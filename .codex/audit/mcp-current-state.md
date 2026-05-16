# MCP Current State

Date: 2026-05-16

## Executive Summary

The post-restart MCP architecture remains minimal and governed. No new MCP servers are enabled. Kubernetes access remains read-only through MCP, Secret access is denied, and Docker MCP uses the restricted `ops-platform` profile.

## Current MCP State

- Active top-level MCP servers: `MCP_DOCKER`, `figma`, `playwright`, `kubernetes`.
- `MCP_DOCKER`: `docker.exe mcp gateway run --profile ops-platform`.
- `playwright`: pinned to `@playwright/mcp@0.0.75`.
- `kubernetes`: pinned to `kubernetes-mcp-server@0.0.62`.
- `figma`: remote Figma MCP URL remains configured.
- No GitHub, Prometheus, Grafana, Ollama, WSL, filesystem, or memory MCP server was added.

## Kubernetes Safety State

- Windows Kubernetes context: `docker-desktop`.
- WSL Kubernetes context: `k3d-portfolio`.
- Both contexts match local lab-safe policy, but the difference must be treated as an operator warning.
- Kubernetes MCP policy file has `read_only = true`, `disable_destructive = true`, and denies `v1 Secret`.
- Runtime Secret check returned the expected denial: `resource not allowed: /v1, Kind=Secret`.

## Docker MCP Profile State

`ops-platform` exposes only these Kubernetes tools:

- `explain_resource`
- `kubectl_describe`
- `kubectl_get`
- `kubectl_logs`
- `list_api_resources`
- `ping`

The full Docker catalog snapshot still contains destructive Kubernetes tools, but they are not exposed by the profile allowlist.

## Validation Evidence

The latest safety checker run reports:

- `PASS: 11`
- `WARN: 2`

Expected warnings:

- WSL context differs from Windows: `k3d-portfolio` vs `docker-desktop`.
- Zero-byte `C:\Windows\System32\kubectl` remains present and was not modified.

## Security Notes

- Direct `kubectl` may have broader authority than MCP and remains manual-only.
- Do not target unknown, VPN, customer, enterprise, or production contexts.
- Do not add broad filesystem or shell-execution MCP servers.
