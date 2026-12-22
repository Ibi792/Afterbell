"""Uploads Afterbell's sounds to Roblox with Open Cloud and writes their ids into Data/SoundIds.luau.

Run by the "Upload sounds" GitHub job (.github/workflows/sounds.yml). Standard library only.

What it does:
  1. Reads the sound list from src/shared/Data/Sounds.luau.
  2. Uploads every file that's new or changed since last time (assets/sounds/uploaded.json remembers
     each file's hash and asset id). Roblox can't replace an audio file, so a changed file is a new asset.
  3. Writes every uploaded id into Data/SoundIds.luau (Roblox just keeps a sound quiet until it's
     approved), then waits for Roblox's review where the key is allowed to check it. Still in review
     when time runs out: the next run checks again. Rejected: taken out, and the job says which.

Needs: env ROBLOX_API_KEY (Open Cloud key with asset read and write), and who owns the sounds:
  ROBLOX_CREATOR_USER_ID or ROBLOX_CREATOR_GROUP_ID, or else ROBLOX_UNIVERSE_ID (the owner is looked up).
Options: --dry-run (just print the plan), --wait SECONDS (how long to wait for approval, default 900).
"""
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SOUNDS_LUAU = os.path.join(ROOT, "src", "shared", "Data", "Sounds.luau")
IDS_LUAU = os.path.join(ROOT, "src", "shared", "Data", "SoundIds.luau")
SOUND_DIR = os.path.join(ROOT, "assets", "sounds")
MANIFEST = os.path.join(SOUND_DIR, "uploaded.json")
API = "https://apis.roblox.com"

# ---------------------------------------------------------------- pure parts (tested in test_upload.py)


def parse_sounds(text):
    """name -> file, from lines like:  tap = { file = "tap.ogg", group = "Effects", volume = 0.35 },"""
    out = {}
    for name, file in re.findall(r'^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*\{\s*file\s*=\s*"([^"]+)"', text, re.M):
        out[name] = file
    return out


def plan(sounds, hashes, manifest):
    """Which files need uploading: new, changed, or uploaded before but rejected."""
    todo = []
    for name, file in sorted(sounds.items()):
        entry = manifest.get(file)
        if entry is None or entry.get("sha256") != hashes.get(file) or entry.get("state") == "Rejected":
            todo.append((name, file))
    return todo


def ids_luau(sounds, manifest):
    """The Data/SoundIds.luau text: every uploaded sound that wasn't rejected, sorted, formatted like stylua."""
    lines = []
    for name, file in sorted(sounds.items()):
        entry = manifest.get(file)
        if entry and entry.get("state") != "Rejected" and entry.get("assetId"):
            lines.append("\t%s = %d," % (name, int(entry["assetId"])))
    body = "{\n" + "\n".join(lines) + "\n}" if lines else "{}"
    return (
        "--!strict\n"
        '-- Made by the "Upload sounds" GitHub job (tools/sounds/upload.py). Don\'t edit by hand.\n'
        "-- Sound name (Data/Sounds) -> Roblox asset id.\n"
        "\n"
        "local SoundIds: { [string]: number } = " + body + "\n"
        "\n"
        "return SoundIds\n"
    )


def creator_from_universe(info):
    """Open Cloud's universe answer has "user": "users/123" or "group": "groups/456"."""
    if info.get("group"):
        return {"groupId": info["group"].split("/")[-1]}
    if info.get("user"):
        return {"userId": info["user"].split("/")[-1]}
    return None


def multipart(fields, file_field, file_name, file_bytes, content_type):
    boundary = "----afterbell" + uuid.uuid4().hex
    parts = []
    for key, value in fields.items():
        parts.append(
            ("--%s\r\nContent-Disposition: form-data; name=\"%s\"\r\n\r\n%s\r\n" % (boundary, key, value)).encode()
        )
    parts.append(
        (
            "--%s\r\nContent-Disposition: form-data; name=\"%s\"; filename=\"%s\"\r\nContent-Type: %s\r\n\r\n"
            % (boundary, file_field, file_name, content_type)
        ).encode()
        + file_bytes
        + b"\r\n"
    )
    parts.append(("--%s--\r\n" % boundary).encode())
    return b"".join(parts), "multipart/form-data; boundary=" + boundary


# ---------------------------------------------------------------- talking to Roblox


def call(method, path, key, body=None, content_type=None, tries=5):
    url = path if path.startswith("http") else API + path
    for attempt in range(tries):
        req = urllib.request.Request(url, data=body, method=method)
        req.add_header("x-api-key", key)
        if content_type:
            req.add_header("Content-Type", content_type)
        try:
            with urllib.request.urlopen(req, timeout=60) as res:
                return json.loads(res.read() or b"{}")
        except urllib.error.HTTPError as e:
            detail = e.read().decode(errors="replace")[:500]
            if e.code in (429, 500, 502, 503, 504) and attempt < tries - 1:
                time.sleep(2 ** attempt * 3)
                continue
            raise RuntimeError("%s %s -> %d %s" % (method, url.split("?")[0], e.code, detail))
    raise RuntimeError("unreachable")


