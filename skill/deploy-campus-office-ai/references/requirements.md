# Deployment requirements

Collect these values before applying changes:

- Windows edition/build and whether the user has local administrator rights.
- Existing non-system drive and intended root, for example `D:\CampusOfficeAI`. Keep only small Windows launchers on C:; place Hermes program/data, model caches, OpenSquilla source, Vault, logs, and workspaces under the chosen root.
- GPU is not required on the workstation when inference runs on campus HPC.
- Campus endpoint base URL, TLS certificate status, VPN requirement, and IP allowlist.
- Exact server-side model IDs returned by `/v1/models`; never infer them from marketing names.
- API-key environment-variable name. Have the user set its value locally.
- Whether NVIDIA means hosted NVIDIA API, a campus-hosted NIM endpoint, or an NVIDIA GPU cluster running vLLM.
- Obsidian Vault path, allowed roots, excluded paths, AI inbox, and team sharing method.
- Identity source, user roles, audit retention, data classification, and external-fallback policy.
- Approved ports and whether Hermes/OpenSquilla are loopback-only or centrally hosted.

Use ports chosen by the existing installation. Detect conflicts rather than assuming defaults.

Do not proceed when the endpoint certificate is invalid, restricted data may route externally, model IDs are unknown, the Vault boundary is undefined, or the user has not approved installation.
