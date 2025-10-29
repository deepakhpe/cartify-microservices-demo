#!/bin/bash

# CartifyHub Development Setup Script
# This script sets up the complete development environment

set -e  # Exit on any error

echo "🚀 Setting up CartifyHub Development Environment..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is installed and running
check_docker() {
    print_status "Checking Docker installation..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    if ! docker info &> /dev/null; then
        print_error "Docker daemon is not running. Please start Docker."
        exit 1
    fi
    
    print_success "Docker is installed and running"
}

# Check if Docker Compose is available
check_docker_compose() {
    print_status "Checking Docker Compose..."
    
    if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
        print_error "Docker Compose is not available. Please install Docker Compose."
        exit 1
    fi
    
    print_success "Docker Compose is available"
}

# Create project structure
create_project_structure() {
    print_status "Creating project structure..."
    
    # Backend services
    mkdir -p backend/{users-service,catalog-service,inventory-service,cart-service,order-service,payment-service,notification-service,analytics-service,shared}
    
    # Frontend applications
    mkdir -p frontend/{customer-portal,admin-dashboard,vendor-portal,shared}
    
    # Infrastructure
    mkdir -p infrastructure/{docker,nginx,monitoring,scripts}
    mkdir -p infrastructure/monitoring/{prometheus,grafana/dashboards}
    
    # Documentation and tests
    mkdir -p {docs,tests/{unit,integration,e2e}}
    
    print_success "Project structure created"
}

# Create environment files
create_env_files() {
    print_status "Creating environment configuration files..."
    
    # Main .env file
    cat > .env << EOF
# Environment Configuration
ENVIRONMENT=development

# Database Configuration
POSTGRES_USER=postgres
POSTGRES_PASSWORD=<YOUR_POSTGRES_PASSWORD>
POSTGRES_DB=cartify_db

# Redis Configuration
REDIS_PASSWORD=<YOUR_REDIS_PASSWORD>

# JWT Configuration
JWT_SECRET_KEY=<GENERATE_SECURE_RANDOM_KEY>
JWT_ALGORITHM=HS256
JWT_ACCESS_TOKEN_EXPIRE_MINUTES=30

# API Gateway
API_GATEWAY_PORT=80

# Service Ports
USERS_SERVICE_PORT=8001
CATALOG_SERVICE_PORT=8002
INVENTORY_SERVICE_PORT=8003
CART_SERVICE_PORT=8004
ORDER_SERVICE_PORT=8005
PAYMENT_SERVICE_PORT=8006
NOTIFICATION_SERVICE_PORT=8007
ANALYTICS_SERVICE_PORT=8008

# Frontend Ports
CUSTOMER_PORTAL_PORT=3000
ADMIN_DASHBOARD_PORT=3001
VENDOR_PORTAL_PORT=3002

# External Services
STRIPE_PUBLISHABLE_KEY=<YOUR_STRIPE_PUBLISHABLE_KEY>
STRIPE_SECRET_KEY=<YOUR_STRIPE_SECRET_KEY>
SENDGRID_API_KEY=<YOUR_SENDGRID_API_KEY>

# Monitoring
PROMETHEUS_PORT=9090
GRAFANA_PORT=3003
EOF

    # Backend .env
    cat > backend/.env << EOF
DATABASE_URL=postgresql://postgres:<YOUR_DATABASE_PASSWORD>@localhost:5432/cartify_db
REDIS_URL=redis://:<YOUR_REDIS_PASSWORD>@localhost:6379
JWT_SECRET_KEY=<GENERATE_SECURE_RANDOM_KEY>
CORS_ORIGINS=http://localhost:3000,http://localhost:3001,http://localhost:3002
EOF

    print_success "Environment files created"
    print_warning "Remember to update the secret keys and API keys in .env files!"
}

