# Online Boutique - AWS Infrastructure

Terraform configuration for running Google Cloud Platform's Online Boutique microservices demo on Amazon EKS.

## AWS layout

- Region: `eu-central-1`
- VPC with two public and two private subnets across two Availability Zones
- Internet Gateway and one NAT Gateway for private worker-node egress
- Amazon EKS control plane with API, audit, and authenticator logs
- EKS managed node group (default: two `t3.medium` workers, scalable to three)
- OIDC provider and IAM role for the VPC CNI
- EKS managed add-ons: VPC CNI, kube-proxy, and CoreDNS
- Terraform remote state in the existing encrypted/versioned S3 bucket

## Application exposure

The Online Boutique Kubernetes manifests include a `frontend-external` Service of type `LoadBalancer` on port 80. When applied to EKS, Kubernetes will request an AWS load balancer for the frontend Service. The team should verify which AWS load balancer controller/cloud integration is installed and check the Service's external address after deployment.

The previous hand-built ApniDukaan ALB and target groups are retained in Terraform for state safety, but they still target the old NodePorts (30080/30081) and are not wired to Online Boutique. Review the Terraform plan and AWS console before deciding whether to repurpose or remove them; deleting them may incur downtime and change AWS resources.

## Images and CI

The new application images are planned to be built and pushed by Jenkins to Docker Hub. Kubernetes manifests must use the exact Docker Hub image repository and tag for each service. Public Docker Hub images do not require ECR pull permissions.

The existing ApniDukaan ECR repositories and Jenkins ECR IAM configuration are retained in Terraform to avoid accidentally deleting existing repositories/images from AWS. They are legacy resources and are not part of the new Online Boutique image flow.

## Important state and naming notes

- The existing S3 backend bucket and state key are intentionally unchanged.
- The existing AWS profile/account and resource-name prefix (`apnidukaan-dev`) are intentionally retained to avoid an accidental EKS cluster replacement. Migrate Terraform state and resource names separately if you want to rename AWS resources later.
- The EKS public API endpoint currently defaults to `0.0.0.0/0` for team access. For safer use, set `cluster_public_access_cidrs` to trusted public IP addresses as `x.x.x.x/32`.
- Worker-node size and count are configurable through Terraform variables. The default is two `t3.medium` nodes, with scaling up to three; check AWS pricing and quota before applying.

## Validate before apply

Run Terraform from `infrastructure/terraform`:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Review the plan carefully. Changes to the node group, EKS version/add-ons, or legacy ALB/ECR resources can affect running infrastructure. Do not apply until the team confirms the expected changes and checks the existing AWS resources/state.
