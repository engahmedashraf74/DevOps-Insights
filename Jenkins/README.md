# Jenkins CI

This folder documents the Jenkins CI pipeline for the Online Boutique microservices application.

## Pipeline overview

The Jenkins job builds Docker images for the 11 application services and pushes both the build-number tag and `latest` to Amazon ECR.

1. Checkout the `main` branch from this repository.
2. Build each service's Docker image.
3. Authenticate to Amazon ECR.
4. Tag and push images to ECR.

> This pipeline currently builds and pushes container images. Kubernetes deployment/GitOps synchronization is a separate deployment stage and should only be described as enabled after Argo CD is configured to sync the manifests.

## Jenkins job configuration

- **Job name:** `online-boutique`
- **Pipeline definition:** Pipeline script (script entered directly in Jenkins job configuration)
- **Repository:** `https://github.com/engahmedashraf74/DevOps-Insights.git`
- **Branch:** `main`
- **SCM polling:** every 5 minutes (`H/5 * * * *`), configured in the pipeline
- **Credential ID:** `aws-ecr-credentials` (Jenkins Username with password credential)

The credential username must be the AWS Access Key ID and the password must be the AWS Secret Access Key. Never commit AWS credentials or print them in logs.

## AWS / ECR settings

- **Region:** `eu-central-1`
- **AWS account:** `661609780585`
- **ECR registry:** `661609780585.dkr.ecr.eu-central-1.amazonaws.com`
- **EKS cluster:** `online-boutique-dev-eks`

Each service is pushed to a repository named `online-boutique-<service>` with two tags: the Jenkins build number and `latest`.

## Services built

`adservice`, `cartservice`, `checkoutservice`, `currencyservice`, `emailservice`, `frontend`, `loadgenerator`, `paymentservice`, `productcatalogservice`, `recommendationservice`, `shippingservice`.

## Important Docker build context

The Cart Service Dockerfile is located at `microservices/src/cartservice/src/Dockerfile`. Its build context must be:

```text
microservices/src/cartservice/src
```

This is required because the Dockerfile copies `cartservice.csproj` and `protos/` from the context root.

## Run / troubleshoot

1. Open the `online-boutique` job in Jenkins and select **Build Now**.
2. Open **Console Output** to follow checkout, image builds, ECR login, and pushes.
3. If Docker permission is denied, ensure the Jenkins service user has Docker access and restart Jenkins.
4. If `aws` is not found, install AWS CLI and ensure it is available in the Jenkins service PATH.
5. If an ECR push is denied, verify the `aws-ecr-credentials` IAM user has ECR push permissions for all service repositories.

## Files in this folder

- [Jenkinsfile](Jenkinsfile) — the exact pipeline script used for the successful Jenkins build. The Jenkins job currently uses **Pipeline script** pasted in the Jenkins UI; this file is a version-controlled copy for documentation and reuse.
- [Architecture diagram](architecture.md) — Mermaid diagram of the CI and AWS architecture.
