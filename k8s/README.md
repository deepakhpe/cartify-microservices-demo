# Cartify Kubernetes Deployment

This directory contains Kubernetes manifests and deployment scripts for the Cartify e-commerce microservices application.

## 🎯 **What's Included**

### Kubernetes Resources
- **Database**: PostgreSQL with persistent storage and health checks
- **Backend**: FastAPI with auto-scaling and load balancing  
- **Frontend**: React app with Vite dev server
- **Ingress**: Nginx reverse proxy with rate limiting and security headers
- **Configuration**: ConfigMaps and Secrets for environment management

### Management Scripts
- `deploy.sh` - Automated deployment script
- `cleanup.sh` - Clean removal of all resources
- `manage.sh` - Comprehensive management utility

## 🚀 **Quick Start**

### Prerequisites
```bash
# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

#if you get SSL error
curl -LO -k "https://dl.k8s.io/release/$(curl -L -s -k https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl

chmod +x kubectl
sudo mv kubectl /usr/local/bin/

# Install minikube (for local development)
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Start minikube
minikube start
```

### Deploy the Application
```bash
# Make scripts executable
chmod +x k8s/*.sh

# Deploy everything
./k8s/deploy.sh

# Or use the management script
./k8s/manage.sh deploy
```

### Access the Application
```bash
# Get the application URL (minikube)
minikube service cartify-nginx-service -n cartify

# Or use port forwarding
./k8s/manage.sh port-forward
# Then open: http://localhost:8080
```

## 📋 **Management Commands**

### Using the Management Script
```bash
# Show application status
./k8s/manage.sh status

# View logs
./k8s/manage.sh logs backend    # Backend logs
./k8s/manage.sh logs frontend   # Frontend logs  
./k8s/manage.sh logs all       # All service logs

# Scale services
./k8s/manage.sh scale backend 3   # Scale backend to 3 replicas
./k8s/manage.sh scale frontend 2  # Scale frontend to 2 replicas

# Restart services
./k8s/manage.sh restart backend   # Restart backend
./k8s/manage.sh restart all      # Restart all services

# Access services
./k8s/manage.sh port-forward     # Interactive port forwarding
./k8s/manage.sh shell backend    # Shell into backend pod
./k8s/manage.sh shell database   # PostgreSQL shell

# Seed database
./k8s/manage.sh seed             # Add sample products
```

### Direct kubectl Commands
```bash
# View all resources
kubectl get all -n cartify

# Check pod status
kubectl get pods -n cartify

# View logs
kubectl logs -l app=cartify-backend -n cartify -f

# Execute commands in pods
kubectl exec -it <pod-name> -n cartify -- /bin/bash

# Port forward services
kubectl port-forward service/cartify-nginx-service 8080:80 -n cartify
```

## 🏗️ **Architecture**

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   LoadBalancer  │    │  Nginx Ingress  │    │   Kubernetes    │
│                 │────│                 │────│    Cluster      │
│  (External IP)  │    │ (Rate Limiting) │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                              │
                              │
                ┌─────────────┴─────────────┐
                │                           │
         ┌─────────────┐              ┌─────────────┐
         │  Frontend   │              │   Backend   │
         │             │              │             │
         │ React/Vite  │              │  FastAPI    │
         │ (Port 5173) │              │ (Port 8000) │
         └─────────────┘              └─────┬───────┘
                                            │
                                     ┌─────────────┐
                                     │  Database   │
                                     │             │
                                     │ PostgreSQL  │
                                     │ (Port 5432) │
                                     └─────────────┘
