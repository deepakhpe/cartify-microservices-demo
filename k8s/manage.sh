#!/bin/bash

# Cartify Kubernetes Management Script
# This script provides easy commands to manage your Cartify application in Kubernetes

set -e

NAMESPACE="cartify"
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}🎯 Cartify Kubernetes Manager${NC}"
    echo "============================="
}

print_usage() {
    echo "Usage: $0 [COMMAND]"
    echo
    echo "Commands:"
    echo "  deploy      Deploy the application to Kubernetes"
    echo "  cleanup     Remove all resources from Kubernetes"
    echo "  status      Show application status"
    echo "  logs        Show logs from all services"
    echo "  restart     Restart all deployments"
    echo "  scale       Scale deployments"
    echo "  port-forward Access application locally"
    echo "  seed        Seed database with sample data"
    echo "  shell       Open shell in a pod"
    echo "  help        Show this help message"
    echo
    echo "Examples:"
    echo "  $0 deploy"
    echo "  $0 status"
    echo "  $0 logs backend"
    echo "  $0 scale backend 3"
    echo "  $0 shell backend"
}

check_kubectl() {
    if ! command -v kubectl &> /dev/null; then
        echo -e "${RED}❌ kubectl is not installed${NC}"
        exit 1
    fi
}

check_namespace() {
    if ! kubectl get namespace $NAMESPACE &> /dev/null; then
        echo -e "${YELLOW}⚠️  Namespace $NAMESPACE does not exist${NC}"
        return 1
    fi
}

deploy() {
    echo -e "${GREEN}🚀 Deploying Cartify to Kubernetes...${NC}"
    ./k8s/deploy.sh
}

cleanup() {
    echo -e "${RED}🧹 Cleaning up Cartify resources...${NC}"
    ./k8s/cleanup.sh
}

status() {
    check_namespace || return 1
    
    echo -e "${BLUE}📊 Application Status${NC}"
    echo "===================="
    
    echo -e "\n${GREEN}Deployments:${NC}"
    kubectl get deployments -n $NAMESPACE
    
    echo -e "\n${GREEN}Pods:${NC}"
    kubectl get pods -n $NAMESPACE
    
    echo -e "\n${GREEN}Services:${NC}"
    kubectl get services -n $NAMESPACE
    
    echo -e "\n${GREEN}ConfigMaps & Secrets:${NC}"
    kubectl get configmaps,secrets -n $NAMESPACE
    
    echo -e "\n${GREEN}Persistent Volumes:${NC}"
    kubectl get pvc -n $NAMESPACE
    
    # Show resource usage if metrics available
    echo -e "\n${GREEN}Resource Usage:${NC}"
    kubectl top pods -n $NAMESPACE 2>/dev/null || echo "Metrics not available (install metrics-server)"
}

logs() {
    check_namespace || return 1
    
    local service=${1:-"all"}
    
    case $service in
        "backend"|"api")
            echo -e "${BLUE}📋 Backend Logs${NC}"
            kubectl logs -l app=cartify-backend -n $NAMESPACE --tail=50 -f
            ;;
        "frontend"|"web")
            echo -e "${BLUE}📋 Frontend Logs${NC}"
            kubectl logs -l app=cartify-frontend -n $NAMESPACE --tail=50 -f
            ;;
        "database"|"db")
            echo -e "${BLUE}📋 Database Logs${NC}"
            kubectl logs -l app=cartify-db -n $NAMESPACE --tail=50 -f
            ;;
        "nginx"|"proxy")
            echo -e "${BLUE}📋 Nginx Logs${NC}"
            kubectl logs -l app=cartify-nginx -n $NAMESPACE --tail=50 -f
            ;;
        "all")
            echo -e "${BLUE}📋 All Service Logs${NC}"
            kubectl logs -l app.kubernetes.io/name=cartify -n $NAMESPACE --tail=20 --prefix=true
            ;;
        *)
            echo -e "${RED}❌ Unknown service: $service${NC}"
            echo "Available services: backend, frontend, database, nginx, all"
            ;;
    esac
}

restart() {
    check_namespace || return 1
    
    local service=${1:-"all"}
    
    case $service in
        "backend")
            kubectl rollout restart deployment/cartify-backend -n $NAMESPACE
            ;;
        "frontend")
            kubectl rollout restart deployment/cartify-frontend -n $NAMESPACE
            ;;
        "database")
            kubectl rollout restart deployment/cartify-db -n $NAMESPACE
            ;;
        "nginx")
            kubectl rollout restart deployment/cartify-nginx -n $NAMESPACE
            ;;
        "all")
            kubectl rollout restart deployment/cartify-backend -n $NAMESPACE
            kubectl rollout restart deployment/cartify-frontend -n $NAMESPACE
            kubectl rollout restart deployment/cartify-nginx -n $NAMESPACE
            ;;
        *)
            echo -e "${RED}❌ Unknown service: $service${NC}"
            ;;
    esac
    
    echo -e "${GREEN}✅ Restart initiated for $service${NC}"
}

