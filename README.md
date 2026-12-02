# Online Boutique — AWS DevOps Automation Platform


> **Project type:** Microservices-based e-commerce application  
> **Instructor:** Mohamed Rahim  
> **Region:** AWS Europe (Frankfurt), `eu-central-1`

## Project team

| Role | Name |
|---|---|
| Team member | Ahmed Ashraf |
| Team member | Mohamed Abu Elhassan |
| Team member | Ahmed Osama |
| Team member | Ahmed Hossam |
| Team member | Nada Wael |

**Instructor:** Mohamed Rahim

## Project objective

The objective of this project is to build and demonstrate a reliable, repeatable DevOps delivery workflow for the Online Boutique microservices application on AWS. We will containerize the services with Docker, automate build and test steps with Jenkins, store versioned container images in Amazon ECR, provision cloud infrastructure using Terraform, and deploy the application to Amazon EKS using Kubernetes and GitOps with Argo CD.

The team will validate each infrastructure and deployment stage, expose the application securely through an Application Load Balancer, and demonstrate the running application and the CI/CD flow.

## Target architecture

This diagram represents the **agreed target architecture**. Components will be considered complete only after they are deployed and verified.

```mermaid
flowchart LR
    Dev[Developers] --> GitHub[GitHub<br/>Application code + Kubernetes manifests]

    GitHub --> Jenkins
    subgraph CI["CI — Dedicated EC2"]
        Jenkins[Jenkins Pipeline] --> Checkout[Checkout and test]
        Checkout --> Docker[Docker Engine<br/>Build service images]
    end
    Docker --> ECR[Amazon ECR<br/>Private image registry]
    Jenkins -. "Update image tags in Git" .-> GitHub

    GitHub --> Argo[Argo CD<br/>GitOps sync]
    Argo --> EKS

    User[User / Browser] --> ALB[Public Application Load Balancer<br/>HTTP 80 / HTTPS 443]
    ALB --> Frontend[Frontend Service]

    subgraph AWS["AWS — eu-central-1"]
      subgraph VPC["VPC — 3 Availability Zones"]
        subgraph Public["Public subnets"]
          ALB
        end
        subgraph Private["Private application subnets"]
          subgraph EKS["Amazon EKS — AWS-managed control plane"]
            subgraph Nodes["Managed EC2 node group — 3 worker nodes"]
              Frontend
              Other[Other microservice Pods]
            end
          end
        end
      end
      Jenkins
      ECR
      State[S3 — Terraform remote state]
      CW[CloudWatch — logs and metrics]
    end

    ECR -->|Pull container images| Nodes
    Frontend --> Other
    Nodes --> CW
```

## Architecture components

- **Jenkins EC2:** a dedicated server, separate from the EKS worker nodes, for CI jobs.
- **Docker:** Docker Engine on Jenkins builds container images from each service's Dockerfile. Docker Compose can be used for local development/testing; it is not the production orchestrator.
- **Amazon ECR:** private registry that stores the service images built by Jenkins.
- **Amazon EKS:** AWS-managed Kubernetes control plane with a managed EC2 worker node group (3 nodes) in private subnets across 3 Availability Zones.
- **Kubernetes:** schedules the microservice Pods on the worker nodes. EKS nodes use a container runtime such as containerd; Docker Engine is not required on the nodes.
- **Application Load Balancer:** public entry point; forwards user traffic to the frontend service.
- **Argo CD:** watches Kubernetes manifests in Git and synchronizes the desired deployment state to EKS.
- **Terraform:** provisions the AWS infrastructure as code.
- **Amazon S3:** stores the Terraform remote state with versioning and encryption.
- **CloudWatch:** centralized logs and metrics.
- **IAM and Security Groups:** control permissions and network access.

## CI/CD and deployment flow

1. Developers push application changes to GitHub.
2. Jenkins checks out the code and runs the configured tests.
3. Docker builds a separate image for each microservice.
4. Jenkins pushes the images to Amazon ECR with versioned tags.
5. The deployment image tags are updated in the Kubernetes manifests in Git.
6. Argo CD detects the Git change and synchronizes the manifests to EKS.
7. EKS worker nodes pull the images from ECR and run the services as Pods.
8. Users access the application through the public ALB endpoint.

## Application microservices

The application includes 11 services:

`adservice`, `cartservice`, `checkoutservice`, `currencyservice`, `emailservice`, `frontend`, `loadgenerator`, `paymentservice`, `productcatalogservice`, `recommendationservice`, and `shippingservice`.

## Scope and deliverables

- Terraform-managed AWS network and compute resources.
- Jenkins CI pipeline with Docker image build and ECR push.
- Kubernetes deployment on EKS.
- GitOps deployment synchronization with Argo CD.
- Public application access through an ALB.
- Basic operational validation using Kubernetes status and CloudWatch logs/metrics.
- Architecture documentation and a live project demonstration.

## Repository structure

- `microservices/` — application source code and the application's original service files, including Dockerfiles.
- `README.md` — project objective, agreed architecture, and delivery flow.

The repository is being reset to the application and this architecture overview. Infrastructure and CI/CD implementation will be added back in reviewed, separate steps as the project is rebuilt.
