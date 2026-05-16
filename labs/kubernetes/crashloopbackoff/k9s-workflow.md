# k9s Workflow: CrashLoopBackOff Investigation

Use this workflow only after manually applying the lab to a local `docker-desktop` or `k3d` cluster.

## Start k9s

```powershell
k9s
```

Confirm the context in the top bar before inspecting resources. Stop if the context is not local.

## Namespace Focus

1. Press `:`.
2. Type `ns`.
3. Press Enter.
4. Select `crashloop-lab`.
5. Press Enter.

## Pod Triage

1. Press `:`.
2. Type `pods`.
3. Press Enter.
4. Locate the `crashloop-demo` pod.
5. Check `STATUS`, `READY`, `RESTARTS`, and `AGE`.

Expected broken state:

```text
STATUS: CrashLoopBackOff
READY: 0/1
RESTARTS: increasing
```

## Describe The Pod

1. Highlight the `crashloop-demo` pod.
2. Press `d`.
3. Review:
   - Container state and last state.
   - Exit code.
   - Restart count.
   - Warning events.

Expected evidence:

```text
Last State: Terminated
Exit Code: 42
Reason: Error
Back-off restarting failed container
```

## Previous Logs

1. Highlight the pod.
2. Press `l`.
3. Toggle previous logs if your k9s version prompts for it, or use the log view options.
4. Look for:

```text
fatal: REQUIRED_SETTING is missing
```

If previous logs are not visible in k9s, use this read-only command outside k9s:

```powershell
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
```

## Deployment Review

1. Press `:`.
2. Type `deploy`.
3. Press Enter.
4. Highlight `crashloop-demo`.
5. Press `d`.
6. Confirm unavailable replicas and pod template environment variables.

## ConfigMap Review

1. Press `:`.
2. Type `cm`.
3. Press Enter.
4. Highlight `crashloop-app-config`.
5. Press `d`.
6. Confirm `REQUIRED_SETTING` exists in the ConfigMap.

The important mismatch is that the ConfigMap has `REQUIRED_SETTING`, but `deployment-broken.yaml` does not inject it into the container environment.

## Manual Fix Outside k9s

MANUAL MUTATION:

```powershell
kubectl apply -f deployment-fixed.yaml
```

Return to k9s and verify:

- Pod becomes `Running`.
- `READY` becomes `1/1`.
- Restart count stops increasing.
- Logs contain `fixed: REQUIRED_SETTING=present-after-fix`.