def find_creator(key):
    if os.environ.get("ROBLOX_CREATOR_GROUP_ID"):
        return {"groupId": os.environ["ROBLOX_CREATOR_GROUP_ID"]}
    if os.environ.get("ROBLOX_CREATOR_USER_ID"):
        return {"userId": os.environ["ROBLOX_CREATOR_USER_ID"]}
    universe = os.environ.get("ROBLOX_UNIVERSE_ID")
    if universe:
        try:
            found = creator_from_universe(call("GET", "/cloud/v2/universes/%s" % universe, key))
            if found:
                return found
        except RuntimeError as e:
            print("Couldn't look up who owns the experience:", e)
    sys.exit(
        "Don't know who should own the sounds. Add a repo variable ROBLOX_CREATOR_USER_ID "
        "(your Roblox user id) or ROBLOX_CREATOR_GROUP_ID (if the game belongs to a group)."
    )


def upload(key, creator, name, path):
    request = {
        "assetType": "Audio",
        "displayName": "Afterbell " + name.replace("_", " "),
        "description": "Original sound for Afterbell, made with tools/sounds/make_sounds.py.",
        "creationContext": {"creator": creator},
    }
    with open(path, "rb") as f:
        data = f.read()
    ctype = "audio/ogg" if path.endswith(".ogg") else "audio/mpeg"
    body, header = multipart({"request": json.dumps(request)}, "fileContent", os.path.basename(path), data, ctype)
    op = call("POST", "/assets/v1/assets", key, body, header)
    for _ in range(60):
        if op.get("done"):
            response = op.get("response") or {}
            if response.get("assetId"):
                return int(response["assetId"])
            raise RuntimeError("upload of %s finished without an asset id: %s" % (name, json.dumps(op)[:300]))
        time.sleep(2)
        op = call("GET", "/assets/v1/" + op["path"], key)
    raise RuntimeError("upload of %s took too long" % name)


def moderation(key, asset_id):
    """The review state, or None if this key isn't allowed to look (then we just don't wait)."""
    try:
        info = call("GET", "/assets/v1/assets/%d?readMask=moderationResult" % asset_id, key)
    except RuntimeError as e:
        if "-> 403" in str(e) or "-> 401" in str(e):
            print("::warning::Can't check Roblox's review with this key (needs asset read), so not waiting:", e)
            return None
        raise
    return (info.get("moderationResult") or {}).get("moderationState", "Reviewing")


# ---------------------------------------------------------------- main


def sha256(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def main():
    dry = "--dry-run" in sys.argv
    wait = int(sys.argv[sys.argv.index("--wait") + 1]) if "--wait" in sys.argv else 900
    with open(SOUNDS_LUAU) as f:
        sounds = parse_sounds(f.read())
    manifest = {}
    if os.path.exists(MANIFEST):
        with open(MANIFEST) as f:
            manifest = json.load(f)
    hashes = {file: sha256(os.path.join(SOUND_DIR, file)) for file in sounds.values()}
    todo = plan(sounds, hashes, manifest)
    pending = [file for file, e in manifest.items() if e.get("state") == "Reviewing" and e.get("sha256") == hashes.get(file)]
    print("%d sounds, %d to upload, %d waiting on review" % (len(sounds), len(todo), len(pending)))
    for name, file in todo:
        print("  upload:", name, file)
    if dry:
        return
    key = os.environ.get("ROBLOX_API_KEY")
    if not key:
        sys.exit("No ROBLOX_API_KEY, nothing uploaded.")
    if todo:
        creator = find_creator(key)
        for name, file in todo:
            asset_id = upload(key, creator, name, os.path.join(SOUND_DIR, file))
            manifest[file] = {"sha256": hashes[file], "assetId": asset_id, "state": "Reviewing"}
            pending.append(file)
            print("  uploaded %s as %d" % (name, asset_id))
            save_manifest(manifest)  # keep what's done even if a later one fails
    # Save the ids now, then wait for moderation.
    with open(IDS_LUAU, "w") as f:
        f.write(ids_luau(sounds, manifest))
    deadline = time.time() + wait
    rejected = []
    while pending:
        for file in list(pending):
            state = moderation(key, manifest[file]["assetId"])
            if state is None:
                pending = []
                break
            if state != "Reviewing":
                manifest[file]["state"] = state
                pending.remove(file)
                print("  %s: %s" % (file, state))
                if state == "Rejected":
                    rejected.append(file)
        if not pending or time.time() > deadline:
            break
        time.sleep(20)
    save_manifest(manifest)
    with open(IDS_LUAU, "w") as f:
        f.write(ids_luau(sounds, manifest))
    if pending:
        print("Still in review (the next run checks again):", ", ".join(pending))
    if rejected:
        sys.exit("Roblox rejected: " + ", ".join(rejected))


def save_manifest(manifest):
    with open(MANIFEST, "w") as f:
        json.dump(manifest, f, indent=2, sort_keys=True)
        f.write("\n")


if __name__ == "__main__":
    main()
