import base64
import json
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from sign_content_manifest import ManifestSigningError, sign_manifest


@unittest.skipUnless(shutil.which("openssl"), "OpenSSL is required for signing interoperability tests")
class ManifestSignerTests(unittest.TestCase):
    def test_signs_exact_utf8_payload_into_runtime_envelope(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            private_key = root / "publisher-private.pem"
            public_key = root / "publisher-public.pem"
            payload = root / "manifest.json"
            envelope_path = root / "manifest.envelope.json"
            payload_bytes = '{"channel":"stable","note":"Elohim — GOOD & EVIL"}'.encode("utf-8")
            payload.write_bytes(payload_bytes)
            subprocess.run(
                ["openssl", "genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048",
                 "-out", str(private_key)],
                check=True, capture_output=True,
            )
            subprocess.run(
                ["openssl", "pkey", "-in", str(private_key), "-pubout", "-out", str(public_key)],
                check=True, capture_output=True,
            )

            result = sign_manifest(payload, private_key, envelope_path)
            envelope = json.loads(envelope_path.read_text(encoding="utf-8"))
            self.assertEqual(envelope["payload"].encode("utf-8"), payload_bytes)
            signature = base64.b64decode(envelope["signature"], validate=True)
            signature_file = root / "signature.bin"
            signature_file.write_bytes(signature)
            verified = subprocess.run(
                ["openssl", "dgst", "-sha256", "-verify", str(public_key),
                 "-signature", str(signature_file), str(payload)],
                check=False, capture_output=True, text=True,
            )
            self.assertEqual(verified.returncode, 0, verified.stderr + verified.stdout)
            self.assertEqual(result["algorithm"], "RSA-SHA256")
            self.assertFalse(envelope_path.read_text(encoding="utf-8").find("PRIVATE KEY") >= 0)

    def test_rejects_non_object_payload(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            private_key = root / "publisher-private.pem"
            payload = root / "manifest.json"
            payload.write_text("[]", encoding="utf-8")
            subprocess.run(
                ["openssl", "genpkey", "-algorithm", "RSA", "-pkeyopt", "rsa_keygen_bits:2048",
                 "-out", str(private_key)],
                check=True, capture_output=True,
            )
            with self.assertRaises(ManifestSigningError):
                sign_manifest(payload, private_key, root / "envelope.json")


if __name__ == "__main__":
    unittest.main()
