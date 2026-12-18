"""Convert Solved Exile XML or PoB code for the legacy PoB2 quest config."""
import base64
import sys
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path

FIXED = {
    "questGemcrustSkullUsed": "questInterlude 3Kriar VillageLythara",
    "questWaterWheelVial-TitansHeadUsed": "questInterlude 2Khari CrossingMolten Shrine",
}
# Legacy PoB uses the full option text. Tattoo3 follows the first two IDs.
CHOICES = {
    ("questTattoo1UsedMaster", "Tattoo1_2Used"):
        ("questAct 4Halls Of The DeadTawhoa's Test", "+5% to Lightning Resistance"),
    ("questTattoo2UsedMaster", "Tattoo2_2Used"):
        ("questAct 4Halls Of The DeadTasalio's Test", "+5% to Cold Resistance"),
    ("questTattoo3UsedMaster", "Tattoo3_2Used"):
        ("questAct 4Halls Of The DeadNgamahu's Test", "+5% to Fire Resistance"),
}


def convert(data):
    if not data.lstrip().startswith(b"<"):
        code = b"".join(data.split())
        if not code:
            raise ValueError("PoB code file is empty")
        data = zlib.decompress(base64.urlsafe_b64decode(code + b"==="))
    root = ET.fromstring(data)
    if root.tag != "PathOfBuilding2":
        raise ValueError("Expected a PoB2 build")
    for config in root.findall("./Config/ConfigSet"):
        inputs = {i.get("name"): i for i in config.findall("Input")}
        for key, node in inputs.items():
            if key in FIXED and node.get("boolean") in ("true", "false"):
                name, attr, value = FIXED[key], "boolean", node.get("boolean")
            elif (key, node.get("string")) in CHOICES:
                name, value = CHOICES[key, node.get("string")]
                attr = "string"
            else:
                continue
            if name in inputs:
                if inputs[name].get(attr) != value:
                    raise ValueError(f"Conflicting quest settings for {name}")
            else:
                ET.SubElement(config, "Input", name=name, **{attr: value})
    return ET.tostring(root, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    try:
        result = convert(Path(sys.argv[1]).read_bytes())
    except (ValueError, ET.ParseError, zlib.error) as error:
        sys.exit(f"Invalid PoB input: {error}")
    with Path(sys.argv[2]).open("xb") as output:
        output.write(result)
