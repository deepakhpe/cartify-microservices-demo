# Cartify - E-commerce Microservices Application

A modern, cloud-native e-commerce platform built with FastAPI/Node.js, React, and PostgreSQL. Available in both **Docker Compose** and **Kubernetes** deployments.

## ⚠️ **SECURITY NOTICE**

**🔒 This repository contains placeholder values for sensitive configuration. Before deployment:**

1. **Read [SECURITY.md](./SECURITY.md)** for complete security setup
2. **Replace all `<PLACEHOLDER>` values** with your actual secure credentials
3. **Never commit real secrets** to version control

## 🚀 **Quick Start**

### Option 1: Docker Compose (Recommended for Development)
```bash
# Direct services
docker compose up -d

# With nginx reverse proxy
docker compose -f compose-with-nginx.yaml up -d

# Access: http://localhost (nginx) or http://localhost:3000 (direct)
```

### Option 2: Kubernetes (Production-Ready)
```bash
# Deploy to Kubernetes
./k8s/deploy.sh

# Manage with utility script
./k8s/manage.sh status
./k8s/manage.sh logs backend
./k8s/manage.sh scale backend 3
```

## 🏗️ **Architecture**

### Services
- **Frontend**: React 19 + Vite (Port 3000/5173)
- **Backend**: FastAPI + SQLAlchemy (Port 8000)  
- **Database**: PostgreSQL 15 (Port 5432)
- **Proxy**: Nginx reverse proxy (Port 80)

### Features
- ✅ **CRUD Operations**: Complete product management
- ✅ **Database Migrations**: Alembic integration  
- ✅ **API Documentation**: Auto-generated OpenAPI/Swagger
- ✅ **Health Checks**: Monitoring and observability
- ✅ **CORS Support**: Cross-origin request handling
- ✅ **Auto-scaling**: Kubernetes HPA ready
- ✅ **Security**: Non-root containers, security headers

## 📁 **Project Structure**

```
cartify-app/
├── backend/                 # FastAPI application
│   ├── app/                # Application code
│   ├── alembic/            # Database migrations
│   ├── Dockerfile          # Backend container
│   └── start.sh            # Startup script
├── frontend/               # React application  
│   ├── src/                # React components
│   ├── Dockerfile          # Frontend container
│   └── package.json        # Dependencies
├── nginx/                  # Reverse proxy configs
├── k8s/                    # Kubernetes manifests
│   ├── *.yaml              # Resource definitions
│   ├── deploy.sh           # Deployment script
│   ├── manage.sh           # Management utility
│   └── README.md           # K8s documentation
├── docs/                   # Documentation
├── compose.yaml            # Docker Compose (direct)
└── compose-with-nginx.yaml # Docker Compose (with proxy)
```

## 🔧 **Development Setup**

### Prerequisites
```bash
# Docker & Docker Compose
sudo apt install docker.io docker-compose-plugin

# For Kubernetes (optional)
# kubectl, minikube - see k8s/README.md
```

### Environment Setup
```bash
git clone https://github.com/deepakhpe/cartify-app.git
cd cartify-app

# Start development environment
docker compose up -d

# Seed database with sample data
./seed-database.sh
```

### API Access
- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:8000
- **API Docs**: http://localhost:8000/docs
- **With Nginx**: http://localhost (all services)

## 📊 **API Endpoints**

### Products API
```bash
# Get all products
GET /products/

# Get specific product  
GET /products/{id}

# Create product
POST /products/
{
  "name": "Product Name",
  "description": "Description", 
  "price": 99.99,
  "stock_quantity": 10,
  "category": "Electronics"
}

# Update product
PUT /products/{id}

# Delete product
DELETE /products/{id}

# Health check
GET /health
```

## 🐳 **Docker Deployment Options**

### 1. Direct Services (Development)
```bash
docker compose up -d
# Frontend: http://localhost:3000
# Backend: http://localhost:8000
```

### 2. With Nginx Proxy (Production-like)
```bash
docker compose -f compose-with-nginx.yaml up -d  
# All services: http://localhost
```

### Management
```bash
# View logs
docker compose logs backend frontend

# Scale services
docker compose up -d --scale backend=3

# Clean up
docker compose down --volumes
```

## ☸️ **Kubernetes Deployment**

