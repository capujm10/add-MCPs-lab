# MCP Validation Report

Date: 2026-05-16

## Executive Summary

The hardening pass is designed to keep the active MCP surface stable and reduce version drift. The only Codex config change is replacing two `@latest` MCP package references with validated versions.

## Current State

- Codex config path: `C:\Users\PERSONAL\.codex\config.toml`.
- Backup path: `C:\Users\PERSONAL\.codex\backups\config-before-mcp-safety-20260516-003646.toml`.
- Repo audit path: `.codex/audit`.
- Safety script path: `scripts/mcp-safety-check.ps1`.

## MCP Health Check

- Docker MCP: `MCP_DOCKER` uses `docker.exe mcp gateway run --profile ops-platform`.
- Figma MCP: remote URL remains configured.
- Playwright MCP: pinned to `@playwright/mcp@0.0.75`.
- Kubernetes MCP: pinned to `kubernetes-mcp-server@0.0.62`.

## WSL2 Health Check

The safety script validates WSL availability with:

```powershell
wsl.exe --status
wsl.exe -l -v
```

It also checks Ubuntu-side `kubectl config current-context` and reports when it differs from Windows.

## Kubernetes Safety Check

Required policy:

- `read_only = true`
- `disable_destructive = true`
- denied resource `v1 Secret`
- allowed context patterns limited to local/lab clusters

Runtime MCP Secret denial must be confirmed from Codex by listing `apiVersion=v1`, `kind=Secret`; expected result is `resource not allowed: /v1, Kind=Secret`.

## Tool Overlap Analysis

Docker MCP and Kubernetes MCP both support Kubernetes inspection, but the Docker MCP profile has an explicit allowlist. Direct Kubernetes MCP remains useful as a fallback because it has an independent read-only config.

## WSL MCP Evaluation

No WSL MCP was installed. The implementation uses scriptable WSL validation through PowerShell because it is auditable, reversible, and does not introduce broad host execution through a new MCP server.

## GitHub MCP Recommendation

Document-only. The future safe path is GitHub Official MCP with a dedicated least-privilege token and restricted toolsets. Do not use the existing broad `gh` credential as a background MCP credential.

## Prometheus/Grafana MCP Recommendation

Prometheus MCP should be evaluated first because its Docker catalog tools are query-oriented. Grafana MCP should be delayed unless configured with write operations disabled and a narrow service account.

## Config Changes

```diff
-  '@playwright/mcp@latest',
+  '@playwright/mcp@0.0.75',

-  'kubernetes-mcp-server@latest',
+  'kubernetes-mcp-server@0.0.62',
```

## Before/After Diff

No MCP server was added or removed. No Kubernetes toolset was broadened. No system file was deleted or renamed.

## Security Review

- Secrets are not included in repo artifacts.
- Kubernetes mutation remains disabled at MCP configuration and profile levels.
- The zero-byte `kubectl` shim is documented only; remediation requires explicit approval.
- Production contexts remain blocked by the allowed-context policy.

## Validation Commands

```powershell
git diff -- C:\Users\PERSONAL\.codex\config.toml
npx @playwright/mcp@0.0.75 --isolated --allowed-hosts localhost,127.0.0.1 --block-service-workers --help
npx kubernetes-mcp-server@0.0.62 --config C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml --read-only --disable-destructive --kubeconfig C:\Users\PERSONAL\.kube\config --toolsets config,core,helm --version
docker mcp profile show ops-platform
cmd /c kubectl config current-context
cmd /c kubectl get nodes -o wide --request-timeout=10s
wsl.exe -d Ubuntu-24.04 -- sh -lc "kubectl config current-context && kubectl get ns --request-timeout=10s"
where.exe kubectl
k9s version
powershell -ExecutionPolicy Bypass -File .\scripts\mcp-safety-check.ps1 -ExpectedContext docker-desktop
```

## Rollback Plan

```powershell
Copy-Item -Force C:\Users\PERSONAL\.codex\backups\config-before-mcp-safety-20260516-003646.toml C:\Users\PERSONAL\.codex\config.toml
```

Restart Codex after rollback.

## Next 30/60/90 Day Roadmap

- 30 days: run the safety check before cluster work and keep all Kubernetes MCP activity read-only.
- 60 days: add read-only Prometheus MCP only after OpsSight lab endpoints are stable.
- 90 days: add GitHub MCP only with a constrained token and explicit tool allowlist.
