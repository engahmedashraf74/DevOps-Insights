# Deploy Online Boutique with Kustomize

This directory contains Kubernetes manifests and optional Kustomize components for the Online Boutique microservices application. The default configuration deploys the application and its in-cluster Redis dependency to an existing Kubernetes cluster, including Amazon EKS.

## Prerequisites

- An existing Kubernetes cluster and a working `kubectl` context
- `kubectl` with Kustomize support
- Container images built and pushed to a registry accessible by the cluster, such as Amazon ECR

## Render and deploy

From this directory:

```bash
kubectl kustomize .
kubectl apply -k .
kubectl get pods
kubectl get services
```

Before deploying, verify that the image references in `base/` point to the correct registry and tags for your environment.

## Optional components

The following generic Kubernetes components remain available:

- `network-policies`: apply fine-grained NetworkPolicies
- `non-public-frontend`: keep the frontend internal
- `service-mesh-istio`: configure Istio resources
- `single-shared-session`: use a single shared frontend session
- `without-loadgenerator`: omit the load generator
- `container-images-registry`, `container-images-tag`, and `container-images-tag-suffix`: customize image references

Enable a component by adding its path under `components` in `kustomization.yaml`. Review each component's README before enabling it.

## Application access

Use the service exposure configured for your cluster. On EKS, the project may use its AWS load balancer or the existing public entry point configured by the infrastructure deployment. Check the service type and endpoints with:

```bash
kubectl get svc frontend-external
kubectl get endpoints frontend-external
```

## Cleanup

```bash
kubectl delete -k .
```
