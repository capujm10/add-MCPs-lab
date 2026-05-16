\### 1. CrashLoopBackOff Troubleshooting Checklist



\*\*CrashLoopBackOff Troubleshooting Checklist\*\*



| Issue | Steps to Check |

|-------|----------------|

| Pod Status | Check the status of the pod with `kubectl get pods -n crashloop-lab`. Look for `CrashLoopBackOff`

status. |

| Container Logs | Get logs from the failing container using `kubectl logs <pod-name> -n crashloop-lab`. Analyze

the logs for errors and warnings. |

| Pod Events | Check events related to the pod with `kubectl describe pod <pod-name> -n crashloop-lab`. Look for

error messages that might indicate why the pod is crashing. |

| Configuration Files | Verify that the configuration files (e.g., deployment, config maps, secrets) are correct

and complete. Use `kubectl get configmap <config-map-name> -o yaml` to view them. |

| Environment Variables | Ensure all required environment variables are set correctly in the deployment or pod

spec. Check with `kubectl get pod <pod-name> -n crashloop-lab -o jsonpath='{.spec.containers\[\*].env}'`. |

| Resource Limits | Inspect resource limits and requests for both containers and nodes. Use `kubectl describe node

<node-name>` to check resource usage. Adjust if necessary. |

| Liveness and Readiness Probes | Ensure liveness and readiness probes are configured correctly and are not

causing the pod to be restarted unnecessarily. Check with `kubectl describe pod <pod-name> -n crashloop-lab`. |

| Storage Issues | Verify that storage volumes are correctly mounted and accessible from the container. Use

`kubectl exec -it <pod-name> -n crashloop-lab -- ls /path/to/volume` to check if the volume is readable. |



\### 2. Reusable RCA Template for Kubernetes Incidents



\*\*Reproducible Crash Loop Backoff (RCA) Template\*\*



1\. \*\*Identify the Issue\*\*:

&#x20;  - What is observed?

&#x20;  - Steps to reproduce the issue.



2\. \*\*Collect Data\*\*:

&#x20;  - \*\*Pod Status\*\*: Run `kubectl get pods <pod-name> -n crashloop-lab`.

&#x20;  - \*\*Container Logs\*\*: Run `kubectl logs <pod-name> -n crashloop-lab`.

&#x20;  - \*\*Pod Events\*\*: Run `kubectl describe pod <pod-name> -n crashloop-lab`.



3\. \*\*Analyze Data\*\*:

&#x20;  - Look for error messages and patterns in the logs.

&#x20;  - Check pod events for specific error codes or messages.



4\. \*\*Formulate Hypothesis\*\*:

&#x20;  - Based on collected data, formulate a hypothesis about the root cause.



5\. \*\*Verify Hypothesis\*\*:

&#x20;  - Modify the configuration to test the hypothesis.

&#x20;  - Monitor changes and observe if the issue is resolved.



6\. \*\*Implement Fix\*\*:

&#x20;  - If the hypothesis is correct, apply the fix.

&#x20;  - Use `kubectl edit deployment <deployment-name> -n crashloop-lab` or directly modify YAML files.



7\. \*\*Verify Resolution\*\*:

&#x20;  - Confirm that the issue has been resolved.

&#x20;  - Run additional tests to ensure no side effects.



\### 3. Short Interview Story Using the STAR Method



\*\*STAR Method: CrashLoopBackOff Troubleshooting\*\*



\*\*Situation\*\*: A Kubernetes user reports that their pod is in a `CrashLoopBackOff` state in the `crashloop-lab`

namespace.



\*\*Task\*\*: You are asked to troubleshoot and resolve the issue.



\*\*Action\*\*:



1\. \*\*Analyze Logs\*\*:

&#x20;  - Run `kubectl logs <pod-name> -n crashloop-lab`.

&#x20;  - Notice an error message indicating that a required environment variable (`REQUIRED\_SETTING`) is missing.



2\. \*\*Update Configuration\*\*:

&#x20;  - Edit the deployment configuration using `kubectl edit deployment <deployment-name> -n crashloop-lab`.

&#x20;  - Add the missing `REQUIRED\_SETTING` environment variable to the pod spec.



3\. \*\*Restart Pod\*\*:

&#x20;  - Save and exit the editor.

&#x20;  - Watch the pod status with `kubectl get pods -n crashloop-lab`.



4\. \*\*Verify Fix\*\*:

&#x20;  - Confirm that the pod is no longer in a `CrashLoopBackOff` state.

&#x20;  - Check the logs again to ensure there are no other issues.



\*\*Result\*\*: The pod starts running as expected, and the user reports that the issue is resolved.



\### 4. List of Next Labs



1\. \*\*OOMKilled\*\*

&#x20;  - \*\*Learning Objective\*\*: Understand Out Of Memory (OOM) errors in Kubernetes.

&#x20;  - \*\*Broken Behavior\*\*: Pod is terminated with `OOMKilled` status.

&#x20;  - \*\*Expected kubectl Commands\*\*:

