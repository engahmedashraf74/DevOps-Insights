# Online Boutique Architecture

This architecture diagram documents the currently implemented infrastructure and the Jenkins CI image publishing workflow.

```mermaid
flowchart TB
    Developer[Developer] -->|Push to main| GitHub[GitHub Repository]
    GitHub -->|SCM polling every 5 minutes| Jenkins[Jenkins CI]

    subgraph CI[Continuous Integration]
        Jenkins --> Checkout[Checkout source]
        Checkout --> Build[Build 11 Docker images]
        Build --> ECRLogin[Authenticate to Amazon ECR]
        ECRLogin --> Push[Tag and push build number and latest]
    end

    Push --> ECR[(Amazon ECR\n11 service repositories)]

    subgraph AWS[AWS eu-central-1]
        ECR -->|Images pulled by workloads| EKS[Amazon EKS\nonline-boutique-dev-eks]
        EKS --> Nodes[Worker nodes\nPrivate subnets]
        Nodes --> Services[Online Boutique microservice pods]
        Users[Users / Browser] --> ALB[Public Application Load Balancer]
        ALB --> Frontend[Frontend Service\nNodePort 30080]
        Frontend --> Services
    end
```

## Delivery flow

1. Developer pushes changes to the repository's `main` branch.
2. Jenkins checks the repository every five minutes.
3. Jenkins builds Docker images for the 11 application services.
4. Jenkins authenticates to ECR and pushes each image with the Jenkins build number and `latest` tags.
5. EKS workloads run the microservices on worker nodes in private subnets.
6. User requests enter through the public Application Load Balancer and reach the frontend.

## Current CI scope

The Jenkins pipeline currently performs **checkout, Docker image build, and ECR push**. Kubernetes rollout and Argo CD synchronization are separate deployment steps and are not included in this Jenkins pipeline yet.

## Environment

- AWS Region: `eu-central-1`
- EKS cluster: `online-boutique-dev-eks`
- ECR registry: `661609780585.dkr.ecr.eu-central-1.amazonaws.com`
- Frontend NodePort: `30080`
- Public ALB DNS: `online-boutique-dev-alb-1479052919.eu-central-1.elb.amazonaws.com`
