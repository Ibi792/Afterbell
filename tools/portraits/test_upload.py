"""Checks the pure parts of tools/portraits/upload.py. Run: python3 tools/portraits/test_upload.py"""
import importlib.util
import os

spec = importlib.util.spec_from_file_location("portrait_upload", os.path.join(os.path.dirname(__file__), "upload.py"))
up = importlib.util.module_from_spec(spec)
spec.loader.exec_module(up)

files = up.portrait_files(["Juno_normal.png", "Juno_smirk.png", "Theo_normal.png", "Juno_normal.svg", "readme.txt", "x_bad.png"])
assert [f[2] for f in files] == ["Juno_normal.png", "Juno_smirk.png", "Theo_normal.png"], files
assert files[0][:2] == ("Juno", "normal")

hashes = {"Juno_normal.png": "a", "Juno_smirk.png": "b", "Theo_normal.png": "c"}
manifest = {
    "Juno_normal.png": {"sha256": "a", "assetId": 11, "state": "Approved"},
    "Juno_smirk.png": {"sha256": "old", "assetId": 12, "state": "Approved"},
    "Theo_normal.png": {"sha256": "c", "assetId": 13, "state": "Rejected"},
}
assert up.plan(files, hashes, manifest) == ["Juno_smirk.png", "Theo_normal.png"]

text = up.ids_luau(files, manifest)
assert "Juno = {" in text and "normal = 11," in text and "smirk = 12," in text
assert "Theo" not in text, "rejected images stay out"
assert text.startswith("--!strict") and text.endswith("return PortraitIds\n")
print("portrait upload checks passed")
