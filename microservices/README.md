# Online Boutique — AWS EKS Deployment

Online Boutique is a sample e-commerce application composed of 11 microservices communicating over gRPC. This repository is used to practice containerization, Kubernetes deployment, CI/CD, infrastructure automation, and observability on AWS.

## Architecture

The application includes a frontend, cart, checkout, product catalog, currency, payment, shipping, email, recommendation, advertising, and load-generator service. The cart uses Redis. Product catalog data is loaded from the local `products.json` file.

## AWS environment

The current project deployment targets:

- AWS Region: `eu-central-1`
- EKS cluster: `online-boutique-dev-eks`
- ECR image repository prefix: `661609780585.dkr.ecr.eu-central-1.amazonaws.com/online-boutique`

The AWS infrastructure is managed separately with Terraform. Do not create or modify AWS infrastructure by following upstream cloud-provider quickstarts in this application directory.

## Build and publish images

Authenticate Docker to Amazon ECR:

```bash
aws ecr get-login-password --region eu-central-1 | docker login --username AWS --password-stdin 661609780585.dkr.ecr.eu-central-1.amazonaws.com
```

Build each microservice image from its corresponding source directory and push it to the matching ECR repository. Ensure the image names and tags match the Kubernetes manifests before deployment.

## Deploy with Helm

From the repository root:

```bash
helm lint microservices/helm-chart
helm upgrade --install onlineboutique ./microservices/helm-chart \
  --namespace onlineboutique \
  --create-namespace \
  --set frontend.platform=aws
```

The chart defaults to the project's ECR repository prefix. Confirm all required images have been pushed before installing or upgrading the release.

## Verify the deployment

```bash
kubectl get nodes
kubectl get pods -n onlineboutique
kubectl get services -n onlineboutique
```

## Notes

- Redis is the default cart backend.
- Product catalog data is loaded from `products.json`.
- AWS infrastructure provisioning and application deployment are separate workflows.
- Keep AWS credentials out of source control. Use an IAM role or a securely configured AWS CLI profile.
