# RCA: CrashLoopBackOff Local Lab

## Summary

- Incident ID: `crashloopbackoff-local-lab`
- Date: 2026-05-16
- Status: Active lab incident observed
- Environment: Local Kubernetes only, expected context `docker-desktop` or `k3d-*`
- Namespace: `crashloop-lab`
- Workload: `deployment/crashloop-demo`
- Service: `service/crashloop-demo`
- Severity: Local lab only

This RCA documents the investigation and remediation path for a local Kubernetes CrashLoopBackOff lab. The broken lab was deployed after explicit operator approval on the local `docker-desktop` context.

## Impact

- Impacted users: None; local lab only.
- Impacted workflow: Local troubleshooting exercise for `kubectl`, k9s, and read-only Kubernetes MCP investigation.
- Customer impact: None.
- Data loss: None expected. The workload is a stateless `busybox` container in an isolated local namespace.
- Blast radius: Intended to be limited to namespace `crashloop-lab` on a local-only cluster.

## Symptoms

Observed symptoms after the broken manifest was manually applied:

- Pod status becomes `CrashLoopBackOff`.
- Container readiness remains `0/1`.
- Restart count increases over time.
- Container last state is `Terminated`.
- Container exit code is `42`.
- Previous logs include `fatal: REQUIRED_SETTING is missing`.
- Deployment has one desired replica and zero available replicas.

Current status:

- Runtime pod name: `crashloop-demo-79c7d774cc-dl2xb`
- Deployment: `crashloop-demo` reports `READY 0/1`, `AVAILABLE 0`
- Pod readiness: `0/1`
- Pod status observed through MCP: `Error`
- Restart count observed through MCP: `4`
- Last/current exit code observed through MCP: `42`
- First deployment event: `2026-05-16 01:01:18 -0600`
- Notable transient precondition: initial `ErrImagePull` / `ImagePullBackOff` for `busybox:1.36.1` due to Docker Hub `unexpected EOF`; it recovered automatically before the intended application crash loop was confirmed.

## Evidence

Static manifest evidence:

- `deployment-broken.yaml` injects `APP_MODE` from `configmap/crashloop-app-config`.
- `deployment-broken.yaml` does not inject `REQUIRED_SETTING`.
- The container command exits with code `42` when `REQUIRED_SETTING` is missing.
- `configmap.yaml` contains `REQUIRED_SETTING: "present-after-fix"`.
- `deployment-fixed.yaml` wires `REQUIRED_SETTING` from the ConfigMap into the container environment.

Runtime evidence:

```text
kubectl get pods -n crashloop-lab
NAME                              READY   STATUS   RESTARTS
crashloop-demo-79c7d774cc-dl2xb   0/1     Error    4

kubectl describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
Last/current container state: Error
Exit Code: 42
Ready: false
Restart Count: 4

kubectl logs -n crashloop-lab crashloop-demo-79c7d774cc-dl2xb --tail=20
crashloop-demo starting
APP_MODE=lab
fatal: REQUIRED_SETTING is missing

kubectl get events -n crashloop-lab --sort-by=.lastTimestamp
Failed to pull image "busybox:1.36.1": unexpected EOF
Error: ErrImagePull
Error: ImagePullBackOff
Successfully pulled image "busybox:1.36.1"
Back-off restarting failed container app
```

Expected runtime indicators:

```text
STATUS: CrashLoopBackOff
READY: 0/1
Last State: Terminated
Exit Code: 42
fatal: REQUIRED_SETTING is missing
Back-off restarting failed container
```

## Timeline

| Time | Event | Evidence |
| --- | --- | --- |
| 2026-05-16 01:01:18 -0600 | Broken lab resources applied | Deployment scaled ReplicaSet from 0 to 1 |
| 2026-05-16 01:01:38 -0600 | Initial image pull failed | `unexpected EOF`, `ErrImagePull` |
| 2026-05-16 01:01:49 -0600 | Temporary pull backoff | `ImagePullBackOff` |
| 2026-05-16 01:02:04 -0600 | Image pull recovered | BusyBox image pulled successfully |
| 2026-05-16 01:03:44 -0600 | Application failure loop observed | Back-off restarting failed container |
| 2026-05-16 01:03:44 -0600 | Root cause confirmed | Logs show `fatal: REQUIRED_SETTING is missing`; exit code `42` |
| Pending | Fixed manifest applied | `kubectl apply -f deployment-fixed.yaml` |
| Pending | Recovery verified | `kubectl rollout status deployment/crashloop-demo -n crashloop-lab` |

## Root Cause

The broken Deployment starts a container that requires the environment variable `REQUIRED_SETTING`, but `deployment-broken.yaml` does not define that variable in the pod template.

The ConfigMap already contains the required key, but the pod never receives it:

```text
configmap/crashloop-app-config:
  REQUIRED_SETTING: present-after-fix

deployment-broken.yaml:
  env:
    APP_MODE: from configmap
    REQUIRED_SETTING: missing
```

The container entrypoint treats the missing value as fatal:

```sh
if [ -z "${REQUIRED_SETTING:-}" ]; then
  echo "fatal: REQUIRED_SETTING is missing"
  exit 42
fi
```

Kubernetes restarts the failed container under the Deployment pod restart policy, producing `CrashLoopBackOff`.

