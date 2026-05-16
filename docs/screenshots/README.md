# Troubleshooting Screenshots

This folder contains documentation and placeholder guidance for screenshots that illustrate the Kubernetes troubleshooting labs.

Each lab should include before-and-after remediation evidence showing the key failure state and the resolved state.

## CrashLoopBackOff

Expected screenshot filenames:
- `docs/screenshots/crashloopbackoff-error.png`
- `docs/screenshots/crashloopbackoff-remediated.png`

What to capture:
- The pod status showing `CrashLoopBackOff` in `kubectl get pods`.
- The `kubectl describe pod` output with restart events and error message.
- The corrected pod or deployment after remediation.

Before/after remediation evidence:
- Before: pod in `CrashLoopBackOff` with repeated restart count.
- After: pod running successfully with no restarts or crash loop.

## ImagePullBackOff

Expected screenshot filenames:
- `docs/screenshots/imagepullbackoff-error.png`
- `docs/screenshots/imagepullbackoff-remediated.png`

What to capture:
- The pod status showing `ImagePullBackOff` from `kubectl get pods`.
- The `kubectl describe pod` output showing image pull failure details.
- The updated pod or deployment after fixing the image tag or registry access.

Before/after remediation evidence:
- Before: pod unable to pull the container image.
- After: pod successfully pulls the image and enters the `Running` state.

## Pending Unschedulable

Expected screenshot filenames:
- `docs/screenshots/pending-unschedulable-error.png`
- `docs/screenshots/pending-unschedulable-remediated.png`

What to capture:
- The pod status showing `Pending` in `kubectl get pods`.
- The `kubectl describe pod` output with scheduling failure reasons.
- The cluster node status or resource availability details.
- The pod after remediation when it becomes scheduled and running.

Before/after remediation evidence:
- Before: pod stuck in `Pending` because resources are unavailable.
- After: pod is scheduled on a node and transitions to `Running`.

## DNS Failure

Expected screenshot filenames:
- `docs/screenshots/dns-failure-error.png`
- `docs/screenshots/dns-failure-remediated.png`

What to capture:
- The service or pod failure caused by DNS lookup issues.
- `kubectl get services` showing missing or incorrect service status.
- The DNS resolution check or `nslookup` output if available.
- The corrected service and successful DNS resolution after remediation.

Before/after remediation evidence:
- Before: service name fails to resolve, or the pod cannot reach a service by DNS.
- After: DNS resolution succeeds and the service is reachable.

## Service Selector Mismatch

Expected screenshot filenames:
- `docs/screenshots/service-selector-mismatch-error.png`
- `docs/screenshots/service-selector-mismatch-remediated.png`

What to capture:
- `kubectl get services` and `kubectl describe service` showing empty endpoints.
- `kubectl get pods --show-labels` to show pod labels.
- The service selector configuration before and after correction.
- The service endpoints populated after the selector is fixed.

Before/after remediation evidence:
- Before: service has no endpoints due to selector mismatch.
- After: the service endpoints are populated and traffic can reach the matching pods.
