# Kubernetes MCP Read-Only Investigation

This checklist assumes Kubernetes MCP is configured with read-only tools only. It is written so an agent can investigate the incident without applying, deleting, patching, execing, or port-forwarding.

Allowed operation classes:

- Get resources.
- Describe resources.
- Read logs.
- Explain resource schemas.
- List API resources.

Disallowed operation classes:

- Apply, create, update, patch, delete.
- Scale or rollout mutation.
- Exec, attach, cp, port-forward.
- Secret extraction or broad cluster inventory unrelated to this lab.

## Scope

- Cluster: local `docker-desktop` or `k3d`.
- Namespace: `crashloop-lab`.
- Workload: `deployment/crashloop-demo`.
- Service: `service/crashloop-demo`.
- ConfigMap: `configmap/crashloop-app-config`.

## Investigation Steps

1. Confirm namespace exists.

```text
kubectl_get namespace crashloop-lab
```

2. List scoped workload resources.

```text
kubectl_get pods -n crashloop-lab
kubectl_get deployments -n crashloop-lab
kubectl_get services -n crashloop-lab
kubectl_get configmaps -n crashloop-lab
```

3. Describe the failing pod.

```text
kubectl_describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
```

Evidence to capture:

- Current waiting reason.
- Last terminated reason.
- Exit code.
- Restart count.
- Event messages.

4. Read previous container logs.

```text
kubectl_logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
```

Expected log:

```text
fatal: REQUIRED_SETTING is missing
```

5. Describe the Deployment.

```text
kubectl_describe deployment crashloop-demo -n crashloop-lab
```

Evidence to capture:

- Desired replicas.
- Available replicas.
- Pod template environment variables.
- ReplicaSet rollout status.

6. Read the ConfigMap.

```text
kubectl_get configmap crashloop-app-config -n crashloop-lab -o yaml
```

Expected data:

```text
APP_MODE: lab
REQUIRED_SETTING: present-after-fix
```

7. Compare Deployment env wiring with ConfigMap data.

Conclusion:

```text
The ConfigMap contains REQUIRED_SETTING, but the broken Deployment does not reference it in env. The container exits by design when REQUIRED_SETTING is missing.
```

## MCP Response Requirements

When reporting findings, include:

- The current namespace and workload.
- The read-only commands or MCP tools used.
- The exact observed status, restart count, exit code, and log line.
- The minimal manual fix command, clearly marked as manual mutation.
- The cleanup command, clearly marked as manual destructive.

## Manual Commands To Give The Operator

MANUAL MUTATION:

```powershell
kubectl apply -f deployment-fixed.yaml
```

MANUAL DESTRUCTIVE:

```powershell
kubectl delete namespace crashloop-lab
```

Do not execute those commands through MCP.
