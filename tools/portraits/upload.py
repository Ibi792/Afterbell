"""Uploads Afterbell's portrait images to Roblox with Open Cloud and writes their ids into Data/PortraitIds.luau.

Run by the "Upload portraits" GitHub job (.github/workflows/portraits.yml). Standard library only.
Same idea as tools/sounds/upload.py (and it reuses that file's Roblox helpers):
  1. Finds every assets/portraits/<Who>_<mood>.png (made by tools/portraits/make_portraits.py).
  2. Uploads the new or changed ones as Image assets (assets/portraits/uploaded.json remembers each file's
     hash and asset id). An Image id works straight in ImageLabel.Image as rbxassetid://<id>.
  3. Writes Data/PortraitIds.luau (Who -> mood -> id), then waits for Roblox's review where the key can check.

Needs: env ROBLOX_API_KEY (Open Cloud key with asset read and write) and who owns the images, as for sounds.
Options: --dry-run (just print the plan), --wait SECONDS (how long to wait for approval, default 900).
"""
import importlib.util
import json
import os
import re
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
PORTRAIT_DIR = os.path.join(ROOT, "assets", "portraits")
MANIFEST = os.path.join(PORTRAIT_DIR, "uploaded.json")
IDS_LUAU = os.path.join(ROOT, "src", "shared", "Data", "PortraitIds.luau")
NAME = re.compile(r"^([A-Z][A-Za-z]+)_(normal|smirk|worried|shocked)\.png$")

_spec = importlib.util.spec_from_file_location("sound_upload", os.path.join(ROOT, "tools", "sounds", "upload.py"))
sound_upload = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(sound_upload)

# ---------------------------------------------------------------- pure parts (tested in test_upload.py)


def portrait_files(names):
    """(who, mood, file) for every portrait file name, sorted."""
    out = []
    for name in sorted(names):
        m = NAME.match(name)
        if m:
            out.append((m.group(1), m.group(2), name))
    return out


def plan(files, hashes, manifest):
    """Which files need uploading: new, changed, or uploaded before but rejected."""
    todo = []
    for who, mood, file in files:
        entry = manifest.get(file)
        if entry is None or entry.get("sha256") != hashes.get(file) or entry.get("state") == "Rejected":
            todo.append(file)
    return todo


def ids_luau(files, manifest):
    """The Data/PortraitIds.luau text: who -> mood -> id, for every uploaded image that wasn't rejected."""
    table = {}
    for who, mood, file in files:
        entry = manifest.get(file)
        if entry and entry.get("state") != "Rejected" and entry.get("assetId"):
            table.setdefault(who, {})[mood] = int(entry["assetId"])
    lines = [
        "--!strict",
        "-- Written by the Upload portraits job (tools/portraits/upload.py). Don't edit by hand.",
        "-- Who -> mood -> Roblox image id. Anyone missing here is drawn with UI frames instead (PortraitView).",
        "",
        "local PortraitIds: { [string]: { [string]: number } } = {",
    ]
    for who in sorted(table):
        lines.append("\t%s = {" % who)
        for mood in sorted(table[who]):
            lines.append("\t\t%s = %d," % (mood, table[who][mood]))
        lines.append("\t},")
    lines += ["}", "", "return PortraitIds", ""]
    return "\n".join(lines)


# ---------------------------------------------------------------- talking to Roblox


def upload(key, creator, name, path):
    request = {
        "assetType": "Image",
        "displayName": "Afterbell " + name.replace("_", " ").replace(".png", ""),
        "description": "Original portrait for Afterbell, drawn with tools/portraits/make_portraits.py.",
        "creationContext": {"creator": creator},
    }
    with open(path, "rb") as f:
        data = f.read()
    body, header = sound_upload.multipart({"request": json.dumps(request)}, "fileContent", name, data, "image/png")
    op = sound_upload.call("POST", "/assets/v1/assets", key, body, header)
    for _ in range(60):
        if op.get("done"):
            response = op.get("response") or {}
            if response.get("assetId"):
                return int(response["assetId"])
            raise RuntimeError("upload of %s finished without an asset id: %s" % (name, json.dumps(op)[:300]))
        time.sleep(2)
        op = sound_upload.call("GET", "/assets/v1/" + op["path"], key)
    raise RuntimeError("upload of %s took too long" % name)


def save_manifest(manifest):
    with open(MANIFEST, "w") as f:
        json.dump(manifest, f, indent=2, sort_keys=True)
        f.write("\n")


def write_ids(files, manifest):
    with open(IDS_LUAU, "w") as f:
        f.write(ids_luau(files, manifest))


def main():
    dry = "--dry-run" in sys.argv
    wait = int(sys.argv[sys.argv.index("--wait") + 1]) if "--wait" in sys.argv else 900
    files = portrait_files(os.listdir(PORTRAIT_DIR))
    manifest = {}
    if os.path.exists(MANIFEST):
        with open(MANIFEST) as f:
            manifest = json.load(f)
    hashes = {file: sound_upload.sha256(os.path.join(PORTRAIT_DIR, file)) for _, _, file in files}
    todo = plan(files, hashes, manifest)
    pending = [f for f, e in manifest.items() if e.get("state") == "Reviewing" and e.get("sha256") == hashes.get(f)]
    print("%d portraits, %d to upload, %d waiting on review" % (len(files), len(todo), len(pending)))
    if dry:
        for file in todo:
            print("  upload:", file)
        return
    key = os.environ.get("ROBLOX_API_KEY")
    if not key:
        sys.exit("No ROBLOX_API_KEY, nothing uploaded.")
    if todo:
        creator = sound_upload.find_creator(key)
        for file in todo:
            asset_id = upload(key, creator, file, os.path.join(PORTRAIT_DIR, file))
            manifest[file] = {"sha256": hashes[file], "assetId": asset_id, "state": "Reviewing"}
            pending.append(file)
            print("  uploaded %s as %d" % (file, asset_id))
            save_manifest(manifest)
    write_ids(files, manifest)
    deadline = time.time() + wait
    rejected = []
    while pending:
        for file in list(pending):
            state = sound_upload.moderation(key, manifest[file]["assetId"])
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
    write_ids(files, manifest)
    if pending:
        print("Still in review (the next run checks again):", ", ".join(pending))
    if rejected:
        sys.exit("Roblox rejected: " + ", ".join(rejected))


if __name__ == "__main__":
    main()
