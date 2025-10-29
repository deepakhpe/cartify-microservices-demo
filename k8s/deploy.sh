#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
NAMESPACE="cartify"
CONTEXT="minikube"  # Change to your cluster context

echo -e "${BLUE}🚀 Cartify Kubernetes Deployment Script${NC}"
echo "=================================="

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    print_error "kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if we're using the right context
CURRENT_CONTEXT=$(kubectl config current-context)
if [[ "$CURRENT_CONTEXT" != "$CONTEXT" ]]; then
    print_warning "Current context is $CURRENT_CONTEXT, expected $CONTEXT"
    read -p "Continue anyway? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

print_info "Using Kubernetes context: $CURRENT_CONTEXT"

# Function to wait for deployment
wait_for_deployment() {
    local deployment=$1
    local namespace=$2
    
    print_info "Waiting for deployment $deployment to be ready..."
    
    # First check if deployment exists
    if ! kubectl get deployment $deployment -n $namespace &>/dev/null; then
        print_error "Deployment $deployment does not exist in namespace $namespace"
        return 1
    fi
    
    # Wait with timeout and better error handling
    if kubectl wait --for=condition=available --timeout=300s deployment/$deployment -n $namespace; then
        print_status "Deployment $deployment is ready"
    else
        print_error "Deployment $deployment failed to become ready within 5 minutes"
        print_info "Checking pod status for debugging..."
        kubectl get pods -l app=$deployment -n $namespace
        print_info "Recent events for debugging..."
        kubectl get events -n $namespace --sort-by='.lastTimestamp' | tail -10
        print_info "Pod logs for debugging..."
        kubectl logs -l app=$deployment -n $namespace --tail=20 || true
        return 1
    fi
}

# Build Docker images if using minikube
if [[ "$CURRENT_CONTEXT" == "minikube" ]]; then
    print_info "Building Docker images for minikube..."
    
    # Set Docker environment to use minikube
    eval $(minikube docker-env)
    
    # Build backend image
    print_info "Building backend image..."
    docker build -t cartify-backend:latest ./backend/
    
    # Build frontend image  
    print_info "Building frontend image..."
    docker build -t cartify-frontend:latest --target frontend-dev ./frontend/
    
    print_status "Docker images built successfully"
fi

# Deploy Kubernetes resources
print_info "Deploying Kubernetes resources..."

# Apply manifests in order
kubectl apply -f k8s/01-namespace-config.yaml
print_status "Namespace and configuration applied"

kubectl apply -f k8s/02-database.yaml
print_status "Database resources applied"

# Wait for database to be ready before deploying backend
wait_for_deployment "cartify-db" "$NAMESPACE"

kubectl apply -f k8s/03-backend.yaml
print_status "Backend resources applied"

# Wait for backend to be ready before deploying frontend
wait_for_deployment "cartify-backend" "$NAMESPACE"

kubectl apply -f k8s/04-frontend.yaml
print_status "Frontend resources applied"

# Wait for frontend to be ready before deploying nginx
wait_for_deployment "cartify-frontend" "$NAMESPACE"

kubectl apply -f k8s/05-nginx-ingress.yaml
print_status "Nginx ingress resources applied"

# Wait for nginx to be ready
wait_for_deployment "cartify-nginx" "$NAMESPACE"

print_status "All resources deployed successfully!"

# Get service information
print_info "Getting service information..."
kubectl get services -n $NAMESPACE

# Get pod status
print_info "Pod status:"
kubectl get pods -n $NAMESPACE

# Get ingress URL for minikube
if [[ "$CURRENT_CONTEXT" == "minikube" ]]; then
    print_info "Getting minikube service URL..."
    MINIKUBE_IP=$(minikube ip)
    NGINX_NODEPORT=$(kubectl get service cartify-nginx-service -n $NAMESPACE -o jsonpath='{.spec.ports[0].nodePort}')
    
    if [[ -n "$NGINX_NODEPORT" ]]; then
        print_status "Application URL: http://$MINIKUBE_IP:$NGINX_NODEPORT"
    else
        print_info "Getting LoadBalancer URL..."
        kubectl get service cartify-nginx-service -n $NAMESPACE
        print_info "Run 'minikube service cartify-nginx-service -n $NAMESPACE' to access the application"
    fi
fi

# Seed database with sample data
print_info "Seeding database with sample products..."
sleep 10  # Wait a bit more for services to stabilize

# Port forward to access the API temporarily
kubectl port-forward service/cartify-nginx-service 8080:80 -n $NAMESPACE &
PORT_FORWARD_PID=$!
sleep 5

# Seed data
curl -X POST http://localhost:8080/api/products/ \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Kubernetes Laptop",
    "description": "High-performance laptop perfect for Kubernetes development",
    "price": 1499.99,
    "stock_quantity": 10,
    "category": "Electronics"
  }' || print_warning "Could not seed database - you can do this manually later"

# Kill port forward
kill $PORT_FORWARD_PID 2>/dev/null || true

print_status "Deployment completed successfully! 🎉"
print_info "Use 'kubectl get all -n $NAMESPACE' to see all resources"
print_info "Use './k8s/scripts/cleanup.sh' to remove all resources"