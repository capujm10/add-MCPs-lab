# MCP Rollback Guide

## Executive Summary

Rollback is simple because the only global config mutation in this pass is version pinning in `C:\Users\PERSONAL\.codex\config.toml`.

## Current State

- Backup file: `C:\Users\PERSONAL\.codex\backups\config-before-mcp-safety-20260516-003646.toml`
- Current config file: `C:\Users\PERSONAL\.codex\config.toml`
- Local audit files live in the repo and do not affect Codex runtime.

## MCP Health Check

After rollback, Codex should again load the previous MCP package references. Docker MCP, Figma, Playwright, and Kubernetes fallback definitions should still exist.

## WSL2 Health Check

Rollback does not modify WSL distributions, WSL config, Docker Desktop, or Kubernetes contexts.

## Kubernetes Safety Check

Rollback does not modify Kubernetes cluster state. If rollback restores `@latest`, re-run the safety script and MCP Secret denial check before using Kubernetes MCP again.

## Tool Overlap Analysis

No MCP server additions are rolled back because none are added.

## WSL MCP Evaluation

No WSL MCP exists to remove.

## GitHub MCP Recommendation

No GitHub MCP exists to remove.

## Prometheus/Grafana MCP Recommendation

No Prometheus or Grafana MCP exists to remove.

## Config Changes

Rollback command:

```powershell
Copy-Item -Force C:\Users\PERSONAL\.codex\backups\config-before-mcp-safety-20260516-003646.toml C:\Users\PERSONAL\.codex\config.toml
```

## Before/After Diff

Expected rollback diff reverses:

```diff
-  '@playwright/mcp@0.0.75',
+  '@playwright/mcp@latest',

-  'kubernetes-mcp-server@0.0.62',
+  'kubernetes-mcp-server@latest',
```

## Security Review

Rollback may reintroduce version drift through `@latest`. It should not broaden Kubernetes tools unless the backup already contained a broader configuration.

## Validation Commands

```powershell
Select-String -LiteralPath C:\Users\PERSONAL\.codex\config.toml -Pattern '@playwright/mcp|kubernetes-mcp-server'
docker mcp profile show ops-platform
powershell -ExecutionPolicy Bypass -File .\scripts\mcp-safety-check.ps1 -ExpectedContext docker-desktop
```

## Rollback Plan

1. Restore the backup with `Copy-Item`.
2. Restart Codex.
3. Re-run the safety script.
4. Confirm Kubernetes MCP Secret denial from Codex.

## Next 30/60/90 Day Roadmap

- 30 days: keep backups for every MCP config change.
- 60 days: create a version-pinning review cadence.
- 90 days: move optional MCP additions into separate profiles rather than broadening the default profile.
