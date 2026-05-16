# WSL2 Health Checklist

## Executive Summary

Use PowerShell and WSL commands for WSL2 inspection. Do not add a broad WSL MCP server unless it can be constrained and audited better than the existing shell workflow.

## Current State

- Default WSL distro observed: `Ubuntu-24.04`.
- Docker Desktop WSL integration is operational.
- WSL `kubectl` may target a different lab cluster than Windows `kubectl`.

## MCP Health Check

No WSL MCP is configured or recommended in this pass.

## WSL2 Health Check

Run:

```powershell
wsl.exe --status
wsl.exe -l -v
docker context ls
wsl.exe -d Ubuntu-24.04 -- sh -lc "which kubectl"
wsl.exe -d Ubuntu-24.04 -- sh -lc "docker version"
wsl.exe -d Ubuntu-24.04 -- sh -lc "kubectl config current-context"
wsl.exe -d Ubuntu-24.04 -- sh -lc "kubectl get ns --request-timeout=10s"
```

## Kubernetes Safety Check

Any WSL Kubernetes context must match `docker-desktop`, `minikube`, `kind-*`, or `k3d-*`.

## Tool Overlap Analysis

- PowerShell is the orchestration shell.
- WSL is the Linux compatibility and Docker CLI environment.
- Docker Desktop bridges Windows and WSL container workflows.

## WSL MCP Evaluation

Avoid WSL MCP for now. A safe candidate would need allowed-distro restrictions, no broad filesystem access, no destructive command execution by default, and usable audit logs.

## GitHub MCP Recommendation

No dependency on WSL MCP.

## Prometheus/Grafana MCP Recommendation

No dependency on WSL MCP.

## Config Changes

None.

## Before/After Diff

No WSL config is changed.

## Security Review

Do not mount or expose broad Windows filesystem paths to any future WSL MCP. Avoid automated destructive Linux commands from Codex.

## Validation Commands

```powershell
wsl.exe --status
wsl.exe -l -v
wsl.exe -d Ubuntu-24.04 -- sh -lc "kubectl config get-contexts"
```

## Rollback Plan

No rollback is needed because no WSL config is changed.

## Next 30/60/90 Day Roadmap

- 30 days: standardize Windows-vs-WSL context checks.
- 60 days: document Docker Desktop networking from WSL to local observability services.
- 90 days: revisit WSL MCP only if a well-maintained constrained option exists.
