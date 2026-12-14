extends RefCounted
class_name ContentManifestSignatureVerifier
## Verifies the exact UTF-8 payload bytes using an embedded RSA public key.
## The private signing key must never be shipped in the game.

static func verify_payload(payload_text: String, signature_base64: String, public_key_pem: String) -> bool:
	if payload_text.is_empty() or signature_base64.is_empty() or public_key_pem.is_empty():
		return false
	var signature := Marshalls.base64_to_raw(signature_base64)
	if signature.is_empty():
		return false
	var key := CryptoKey.new()
	if key.load_from_string(public_key_pem, true) != OK or not key.is_public_only():
		return false
	var payload_hash := payload_text.to_utf8_buffer().sha256_buffer()
	if payload_hash.size() != 32:
		return false
	var crypto := Crypto.new()
	return crypto.verify(HashingContext.HASH_SHA256, payload_hash, signature, key)
