# Online Boutique Infrastructure

Terraform infrastructure for deploying the Online Boutique microservices application on AWS.

## AWS Environment

- Region: `eu-central-1`
- VPC CIDR: `10.20.0.0/16`
- Availability Zones: `eu-central-1a`, `eu-central-1b`
- Amazon EKS cluster: `online-boutique-dev-eks`
- Managed worker node group: `online-boutique-dev-workers`
- Worker instances: `t3.small`
- Amazon ECR: repositories for the application microservices
- Application Load Balancer: public entry point
- NAT Gateway: outbound internet access for private subnets

## Network Architecture

The VPC contains four subnets:

- Two public subnets, one in each Availability Zone
- Two private subnets, one in each Availability Zone

The public subnets host the Application Load Balancer and NAT Gateway.
The EKS worker nodes run in the private subnets.

```mermaid
flowchart TB
    Users[Users] --> Internet[Internet]
    Internet --> IGW[Internet Gateway]

    subgraph VPC[AWS VPC - 10.20.0.0/16]
        subgraph AZ1[eu-central-1a]
            PubA[Public Subnet A]
            Nat[NAT Gateway]
            PrivA[Private Subnet A]
            NodeA[EKS Worker Node]
        end

        subgraph AZ2[eu-central-1b]
            PubB[Public Subnet B]
            PrivB[Private Subnet B]
            NodeB[EKS Worker Node]
        end

        ALB[Application Load Balancer]
        EKS[EKS Control Plane]
        ECR[Amazon ECR]
    end

    IGW --> PubA
    IGW --> PubB
    PubA --> ALB
    PubA --> Nat
    Nat --> IGW

    EKS --> NodeA
    EKS --> NodeB
    PrivA --> NodeA
    PrivB --> NodeB

    ECR -. Image Pull .-> NodeA
    ECR -. Image Pull .-> NodeB

    Jenkins[Jenkins CI Pipeline] --> ECR
    ALB --> NodeA
    ALB --> NodeB