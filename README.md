\# add-MCPs-lab



\*\*Welcome to the add-MCPs-lab Repository!\*\*



\## Project Overview



The add-MCPs-lab is a local-first Kubernetes troubleshooting and AI-assisted 

operations lab designed for professionals looking to enhance their operational 

skills with AI-driven assistance. This environment enables hands-on practice in 

identifying, diagnosing, and resolving common Kubernetes issues using Windows 11, 

WSL2, Docker Desktop Kubernetes, VS Code, Ollama local models, Git, kubectl, Helm, 

and K9s.



\## Architecture



The lab architecture consists of a locally running Kubernetes cluster with the 

following components:

\- \*\*Windows 11\*\*: The host operating system.

\- \*\*WSL2\*\*: A Linux environment on Windows for running Docker and Kubernetes.

\- \*\*Docker Desktop Kubernetes\*\*: Local Kubernetes installation for development 

purposes.

\- \*\*VS Code\*\*: Integrated Development Environment for coding and debugging.

\- \*\*Ollama local models\*\*: AI-based assistance for troubleshooting.

\- \*\*Git\*\*: Version control system for tracking changes and evidence.

\- \*\*kubectl\*\*: Command-line tool for interacting with Kubernetes clusters.

\- \*\*Helm\*\*: Package manager for deploying applications to Kubernetes.

\- \*\*K9s\*\*: A terminal-based UI for managing Kubernetes.



\## Repository Structure



The repository is organized as follows:

```

add-MCPs-lab/

├── labs/

│   ├── CrashLoopBackOff/

│   │   ├── README.md

│   │   ├── kubectl\_commands.sh

│   │   └── validation.sh

│   ├── ImagePullBackOff/

│   ├── PendingUnschedulable/

│   ├── DNSFailureNXDOMAIN/

│   ├── ServiceSelectorMismatch/

│   └── ...

├── ai-assisted-troubleshooting/

│   ├── README.md

│   ├── ollama\_usage.ipynb

│   ├── token\_optimization.md

│   └── ...

├── docs/

│   ├── screenshots/

│   │   └── README.md

│   ├── diagrams/

│   │   └── README.md

│   ├── runbook.md

├── monitoring/

│   ├── prometheus/

│   │   └── README.md

│   ├── grafana/

│   │   └── README.md

│   ├── loki/

│   │   └── README.md

│   └── README.md

├── .gitignore

├── CONTRIBUTING.md

└── README.md

```



\## Troubleshooting Screenshots

A dedicated screenshot documentation section is available in `docs/screenshots/README.md`.

This section outlines the expected screenshot filenames and the type of before/after remediation evidence to capture for each lab scenario.

\## Troubleshooting Diagrams

A dedicated diagram documentation section is available in `docs/diagrams/README.md`.

This section contains Mermaid troubleshooting diagrams for each Kubernetes lab, including failure state, investigation commands, root cause, remediation, and validation.

## Future Observability Expansion

The `monitoring/` directory defines a lightweight observability stack structure for future implementation.

- `monitoring/prometheus/` — metrics collection and scrape configuration guidance.
- `monitoring/grafana/` — dashboard definitions and visualization plans.
- `monitoring/loki/` — centralized log aggregation and query intent.

These placeholders document architecture goals without deploying anything yet.

## Operational Documentation

- `CONTRIBUTING.md` — contribution guidelines for adding new labs and documentation.
- `docs/runbook.md` — standard troubleshooting runbook template with symptoms, impact, evidence collection, kubectl commands, root cause, remediation, validation, and lessons learned.

## CI Validation

A lightweight validation workflow is defined in `.github/workflows/validate.yml`.

It runs on `push` and `pull_request`, with jobs for:
- YAML syntax validation
- Markdown formatting and local Markdown link checking
- Kubernetes manifest validation via `kubectl apply --dry-run=client`

\## Local Setup



\### Prerequisites

\- Windows 11

\- WSL2 enabled

\- Docker Desktop with Kubernetes installed

\- VS Code installed

\- Git configured on your system



\### Installation Steps

1\. \*\*Install WSL2\*\*: Ensure WSL2 is enabled and set as the default version.

&#x20;  ```bash

&#x20;  wsl --install -d Ubuntu

&#x20;  ```

2\. \*\*Install Docker Desktop\*\*: Download and install Docker Desktop with Kubernetes 

enabled.

3\. \*\*Configure VS Code\*\*:

&#x20;  - Install Remote - WSL extension in VS Code.

&#x20;  - Connect to your WSL2 instance via the Remote - WSL extension.

4\. \*\*Clone the Repository\*\*:

&#x20;  ```bash

&#x20;  git clone https://github.com/yourusername/add-MCPs-lab.git

&#x20;  cd add-MCPs-lab

&#x20;  ```



\## Kubernetes Labs



Each lab in the `labs` directory contains a detailed guide with symptoms, root 

cause, kubectl commands, remediation steps, validation scripts, and skills 

learned.



\### Lab 1: CrashLoopBackOff

\- \*\*Symptoms\*\*: Pod continuously restarting.

\- \*\*Root Cause\*\*: Missing environment variable or ConfigMap injection issue.

\- \*\*Kubectl Commands\*\*:

&#x20; ```bash

&#x20; kubectl get pods

&#x20; kubectl describe pod <pod-name>

&#x20; ```

