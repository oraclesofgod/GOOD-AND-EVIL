# GOOD & EVIL — Production updater release runbook

Status: production release pipeline implemented on the audit/staging branch; not yet credentialed or device-accepted.

## Permanent production identity

- Android application ID: `com.elohims.goodandevil`
- Development application ID: `com.elohims.goodandevil.dev`
- Production channel: `stable`
- Development channel: `development`
- Production release preset: `Android Production`
- Production releases must use the same permanent Android release keystore for every version.
- Never replace or regenerate the production keystore after the first production APK is distributed.

## GitHub Actions secrets required

Repository Settings → Secrets and variables → Actions → New repository secret:

| Secret name | Value |
| --- | --- |
| `GAE_PROD_KEYSTORE_BASE64` | Base64 text of the permanent production Android keystore file |
| `GAE_PROD_KEYSTORE_PASSWORD` | Keystore password |
| `GAE_PROD_KEYSTORE_ALIAS` | Key alias inside the keystore |
| `GAE_PUBLISHER_PRIVATE_KEY_PEM` | Entire RSA publisher private PEM; never commit or share |
| `GAE_PUBLISHER_PUBLIC_KEY_PEM` | Matching RSA publisher public PEM |

The release workflow derives the public key from the private key and refuses to build if the two do not match. Secrets are only injected into the release runner. Do not use the development keystore for production.

## Key generation

Generate these keys in a trusted local environment. Keep the production Android keystore and publisher private key backed up offline in separate secure locations. Do not paste either private key into chat, issues, source files or workflow logs.

### Android release keystore

Example command (replace the alias and choose your own strong passwords locally):

```bash
keytool -genkeypair -v -keystore good-and-evil-production.jks -alias goodandevil-release -keyalg RSA -keysize 4096 -validity 10000
```

Export as Base64 for the GitHub secret without uploading the original file to the repository:

```bash
base64 -w 0 good-and-evil-production.jks
```

Copy the output directly into the GitHub Actions secret value. Keep the original keystore and its passwords in secure offline backups.

### Publisher keypair

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out publisher-private.pem
openssl pkey -in publisher-private.pem -pubout -out publisher-public.pem
```

Put the entire contents of `publisher-private.pem` into `GAE_PUBLISHER_PRIVATE_KEY_PEM` and the entire contents of `publisher-public.pem` into `GAE_PUBLISHER_PUBLIC_KEY_PEM`. The release workflow checks that they match and embeds only the public key into the production app.

## Production release workflow

After all five secrets are configured, open Actions → GOOD & EVIL — Production Android release → Run workflow. Supply:
- semantic app version (for example `0.3.0`);
- a production Android versionCode greater than all previously distributed production version codes;
- minimum supported versionCode;
- release notes;
- whether the update is mandatory.

The workflow builds and inspects the APK, verifies the package ID and version code, extracts its signing certificate fingerprint, generates signed app/content manifests, and publishes three assets to a versioned GitHub Release:
- `GOOD_AND_EVIL.apk`
- `app-update-manifest.json`
- `content-update-manifest.json`

The in-game manifest endpoints use GitHub Releases' latest-release asset URLs. The APK URL embedded in each signed app manifest is version-specific.

## Required acceptance tests before production is declared complete

1. CI passes all updater, signature, pack-installer and project-startup tests.
2. Production workflow builds a release-signed APK and validates package ID, version code, APK signature and manifest signature.
3. Install the first production APK on a clean Android test device.
4. Publish a higher versionCode signed by the same Android keystore.
5. The installed app detects the signed manifest, downloads and hashes the APK, confirms package/version/signer identity, and hands off to Android's installer.
6. Confirm Android's user-approved install succeeds, app launches, and saved data survives.
7. Publish a data-only content pack, verify its signature and hashes, activate it, restart the app, and confirm the actual game consumer reads the activated asset.
8. Test cancellation, offline retry, insufficient storage, interrupted downloads, and interrupted activation recovery on-device.

Android requires user confirmation for the package installer handoff; the app cannot silently replace itself. The first production installation and the upgrade path must both be tested. No production APK should be distributed until these acceptance checks pass.
