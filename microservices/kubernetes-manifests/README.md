
# Kubernetes Documentation – Online Boutique

## 1. Overview

This directory documents the Kubernetes implementation of the Online Boutique microservices application.

The project uses Kubernetes to orchestrate application services, manage container deployments, handle service communication, and provide scalability and availability.

The application is deployed on **Amazon Elastic Kubernetes Service (EKS)**, with container images stored in **Amazon Elastic Container Registry (ECR)**.

## 2. Kubernetes Architecture

```mermaid
flowchart TB
    User([User]) --> ALB["AWS Application Load Balancer :80"]

    subgraph AWS["AWS Cloud"]
        ALB --> NodePort["EKS Worker Nodes :30080"]

        subgraph EKS["Amazon EKS Cluster"]
            Frontend["Frontend :8080"]

            subgraph Services["Microservices"]
                Ad["Ad Service :9555"]
                Cart["Cart Service :7070"]
                Checkout["Checkout Service :5050"]
                Currency["Currency Service :7000"]
                Email["Email Service :8080"]
                Payment["Payment Service :50051"]
                Catalog["Product Catalog :3550"]
                Recommendation["Recommendation Service :8080"]
                Shipping["Shipping Service :50051"]
            end

            Redis[("Redis :6379")]
            LoadGen["Load Generator"]

            NodePort --> Frontend

            Frontend --> Ad
            Frontend --> Cart
            Frontend --> Checkout
            Frontend --> Currency
            Frontend --> Catalog
            Frontend --> Recommendation
            Frontend --> Shipping

            Cart --> Redis
            Checkout --> Cart
            Checkout --> Currency
            Checkout --> Payment
            Checkout --> Shipping
            Checkout --> Email
            Checkout --> Catalog
            Recommendation --> Catalog

            LoadGen -.-> Frontend
        end

        ECR[("Amazon ECR")]
        ECR -. "Container Images" .-> EKS
    end
```

## 3. Kubernetes Resources

The project uses the following Kubernetes resources:

- **Deployments:** Manage application Pods and maintain the desired number of replicas.
- **Pods:** Run the application containers.
- **Services:** Provide stable networking and communication between microservices.
- **ClusterIP:** Exposes services internally inside the Kubernetes cluster.
- **NodePort:** Exposes the frontend through the EKS worker nodes.
- **ServiceAccounts:** Provide identities for Kubernetes workloads.
- **ConfigMaps and Secrets:** Can be used to manage application configuration and sensitive data.
- **Probes:** Monitor application health using readiness and liveness checks.
- **Volumes:** Provide storage to containers when required.

## 4. Kubernetes Implementation

The project includes:

- Individual Kubernetes YAML manifests for the microservices.
- Deployments to manage application containers.
- ClusterIP Services for internal communication.
- A NodePort Service to expose the frontend.
- Service discovery using Kubernetes DNS.
- Readiness and liveness probes.
- CPU and memory requests and limits.
- Security contexts to improve container security.
- Kustomize to manage and apply multiple Kubernetes manifests.
- Redis Deployment and Service for cart storage.

## 5. Container Images

Application images are stored in **Amazon ECR**.

Each Kubernetes Deployment must reference the correct ECR repository and image tag.

Example:

```yaml
containers:
  - name: server
    image: <aws-account-id>.dkr.ecr.<aws-region>.amazonaws.com/frontend:<tag>
```

The EKS worker node IAM role must have permission to pull images from ECR.

For the complete list of Docker images, tags, ports, and registry information, see:

[Docker Images Documentation](../Docker/images.md)

## 6. Deploying the Application

Configure kubectl to connect to the EKS cluster:

```bash
aws eks update-kubeconfig \
  --region <aws-region> \
  --name <eks-cluster-name>
```

Check the cluster nodes:

```bash
kubectl get nodes
```

Navigate to the Kubernetes manifests directory:

```bash
cd microservices/kubernetes-manifests
```

Apply the Kubernetes resources using Kustomize:

```bash
kubectl apply -k .
```

Check running Pods:

```bash
kubectl get pods
```

Check Deployments and Services:

```bash
kubectl get deployments
kubectl get services
```

View application logs:

```bash
kubectl logs -f <pod-name>
```

Stop the application:

```bash
kubectl delete -k .
```

**Note:** The current manifests contain placeholder image names such as `image: frontend`. Replace them with the actual ECR image URIs and tags before deployment. The manifests directory also documents their use with Skaffold. Make sure the selected image-building and deployment workflow is configured before applying them.

## 7. Application Access

The frontend is exposed using a Kubernetes NodePort Service.

- **Frontend Container Port:** 8080
- **Kubernetes Service Port:** 80
- **NodePort:** 30080
- **AWS Load Balancer:** Application Load Balancer (ALB)

The ALB listens on port 80 and forwards traffic to the EKS worker nodes through NodePort 30080.

Application access is provided through the ALB DNS address after the infrastructure and application are successfully deployed.

## 8. AWS EKS Integration

The project uses AWS services to support Kubernetes deployment:

- **Amazon EKS:** Managed Kubernetes control plane.
- **Amazon ECR:** Container image registry.
- **AWS IAM:** Permissions for the EKS cluster and worker nodes.
- **Amazon VPC:** Network infrastructure for the cluster.
- **Application Load Balancer:** External access to the frontend.
- **Security Groups:** Control network traffic between AWS resources.

The EKS infrastructure and AWS resources are provisioned using Terraform.

## 9. Notes

- Kubernetes Deployments, Pods, Services, and other core resources are cloud-agnostic.
- AWS-specific configuration mainly concerns EKS, ECR, IAM, networking, and the Application Load Balancer.
- The frontend NodePort must remain consistent with the ALB target group configuration.
- Redis currently uses `emptyDir` for temporary storage.
- The Load Generator is optional and is not included in the default Kustomize deployment.
- The application microservices communicate through internal Kubernetes Services.
- Container image references must be updated before deploying to EKS.

## 10. Project Repository

GitHub:

https://github.com/engahmedashraf74/DevOps-Insights