\- \*\*Remediation\*\*:

&#x20; - Check for missing environment variables or incorrect ConfigMap references.

&#x20; - Update the Pod specification to include the necessary environment variables or 

correct ConfigMap settings.

\- \*\*Validation\*\*:

&#x20; - Restart the pod and verify it is no longer in a CrashLoopBackOff state.



\### Lab 2: ImagePullBackOff

\- \*\*Symptoms\*\*: Pod unable to pull image.

\- \*\*Root Cause\*\*: Invalid image tag.

\- \*\*Kubectl Commands\*\*:

&#x20; ```bash

&#x20; kubectl get pods

&#x20; kubectl describe pod <pod-name>

&#x20; ```

\- \*\*Remediation\*\*:

&#x20; - Verify the correct image tag is specified in the deployment or pod 

specification.

&#x20; - Correct the tag and redeploy.

\- \*\*Validation\*\*:

&#x20; - Confirm the pod successfully pulls the image.



\### Lab 3: Pending/Unschedulable

\- \*\*Symptoms\*\*: Pod stuck in Pending state.

\- \*\*Root Cause\*\*: Excessive CPU and memory requests.

\- \*\*Kubectl Commands\*\*:

&#x20; ```bash

&#x20; kubectl get pods

&#x20; kubectl describe pod <pod-name>

&#x20; kubectl top node

&#x20; ```

\- \*\*Remediation\*\*:

&#x20; - Adjust resource requests and limits to match available resources on the node.

\- \*\*Validation\*\*:

&#x20; - Verify the pod is scheduled and running.



\### Lab 4: DNS Failure/NXDOMAIN

\- \*\*Symptoms\*\*: Service not resolvable via DNS.

\- \*\*Root Cause\*\*: Missing Kubernetes Service.

\- \*\*Kubectl Commands\*\*:

&#x20; ```bash

&#x20; kubectl get services

&#x20; kubectl describe service <service-name>

&#x20; ```

\- \*\*Remediation\*\*:

&#x20; - Create a Kubernetes Service to expose the pod(s).

\- \*\*Validation\*\*:

&#x20; - Confirm DNS resolution for the service name.



\### Lab 5: Service Selector Mismatch

\- \*\*Symptoms\*\*: Service endpoints empty.

\- \*\*Root Cause\*\*: Service selector does not match pod labels.

\- \*\*Kubectl Commands\*\*:

&#x20; ```bash

&#x20; kubectl get services

&#x20; kubectl describe service <service-name>

&#x20; kubectl get pods

&#x20; ```

\- \*\*Remediation\*\*:

&#x20; - Update the service selector to match the pod labels.

\- \*\*Validation\*\*:

&#x20; - Verify the service endpoints are populated.



\## RCA Methodology



Our Root Cause Analysis (RCA) methodology is designed for efficient 

troubleshooting. It involves identifying symptoms, root causes, and applying 

targeted remediation steps. Each lab includes detailed guides on how to use this 

method effectively.



\## AI-Assisted Troubleshooting Workflow



\### Ollama Local Usage

\- \*\*Usage\*\*: Integrate local models with kubectl commands and scripts to provide 

immediate assistance.

&#x20; ```python

&#x20; # Example usage of Ollama model in a Python script

&#x20; from ollama import Model



&#x20; model = Model("local-model")

&#x20; response = model.query("How can I fix this Kubernetes issue?")

&#x20; print(response)

&#x20; ```



\### Codex/GPT Escalation-Only Strategy

\- \*\*Strategy\*\*: Use Codex or GPT for complex issues requiring human judgment.



\### Token Optimization

\- \*\*Optimization Techniques\*\*: Minimize prompt size and use efficient language 

patterns to improve model performance.

\- \*\*Example\*\*:

&#x20; ```bash

&#x20; # Optimal kubectl command example

&#x20; kubectl get pods -n <namespace> --selector=<label>=<value>

&#x20; ```



\### Local-First Reasoning

\- \*\*Reasoning\*\*: Leverage local tools and resources for troubleshooting without 

external cloud dependencies.



\### Avoiding Cloud Dependency

\- \*\*Dependency Management\*\*: Reduce reliance on cloud services for development and 

testing.



\### Git-Based Evidence Tracking

\- \*\*Evidence Collection\*\*: Use Git to track evidence, commands, and outputs for 

debugging.

&#x20; ```bash

&#x20; # Staging evidence in a Git repository

&#x20; git add kubectl\_commands.sh

&#x20; git commit -m "Staged kubectl commands for CrashLoopBackOff troubleshooting"

&#x20; ```



\## Operational Skills Demonstrated



\- Kubernetes deployment and management.

\- Debugging and issue resolution.

\- Root Cause Analysis (RCA).

\- AI-assisted problem-solving.

\- Token optimization strategies.



\## Interview Relevance



This lab is highly relevant for candidates seeking roles in DevOps, SRE, and 

Operations Engineering. It showcases a combination of technical skills, 

problem-solving abilities, and proficiency with Kubernetes.



\## Future Roadmap



We are planning to add more advanced labs covering:

\- Microservices architecture.

\- CI/CD pipelines.

\- Stateful applications.

\- Service mesh integration.



Stay tuned for updates!



\---



\*\*Contributors are welcome! Feel free to contribute to this lab by submitting your 

own labs or improvements.\*\*



\*Happy troubleshooting!\*

