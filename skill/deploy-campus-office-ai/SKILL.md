---
name: deploy-campus-office-ai
description: Deploy, configure, validate, upgrade, or repair a Windows-based campus office AI stack that combines Hermes Agent, OpenSquilla model routing, NVIDIA NIM/API or an OpenAI-compatible campus HPC endpoint, Qwen/DeepSeek models, and an Obsidian local knowledge vault. Use for one-click installation, dry-run checks, model endpoint integration, Windows startup configuration, knowledge-base wiring, acceptance testing, or rollback planning. Never expose secrets or make production changes without explicit approval.
---

# Deploy Campus Office AI

Build a governed Windows office automation stack. Keep these roles separate:

- Hermes: user entry point, skills, tools, profiles, cron, and workflows.
- OpenSquilla: model selection and routing only.
- Campus HPC or NVIDIA endpoint: inference.
- Obsidian: editable long-term knowledge; do not use it as a transaction database.

## Required workflow

1. On a blank Windows 10/11 computer, run `scripts/bootstrap-windows.ps1` from built-in Windows PowerShell. This installs PowerShell 7 and Hermes, then prints the exact next commands. Do not require the user to preinstall Git, Python, Node, uv, or WSL.
2. Detect the execution environment. Require Windows 10/11 PowerShell 7 for the managed installation phase. Allow non-Windows hosts only to generate a deployment bundle.
3. Read `references/requirements.md`. Collect missing values without asking for secrets in chat.
4. Copy `assets/campus-office-ai.example.json` to a user-controlled path and ask the user to fill non-secret settings. Store API keys in environment variables or Windows Credential Manager, never in the JSON file.
5. Run `scripts/preflight.ps1 -ConfigPath <path>` first. Do not install when preflight reports a blocking error.
6. Present the intended changes, external downloads, target directories, services, firewall implications, and rollback plan. Obtain explicit approval before using `-Apply`.
7. Run `scripts/install-campus-office-ai.ps1 -ConfigPath <path> -Apply` only after approval. Never bypass PowerShell execution policy globally.
8. Run `scripts/validate-campus-office-ai.ps1 -ConfigPath <path>`. Save the JSON report and summarize failures.
9. Repair only failed components. Do not reinstall working components unnecessarily.
10. Ask for approval before enabling startup tasks, indexing a Vault, changing firewall rules, or writing into a shared Vault.

## Backend selection

Use `campus-openai-compatible` when the campus supercomputer exposes `/v1/models` and `/v1/chat/completions`. Use `nvidia-nim` when the institution supplies an NVIDIA NIM-compatible base URL and API key. Use `local-ollama` only as a workstation fallback.

Prefer Qwen for Chinese office writing, summarization, classification, tool calls, and multimodal document understanding. Prefer DeepSeek for difficult reasoning, code review, research synthesis, and second-pass validation. Route simple tasks to the smallest adequate model.

## Safety gates

- Treat email sending, file deletion, document overwrite, external upload, firewall modification, and startup registration as approval-required actions.
- Keep restricted data on campus endpoints. Refuse external routing when `data_policy` is `restricted`.
- Bind local gateways to loopback unless the user provides an approved reverse proxy and authentication design.
- Index only explicitly allowed Obsidian folders. Exclude credentials, attachments with patient identifiers, `.obsidian`, trash, and private folders.
- Log model name, route, latency, token count, tool action, and result status; do not log API keys or full restricted prompts.

## Resources

- Read `references/requirements.md` for required decisions, ports, endpoints, and security constraints.
- Read `references/architecture.md` when adapting component boundaries or multi-user deployment.
- Use `assets/campus-office-ai.example.json` as the only configuration schema.
- Use `scripts/bootstrap-windows.ps1` only for a blank Windows workstation.
- Use `scripts/preflight.ps1` for read-only checks.
- Use `scripts/install-campus-office-ai.ps1` for approved installation and configuration.
- Use `scripts/validate-campus-office-ai.ps1` for endpoint and component acceptance tests.

## Completion criteria

Report success only when:

1. Hermes responds and can see the configured model gateway.
2. Qwen and DeepSeek each pass a deterministic health prompt.
3. OpenSquilla selects at least two model tiers and records the route.
4. An allowed Obsidian note is retrieved with its path and metadata.
5. A generated note is written only to the configured AI inbox.
6. A dry-run office workflow completes without sending messages or overwriting a production file.
7. The validation report contains no blocking failures.