## Resolution

Current status: Pending manual fix.

Manual mutation required after approval:

```powershell
kubectl apply -f deployment-fixed.yaml
```

The fixed Deployment injects both `APP_MODE` and `REQUIRED_SETTING` from `configmap/crashloop-app-config`.

Verification commands after the fix:

```powershell
kubectl rollout status deployment/crashloop-demo -n crashloop-lab
kubectl get pods -n crashloop-lab
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --tail=20
```

Expected recovery state:

- Pod status becomes `Running`.
- Readiness becomes `1/1`.
- Restart count stops increasing.
- Logs include `fixed: REQUIRED_SETTING=present-after-fix`.

## Prevention

- Add a local preflight check that renders manifests and verifies required ConfigMap keys are wired into the Deployment environment.
- Add policy validation for required environment variables before deployment.
- Keep the Kubernetes MCP profile read-only for investigation workflows.
- Keep mutation commands manual and clearly labeled.
- Add smoke checks after applying manifests to catch missing runtime configuration before considering a lab complete.
- Document expected failure signatures so investigators can distinguish application configuration failure from image pull, scheduling, or probe failures.

## Commands Used

Cluster mutation command executed after explicit operator approval:

```powershell
kubectl apply -k labs/kubernetes/crashloopbackoff
```

Safe read-only commands for the operator to run after manual deployment:

```powershell
kubectl config current-context
kubectl config get-contexts
kubectl get nodes
kubectl get pods -n crashloop-lab
kubectl get deployment crashloop-demo -n crashloop-lab
kubectl describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
kubectl get events -n crashloop-lab --sort-by=.lastTimestamp
kubectl get configmap crashloop-app-config -n crashloop-lab -o yaml
```

Manual mutation commands, only after confirming a local context:

```powershell
kubectl apply -k .
kubectl apply -f deployment-fixed.yaml
```

Manual destructive cleanup, only after confirming a local context:

```powershell
kubectl delete namespace crashloop-lab
```

## k9s Workflow

Current status: Ready for operator use against the active `crashloop-lab` namespace.

1. Start k9s:

```powershell
k9s
```

2. Confirm the active context in the top bar is local, such as `docker-desktop` or `k3d-*`.
3. Switch namespace:

```text
:ns
```

Select `crashloop-lab`.

4. Open pods:

```text
:pods
```

5. Inspect the `crashloop-demo` pod and capture:

- `STATUS`
- `READY`
- `RESTARTS`
- `AGE`

6. Describe the highlighted pod with `d` and capture:

- Current waiting reason
- Last terminated reason
- Exit code
- Restart count
- Warning events

7. Open logs with `l` and look for:

```text
fatal: REQUIRED_SETTING is missing
```

8. Open deployments:

```text
:deploy
```

Describe `crashloop-demo` and verify unavailable replicas plus pod template environment variables.

9. Open ConfigMaps:

```text
:cm
```

Describe `crashloop-app-config` and verify the ConfigMap includes `REQUIRED_SETTING`.

10. After the manual fix is applied outside k9s, verify the pod becomes `Running`, readiness becomes `1/1`, and logs include `fixed: REQUIRED_SETTING=present-after-fix`.

## MCP Investigation Notes

Current status: Executed read-only after deployment.

Kubernetes MCP usage must remain read-only. The investigation should use only get, describe, logs, explain, and API discovery operations.

Allowed scope:

- Namespace: `crashloop-lab`
- Deployment: `deployment/crashloop-demo`
- Service: `service/crashloop-demo`
- ConfigMap: `configmap/crashloop-app-config`
- Pods labeled `app.kubernetes.io/name=crashloop-demo`

MCP read-only checklist:

```text
kubectl_get namespace crashloop-lab
kubectl_get pods -n crashloop-lab
kubectl_get deployments -n crashloop-lab
kubectl_get services -n crashloop-lab
kubectl_get configmaps -n crashloop-lab
kubectl_describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
kubectl_logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
kubectl_describe deployment crashloop-demo -n crashloop-lab
kubectl_get configmap crashloop-app-config -n crashloop-lab -o yaml
```

MCP findings captured:

- Namespace exists: `crashloop-lab`
- Deployment availability: `READY 0/1`, `AVAILABLE 0`
- Pod: `crashloop-demo-79c7d774cc-dl2xb`
- Pod readiness: `0/1`
- Pod status: `Error`
- Restart count: `4`
- Exit code: `42`
- Log line: `fatal: REQUIRED_SETTING is missing`
- Events: transient `ErrImagePull` / `ImagePullBackOff` recovered, followed by `Back-off restarting failed container app`

MCP must not apply, create, update, patch, delete, scale, exec, attach, copy files, or port-forward.

## Lessons Learned

- The failure is intentionally simple, but the investigation path mirrors real Kubernetes configuration incidents.
- A ConfigMap containing a key is not enough; the Deployment pod template must explicitly wire that key into the container environment.
- Previous container logs are critical for CrashLoopBackOff triage because the current container may not stay alive long enough for normal log inspection.
- k9s provides fast navigation for symptoms, but command output or MCP read-only results should be captured for durable RCA evidence.
- Read-only MCP access is appropriate for incident investigation when mutation is not approved.
- Runtime RCA fields should remain placeholders until the lab is manually deployed and verified.
