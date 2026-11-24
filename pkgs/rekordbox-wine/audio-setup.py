"""Seed upstream's conservative audio settings while rekordbox is stopped."""

import pathlib
import shutil
import sys
import xml.etree.ElementTree as ET

users = pathlib.Path(sys.argv[1]) / "drive_c/users"
for roaming in users.glob("*/AppData/Roaming"):
    if roaming.parts[-3].lower() in {"public", "default", "default user"}:
        continue
    path = roaming / "Pioneer/rekordbox6/rekordbox3.settings"
    tree = ET.parse(path) if path.exists() else ET.ElementTree(ET.Element("PROPERTIES"))
    root = tree.getroot()
    if root.tag != "PROPERTIES":
        raise ValueError(f"Unexpected settings format: {path}")
    changed = False
    for name, value in (("WasapiPolling", "1"), ("AudioBufferSize", "512")):
        element = root.find(f"VALUE[@name='{name}']")
        if element is None:
            element = ET.SubElement(root, "VALUE", name=name)
        current = element.get("val", "")
        if name == "AudioBufferSize" and current.isdigit() and int(current) >= 512:
            continue
        if current != value:
            element.set("val", value)
            changed = True
    if changed:
        path.parent.mkdir(parents=True, exist_ok=True)
        if path.exists():
            shutil.copy2(path, path.with_suffix(".settings.rbw-backup"))
        temporary = path.with_suffix(".settings.tmp")
        tree.write(temporary, encoding="utf-8", xml_declaration=True)
        temporary.replace(path)
