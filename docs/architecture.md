# Online Boutique Architecture

The diagram below shows the current application delivery flow and the AWS runtime architecture for the project.

```mermaid
flowchart TB
    Dev[Developer] -->|Push to main| GitHub[GitHub Repository\nDevOps-Insights]
    GitHub -->|SCM polling every 5 min| Jenkins[Jenkins CI\nBuild # / latest]

    subgraph CI[Continuous Integration]
        Jenkins --> Checkout[Checkout source]
        Checkout --> Build[Build 11 Docker images]
        Build --> Auth[Authenticate to Amazon ECR]
        Auth --> Push[Tag and push images]
    end

    Push --> ECR[(Amazon ECR\n11 service repositories)]

    subgraph AWS[AWS eu-central-1]
        ECR -->|Images pulled by workloads| EKS[Amazon EKS\nonline-boutique-dev-eks]
        EKS --> Nodes[Worker nodes\nPrivate subnets]
        Nodes --> Pods[Online Boutique microservice pods]
        ALB[Application Load Balancer\nPublic entry point] -->|HTTP traffic| Frontend[Frontend Service\nNodePort 30080]
        Frontend --> Pods
    end

    Users[Users / Browser] --> ALB

    classDef external fill:#f4f4f4,stroke:#555,color:#111;
    classDef ci fill:#e8f1ff,stroke:#3267a8,color:#111;
    classDef aws fill:#fff1db,stroke:#b87916,color:#111;
    class GitHub,Dev,Users external;
    class Jenkins,Checkout,Build,Auth,Push ci;
    class ECR,EKS,Nodes,Pods,ALB,Frontend aws;
```

## Flow summary

1. A developer pushes application changes to the `main` branch.
2. Jenkins checks the repository on its configured SCM polling schedule.
3. Jenkins builds Docker images for the 11 Online Boutique services.
4. Jenkins authenticates to ECR and pushes each image with the build-number tag and `latest`.
5. The EKS workloads run the microservices on worker nodes in private subnets.
6. User traffic enters through the public Application Load Balancer and reaches the frontend.

## Current CI scope

The Jenkins pipeline currently performs **source checkout, Docker image build, and ECR push**. Kubernetes rollout / Argo CD synchronization is a separate deployment flow; do not consider it part of this Jenkins job until that stage is configured and verified.

## Project environment

- AWS Region: `eu-central-1`
- EKS cluster: `online-boutique-dev-eks`
- ECR registry: `661609780585.dkr.ecr.eu-central-1.amazonaws.com`
- Frontend NodePort: `30080`
- ALB: `online-boutique-dev-alb-1479052919.eu-central-1.elb.amazonaws.com`

See [Jenkins CI documentation](../Jenkins/README.md) for the job and image publishing details.
