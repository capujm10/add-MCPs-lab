# Next MCP Roadmap

Date: 2026-05-16

## Executive Summary

Keep the current MCP stack unchanged until the first Kubernetes failure lab and local observability lab are in place. The next high-value MCP addition is likely Prometheus read-only after observability data exists. GitHub MCP should wait for a least-privilege token and tool allowlist. Ollama MCP is not recommended unless a trustworthy server provides value beyond the local CLI and REST API.

## Priority C: kubectl PATH Remediation

Status: document now, fix after explicit approval.

Recommended next action:

- Approve renaming the zero-byte `C:\Windows\System32\kubectl`, or adjust PATH manually so a valid `kubectl.exe` resolves first.
- Validate with `kubectl version --client`, `kubectl config current-context`, and `kubectl get ns`.

## Priority B: First Kubernetes Failure Lab

Status: implement local CrashLoopBackOff lab.

Rules:

- Use only `docker-desktop` or `k3d-*`.
- Keep apply/delete commands manual.
- Investigate with read-only Kubernetes MCP, `kubectl get/describe/logs/events`, and k9s.
- Capture RCA using a repeatable template.

## Priority A: GitHub MCP

Recommendation: delay.

Current shell git and `gh` already cover most workflows. GitHub MCP becomes worth adding when:

- A dedicated least-privilege token exists.
- Toolsets are limited to repos, issues, pull requests, Actions, and code review.
- Repository administration, delete, merge, and file-push tools are disabled by default.
- A rollback plan and validation runbook are prepared.

No GitHub MCP config should be added in the current pass.

If added later, expected config diff should be isolated to a new `mcp_servers.github` entry and should not alter Kubernetes, Docker MCP, Playwright, or Figma entries. Validation should prove the token is loaded from an environment variable, the server starts, and destructive/admin tools are absent from the exposed tool list. Rollback should remove only the GitHub MCP entry and restart Codex.

## Priority D: Prometheus MCP

Recommendation: delay until a local observability lab exists.

Prometheus MCP is high-value for RCA when it is query-only and local:

- `execute_query`
- `execute_range_query`
- `get_targets`
- `list_metrics`
- `get_metric_metadata`

Add only after a local Prometheus endpoint is active and non-secret, for example `http://localhost:9090` or `http://host.docker.internal:9090`.

If added later, expected config diff should be isolated to a Prometheus MCP entry that points to a local URL and exposes query-only operations. Rollback should remove that entry and leave all Kubernetes MCP restrictions unchanged.

## Priority E: Ollama MCP

Recommendation: do not add now.

Ollama is already available locally through:

- `ollama --version`
- `ollama list`
- `http://localhost:11434/api/tags`
- OpenAI-compatible endpoint at `http://localhost:11434/v1`

Add an Ollama MCP only if it is official or widely maintained, local-only, does not expose shell or broad filesystem access, and adds audited model inventory/pull/run/embeddings workflows beyond existing CLI/API access.

Current evaluation found community Ollama MCP servers, but no clearly official Ollama MCP server that is safer or more valuable than the local CLI and REST API for this workstation.

## Reference Links

- GitHub MCP server: https://github.com/github/github-mcp-server
- GitHub MCP toolsets: https://docs.github.com/copilot/how-tos/provide-context/use-mcp/configure-toolsets
- Ollama API: https://docs.ollama.com/api
- Ollama OpenAI compatibility: https://docs.ollama.com/openai
- Open WebUI Ollama setup: https://docs.openwebui.com/getting-started/quick-start/connect-a-provider/starting-with-ollama/

## 30/60/90 Day Roadmap

- 30 days: fix or document kubectl path issue, run CrashLoopBackOff lab, write one RCA artifact.
- 60 days: add a local Prometheus/Grafana/Loki lab and evaluate Prometheus MCP read-only.
- 90 days: evaluate GitHub MCP with least-privilege token and add OpenShift-specific read-only troubleshooting labs.
