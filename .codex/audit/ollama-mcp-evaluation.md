# Ollama MCP Evaluation

Generated: 2026-05-16

## Decision

Do not add an Ollama MCP server right now.

Ollama is already reachable through low-risk local interfaces: the `ollama` CLI, the native REST API on `localhost:11434`, OpenAI-compatible clients at `http://localhost:11434/v1`, and Codex native capabilities for repository work. An MCP server should only be added later if it is clearly read-only by default, actively maintained, version-pinned, localhost-scoped, and provides workflow value that the CLI/API clients do not already cover.

Public search found community Ollama MCP implementations, but no clearly official Ollama MCP server with a better security posture than the local CLI/API path for this workstation.

## Required Safety Bar

Any future Ollama MCP candidate must meet these constraints before installation:

- Local-only binding to `127.0.0.1` or `localhost`; no remote exposure.
- No write, delete, pull, push, serve, or model-management tools enabled by default.
- Explicit allowlist for read-only model discovery and health/status checks.
- Version pinning; no `latest` or unreviewed auto-update behavior.
- No secrets in config, prompts, logs, or generated audit files.
- Clear logs, timeouts, and failure modes.
- Reversible setup with documented rollback steps.
- No weakening of existing Codex, Docker, Kubernetes, or MCP safety controls.

## Option Comparison

| Option | Value | Security posture | Recommendation |
|---|---|---|---|
| Ollama CLI | Direct local model inspection with `ollama --version` and `ollama list`. | Low risk when limited to read-only commands. | Use for health checks and inventory. |
| Ollama REST API | Native local service checks through `GET /api/tags`. | Low risk when scoped to `localhost:11434` and read-only endpoints. | Use for automation and app integration checks. |
| Obsidian ChatGPT MD | Useful note-taking interface against local OpenAI-compatible endpoint. | Acceptable if configured to localhost and a dummy local key. | Use only for local note workflows. |
| Open WebUI | Full local chat UI for Ollama. | More surface area than CLI/API; should remain optional and local-only. | Optional, not required for Codex hardening. |
| Codex native capabilities | Best fit for repository edits, audits, validation, and shell-based checks. | Already governed by Codex permissions and repo ownership rules. | Prefer for engineering workflows. |
| Ollama MCP | Could expose Ollama discovery or generation as tools. | Additional tool surface with unclear value unless tightly constrained. | Do not add unless a safe, read-only, version-pinned server proves value. |

## Local Model Recommendations

Start with small, practical local models and validate responsiveness on the workstation before wiring them into any workflow:

- `qwen3:8b` or `llama3.1:8b` for general local reasoning if memory and latency are acceptable.
- `gemma3:4b` for faster, lighter local use.
- `deepseek-r1` only if local performance is acceptable for the target machine and workflow.

Avoid making these models part of a mandatory repo path. Local model availability, hardware capacity, and latency vary, so health checks should report the current state instead of enforcing a specific model.

## Obsidian ChatGPT MD Configuration

For local-only Obsidian use, configure the plugin to target Ollama's OpenAI-compatible endpoint:

- Base URL: `http://localhost:11434/v1`
- API key: `ollama`
- Model: one of the locally installed models, such as `qwen3:8b`, `llama3.1:8b`, or `gemma3:4b`

Keep this configuration local. Do not add real cloud API keys, workspace tokens, or private repo content to Obsidian plugin settings unless that workflow is separately reviewed.

## Open WebUI Optional Setup

Open WebUI can be useful as an optional local chat interface for Ollama, but it is not required for MCP hardening. If used later, keep it localhost-only, document the exact startup command, avoid default shared credentials, and keep it outside the critical Codex/MCP path.

## Health Check

Use `scripts/ollama-health-check.ps1` for read-only validation:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\ollama-health-check.ps1
```

The script checks:

- `ollama --version`
- `ollama list`
- `GET http://localhost:11434/api/tags`

The script does not install packages, pull models, change Ollama settings, edit MCP configuration, or touch Kubernetes lab files.

## Rollback

Rollback is limited to removing the evaluation document and the read-only health-check script:

```powershell
Remove-Item .\scripts\ollama-health-check.ps1
Remove-Item .\.codex\audit\ollama-mcp-evaluation.md
```

No runtime, Kubernetes, MCP, Docker, or Ollama configuration changes are required because this evaluation does not modify those systems.

## Risks

- A future Ollama MCP server could expose prompt or model-management operations beyond the intended read-only boundary.
- Open WebUI adds a broader local web surface than the CLI/API path.
- Obsidian plugin configuration can accidentally mix local notes, prompts, and sensitive workspace content.
- Local model performance can vary substantially by workstation hardware and active workload.

## Next Recommended Action

Run the health checker locally, capture the result in a separate audit note if needed, and continue using CLI/API integrations until a specific Ollama MCP candidate demonstrates clear value beyond existing local interfaces.

## Reference Links

- Ollama API: https://docs.ollama.com/api
- Ollama OpenAI compatibility: https://docs.ollama.com/openai
- Open WebUI with Ollama: https://docs.openwebui.com/getting-started/quick-start/connect-a-provider/starting-with-ollama/