scale() {
    check_namespace || return 1
    
    local service=$1
    local replicas=${2:-2}
    
    case $service in
        "backend")
            kubectl scale deployment cartify-backend --replicas=$replicas -n $NAMESPACE
            ;;
        "frontend")
            kubectl scale deployment cartify-frontend --replicas=$replicas -n $NAMESPACE
            ;;
        "nginx")
            kubectl scale deployment cartify-nginx --replicas=$replicas -n $NAMESPACE
            ;;
        *)
            echo -e "${RED}❌ Unknown service: $service${NC}"
            echo "Scalable services: backend, frontend, nginx"
            return 1
            ;;
    esac
    
    echo -e "${GREEN}✅ Scaled $service to $replicas replicas${NC}"
}

port_forward() {
    check_namespace || return 1
    
    echo -e "${BLUE}🔌 Port forwarding options:${NC}"
    echo "1. Full application (nginx) - http://localhost:8080"
    echo "2. Backend API only - http://localhost:8000"
    echo "3. Frontend only - http://localhost:3000"
    echo "4. Database - localhost:5432"
    
    read -p "Choose option (1-4): " choice
    
    case $choice in
        1)
            echo -e "${GREEN}Forwarding full application...${NC}"
            kubectl port-forward service/cartify-nginx-service 8080:80 -n $NAMESPACE
            ;;
        2)
            echo -e "${GREEN}Forwarding backend API...${NC}"
            kubectl port-forward service/cartify-backend-service 8000:8000 -n $NAMESPACE
            ;;
        3)
            echo -e "${GREEN}Forwarding frontend...${NC}"
            kubectl port-forward service/cartify-frontend-service 3000:5173 -n $NAMESPACE
            ;;
        4)
            echo -e "${GREEN}Forwarding database...${NC}"
            kubectl port-forward service/cartify-db-service 5432:5432 -n $NAMESPACE
            ;;
        *)
            echo -e "${RED}❌ Invalid choice${NC}"
            ;;
    esac
}

seed_database() {
    check_namespace || return 1
    
    echo -e "${BLUE}🌱 Seeding database with sample data...${NC}"
    
    # Port forward temporarily
    kubectl port-forward service/cartify-nginx-service 8080:80 -n $NAMESPACE &
    PF_PID=$!
    
    sleep 5
    
    # Sample products
    products=(
        '{"name":"Kubernetes Book","description":"Complete guide to Kubernetes","price":49.99,"stock_quantity":20,"category":"Books"}'
        '{"name":"Docker Mug","description":"Keep your coffee hot while containerizing","price":15.99,"stock_quantity":50,"category":"Accessories"}'
        '{"name":"Cloud Native Laptop","description":"Perfect for cloud development","price":1299.99,"stock_quantity":5,"category":"Electronics"}'
        '{"name":"DevOps Sticker Pack","description":"Cool stickers for your laptop","price":9.99,"stock_quantity":100,"category":"Accessories"}'
    )
    
    for product in "${products[@]}"; do
        curl -X POST http://localhost:8080/api/products/ \
            -H "Content-Type: application/json" \
            -d "$product" -s > /dev/null && echo "✅ Added product" || echo "❌ Failed to add product"
    done
    
    # Kill port forward
    kill $PF_PID 2>/dev/null
    
    echo -e "${GREEN}✅ Database seeded with sample products${NC}"
}

shell() {
    check_namespace || return 1
    
    local service=${1:-"backend"}
    
    case $service in
        "backend")
            pod=$(kubectl get pods -l app=cartify-backend -n $NAMESPACE -o jsonpath='{.items[0].metadata.name}')
            kubectl exec -it $pod -n $NAMESPACE -- /bin/bash
            ;;
        "frontend")
            pod=$(kubectl get pods -l app=cartify-frontend -n $NAMESPACE -o jsonpath='{.items[0].metadata.name}')
            kubectl exec -it $pod -n $NAMESPACE -- /bin/sh
            ;;
        "database")
            pod=$(kubectl get pods -l app=cartify-db -n $NAMESPACE -o jsonpath='{.items[0].metadata.name}')
            kubectl exec -it $pod -n $NAMESPACE -- psql -U cartify_user -d cartify_db
            ;;
        *)
            echo -e "${RED}❌ Unknown service: $service${NC}"
            echo "Available services: backend, frontend, database"
            ;;
    esac
}

# Main script logic
check_kubectl

case ${1:-"help"} in
    "deploy")
        deploy
        ;;
    "cleanup")
        cleanup
        ;;
    "status")
        status
        ;;
    "logs")
        logs $2
        ;;
    "restart")
        restart $2
        ;;
    "scale")
        scale $2 $3
        ;;
    "port-forward"|"pf")
        port_forward
        ;;
    "seed")
        seed_database
        ;;
    "shell"|"exec")
        shell $2
        ;;
    "help"|"--help"|"-h")
        print_header
        print_usage
        ;;
    *)
        print_header
        echo -e "${RED}❌ Unknown command: $1${NC}"
        echo
        print_usage
        exit 1
        ;;
esac