```

## 🔧 **Configuration**

### Environment Variables
- Configured via ConfigMaps and Secrets
- Database credentials stored securely
- Environment-specific settings easily manageable

### Persistent Storage
- Database data persists across pod restarts
- 5GB storage allocated for PostgreSQL
- Uses default StorageClass (adjust for production)

### Security Features
- Non-root containers
- Security contexts applied
- RBAC ready (add service accounts as needed)
- Network policies ready (add for production)

### Auto-scaling
- Horizontal Pod Autoscaler configured for backend
- Scales based on CPU and memory usage
- Min: 2 replicas, Max: 10 replicas

## 📊 **Monitoring & Health Checks**

### Health Checks
- **Liveness Probes**: Restart unhealthy pods
- **Readiness Probes**: Route traffic only to ready pods
- **Database**: `pg_isready` checks

### Resource Limits
```yaml
Backend:
  requests: 256Mi memory, 100m CPU
  limits: 512Mi memory, 500m CPU

Frontend:  
  requests: 128Mi memory, 50m CPU
  limits: 256Mi memory, 200m CPU

Database:
  requests: 256Mi memory, 100m CPU  
  limits: 512Mi memory, 500m CPU
```

### Logging
- Centralized logging via kubectl
- Application logs available per service
- Nginx access logs for request tracking

## 🚢 **Production Considerations**

### Before Production Deployment
1. **Security**
   ```bash
   # Add network policies
   # Configure RBAC
   # Use private container registry
   # Enable Pod Security Standards
   ```

2. **Monitoring**
   ```bash
   # Install Prometheus & Grafana
   # Set up alerting rules
   # Configure log aggregation (ELK/EFK)
   ```

3. **Ingress**
   ```bash
   # Use cloud load balancer
   # Configure SSL/TLS certificates
   # Set up domain and DNS
   ```

4. **Storage**
   ```bash
   # Use production-grade storage class
   # Configure backup strategy
   # Set up monitoring for disk usage
   ```

5. **Scaling**
   ```bash
   # Adjust HPA settings
   # Configure cluster autoscaling
   # Set up multi-zone deployment
   ```

## 🐛 **Troubleshooting**

### Common Issues

**Pods not starting:**
```bash
kubectl describe pod <pod-name> -n cartify
kubectl logs <pod-name> -n cartify
```

**Database connection issues:**
```bash
# Check database pod
kubectl logs -l app=cartify-db -n cartify

# Test connection
kubectl exec -it <backend-pod> -n cartify -- nc -zv cartify-db-service 5432
```

**Image pull errors (minikube):**
```bash
# Set Docker environment
eval $(minikube docker-env)

# Rebuild images
docker build -t cartify-backend:latest ./backend/
docker build -t cartify-frontend:latest --target frontend-dev ./frontend/
```

**Service not accessible:**
```bash
# Check service endpoints
kubectl get endpoints -n cartify

# Test internal connectivity
kubectl run test-pod --image=busybox -n cartify -- sleep 3600
kubectl exec test-pod -n cartify -- nslookup cartify-backend-service
```

## 🔄 **Migration from Docker Compose**

### Key Differences
- **Service Discovery**: DNS-based instead of container names
- **Networking**: Kubernetes Services instead of Docker networks
- **Storage**: PersistentVolumes instead of Docker volumes
- **Configuration**: ConfigMaps/Secrets instead of environment files
- **Scaling**: HPA instead of manual scaling

### Migration Benefits
- **High Availability**: Multiple replicas and auto-restart
- **Auto-scaling**: Scale based on metrics
- **Rolling Updates**: Zero-downtime deployments
- **Resource Management**: CPU/memory limits and requests
- **Service Mesh Ready**: Easy integration with Istio/Linkerd

## 📚 **Useful Commands**

```bash
# Quick status check
watch kubectl get pods -n cartify

# Resource usage
kubectl top pods -n cartify

# Events (helpful for debugging)
kubectl get events -n cartify --sort-by=.metadata.creationTimestamp

# Cleanup everything
./k8s/cleanup.sh
```

## 🎯 **Next Steps**

1. **Try the deployment**: `./k8s/deploy.sh`
2. **Access the application**: Use port-forward or minikube service
3. **Explore management**: Use `./k8s/manage.sh` commands
4. **Scale services**: Test auto-scaling under load
5. **Monitor**: Set up observability stack

---

**🎉 Congratulations! Your Cartify application is now cloud-native and Kubernetes-ready!**