&#x20;    ```powershell

&#x20;    kubectl get pods -n oom-lab

&#x20;    kubectl describe pod <pod-name> -n oom-lab

&#x20;    kubectl logs <pod-name> -n oom-lab

&#x20;    ```

&#x20;  - \*\*Evidence to Capture\*\*: Pod events and container logs.

&#x20;  - \*\*Safe Fix Approach\*\*: Increase resource limits in the deployment configuration.

&#x20;  - \*\*Cleanup Command\*\*:

&#x20;    ```powershell

&#x20;    # Manual: Remove pod if stuck in terminating state

&#x20;    kubectl delete pod <pod-name> --force --grace-period=0 -n oom-lab

&#x20;    ```



2\. \*\*Pending Pod\*\*

&#x20;  - \*\*Learning Objective\*\*: Identify and resolve issues causing a pod to be stuck in `Pending` status.

&#x20;  - \*\*Broken Behavior\*\*: Pod is stuck in `Pending`.

&#x20;  - \*\*Expected kubectl Commands\*\*:

&#x20;    ```powershell

&#x20;    kubectl get pods -n pending-lab

&#x20;    kubectl describe pod <pod-name> -n pending-lab

&#x20;    ```

&#x20;  - \*\*Evidence to Capture\*\*: Events, node information.

&#x20;  - \*\*Safe Fix Approach\*\*: Check for resource constraints and correct node taints.

&#x20;  - \*\*Cleanup Command\*\*:

&#x20;    ```powershell

&#x20;    # Manual: Remove pod if stuck in terminating state

&#x20;    kubectl delete pod <pod-name> --force --grace-period=0 -n pending-lab

&#x20;    ```



3\. \*\*Service Selector Mismatch\*\*

&#x20;  - \*\*Learning Objective\*\*: Troubleshoot issues caused by a mismatch between service selectors and pod labels.

&#x20;  - \*\*Broken Behavior\*\*: Service is not routing traffic to the correct pods.

&#x20;  - \*\*Expected kubectl Commands\*\*:

&#x20;    ```powershell

&#x20;    kubectl get svc <service-name> -n selector-lab

&#x20;    kubectl describe svc <service-name> -n selector-lab

&#x20;    kubectl get pods -l app=<app-label> -n selector-lab

&#x20;    ```

&#x20;  - \*\*Evidence to Capture\*\*: Service and pod details.

&#x20;  - \*\*Safe Fix Approach\*\*: Correct the service selector or pod labels to match.

&#x20;  - \*\*Cleanup Command\*\*:

&#x20;    ```powershell

&#x20;    # Manual: Remove service if no longer needed

&#x20;    kubectl delete svc <service-name> -n selector-lab

&#x20;    ```



4\. \*\*DNS Failure\*\*

&#x20;  - \*\*Learning Objective\*\*: Identify and resolve DNS issues in a Kubernetes cluster.

&#x20;  - \*\*Broken Behavior\*\*: Pods are unable to resolve domain names.

&#x20;  - \*\*Expected kubectl Commands\*\*:

&#x20;    ```powershell

&#x20;    kubectl run debug-pod --image=busybox -n dns-lab -- sleep 3600

&#x20;    kubectl exec -it debug-pod -n dns-lab -- nslookup <domain-name>

&#x20;    ```

&#x20;  - \*\*Evidence to Capture\*\*: DNS resolution logs.

&#x20;  - \*\*Safe Fix Approach\*\*: Check CoreDNS configuration, network policies, and node network settings.

&#x20;  - \*\*Cleanup Command\*\*:

&#x20;    ```powershell

&#x20;    kubectl delete pod debug-pod -n dns-lab

&#x20;    ```



5\. \*\*Ingress Failure\*\*

&#x20;  - \*\*Learning Objective\*\*: Troubleshoot issues with Ingress resources in Kubernetes.

&#x20;  - \*\*Broken Behavior\*\*: External traffic is not reaching the application.

&#x20;  - \*\*Expected kubectl Commands\*\*:

&#x20;    ```powershell

&#x20;    kubectl get ingress <ingress-name> -n ingress-lab

&#x20;    kubectl describe ingress <ingress-name> -n ingress-lab

&#x20;    kubectl get svc <service-name> -n ingress-lab

&#x20;    ```

&#x20;  - \*\*Evidence to Capture\*\*: Ingress rules, service details.

&#x20;  - \*\*Safe Fix Approach\*\*: Verify Ingress controller configuration and routing rules.

&#x20;  - \*\*Cleanup Command\*\*:

&#x20;    ```powershell

&#x20;    # Manual: Remove ingress if no longer needed

&#x20;    kubectl delete ingress <ingress-name> -n ingress-lab

&#x20;    ```



\### Summary



This structured approach provides a comprehensive guide to troubleshooting common Kubernetes issues using a lab

environment. Each next lab is designed with practical, real-world challenges that help in understanding and

resolving common problems encountered by SREs and DevOps engineers.

