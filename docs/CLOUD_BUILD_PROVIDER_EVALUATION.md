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

Previously published pricing snapshot:
- Starter: USD $99/month, one project and one concurrent build, PC/Android/iOS.
- Standard: USD $399/month with parallel cloud builds and 100 GB+ artifact storage.

Current public-site recheck (2026-12-13):
- The current site advertises a free pilot on a real Unreal project and managed cloud build runners for PC and mobile.
- Its public FAQ lists Unreal Engine 5.3 through 5.8 and Unreal Engine 6, and asks users of other versions to contact the provider for confirmation. It does **not** publicly confirm UE 5.9 compatibility.
- The current public landing page does not provide a current, verifiable subscription price. The older pricing snapshot above must not be treated as a current quote.
- A free pilot is an invitation to discuss a provider-run evaluation, not proof that this project has been accepted, that UE 5.9 is supported, or that the pilot includes the required build and device tests.

No account has been created and no pricing commitment has been made. Age eligibility, detailed billing limits, runner specifications, retention and security terms must be reviewed by an eligible contracting adult before consideration.

## Additional route checked — Unreal Engine 5.9 UBACloud

UE 5.9 release notes describe **UBACloud (Experimental)**:
- It runs Unreal Build Accelerator helper workers in a developer's own Google Cloud or AWS account.
- It offloads C++ compilation; it is not a managed Unreal Editor workstation or a complete project build-and-test service.
- It does not, by itself, provide asset authoring, editor validation, cooking/packaging orchestration, artifact delivery or physical Android/Windows device testing.
- It requires an existing UE 5.9 installation and local UnrealBuildTool workflow, plus cloud account setup and configuration. Cloud compute and storage may incur charges.
- Because this project does not have a verified Unreal-capable host, approved cloud account or adult-reviewed budget, UBACloud does not clear the Phase One build-environment gate.

This is a potential future compile-acceleration component only, not a substitute for the required build worker.

## Additional route checked — Unreal Cloud Build

The public Unreal Cloud Build page describes Unreal Build Accelerator workers across on-premises and cloud Kubernetes clusters, but says access is currently extremely limited and requires contacting sales. It is not an immediately available, self-serve worker that can be treated as secured for this project.

## Decision and next gate

1. Do not select a paid provider based on marketing pages alone.
2. Do not create accounts, connect the GitHub repository, grant OAuth permissions, upload source or configure signing credentials until an eligible adult has reviewed and accepted the provider's terms, privacy policy and total costs.
3. Ask SpeedrunCI to confirm UE 5.9 support, pilot eligibility, age/contract requirements, exact included build targets, device-test path and all costs before considering a pilot. No connection or commitment is authorised by this evaluation.
4. Treat UBACloud only as experimental compile acceleration; do not count it as the missing editor/build/test worker.
5. Prefer a time-limited, cancellable proof engagement only if the provider offers it under its terms; do not assume a free trial exists.
6. Before connecting any provider, restrict its GitHub installation to this repository and least-privilege permissions.
7. Never upload Android signing keys or release secrets as ordinary repository files. Use the provider's documented protected secret mechanism only after security review.
8. Prove both Windows and Android packages, artifact integrity, logs, build repeatability and test installation before adopting the provider for production.

## Sources reviewed

- Unreal Cloud features: https://unrealcloud.io/features/build-automation
- Unreal Cloud pricing: https://unrealcloud.io/pricing
- Unreal Cloud getting started: https://docs.unrealcloud.io/
- Unreal Cloud security policy: https://docs.unrealcloud.io/site-policy/security-policy
- Unreal Cloud terms: https://docs.unrealcloud.io/site-policy/terms-of-service/
- SpeedrunCI current platform and engine-version FAQ: https://speedrun.ci/
- SpeedrunCI historical pricing page: https://speedrun.ci/pricing
- Unreal Engine 5.9 release notes (UBACloud Experimental): https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes?application_version=5.9
- Unreal Engine 5.9 packaging workflow: https://dev.epicgames.com/documentation/unreal-engine/packaging-your-project?lang=en-US
- Unreal Cloud Build access notice: https://unreal.build/

This is a dated public-information snapshot, not an endorsement or a substitute for reviewing the live contract before use.