# Create Nginx configuration
create_nginx_config() {
    print_status "Creating Nginx API Gateway configuration..."
    
    mkdir -p infrastructure/nginx
    
    cat > infrastructure/nginx/nginx.conf << 'EOF'
events {
    worker_connections 1024;
}

http {
    upstream users_service {
        server users-service:8001;
    }
    
    upstream catalog_service {
        server catalog-service:8002;
    }
    
    upstream cart_service {
        server cart-service:8004;
    }
    
    upstream order_service {
        server order-service:8005;
    }

    server {
        listen 80;
        server_name localhost;

        # CORS headers
        add_header 'Access-Control-Allow-Origin' '*' always;
        add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
        add_header 'Access-Control-Allow-Headers' 'DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range,Authorization' always;

        # Handle preflight requests
        if ($request_method = 'OPTIONS') {
            add_header 'Access-Control-Allow-Origin' '*';
            add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS';
            add_header 'Access-Control-Allow-Headers' 'DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range,Authorization';
            add_header 'Access-Control-Max-Age' 1728000;
            add_header 'Content-Type' 'text/plain; charset=utf-8';
            add_header 'Content-Length' 0;
            return 204;
        }

        # API routes
        location /api/v1/users/ {
            proxy_pass http://users_service/api/v1/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /api/v1/products/ {
            proxy_pass http://catalog_service/api/v1/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /api/v1/cart/ {
            proxy_pass http://cart_service/api/v1/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        location /api/v1/orders/ {
            proxy_pass http://order_service/api/v1/;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
        }

        # Health check endpoint
        location /health {
            access_log off;
            return 200 "healthy\n";
            add_header Content-Type text/plain;
        }
    }
}
EOF

    print_success "Nginx configuration created"
}

# Create database initialization script
create_db_script() {
    print_status "Creating database initialization script..."
    
    cat > infrastructure/scripts/create-multiple-databases.sh << 'EOF'
#!/bin/bash

set -e
set -u

function create_user_and_database() {
    local database=$1
    echo "Creating user and database '$database'"
    psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
        CREATE DATABASE $database;
EOSQL
}

if [ -n "$POSTGRES_MULTIPLE_DATABASES" ]; then
    echo "Multiple database creation requested: $POSTGRES_MULTIPLE_DATABASES"
    for db in $(echo $POSTGRES_MULTIPLE_DATABASES | tr ',' ' '); do
        create_user_and_database $db
    done
    echo "Multiple databases created"
fi
EOF

    chmod +x infrastructure/scripts/create-multiple-databases.sh
    print_success "Database initialization script created"
}

# Create monitoring configuration
create_monitoring_config() {
    print_status "Creating monitoring configuration..."
    
    # Prometheus configuration
    cat > infrastructure/monitoring/prometheus.yml << 'EOF'
global:
  scrape_interval: 15s
  evaluation_interval: 15s

rule_files:
  # - "first_rules.yml"
  # - "second_rules.yml"

scrape_configs:
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'users-service'
    static_configs:
      - targets: ['users-service:8001']
    metrics_path: '/metrics'

  - job_name: 'catalog-service'
    static_configs:
      - targets: ['catalog-service:8002']
    metrics_path: '/metrics'

  - job_name: 'cart-service'
    static_configs:
      - targets: ['cart-service:8004']
    metrics_path: '/metrics'

  - job_name: 'order-service'
    static_configs:
      - targets: ['order-service:8005']
    metrics_path: '/metrics'
EOF

    print_success "Monitoring configuration created"
}