### Quick Deploy
```bash
# Prerequisites: kubectl, minikube
minikube start

# Deploy application
./k8s/deploy.sh

# Access application
minikube service cartify-nginx-service -n cartify
```

### Management
```bash
# Application status
./k8s/manage.sh status

# View logs  
./k8s/manage.sh logs backend

# Scale services
./k8s/manage.sh scale backend 5

# Port forwarding
./k8s/manage.sh port-forward

# Clean up
./k8s/cleanup.sh
```

## 🔍 **Monitoring & Observability**

### Health Checks
- **Backend**: `GET /health`
- **Database**: `pg_isready` checks
- **Frontend**: HTTP 200 response

### Logging
```bash
# Docker Compose
docker compose logs -f backend

# Kubernetes  
kubectl logs -l app=cartify-backend -n cartify -f
```

### Metrics (Kubernetes)
```bash
# Resource usage
kubectl top pods -n cartify

# Auto-scaling status
kubectl get hpa -n cartify
```

## 🔄 **Database Management**

### Migrations
```bash
# Docker
docker compose exec backend alembic upgrade head

# Kubernetes
kubectl exec -n cartify deployment/cartify-backend -- alembic upgrade head
```

### Seed Data
```bash
# Add sample products
./seed-database.sh

# Kubernetes
./k8s/manage.sh seed
```

### Direct Access
```bash
# Docker
docker compose exec db psql -U cartify_user -d cartify_db

# Kubernetes  
./k8s/manage.sh shell database
```

## 🚢 **Production Deployment**

### Docker Swarm
```bash
# Initialize swarm
docker swarm init

# Deploy stack
docker stack deploy -c compose-with-nginx.yaml cartify
```

### Cloud Kubernetes (AWS/GCP/Azure)
1. **Update image registry** in k8s manifests
2. **Configure ingress** for LoadBalancer  
3. **Add TLS certificates**
4. **Set up monitoring** (Prometheus/Grafana)
5. **Configure autoscaling**

See `k8s/README.md` for detailed production setup.

## 🎯 **Key Features Implemented**

### Backend (FastAPI)
- ✅ RESTful API with CRUD operations
- ✅ SQLAlchemy ORM with Alembic migrations
- ✅ Pydantic models for validation
- ✅ CORS middleware for frontend integration
- ✅ Health check endpoints
- ✅ Docker containerization

### Frontend (React)  
- ✅ Modern React 19 with hooks
- ✅ Vite build tool for fast development
- ✅ Axios for API communication
- ✅ Responsive UI components
- ✅ Real-time product management
- ✅ Docker containerization

### Infrastructure
- ✅ PostgreSQL with persistent storage
- ✅ Nginx reverse proxy with rate limiting
- ✅ Docker Compose orchestration
- ✅ Kubernetes deployment with auto-scaling
- ✅ Health checks and monitoring
- ✅ Security best practices

## 🐛 **Troubleshooting**

### Common Issues

**Port conflicts:**
```bash
# Check port usage
sudo lsof -i :3000 -i :8000 -i :5432

# Use different ports
docker compose up -d --scale frontend=1 --scale backend=1
```

**Database connection:**
```bash
# Check database logs
docker compose logs db

# Verify connection
docker compose exec backend nc -zv db 5432
```

**Build issues:**
```bash
# Clean rebuild
docker compose down --volumes
docker compose build --no-cache
docker compose up -d
```

## 📚 **Documentation**

- [`k8s/README.md`](k8s/README.md) - Kubernetes deployment guide
- [`docs/REVERSE_PROXY_GUIDE.md`](docs/REVERSE_PROXY_GUIDE.md) - Nginx proxy setup
- [`docs/IMPLEMENTATION_ROADMAP.md`](docs/IMPLEMENTATION_ROADMAP.md) - Development roadmap

## 🤝 **Contributing**

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)  
5. Open Pull Request

## 📄 **License**

This project is licensed under the MIT License.

## 🔗 **References**

- [FastAPI Documentation](https://fastapi.tiangolo.com/learn/)
- [React Documentation](https://react.dev/)
- [Docker Compose Examples](https://github.com/docker/awesome-compose/tree/master/fastapi)
- [Kubernetes Documentation](https://kubernetes.io/docs/)