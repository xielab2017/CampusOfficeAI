# Architecture boundary

Use one orchestration authority. Hermes owns task planning, tool execution, profiles, cron, and office workflows. Configure OpenSquilla as the inference router beneath Hermes; disable overlapping autonomous execution and duplicate long-term memory where possible.

Keep three stores:

1. Hermes session memory for short-lived interaction context.
2. Obsidian Markdown for reviewed organizational knowledge.
3. An append-only audit store for routes, tools, approvals, and outcomes.

Use hybrid retrieval: metadata and access filter, full-text retrieval, vector retrieval, reranking, then citation-preserving context assembly. Never index the full shared drive by default.

For multi-user deployments, run the model endpoint and optional routing gateway centrally. Keep each user's Hermes profile and personal Vault permissions separate. Publish organization skills from a reviewed, versioned directory.
