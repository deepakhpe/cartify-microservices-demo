#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

NAMESPACE="cartify"

echo -e "${RED}🧹 Cartify Kubernetes Cleanup Script${NC}"
echo "===================================="

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Check if namespace exists
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    print_warning "Namespace $NAMESPACE does not exist. Nothing to clean up."
    exit 0
fi

# Show current resources
print_info "Current resources in namespace $NAMESPACE:"
kubectl get all -n $NAMESPACE

echo
read -p "Are you sure you want to delete all resources in namespace $NAMESPACE? (y/N): " -n 1 -r
echo

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_info "Cleanup cancelled."
    exit 0
fi

print_info "Cleaning up Kubernetes resources..."

# Delete resources in reverse order
kubectl delete -f k8s/05-nginx-ingress.yaml --ignore-not-found=true
print_status "Nginx ingress resources deleted"

kubectl delete -f k8s/04-frontend.yaml --ignore-not-found=true
print_status "Frontend resources deleted"

kubectl delete -f k8s/03-backend.yaml --ignore-not-found=true
print_status "Backend resources deleted"

kubectl delete -f k8s/02-database.yaml --ignore-not-found=true
print_status "Database resources deleted"

kubectl delete -f k8s/01-namespace-config.yaml --ignore-not-found=true
print_status "Namespace and configuration deleted"

# Wait for namespace to be fully deleted
print_info "Waiting for namespace to be fully deleted..."
kubectl wait --for=delete namespace/$NAMESPACE --timeout=60s || true

print_status "Cleanup completed successfully! 🎉"
print_info "All Cartify resources have been removed from Kubernetes."