# RCA Template: CrashLoopBackOff Local Lab

## Incident Summary

- Incident ID:
- Date:
- Investigator:
- Cluster context:
- Namespace: `crashloop-lab`
- Workload: `deployment/crashloop-demo`
- Severity: local lab only

## Customer Or User Impact

- Impacted users:
- Impacted workflow:
- Duration:
- Data loss:

## Detection

- First signal:
- Tool used: `kubectl`, k9s, Kubernetes MCP, or other
- Alert or symptom:
- Detection timestamp:

## Timeline

| Time | Event | Evidence |
| --- | --- | --- |
| | Lab applied | |
| | Pod entered `CrashLoopBackOff` | |
| | Logs reviewed | |
| | Root cause identified | |
| | Fix applied | |
| | Recovery verified | |

## Technical Symptoms

- Pod phase/status:
- Restart count:
- Last exit code:
- Previous logs:
- Relevant events:
- Deployment availability:

## Root Cause

State the direct technical cause:

```text
The container exited because REQUIRED_SETTING was not provided in deployment-broken.yaml.
```

Contributing factors:

- Missing configuration validation before deploy.
- No preflight check for required environment variables.
- No readiness gate or smoke check in the local workflow.

## Resolution

- Fixed manifest:
- Command used:
- Verification commands:
- Final pod state:

## Prevention

- Add schema or policy validation for required env vars.
- Add a local preflight command that renders manifests and checks required ConfigMap references.
- Add a runbook link in incident docs.
- Keep MCP Kubernetes access read-only for investigation flows.

## Evidence Appendix

Paste command outputs or MCP read-only results:

```text
kubectl get pods -n crashloop-lab
kubectl describe pod -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo
kubectl logs -n crashloop-lab -l app.kubernetes.io/name=crashloop-demo --previous
kubectl get events -n crashloop-lab --sort-by=.lastTimestamp
```

## Follow-Up Actions

| Owner | Action | Due Date | Status |
| --- | --- | --- | --- |
| | | | |
