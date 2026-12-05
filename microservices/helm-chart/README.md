# Online Boutique Helm Chart (AWS EKS)

This chart deploys the Online Boutique microservices to a Kubernetes cluster. The project is configured to use Amazon ECR in `eu-central-1`.

## Prerequisites

- Kubernetes cluster (for example, Amazon EKS)
- Helm 3
- Access to the project's Amazon ECR repositories

## Install

From the repository root:

```bash
helm upgrade --install onlineboutique ./microservices/helm-chart \
  --namespace onlineboutique \
  --create-namespace \
  --set images.repository=661609780585.dkr.ecr.eu-central-1.amazonaws.com/online-boutique \
  --set frontend.platform=aws
```

Make sure the application images have been built and pushed to ECR before installing the chart.

## Configuration

Review [values.yaml](./values.yaml) to customize service resources, service accounts, network policies, Istio options, and Redis. The cart service is configured to use Redis. Google Cloud-specific integrations are not part of this AWS deployment.

## Upgrade

```bash
helm upgrade onlineboutique ./microservices/helm-chart --namespace onlineboutique
```

## Uninstall

```bash
helm uninstall onlineboutique --namespace onlineboutique
```
