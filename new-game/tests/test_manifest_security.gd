extends SceneTree

const SignatureVerifier = preload("res://scripts/updates/content_manifest_signature_verifier.gd")
const UpdateCoordinator = preload("res://scripts/updates/content_update_coordinator.gd")
const EXTERNAL_TEST_PUBLIC_KEY := """-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA0h6yr1n8O4zIqgIfunUC
OhwlRTx+KzoKoM9z5CTxo/v+whQ9EzwJ0V9ALc4B7gu3p6cNGed5ve1cwjsIgrd9
Q6/eCfTxDF4gEMwo1G2XfkkUl1A8FSRzG1l8599yGhMmO+htn2m3jKWtV8anFJzU
4iq+cAyFSYiyCnBaRekK9YthHK69frCDPkGOnTS89ZU8SMTdmkDVgoMTEJOpdfZG
NFWywRZf8fM4YoFs7/6FXIRbCvofWFxMnamg/jLKQcnKTd3lVBoB59bqwVzf0GMr
kFUbDAXDgE7qLZHrE+Z30mq6eJ7lFBs9aa1ggoxrIrK/yhtY6wdXDUkl6sTYOdGl
xQIDAQAB
-----END PUBLIC KEY-----"""
const EXTERNAL_TEST_SIGNATURE := "KMPhy9ynb5UzRNzXmc7sq04EvqQcP9t3+V+CoKE17TOHRlDYW71t3VoAHRT4s5r/jPm31w5HqfHb5zXt+HE9hOUvlsqDHNaqyJAwXoRYIAl5/7Hl+Rfj2VbPdIBAe+TzrW5cqbL8iH3aejtD24KHRhq24noJ7KKCen7doHyj/mwuidFWqH8Zn+OZdCH52VyAUaiAO74jUw3X/pNRUglWP7GaJfDSEdVPuIBjf4XlqW2phfo9oXDWkqJX3yad4c3vp3YQGG+q68mH/vU1JwfHStakrmsrLkF9APr2pMmtxSV5uqf9839spp/5BD4dwIKLhnFL+TK7/dzErraaD0jGFQ=="
const EXTERNAL_TEST_PAYLOAD := "{\"channel\":\"stable\",\"version\":7,\"note\":\"GOOD & EVIL signature fixture\"}"
const COORDINATOR_TEST_PUBLIC_KEY := """-----BEGIN PUBLIC KEY-----
MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvFZmUX8tABRFIZabbQu+
YdHzUar2sfJ20gFZ6KcVvF+2h/92BhKAiJgT0F5+EVDEWW5YS0IkwmrKJ0zqlz2K
nsJJpH2cA5xNSkSHNAWNrDAS/LVJ2wYB9/taJzckqFP90bzjqMa3gYXI3j0tXuuq
XJdwXCHvFG8KRZbdKJrXWhQKGjPpUx2Ehq47QW0gOr7wW7sEO2ezaPCqZf284jVC
ihEAwm+a8eG2I3cP9K842eFKaoVjW0CEOM/sfZpIaDc1dsa8pAQnq/n0GFbbOcPV
jGlmSpCkzqjajSKvivqWFfni1nW8XASxmg9BL1dQaueRfR6lSKaW2bssBV/2df3V
ZQIDAQAB
-----END PUBLIC KEY-----"""
const COORDINATOR_TEST_PAYLOAD := "{\"schema_version\":1,\"channel\":\"stable\",\"app_version\":\"0.1.0\",\"version_code\":1,\"minimum_supported_version_code\":1,\"content_manifest_version\":1,\"content_packs\":[]}"
const COORDINATOR_TEST_SIGNATURE := "ZG6rzQM+gJICgZcEg2SEuX4qRjn60IGIEkoEPom0xVgANHCrKJ72slGmqs7y/utTlFPa0RilrTGYMMmhgKnU5SgIGBQKBQU0eDxMxcOG77Q80ktJronwQoh1LBCaTdhFSyRDeIuYsh8I4+qLYazt4czCc5B3VZZyEoQe+3qV60gzggV6mAPOcGxmqZt5QvVAgJMPEMaFiqZjxavTpK6TkhqR9wmjp97WzJfVjYu41w0rgU1IDFqWCDK0cLd0hjFG9SdfdEyUhn40/TbM0/RmTRut3sagFrTGej0exHCKwia0P7WAfLsZbyUK4mSX6ktNfLgquU3J1Zp3jxcAA2RTCQ=="


func _initialize() -> void:
	print("TRACE manifest-security: start")
	if not _expect(SignatureVerifier.verify_payload(EXTERNAL_TEST_PAYLOAD, EXTERNAL_TEST_SIGNATURE, EXTERNAL_TEST_PUBLIC_KEY), "An OpenSSL-produced RSA/SHA-256 signature must verify in Godot."):
		return
	print("TRACE manifest-security: external fixture verified")
	if not _expect(not SignatureVerifier.verify_payload(EXTERNAL_TEST_PAYLOAD + " ", EXTERNAL_TEST_SIGNATURE, EXTERNAL_TEST_PUBLIC_KEY), "OpenSSL signature must reject altered payload bytes."):
		return
	if not _expect(SignatureVerifier.verify_payload(COORDINATOR_TEST_PAYLOAD, COORDINATOR_TEST_SIGNATURE, COORDINATOR_TEST_PUBLIC_KEY), "A fixed independently signed manifest fixture must verify."):
		return
	if not _expect(not SignatureVerifier.verify_payload(COORDINATOR_TEST_PAYLOAD, COORDINATOR_TEST_SIGNATURE, ""), "A missing publisher key must fail closed."):
		return
	print("TRACE manifest-security: signature acceptance and rejection passed")
	var coordinator := UpdateCoordinator.new()
	coordinator.publisher_public_key_pem = COORDINATOR_TEST_PUBLIC_KEY
	var messages := PackedStringArray()
	coordinator.state_changed.connect(func(_state: int, message: String) -> void: messages.append(message))
	coordinator._installed_app_version_code = 1
	coordinator._installed_content_version = 0
	coordinator._handle_manifest_response(HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"payload": COORDINATOR_TEST_PAYLOAD, "signature": COORDINATOR_TEST_SIGNATURE}).to_utf8_buffer())
	if not _expect(coordinator.state == UpdateCoordinator.State.READY, "A signed, structurally valid manifest must unlock READY. Last message: %s" % (messages[messages.size() - 1] if not messages.is_empty() else "none")):
		coordinator.free()
		return
	print("TRACE manifest-security: coordinator accepted authenticated manifest")
	coordinator._handle_manifest_response(HTTPRequest.RESULT_SUCCESS, 200, JSON.stringify({"payload": COORDINATOR_TEST_PAYLOAD + " ", "signature": COORDINATOR_TEST_SIGNATURE}).to_utf8_buffer())
	if not _expect(coordinator.state == UpdateCoordinator.State.FAILED, "A tampered manifest must fail closed."):
		coordinator.free()
		return
	coordinator.free()
	print("PASS: publisher signature and update-coordinator manifest gate tests.")
	quit(0)


func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("MANIFEST SECURITY TEST FAILURE: " + message)
	quit(1)
	return false
