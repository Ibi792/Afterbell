"""Checks the parts of upload.py that don't need Roblox. Run: python3 tools/sounds/test_upload.py"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
import upload  # noqa: E402

text = open(upload.SOUNDS_LUAU).read()
sounds = upload.parse_sounds(text)
assert sounds["tap"] == "tap.ogg", sounds
assert "Sound" not in sounds and "file" not in sounds and len(sounds) >= 13, sounds
for name, file in sounds.items():
    assert os.path.isfile(os.path.join(upload.SOUND_DIR, file)), file

hashes = {"a.ogg": "1", "b.ogg": "2", "c.ogg": "3", "d.ogg": "4"}
manifest = {
    "a.ogg": {"sha256": "1", "assetId": 11, "state": "Approved"},
    "b.ogg": {"sha256": "old", "assetId": 12, "state": "Approved"},
    "c.ogg": {"sha256": "3", "assetId": 13, "state": "Rejected"},
}
four = {"a": "a.ogg", "b": "b.ogg", "c": "c.ogg", "d": "d.ogg"}
assert upload.plan(four, hashes, manifest) == [("b", "b.ogg"), ("c", "c.ogg"), ("d", "d.ogg")]

out = upload.ids_luau(four, manifest)
assert "\ta = 11," in out and "b = 12" in out and "c = 13" not in out and "d =" not in out, out
manifest["d.ogg"] = {"sha256": "4", "assetId": 14, "state": "Reviewing"}
assert "d = 14" in upload.ids_luau(four, manifest), "ids go in while Roblox reviews"
assert upload.ids_luau(four, {}).count("= {}") == 1
import json  # noqa: E402

saved = json.load(open(upload.MANIFEST)) if os.path.exists(upload.MANIFEST) else {}
assert open(upload.IDS_LUAU).read() == upload.ids_luau(sounds, saved), "Data/SoundIds.luau is out of date"

assert upload.creator_from_universe({"user": "users/42"}) == {"userId": "42"}
assert upload.creator_from_universe({"group": "groups/7", "user": None}) == {"groupId": "7"}
assert upload.creator_from_universe({}) is None

body, header = upload.multipart({"request": "{}"}, "fileContent", "x.ogg", b"OggS", "audio/ogg")
boundary = header.split("boundary=")[1]
assert body.startswith(b"--" + boundary.encode()) and b'name="fileContent"; filename="x.ogg"' in body
assert body.endswith(("--%s--\r\n" % boundary).encode())
print("upload.py checks passed")
