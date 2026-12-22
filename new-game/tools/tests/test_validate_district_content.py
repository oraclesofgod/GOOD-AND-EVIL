import json
import struct
import tempfile
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from validate_district_content import DistrictValidationError, validate_district


class DistrictContentPreflightTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        (self.root / "districts/market").mkdir(parents=True)
        (self.root / "models").mkdir()
        (self.root / "models/market.glb").write_bytes(self.make_glb())
        self.layout_path = self.root / "districts/market/layout.json"
        self.write_layout()

    def tearDown(self):
        self.temp.cleanup()

    @staticmethod
    def make_glb(document=None):
        if document is None:
            document = {"asset": {"version": "2.0"}, "scene": 0, "scenes": [{"nodes": [0]}], "nodes": [{"name": "MarketFixture"}]}
        raw = json.dumps(document, separators=(",", ":")).encode("utf-8")
        raw += b" " * ((4 - len(raw) % 4) % 4)
        return struct.pack("<5I", 0x46546C67, 2, 20 + len(raw), len(raw), 0x4E4F534A) + raw

    def write_layout(self, asset="models/market.glb"):
        self.layout_path.write_text(json.dumps({
            "schema_version": 1,
            "template_id": "market_district",
            "placements": [{
                "instance_id": "market_shop_01",
                "asset_path": asset,
                "position": [-12, 0, -8],
                "rotation": [0, 0, 0],
                "scale": [1, 1, 1]
            }]
        }), encoding="utf-8")

    def test_valid_layout_and_self_contained_glb(self):
        report = validate_district(self.root, "districts/market/layout.json")
        self.assertTrue(report["valid"])
        self.assertEqual(report["template_id"], "market_district")
        self.assertEqual(report["placement_count"], 1)
        self.assertEqual(report["models"], ["models/market.glb"])

    def test_rejects_missing_model_and_traversal(self):
        self.write_layout("../outside.glb")
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")
        self.write_layout("models/missing.glb")
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")

    def test_rejects_duplicate_ids_and_invalid_scale(self):
        document = json.loads(self.layout_path.read_text())
        document["placements"].append(dict(document["placements"][0]))
        self.layout_path.write_text(json.dumps(document))
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")
        self.write_layout()
        document = json.loads(self.layout_path.read_text())
        document["placements"][0]["scale"] = [1, 0, 1]
        self.layout_path.write_text(json.dumps(document))
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")

    def test_rejects_external_uri_glb(self):
        self.write_layout()
        (self.root / "models/market.glb").write_bytes(self.make_glb({
            "asset": {"version": "2.0"},
            "images": [{"uri": "../outside.png"}],
            "scene": 0,
            "scenes": [{"nodes": []}]
        }))
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")

    def test_rejects_invalid_glb_header_and_layout_schema(self):
        (self.root / "models/market.glb").write_bytes(b"not-glb")
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")
        (self.root / "models/market.glb").write_bytes(self.make_glb())
        self.write_layout()
        document = json.loads(self.layout_path.read_text())
        document["schema_version"] = 2
        self.layout_path.write_text(json.dumps(document))
        with self.assertRaises(DistrictValidationError):
            validate_district(self.root, "districts/market/layout.json")


if __name__ == "__main__":
    unittest.main()
