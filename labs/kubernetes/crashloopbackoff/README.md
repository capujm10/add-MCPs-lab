# Kubernetes CrashLoopBackOff Local Lab

Date: 2026-05-16

This lab creates a local-only Kubernetes incident for `docker-desktop` or `k3d`: one Deployment enters `CrashLoopBackOff` because a required environment variable is missing. The investigation flow is designed for manual `kubectl`, k9s, and read-only Kubernetes MCP tooling.

The manifests are intentionally scoped to namespace `crashloop-lab`. Do not use this lab against shared, production, or customer clusters.

## Files

- `namespace.yaml`: isolated local namespace.
- `configmap.yaml`: application configuration that contains the value required by the fixed workload.
- `deployment-broken.yaml`: intentionally broken workload that exits with code `42`.
- `deployment-fixed.yaml`: corrected workload with `REQUIRED_SETTING` wired from the ConfigMap.
- `service.yaml`: simple ClusterIP service for discovery practice.
- `kustomization.yaml`: default local lab composition using the broken Deployment.
- `rca-template.md`: post-incident RCA template.
- `k9s-workflow.md`: keyboard-driven k9s investigation workflow.
- `mcp-readonly-investigation.md`: read-only MCP investigation checklist.

## Assumptions

- A local Kubernetes context is selected, usually `docker-desktop` or a local `k3d-*` context.
- `kubectl` can read the active context.
- You will run apply, delete, and rollout commands manually. This repository does not include automation that mutates the cluster.
- Kubernetes MCP tools are configured read-only and expose only safe read operations such as get, describe, logs, explain, and API discovery.

## Safety Guardrails

- Confirm the current context before any mutation:

```powershell
kubectl config current-context
kubectl config get-contexts
```

- Expected local contexts include:

```text
docker-desktop
k3d-<local-cluster-name>
```

- Stop if the selected context is a remote, shared, staging, or production cluster.
- Manual destructive commands are explicitly marked `MANUAL DESTRUCTIVE`.
- Do not paste destructive commands into an automated agent session.

## Manual Start

Run from this directory:

```powershell
cd C:\Users\PERSONAL\Documents\GitHub\add-MCPs\labs\kubernetes\crashloopbackoff
```

Confirm context:

```powershell
kubectl config current-context
kubectl get nodes
```

MANUAL MUTATION: create the broken lab resources:

```powershell
kubectl apply -k .
```

## Expected Symptoms

Within one to two restart cycles, the pod should show `CrashLoopBackOff`.

Useful read-only checks:

```powershell
kubectl get pods -n crashloop-lab
kubectl get deployment crashloop-demo -n crashloop-lab
kubectl describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
kubectl get events -n crashloop-lab --sort-by=.lastTimestamp
```

Expected indicators:

- Pod status: `CrashLoopBackOff`.
- Container last state: `Terminated`.
- Exit code: `42`.
- Log line: `fatal: REQUIRED_SETTING is missing`.
- Deployment unavailable replicas: `1`.

## Root Cause

The broken Deployment reads `APP_MODE` from `crashloop-app-config`, but it does not define `REQUIRED_SETTING`. The container entrypoint treats that missing setting as fatal and exits with code `42`. Kubernetes restarts the container according to the Deployment pod restart policy, causing `CrashLoopBackOff`.

## Manual Fix

MANUAL MUTATION: apply the fixed Deployment manifest:

```powershell
kubectl apply -f deployment-fixed.yaml
```

Then verify with read-only commands:

```powershell
kubectl rollout status deployment/crashloop-demo -n crashloop-lab
kubectl get pods -n crashloop-lab
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --tail=20
```

Expected fixed state:

- Pod status: `Running`.
- Restart count stops increasing.
- Logs include `fixed: REQUIRED_SETTING=present-after-fix`.

## Manual Reset To Broken State

MANUAL MUTATION: restore the broken workload:

```powershell
kubectl apply -f deployment-broken.yaml
```

## Manual Cleanup

MANUAL DESTRUCTIVE: delete all lab resources:

```powershell
kubectl delete namespace crashloop-lab
```

Confirm deletion:

```powershell
kubectl get namespace crashloop-lab
```

The confirmation command should return `NotFound` after Kubernetes finishes namespace cleanup.

## Rollback Strategy

- If the lab should be fixed but remains broken, reapply `deployment-fixed.yaml`.
- If local cluster state becomes confusing, run the cleanup command and start again from `kubectl apply -k .`.
- If you accidentally targeted the wrong context, stop immediately and collect `kubectl config current-context`, shell history, and namespace event output before taking further action.

## Risks

- Running against the wrong context can create or delete namespace `crashloop-lab` outside the intended local cluster.
- Reusing the namespace name for unrelated work can cause accidental cleanup of unrelated resources.
- A read-only Kubernetes MCP profile can still expose sensitive metadata through get, describe, logs, and events. Keep the lab local and avoid secrets.

## Next Recommended Action

Run the lab manually on `docker-desktop` or `k3d`, complete `rca-template.md`, then compare the manual findings with the k9s and MCP read-only workflows.
