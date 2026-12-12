# Online Boutique — AWS DevOps Automation Platform

> **Project type:** Microservices-based e-commerce application  
> **Instructor:** Mohamed Rahim  
> **Region:** AWS Europe (Frankfurt), `eu-central-1`

## 1. Project Name

**Online Boutique — AWS DevOps Automation Platform**

## 2. Project Overview

This project uses the Online Boutique microservices-based e-commerce application to demonstrate a repeatable DevOps delivery workflow on AWS. The planned platform combines containerization, CI automation, container image storage, infrastructure as code, Kubernetes orchestration, and GitOps deployment.

The project architecture and delivery flow described below represent the team's target design. Infrastructure and CI/CD implementation will be added back to the repository in reviewed, separate steps as the project is rebuilt.

## 3. Project Team

| Role | Name |
|---|---|
| Team member | Ahmed Ashraf |
| Team member | Mohamed Abu Elhassan |
| Team member | Ahmed Osama |
| Team member | Ahmed Hossam |
| Team member | Nada Wael |

**Instructor:** Mohamed Rahim

## 4. Technologies Used

| Technology / Service | Purpose in the project |
|---|---|
| AWS | Cloud platform for the target infrastructure. |
| Docker | Builds container images from the microservices' Dockerfiles. |
| Docker Compose | Supports local development and testing; it is not the production orchestrator. |
| Jenkins | Runs the planned CI jobs, tests, image builds, and ECR push steps. |
| Amazon ECR | Stores versioned container images. |
| Amazon EKS | Hosts the Kubernetes workloads in the target AWS architecture. |
| Kubernetes | Schedules and manages the microservice Pods. |
| Argo CD | Synchronizes the desired Kubernetes deployment state from Git. |
| Terraform | Provisions AWS infrastructure as code. |
| Amazon S3 | Stores Terraform remote state with versioning and encryption. |
| Application Load Balancer (ALB) | Provides the public entry point for application traffic. |
| IAM and Security Groups | Control permissions and network access. |
| Git and GitHub | Source control and storage of application code and deployment manifests. |
| YAML | Defines Docker Compose and Kubernetes configuration. |

## 5. Project Objectives

- Build and demonstrate a reliable, repeatable DevOps delivery workflow for the Online Boutique microservices application on AWS.
- Containerize the application services with Docker.
- Automate build and test steps with Jenkins.
- Store versioned container images in Amazon ECR.
- Provision cloud infrastructure using Terraform.
- Deploy the application to Amazon EKS using Kubernetes.
- Apply GitOps deployment synchronization with Argo CD.
- Validate infrastructure and deployment stages.
- Expose the application through an Application Load Balancer.
- Demonstrate the running application and the CI/CD flow.

## 6. Target Architecture

<img width="1752" height="897" alt="Target AWS DevOps architecture" src="https://github.com/user-attachments/assets/ff682303-ae3d-4ad8-8418-b04e6aa859ef" />

## 7. Architecture Components

- **Jenkins EC2:** a dedicated server, separate from the EKS worker nodes, for CI jobs.
- **Docker:** Docker Engine on Jenkins builds container images from each service's Dockerfile. Docker Compose can be used for local development/testing; it is not the production orchestrator.
- **Amazon ECR:** private registry that stores the service images built by Jenkins.
- **Amazon EKS:** AWS-managed Kubernetes control plane with a managed EC2 worker node group (3 nodes) in private subnets across 3 Availability Zones.
- **Kubernetes:** schedules the microservice Pods on the worker nodes. EKS nodes use a container runtime such as containerd; Docker Engine is not required on the nodes.
- **Application Load Balancer:** public entry point; forwards user traffic to the frontend service.
- **Argo CD:** watches Kubernetes manifests in Git and synchronizes the desired deployment state to EKS.
- **Terraform:** provisions the AWS infrastructure as code.
- **Amazon S3:** stores the Terraform remote state with versioning and encryption.
- **IAM and Security Groups:** control permissions and network access.

## 8. CI/CD and Deployment Flow

1. Developers push application changes to GitHub.
2. Jenkins checks out the code and runs the configured tests.
3. Docker builds a separate image for each microservice.
4. Jenkins pushes the images to Amazon ECR with versioned tags.
5. The deployment image tags are updated in the Kubernetes manifests in Git.
6. Argo CD detects the Git change and synchronizes the manifests to EKS.
7. EKS worker nodes pull the images from ECR and run the services as Pods.
8. Users access the application through the public ALB endpoint.

## 9. Application Microservices

The application includes 11 services:

`adservice`, `cartservice`, `checkoutservice`, `currencyservice`, `emailservice`, `frontend`, `loadgenerator`, `paymentservice`, `productcatalogservice`, `recommendationservice`, and `shippingservice`.

## 10. Project Scope and Deliverables

- Terraform-managed AWS network and compute resources.
- Jenkins CI pipeline with Docker image build and ECR push.
- Kubernetes deployment on EKS.
- GitOps deployment synchronization with Argo CD.
- Public application access through an ALB.
- Basic operational validation using Kubernetes status and deployment checks.
- Architecture documentation and a live project demonstration.

## 11. Project Plan (5 Weeks)

| Week | Planned activities | Expected outcome |
|---|---|---|
| Week 1 | Review the Online Boutique application and microservices architecture; confirm project requirements and target AWS design. | Agreed project scope and architecture. |
| Week 2 | Prepare Docker-based containerization and the Jenkins CI workflow for building and testing service images. | Containerization and CI workflow. |
| Week 3 | Prepare Terraform infrastructure and Amazon ECR integration for the target AWS environment. | Infrastructure-as-code and image registry setup. |
| Week 4 | Prepare Kubernetes deployment resources for EKS and GitOps synchronization with Argo CD. | Kubernetes and GitOps deployment workflow. |
| Week 5 | Validate the deployment, ALB access, and operational visibility; finalize documentation and prepare the demonstration. | Validation results and final project demonstration. |

## 12. Repository Structure

- `microservices/` — application source code and the application's original service files, including Dockerfiles.
- `README.md` — project objective, agreed architecture, and delivery flow.

The repository is being reset to the application and this architecture overview. Infrastructure and CI/CD implementation will be added back in reviewed, separate steps as the project is rebuilt.

## 13. Project Link

**GitHub Repository:**  
https://github.com/engahmedashraf74/DevOps-Insights

---

> **Implementation status:** The AWS architecture and CI/CD workflow in this README describe the target project design. Infrastructure and CI/CD implementation will be added back to the repository in reviewed, separate steps as the project is rebuilt. Do not interpret the target architecture as confirmation that the AWS resources or pipeline are currently deployed.
