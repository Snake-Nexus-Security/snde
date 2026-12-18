"""Validate the supplied source snapshot without launching SNDE."""
from configparser import ConfigParser
from hashlib import sha256
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
entries = {}
for line in (root / "SOURCE-SHA256SUMS").read_text(encoding="utf-8").splitlines():
    digest, name = line.split("  ", 1)
    rel = Path(name)
    if rel.is_absolute() or ".." in rel.parts or name in entries:
        raise SystemExit("Invalid source manifest")
    entries[name] = digest
for name, digest in entries.items():
    p = root / name
    if not p.is_file() or p.is_symlink() or sha256(p.read_bytes()).hexdigest() != digest:
        raise SystemExit(f"FAIL: {name}")
subprocess.run(["bash", "-n", str(root / "snde-session")], check=True)
ET.parse(root / "config/openbox/rc.xml")
for name in ("snde.desktop", "snde-app.desktop"):
    config = ConfigParser(interpolation=None)
    config.read(root / "packaging" / name, encoding="utf-8")
    entry = config["Desktop Entry"]
    for key in ("Name", "Exec", "TryExec", "Type"):
        if not entry.get(key):
            raise SystemExit(f"FAIL: {name} missing {key}")
    if entry["Type"] != "Application":
        raise SystemExit(f"FAIL: {name} invalid Type")
print(f"PASS: {len(entries)} original files verified; session syntax, XML and desktop metadata checked.")
print("No session launched and no C++ or QML compilation performed.")
