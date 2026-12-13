# Cloud Build Provider Evaluation

**Reviewed:** 2026-12-13
**Decision:** No provider selected; no account connected; no paid service activated.

## Candidate A — Unreal Cloud

Publicly advertised capabilities:
- GitHub or Perforce source connection.
- Windows 64-bit, Linux and Android build targets.
- Standard Epic Unreal Engine versions.
- Fresh 8-vCPU build machines.
- Build logs and downloadable artifacts; public feature page says artifacts are retained for 30 days.

Published pricing snapshot:
- Standard: USD $20 per seat/month.
- Includes one concurrent build, 120 build minutes and 5 GB storage.
- Additional compute: USD $0.08 per build minute.
- Additional storage: USD $0.17 per GB/month.
- Runner disk cap: 200 GiB including preinstalled software.
- No free trial; paid subscription required to use the service.

Important eligibility and contract constraint:
- The provider's Terms of Service require the account user to be at least 18 years old (or the local age of majority) and capable of entering a binding contract.
- The terms also state the service is not directed to children and may not be used on behalf of a child under 16.
- This project must not evade these restrictions or create an account using false details. Any future contracting decision requires an eligible adult to independently review and accept the terms and costs.

Security notes from the provider's published policy:
- Infrastructure is hosted on Google Cloud Platform in US regions.
- Credentials are described as encrypted at rest and traffic encrypted in transit.
- The provider states it is not yet SOC 2 certified.
- Source and build artifacts would leave the project's GitHub environment and be processed/stored by the provider; review privacy, retention, permissions and data residency before any connection.

## Candidate B — SpeedrunCI

Publicly advertised capabilities:
- Managed Unreal build environments, SDKs, packaging and signing.
- Windows and Android build support.
- Google Play AAB output with Google Play Asset Delivery support is described on its builds page.

Published pricing snapshot:
- Free tier covers planning/docs/repos but does not include builds.
- Starter: USD $99/month, one project and one concurrent build, PC/Android/iOS.
- Standard: USD $399/month with parallel cloud builds and 100 GB+ artifact storage.

No account has been created and no pricing commitment has been made. Age eligibility, detailed billing limits, runner specifications, retention and security terms must be reviewed by an eligible contracting adult before consideration.

## Decision and next gate

1. Do not select a paid provider based on marketing pages alone.
2. Do not create accounts, connect the GitHub repository, grant OAuth permissions, upload source or configure signing credentials until an eligible adult has reviewed and accepted the provider's terms, privacy policy and total costs.
3. Prefer a time-limited, cancellable proof engagement only if the provider offers it under its terms; do not assume a free trial exists.
4. Before connecting any provider, restrict its GitHub installation to this repository and least-privilege permissions.
5. Never upload Android signing keys or release secrets as ordinary repository files. Use the provider's documented protected secret mechanism only after security review.
6. Prove both Windows and Android packages, artifact integrity, logs, build repeatability and test installation before adopting the provider for production.

## Sources reviewed

- Unreal Cloud features: https://unrealcloud.io/features/build-automation
- Unreal Cloud pricing: https://unrealcloud.io/pricing
- Unreal Cloud getting started: https://docs.unrealcloud.io/
- Unreal Cloud security policy: https://docs.unrealcloud.io/site-policy/security-policy
- Unreal Cloud terms: https://docs.unrealcloud.io/site-policy/terms-of-service/
- SpeedrunCI builds: https://speedrun.ci/en/builds
- SpeedrunCI pricing: https://speedrun.team/en/pricing

This is a dated public-information snapshot, not an endorsement or a substitute for reviewing the live contract before use.
