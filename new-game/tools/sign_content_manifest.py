#!/usr/bin/env python3
"""Sign an exact UTF-8 JSON manifest payload with an offline RSA private key.

The private key is read from disk and is never copied into the output envelope.
OpenSSL performs RSA/SHA-256 signing; the game verifies the detached signature.
"""
from __future__ import annotations

import argparse
import base64
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path


class ManifestSigningError(Exception):
    pass


def sign_manifest(payload_path: Path, private_key_path: Path, output_path: Path) -> dict[str, object]:
    payload_path = payload_path.resolve(strict=True)
    private_key_path = private_key_path.resolve(strict=True)
    output_path = output_path.resolve()
    if not payload_path.is_file() or not private_key_path.is_file():
        raise ManifestSigningError("payload and private key must be regular files")
    if payload_path == output_path or private_key_path == output_path:
        raise ManifestSigningError("output must not overwrite the payload or private key")
    openssl = shutil.which("openssl")
    if not openssl:
        raise ManifestSigningError("OpenSSL is required but was not found on PATH")

    payload_bytes = payload_path.read_bytes()
    try:
        payload_text = payload_bytes.decode("utf-8", errors="strict")
        parsed = json.loads(payload_text)
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise ManifestSigningError(f"manifest payload must be valid UTF-8 JSON: {error}") from error
    if not isinstance(parsed, dict):
        raise ManifestSigningError("manifest payload must be a JSON object")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    fd, signature_name = tempfile.mkstemp(prefix=".manifest-signature-", suffix=".bin", dir=output_path.parent)
    os.close(fd)
    signature_path = Path(signature_name)
    fd, envelope_name = tempfile.mkstemp(prefix=".manifest-envelope-", suffix=".tmp", dir=output_path.parent)
    os.close(fd)
    envelope_temp = Path(envelope_name)
    try:
        completed = subprocess.run(
            [openssl, "dgst", "-sha256", "-sign", str(private_key_path),
             "-out", str(signature_path), str(payload_path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if completed.returncode != 0:
            detail = completed.stderr.strip() or "OpenSSL signing failed"
            raise ManifestSigningError(detail)
        signature = signature_path.read_bytes()
        if not signature:
            raise ManifestSigningError("OpenSSL produced an empty signature")
        envelope = {
            "payload": payload_text,
            "signature": base64.b64encode(signature).decode("ascii"),
        }
        with envelope_temp.open("w", encoding="utf-8", newline="\n") as stream:
            json.dump(envelope, stream, ensure_ascii=False, separators=(",", ":"))
            stream.write("\n")
            stream.flush()
            os.fsync(stream.fileno())
        os.replace(envelope_temp, output_path)
        return {
            "output": str(output_path),
            "payload_bytes": len(payload_bytes),
            "signature_bytes": len(signature),
            "algorithm": "RSA-SHA256",
        }
    finally:
        signature_path.unlink(missing_ok=True)
        envelope_temp.unlink(missing_ok=True)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("payload", type=Path, help="exact UTF-8 JSON manifest payload")
    parser.add_argument("private_key", type=Path, help="offline PEM RSA private key")
    parser.add_argument("output", type=Path, help="signed manifest envelope output")
    args = parser.parse_args(argv)
    try:
        result = sign_manifest(args.payload, args.private_key, args.output)
    except (OSError, ManifestSigningError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2
    print(json.dumps(result, sort_keys=True, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
