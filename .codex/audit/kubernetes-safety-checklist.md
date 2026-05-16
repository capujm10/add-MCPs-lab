# Kubernetes Safety Checklist

## Executive Summary

Use this checklist before any Codex-assisted Kubernetes inspection. Codex MCP access must remain read-only, lab-scoped, and secret-denied.

## Current State

- Windows context: `docker-desktop`.
- Approved lab context patterns: `docker-desktop`, `minikube`, `kind-*`, `k3d-*`.
- Kubernetes MCP config: `C:\Users\PERSONAL\.codex\mcp\kubernetes-readonly.toml`.

## MCP Health Check

- Confirm `MCP_DOCKER` uses `ops-platform`.
- Confirm direct Kubernetes MCP uses `--read-only` and `--disable-destructive`.
- Confirm Docker MCP profile exposes only read-oriented Kubernetes tools.

## WSL2 Health Check

- Compare Windows and WSL contexts.
- Treat a difference as a warning, not an automatic failure, when both contexts are lab-safe.

## Kubernetes Safety Check

- Never use Codex to apply, delete, patch, scale, rollout, drain, exec, port-forward, or install Helm charts.
- Never inspect Secrets through MCP.
- Never allow unknown, VPN, customer, enterprise, or production contexts.
- Keep raw `kubectl` manual-only for privileged operations.

## Tool Overlap Analysis

- Prefer Kubernetes MCP for governed read-only inspection.
- Use shell `kubectl` for manual validation only.
- Use k9s interactively, not as an automation boundary.

## WSL MCP Evaluation

No WSL MCP is required for Kubernetes safety.

## GitHub MCP Recommendation

GitHub MCP is unrelated to Kubernetes runtime safety and remains document-only in this pass.

## Prometheus/Grafana MCP Recommendation

Prometheus/Grafana MCP can improve RCA later, but neither should receive Kubernetes write capability.

## Config Changes

Kubernetes MCP config must retain:

```toml
read_only = true
disable_destructive = true

[[denied_resources]]
group = ""
version = "v1"
kind = "Secret"
```

## Before/After Diff

No Kubernetes safety policy change is expected in this pass.

## Security Review

The main residual risk is raw `kubectl`, which can exceed MCP restrictions. Use explicit manual confirmation before any mutation.

## Validation Commands

```powershell
cmd /c kubectl config current-context
cmd /c kubectl get nodes -o wide --request-timeout=10s
docker mcp profile show ops-platform
powershell -ExecutionPolicy Bypass -File .\scripts\mcp-safety-check.ps1 -ExpectedContext docker-desktop
```

## Rollback Plan

If a Kubernetes MCP config change broadens access, restore the Codex config backup and re-check `kubernetes-readonly.toml`.

## Next 30/60/90 Day Roadmap

- 30 days: run read-only lab inspections for CrashLoopBackOff, Pending, DNS, and OOMKilled.
- 60 days: integrate Prometheus evidence into RCA notes.
- 90 days: add OpenShift-specific read-only labs with `oc` once a local or sandbox cluster exists.
