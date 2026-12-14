import hashlib
import json
import struct
import tempfile
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from build_content_pack import MAGIC, build_pack, PackBuildError


class ContentPackBuilderTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.root = Path(self.temp.name)
        self.source = self.root / "assets"
        self.source.mkdir()
        (self.source / "district").mkdir()
        (self.source / "district" / "market.glb").write_bytes(b"glb-bytes-" * 12000)
        (self.source / "audio.ogg").write_bytes(b"audio-fixture")

    def tearDown(self):
        self.temp.cleanup()

    def test_builds_runtime_compatible_streaming_pack(self):
        output = self.root / "first.gae"
        result = build_pack(self.source, output)
        raw = output.read_bytes()
        self.assertEqual(raw[:8], MAGIC)
        header_size = struct.unpack("<Q", raw[8:16])[0]
        header = json.loads(raw[16:16 + header_size].decode("utf-8"))
        payload = raw[16 + header_size:]
        self.assertEqual(header["format_version"], 1)
        self.assertEqual([entry["path"] for entry in header["entries"]], ["audio.ogg", "district/market.glb"])
        expected_offset = 0
        for entry in header["entries"]:
            size = entry["size_bytes"]
            chunk = payload[entry["offset"]:entry["offset"] + size]
            self.assertEqual(entry["offset"], expected_offset)
            self.assertEqual(len(chunk), size)
            self.assertEqual(hashlib.sha256(chunk).hexdigest(), entry["sha256"])
            expected_offset += size
        self.assertEqual(expected_offset, len(payload))
        self.assertEqual(result["size_bytes"], len(raw))
        self.assertEqual(result["sha256"], hashlib.sha256(raw).hexdigest())

    def test_build_is_byte_deterministic(self):
        first = self.root / "first.gae"
        second = self.root / "second.gae"
        build_pack(self.source, first)
        build_pack(self.source, second)
        self.assertEqual(first.read_bytes(), second.read_bytes())

    def test_existing_output_requires_force(self):
        output = self.root / "existing.gae"
        output.write_bytes(b"keep-me")
        with self.assertRaises(PackBuildError):
            build_pack(self.source, output)
        self.assertEqual(output.read_bytes(), b"keep-me")

    def test_rejects_case_collisions_and_unsafe_paths(self):
        (self.source / "district" / "Market.glb").write_bytes(b"other")
        with self.assertRaises(PackBuildError):
            build_pack(self.source, self.root / "case.gae")
        (self.source / "district" / "Market.glb").unlink()
        (self.source / "CON.glb").write_bytes(b"reserved")
        with self.assertRaises(PackBuildError):
            build_pack(self.source, self.root / "reserved.gae")

    def test_rejects_executable_and_empty_files(self):
        (self.source / "payload.gd").write_text("extends Node")
        with self.assertRaises(PackBuildError):
            build_pack(self.source, self.root / "script.gae")
        (self.source / "payload.gd").unlink()
        (self.source / "empty.json").write_bytes(b"")
        with self.assertRaises(PackBuildError):
            build_pack(self.source, self.root / "empty.gae")

    def test_output_must_be_outside_source(self):
        with self.assertRaises(PackBuildError):
            build_pack(self.source, self.source / "recursive.gae")


if __name__ == "__main__":
    unittest.main()
