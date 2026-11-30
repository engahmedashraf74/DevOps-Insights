# Kubernetes Documentation – Online Boutique

## 1. Overview

This directory documents the Kubernetes architecture and deployment of the Online Boutique microservices application.

The project uses Kubernetes to orchestrate application containers, manage service discovery and communication, maintain the desired number of replicas, and expose the frontend to users.

The target cloud platform is **Amazon Web Services (AWS)**, using **Amazon Elastic Kubernetes Service (EKS)** for the Kubernetes cluster and **Amazon Elastic Container Registry (ECR)** for container images.

## 2. Kubernetes Architecture

The application runs as a group of Kubernetes workloads inside the EKS cluster.

\`\`\`mermaid
flowchart TB
    User([User]) --> ALB["AWS Application Load Balancer :80"]
    ALB --> NodePort["EKS Worker Nodes<br/>NodePort :30080"]

    subgraph EKS["Amazon EKS Cluster"]
        subgraph K8s["Kubernetes Workloads"]
            Frontend["Frontend Deployment<br/>Service :80 → Pod :8080"]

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

            Redis[("Redis Cart<br/>Service :6379")]
            LoadGen["Load Generator<br/>(optional)"]
        end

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

    subgraph Registry["AWS Container Registry"]
        ECR[("Amazon ECR")]
    end

    ECR -. "Images pulled by worker nodes" .-> EKS
\`\`\`

### Request Flow

1. A user sends an HTTP request to the AWS Application Load Balancer.
2. The load balancer forwards the request to the EKS worker nodes through NodePort \`30080\`.
3. The Kubernetes \`frontend-external\` Service forwards the request to a frontend Pod on port \`8080\`.
4. The frontend communicates with the required backend microservices through their internal Kubernetes Services.
5. Each Service routes traffic to the matching Pods using Kubernetes labels and selectors.

> **Note:** The ALB is provisioned by the Terraform infrastructure in this repository. The Kubernetes manifests define the frontend NodePort Service that the ALB target group forwards traffic to.

## 3. Kubernetes Resources

The Kubernetes manifests use the following resources:

- **Deployment:** Creates and manages application Pods and keeps the desired number of replicas running.
- **Pod:** Runs one or more application containers.
- **Service (ClusterIP):** Provides a stable internal endpoint for communication between microservices.
- **Service (NodePort):** Exposes the frontend through a port on the EKS worker nodes.
- **ServiceAccount:** Provides an identity for a Pod inside Kubernetes.
- **Probes:** Readiness and liveness checks help Kubernetes determine whether a container is ready to receive traffic or needs to be restarted.
- **Resources:** CPU and memory requests and limits define the resource requirements and maximum usage for containers.
- **Volumes:** Provide storage to containers. For example, the Redis manifest currently uses \`emptyDir\`, which is temporary Pod-scoped storage.

## 4. Kubernetes Manifests

The manifests are located in:

\`\`\`text
microservices/
└── kubernetes-manifests/
    ├── adservice.yaml
    ├── cartservice.yaml
    ├── checkoutservice.yaml
    ├── currencyservice.yaml
    ├── emailservice.yaml
    ├── frontend.yaml
    ├── loadgenerator.yaml
    ├── paymentservice.yaml
    ├── productcatalogservice.yaml
    ├── recommendationservice.yaml
    ├── shippingservice.yaml
    └── kustomization.yaml
\`\`\`

Each service manifest generally defines its Deployment, internal Service, and ServiceAccount. The \`cartservice.yaml\` manifest also defines the Redis Deployment and Service used by the cart service.

The \`kustomization.yaml\` file lists the manifests that Kustomize applies together. The Load Generator is currently commented out, so it is not included in the default Kustomize deployment.

## 5. Container Images

Kubernetes Pods use container images stored in a container registry.

For the AWS deployment, application images are expected to be published to **Amazon ECR**. The image reference in each Deployment must point to the correct ECR repository and tag.

Example:

\`\`\`yaml
containers:
  - name: server
    image: <aws-account-id>.dkr.ecr.<aws-region>.amazonaws.com/frontend:<image-tag>
\`\`\`

The EKS worker node IAM role must have permission to pull images from ECR. The actual account ID, region, repository names, and image tags must match the values created by the infrastructure and CI/CD configuration.

> **Important:** The manifests in \`microservices/kubernetes-manifests/\` are upstream templates. Their image fields (for example, \`image: frontend\`) are placeholders and are not directly deployable as-is. Use the project's image-building workflow (such as Skaffold, if configured) or replace the image references with the actual ECR image URIs before deployment. Check the manifest directory's README and the project's release configuration before applying these files.

## 6. Deploying to Amazon EKS

Make sure that:

- The EKS cluster and worker nodes have been created.
- Your AWS credentials and \`kubectl\` context point to the intended EKS cluster.
- The application images have been pushed to ECR.
- The worker node IAM role can pull the required ECR images.
- The image references in the manifests resolve to existing images.

Configure the local \`kubectl\` context for the EKS cluster:

\`\`\`bash
aws eks update-kubeconfig --region <aws-region> --name <eks-cluster-name>
\`\`\`

Check the cluster connection:

\`\`\`bash
kubectl get nodes
\`\`\`

After preparing valid image references, apply the manifests from the Kubernetes directory:

\`\`\`bash
cd microservices/kubernetes-manifests
kubectl apply -k .
\`\`\`

Check the deployed resources:

\`\`\`bash
kubectl get deployments
kubectl get pods
kubectl get services
\`\`\`

Watch Pods while they are starting:

\`\`\`bash
kubectl get pods --watch
\`\`\`

View logs for a Pod:

\`\`\`bash
kubectl logs <pod-name>
\`\`\`

Inspect a Pod when troubleshooting:

\`\`\`bash
kubectl describe pod <pod-name>
\`\`\`

## 7. Application Access

The frontend is exposed through the Kubernetes NodePort Service:

- **NodePort:** \`30080\`
- **Service port:** \`80\`
- **Frontend container port:** \`8080\`

In the AWS deployment, the Terraform-managed Application Load Balancer listens on HTTP port \`80\` and forwards traffic to the worker nodes on NodePort \`30080\`.

The application should be accessed through the ALB DNS name after the infrastructure, target group health checks, and Kubernetes frontend Pods are healthy.

## 8. Health Checks and Resource Management

The service manifests define health probes and resource requirements where applicable.

- **Readiness Probe:** Determines when a Pod can receive traffic.
- **Liveness Probe:** Detects an unhealthy container and allows Kubernetes to restart it.
- **CPU and Memory Requests:** Help Kubernetes schedule Pods on available worker nodes.
- **CPU and Memory Limits:** Set the maximum CPU and memory resources a container can use.

Probe types vary by service. For example, the frontend uses HTTP health checks, while the cart service uses gRPC health checks.

## 9. Notes

- Kubernetes resources such as Deployments, Pods, ClusterIP Services, NodePort Services, probes, and resource limits are cloud-agnostic.
- AWS-specific integration mainly concerns EKS cluster access, ECR image references and permissions, and the ALB/network configuration.
- The ALB is managed by Terraform in the infrastructure directory; it is not created by the frontend Kubernetes Service itself.
- The current Redis manifest uses \`emptyDir\`, so its data is temporary and is not preserved when the Pod is replaced.
- The Load Generator is optional and is excluded from the default Kustomize resource list.
- Optional components and cloud-specific integrations should be reviewed before enabling them in the AWS deployment.

## 10. Project Repository

GitHub:

https://github.com/engahmedashraf74/DevOps-Insights
