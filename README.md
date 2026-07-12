# CampusOfficeAI

Windows-first, privacy-aware office automation built around Hermes Agent, OpenSquilla, campus-hosted Qwen/DeepSeek models, NVIDIA NIM, and Obsidian.

> **v0.1-alpha:** developer preview. Use on a test workstation first. Do not process regulated, clinical, personnel, financial, or otherwise restricted data until your institution has approved the deployment and access controls.

[中文说明](README.zh-CN.md) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md)

## Why

CampusOfficeAI turns a Windows workstation into an entry point for private AI workflows while keeping model inference on a campus supercomputer or approved NVIDIA endpoint. Hermes owns tools, skills, profiles, cron, and workflow execution. OpenSquilla is used only as the model router. Obsidian remains the human-editable knowledge layer.

## Architecture

```mermaid
flowchart LR
  U[Windows user] --> H[Hermes]
  H --> S[Office and research skills]
  H --> R[OpenSquilla router]
  R --> Q[Qwen]
  R --> D[DeepSeek]
  S --> O[Obsidian Vault]
  S --> A[Office, email, NAS, Linux and R]
```

## Quick start

1. Download and extract a release ZIP to a non-system drive.
2. Open built-in Windows PowerShell.
3. Run:

```powershell
cd D:\CampusOfficeAI-Installer\CampusOfficeAI\installer
Set-ExecutionPolicy -Scope Process Bypass -Force
.\bootstrap-windows.ps1 -TargetRoot "D:\CampusOfficeAI" -InstallObsidian
```

4. Open PowerShell 7, run `hermes setup`, then copy and edit `config/campus-office-ai.example.json` without adding API secrets.
5. Set the key locally:

```powershell
[Environment]::SetEnvironmentVariable("CAMPUS_LLM_API_KEY", "YOUR_KEY", "User")
```

6. Ask Hermes to use `deploy-campus-office-ai`, run preflight, show the plan, wait for approval, then install and validate.

## Data safety

- API secrets belong in environment variables or an institutional secret manager.
- Restricted data must not fall back to an external provider.
- AI-generated Obsidian notes go to `00_Inbox/AI_Candidates` before human review.
- Email sending, file deletion/overwrite, firewall changes, startup registration, and shared-Vault writes require explicit approval.
- Local gateways bind to loopback by default.

## Repository layout

```text
installer/                Windows bootstrap, preflight, install and validation
skill/                    Hermes-compatible deployment skill
config/                   Secret-free configuration examples
examples/                 Vault and workflow examples
tests/                    Static checks
docs/                     Operating guidance
```

## Status

The alpha validates structure and endpoint discovery. Provider schemas and upstream installers can change. Pin and review upstream versions before institutional rollout.

## Third-party projects

This is an independent community project and is not affiliated with or endorsed by Nous Research, OpenSquilla, NVIDIA, Alibaba, DeepSeek, or Obsidian. Third-party software remains under its own license and trademark terms.

## License

Project-authored code and documentation are released under Apache License 2.0. See [LICENSE](LICENSE) and [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