# Create development scripts
create_dev_scripts() {
    print_status "Creating development helper scripts..."
    
    # Start development environment
    cat > scripts/dev-start.sh << 'EOF'
#!/bin/bash
echo "🚀 Starting CartifyHub development environment..."
docker-compose up -d postgres redis elasticsearch rabbitmq
echo "⏳ Waiting for services to be ready..."
sleep 10
echo "✅ Infrastructure services are ready!"
echo "📊 Access points:"
echo "  - PostgreSQL: localhost:5432"
echo "  - Redis: localhost:6379"
echo "  - Elasticsearch: http://localhost:9200"
echo "  - RabbitMQ Management: http://localhost:15672 (guest/guest)"
EOF

    # Stop development environment
    cat > scripts/dev-stop.sh << 'EOF'
#!/bin/bash
echo "🛑 Stopping CartifyHub development environment..."
docker-compose down
echo "✅ All services stopped!"
EOF

    # Reset development environment
    cat > scripts/dev-reset.sh << 'EOF'
#!/bin/bash
echo "🔄 Resetting CartifyHub development environment..."
docker-compose down -v
docker-compose up -d postgres redis elasticsearch rabbitmq
echo "⏳ Waiting for services to be ready..."
sleep 15
echo "✅ Development environment reset complete!"
EOF

    # Make scripts executable
    chmod +x scripts/*.sh
    
    print_success "Development scripts created"
}

# Create README with setup instructions
create_readme() {
    print_status "Creating comprehensive README..."
    
    cat > README.md << 'EOF'
# CartifyHub - Microservices E-commerce Platform

A modern, scalable e-commerce platform built with React.js frontend and FastAPI microservices backend.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│  Customer Portal │    │ Admin Dashboard │    │  Vendor Portal  │
│    (React.js)    │    │    (React.js)   │    │   (React.js)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │   API Gateway   │
                    │     (Nginx)     │
                    └─────────────────┘
                                 │
         ┌───────────────────────┼───────────────────────┐
         │                       │                       │
┌─────────────┐    ┌─────────────┐    ┌─────────────┐    ┌──────────────┐
│ Users Service│    │Catalog Service│   │ Cart Service │    │ Order Service │
│   (FastAPI)  │    │   (FastAPI)   │   │  (FastAPI)   │    │   (FastAPI)   │
└─────────────┘    └─────────────┘    └─────────────┘    └──────────────┘
         │                       │                       │                │
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐       │
│   PostgreSQL    │    │   PostgreSQL    │    │      Redis      │       │
│   (Users DB)    │    │  (Catalog DB)   │    │   (Sessions)    │       │
└─────────────────┘    └─────────────────┘    └─────────────────┘       │
                                                                         │
                                                            ┌─────────────────┐
                                                            │   PostgreSQL    │
                                                            │   (Orders DB)   │
                                                            └─────────────────┘
```

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Node.js 18+ (for frontend development)
- Python 3.11+ (for backend development)

### 1. Clone and Setup
```bash
git clone <repository-url>
cd cartify-hub
./setup-dev.sh  # Run the setup script
```

### 2. Start Infrastructure Services
```bash
./scripts/dev-start.sh
```

### 3. Start Backend Services
```bash
# Terminal 1 - Catalog Service (current enhanced service)
cd backend
pip install -r requirements.txt
uvicorn main:app --reload --port 8002

# Terminal 2 - Users Service (to be implemented)
cd backend/users-service
uvicorn main:app --reload --port 8001
```

### 4. Start Frontend Applications
```bash
# Terminal 3 - Customer Portal
cd frontend/customer-portal
npm install
npm run dev  # Available at http://localhost:3000

# Terminal 4 - Admin Dashboard
cd frontend/admin-dashboard
npm install
npm run dev  # Available at http://localhost:3001
```

## 📊 Access Points

| Service | URL | Description |
|---------|-----|-------------|
| Customer Portal | http://localhost:3000 | Main shopping interface |
| Admin Dashboard | http://localhost:3001 | Management interface |
| API Gateway | http://localhost:80 | Unified API endpoint |
| Catalog API | http://localhost:8002/api/v1/docs | Product management API |
| PostgreSQL | localhost:5432 | Database (postgres/<YOUR_POSTGRES_PASSWORD>) |
| Redis | localhost:6379 | Cache & sessions |
| Elasticsearch | http://localhost:9200 | Search engine |
| RabbitMQ | http://localhost:15672 | Message queue (guest/guest) |
| Prometheus | http://localhost:9090 | Metrics |
| Grafana | http://localhost:3003 | Dashboards (admin/admin) |

## 🔧 Development

### Adding a New Microservice
1. Create service directory in `backend/`
2. Copy base FastAPI template
3. Add to `docker-compose.yml`
4. Update API Gateway routes
5. Add monitoring endpoints

### Database Migrations
```bash
# Inside each service directory
alembic init alembic
alembic revision --autogenerate -m "Initial migration"
alembic upgrade head
```

### Testing
```bash
# Unit tests
pytest backend/tests/

# Integration tests
pytest tests/integration/

# E2E tests
pytest tests/e2e/
```

## 📁 Project Structure

```
cartify-hub/
├── backend/
│   ├── main.py                 # Enhanced catalog service
│   ├── requirements.txt        # Python dependencies
│   ├── users-service/         # User management
│   ├── cart-service/          # Shopping cart
│   ├── order-service/         # Order processing
│   └── shared/                # Shared utilities
├── frontend/
│   ├── customer-portal/       # React customer app
│   ├── admin-dashboard/       # React admin app
│   └── shared/               # Shared components
├── infrastructure/
│   ├── nginx/                # API Gateway config
│   ├── monitoring/           # Prometheus & Grafana
│   └── scripts/              # Setup scripts
├── docker-compose.yml        # Development environment
└── scripts/                  # Helper scripts
```

## 🔒 Security Features

- JWT-based authentication
- Role-based access control
- CORS configuration
- Input validation with Pydantic
- SQL injection prevention
- Rate limiting (API Gateway)

## 📈 Monitoring & Observability

- Health check endpoints
- Prometheus metrics
- Grafana dashboards
- Structured logging
- Distributed tracing (planned)

## 🚀 Deployment

### Docker Compose (Development)
```bash
docker-compose up -d
```

### Kubernetes (Production)
```bash
kubectl apply -f infrastructure/kubernetes/
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📝 API Documentation

Each microservice provides OpenAPI documentation:
- Catalog Service: http://localhost:8002/api/v1/docs
- Users Service: http://localhost:8001/api/v1/docs
- Cart Service: http://localhost:8004/api/v1/docs
- Order Service: http://localhost:8005/api/v1/docs

## 🔍 Troubleshooting

### Common Issues

1. **Port conflicts**: Check if ports 3000-3003, 8001-8008, 5432, 6379 are available
2. **Database connection**: Ensure PostgreSQL is running and credentials match
3. **CORS errors**: Check frontend URLs in backend CORS configuration
4. **Service discovery**: Verify all services are registered in API Gateway

### Logs
```bash
# View service logs
docker-compose logs -f catalog-service
docker-compose logs -f postgres
```

### Reset Environment
```bash
./scripts/dev-reset.sh
```

## 📚 Learning Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [React Documentation](https://react.dev/)
- [Microservices Patterns](https://microservices.io/patterns/)
- [Docker Compose](https://docs.docker.com/compose/)

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.
EOF

    print_success "README.md created"
}

# Main execution
main() {
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                    CartifyHub Setup                          ║"
    echo "║              Microservices E-commerce Platform              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    check_docker
    check_docker_compose
    create_project_structure
    create_env_files
    create_nginx_config
    create_db_script
    create_monitoring_config
    create_dev_scripts
    create_readme
    
    echo -e "${GREEN}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                     Setup Complete! 🎉                      ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    
    print_success "CartifyHub development environment is ready!"
    echo ""
    echo "Next steps:"
    echo "1. Review and update .env files with your configuration"
    echo "2. Run: ./scripts/dev-start.sh"
    echo "3. Start developing your microservices!"
    echo ""
    echo "📚 Check README.md for detailed instructions"
    echo "🌐 Visit http://localhost:8002/api/v1/docs to see the enhanced Catalog API"
}

# Create scripts directory if it doesn't exist
mkdir -p scripts

# Run main function
main