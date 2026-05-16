# Troubleshooting Diagrams

This document contains professional SRE-style Mermaid diagrams for each Kubernetes troubleshooting lab.

Each diagram includes:
- failure state
- investigation commands
- root cause
- remediation
- validation

## CrashLoopBackOff

```mermaid
flowchart TB
  A[Failure state: Pod enters CrashLoopBackOff] --> B[Investigation: kubectl get pods, kubectl describe pod <name>]
  B --> C[Root cause: application crash, misconfiguration, or missing env/config]
  C --> D[Remediation: fix the pod spec or ConfigMap, redeploy the workload]
  D --> E[Validation: kubectl get pods shows Running and restart count stabilizes]
```

## ImagePullBackOff

```mermaid
flowchart TB
  A[Failure state: Pod is in ImagePullBackOff] --> B[Investigation: kubectl get pods, kubectl describe pod <name>]
  B --> C[Root cause: invalid image/tag, registry auth, or network pull failure]
  C --> D[Remediation: correct image reference, update credentials, redeploy]
  D --> E[Validation: kubectl get pods shows Running and image pulls successfully]
```

## Pending Unschedulable

```mermaid
flowchart TB
  A[Failure state: Pod remains Pending/Unschedulable] --> B[Investigation: kubectl get pods, kubectl describe pod <name>, kubectl top node]
  B --> C[Root cause: resource requests exceed node capacity or scheduling constraints]
  C --> D[Remediation: lower requests/limits or adjust node resources/taints]
  D --> E[Validation: pod is scheduled and transitions to Running]
```

## DNS Failure

```mermaid
flowchart TB
  A[Failure state: Service DNS lookup fails] --> B[Investigation: kubectl get services, kubectl describe service <name>, nslookup/service ping]
  B --> C[Root cause: missing or incorrect Service object, bad cluster DNS resolution]
  C --> D[Remediation: create/update the Service, fix DNS or service definition]
  D --> E[Validation: DNS resolves and service connectivity works]
```

## Service Selector Mismatch

```mermaid
flowchart TB
  A[Failure state: Service endpoints are empty] --> B[Investigation: kubectl get services, kubectl describe service <name>, kubectl get pods --show-labels]
  B --> C[Root cause: Service selector does not match pod labels]
  C --> D[Remediation: align service selector with pod labels or update pod labels]
  D --> E[Validation: endpoints populate and service traffic reaches pods]
```
