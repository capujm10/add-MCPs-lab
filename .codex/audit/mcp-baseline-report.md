# MCP Baseline Report

Date: 2026-05-16

## Executive Summary

The local Codex MCP architecture remains intentionally minimal: Docker MCP Gateway through the `ops-platform` profile, Figma MCP, hardened Playwright MCP, and direct Kubernetes MCP fallback in read-only mode. This pass does not add GitHub, Prometheus, Grafana, WSL, filesystem, or memory MCP servers.

## Current State

- Host: Windows 11 with WSL2 and Docker Desktop.
- Docker context: `desktop-linux`.
- Windows Kubernetes context: `docker-desktop`.
- WSL Ubuntu Kubernetes context observed during planning: `k3d-portfolio`.
- Kubernetes MCP config: `C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml`.
- Known kubectl issue: `C:\Windows\System32\kubectl` is a zero-byte shim and shadows valid `kubectl.exe` binaries.

## MCP Health Check

- `MCP_DOCKER` starts Docker MCP Gateway with profile `ops-platform`.
- `figma` remains configured at `https://mcp.figma.com/mcp`.
- `playwright` remains configured with isolated browser state and localhost host restriction.
- `kubernetes` direct fallback is pinned to `kubernetes-mcp-server@0.0.62`.

## WSL2 Health Check

- WSL2 is expected to expose `Ubuntu-24.04` and `docker-desktop`.
- WSL context may differ from Windows context; this is acceptable only when it matches a lab-safe pattern.
- The safety script reports Windows and WSL Kubernetes contexts separately.

## Kubernetes Safety Check

- Allowed lab contexts: `docker-desktop`, `minikube`, `kind-*`, `k3d-*`.
- Kubernetes MCP must keep `read_only = true` and `disable_destructive = true`.
- Kubernetes Secret resources must remain denied in MCP config.
- Direct `kubectl` remains manual-only and can have broader local-admin permissions than MCP.

## Tool Overlap Analysis

- Docker MCP Kubernetes and direct Kubernetes MCP overlap on cluster inspection. The Docker profile is the gateway path; direct MCP is a fallback.
- Shell `kubectl` remains useful for manual verification, but it is not a governed MCP boundary.
- k9s is useful for interactive learning and inspection, but not for Codex automation.

## WSL MCP Evaluation

No WSL MCP is added. Existing PowerShell, WSL commands, Docker Desktop integration, and Codex shell access already cover safe WSL inspection. A broad WSL command MCP would add host execution risk without measurable value.

## GitHub MCP Recommendation

Do not add GitHub MCP in this pass. GitHub Official MCP is a later candidate only after creating a least-privilege token and configuring read-only/toolset restrictions. Current `gh` auth has broad scopes, so it is not the right credential for an always-available MCP server.

## Prometheus/Grafana MCP Recommendation

Do not add either server in this pass. Prometheus MCP is a strong future read-only candidate for OpsSight and Kubernetes RCA. Grafana MCP is useful later only with write tools disabled and a least-privilege service account.

## Config Changes

Only version pinning is intended:

```diff
-  '@playwright/mcp@latest',
+  '@playwright/mcp@0.0.75',

-  'kubernetes-mcp-server@latest',
+  'kubernetes-mcp-server@0.0.62',
```

## Before/After Diff

Before: Playwright and Kubernetes MCP were resolved from `@latest`.

After: Playwright and Kubernetes MCP are pinned to the validated package versions. Figma, Docker MCP, Kubernetes flags, and Playwright hardening flags are unchanged.

## Security Review

- No destructive Kubernetes MCP tools are enabled.
- Kubernetes Secret access is denied through the Kubernetes MCP policy.
- No production context is approved by default.
- No broad filesystem MCP is added.
- No GitHub token, kubeconfig, or environment secret is committed.

## Validation Commands

```powershell
npx @playwright/mcp@0.0.75 --isolated --allowed-hosts localhost,127.0.0.1 --block-service-workers --help
npx kubernetes-mcp-server@0.0.62 --config C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml --read-only --disable-destructive --kubeconfig C:\Users\PERSONAL\.kube\config --toolsets config,core,helm --version
docker mcp profile show ops-platform
cmd /c kubectl config current-context
cmd /c kubectl get nodes -o wide --request-timeout=10s
wsl.exe --status
wsl.exe -l -v
where.exe kubectl
k9s version
powershell -ExecutionPolicy Bypass -File .\scripts\mcp-safety-check.ps1 -ExpectedContext docker-desktop
```

## Rollback Plan

Restore the backup created before this hardening pass:

```powershell
Copy-Item -Force C:\Users\PERSONAL\.codex\backups\config-before-mcp-safety-20260516-003646.toml C:\Users\PERSONAL\.codex\config.toml
```

Then restart Codex so MCP server definitions reload.

## Next 30/60/90 Day Roadmap

- 30 days: use the safety script before Kubernetes MCP work and build CrashLoopBackOff, ImagePullBackOff, Pending, DNS, and OOMKilled labs.
- 60 days: add read-only Prometheus MCP only if OpsSight metrics workflows are actively used.
- 90 days: consider GitHub Official MCP with a least-privilege token and read-only or tightly scoped toolsets.
