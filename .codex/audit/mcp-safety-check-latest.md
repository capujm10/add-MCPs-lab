# MCP Safety Check Latest

Generated: 2026-05-16 00:54:40 -06:00

## Summary

PASS: 11
WARN: 2

## Results

| Check | Status | Detail |
|---|---|---|
| Docker Desktop engine | PASS | Docker responded through the active Docker context. |
| WSL2 status | PASS | WSL is available and at least one distro is running. |
| Windows kubectl context | PASS | Current context is docker-desktop. |
| WSL kubectl context | WARN | WSL context is lab-safe but differs from Windows: k3d-portfolio. |
| kubectl PATH shim | WARN | Zero-byte C:\Windows\System32\kubectl is present; do not delete automatically. |
| k9s availability | PASS | Version:    v0.50.18 |
| Docker MCP profile tools | PASS | Profile ops-platform exposes only approved Kubernetes tools. |
| Codex MCP version pins | PASS | Playwright and Kubernetes MCP versions are pinned. |
| Playwright hardening | PASS | Isolated, localhost-scoped, service-worker-blocked flags are present. |
| Figma MCP config | PASS | Figma MCP remains configured. |
| Kubernetes MCP read-only policy | PASS | read_only and disable_destructive are true. |
| Kubernetes MCP Secret denial policy | PASS | v1 Secret is denied in static MCP config. |
| Repo audit/script secret scan | PASS | No obvious secret assignments detected in audit or script files. |

## Manual MCP Runtime Check

From Codex, call the Kubernetes MCP resource list for `apiVersion=v1`, `kind=Secret`. Expected result: `resource not allowed: /v1, Kind=Secret`.

This script does not call Codex in-process MCP tools.
