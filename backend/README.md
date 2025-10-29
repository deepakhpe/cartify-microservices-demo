# Cartify Backend - FastAPI with PostgreSQL

A robust e-commerce backend service built with FastAPI and PostgreSQL, designed for the Cartify microservices architecture.

## 🚀 Features

- **FastAPI Framework**: High-performance, modern Python web framework
- **PostgreSQL Database**: Reliable, scalable relational database
- **SQLAlchemy ORM**: Python SQL toolkit and Object-Relational Mapping
- **Alembic Migrations**: Database schema version control
- **Pydantic Validation**: Data validation and serialization
- **Docker Support**: Fully containerized application
- **Auto-generated Documentation**: Interactive API docs with Swagger UI
- **Health Checks**: Database connectivity monitoring

## 📁 Project Structure

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py              # FastAPI application and routes
│   ├── database.py          # Database configuration and connection
│   ├── models.py            # SQLAlchemy database models
│   ├── schemas.py           # Pydantic models for API validation
│   └── crud.py              # Database CRUD operations
├── alembic/
│   ├── env.py               # Alembic environment configuration
│   ├── script.py.mako       # Migration template
│   └── versions/            # Database migration files
├── alembic.ini              # Alembic configuration
├── requirements.txt         # Python dependencies
├── Dockerfile              # Container image definition
├── start.sh                # Container startup script
├── seed_db.py              # Database seeding script
└── README.md               # This file
```

## 🛠️ Technology Stack

- **Python 3.12**: Modern Python runtime
- **FastAPI**: Web framework for building APIs
- **PostgreSQL 15**: Database server
- **SQLAlchemy**: ORM and database toolkit
- **Alembic**: Database migration tool
- **Pydantic**: Data validation library
- **Uvicorn**: ASGI server
- **Docker**: Containerization platform

## 📋 Prerequisites

- Docker and Docker Compose
- Python 3.12+ (for local development)
- PostgreSQL 15+ (for local development without Docker)

## 🚀 Quick Start

### Using Docker Compose (Recommended)

1. **Start all services**:
   ```bash
   docker compose up --build
   ```

2. **Access the application**:
   - API: http://localhost:8000
   - API Documentation: http://localhost:8000/docs
   - Database: localhost:5432

3. **Stop services**:
   ```bash
   docker compose down
   ```

### Local Development Setup

1. **Create virtual environment**:
   ```bash
   python -m venv .venv
   source .venv/bin/activate  # Linux/Mac
   # or
   .venv\Scripts\activate  # Windows
   ```

2. **Install dependencies**:
   ```bash
   pip install -r requirements.txt
   ```

3. **Set up environment variables**:
   ```bash
   export DATABASE_URL="postgresql://cartify_user:<YOUR_POSTGRES_PASSWORD>@localhost:5432/cartify_db"
   ```

4. **Run database migrations**:
   ```bash
   alembic upgrade head
   ```

5. **Start the application**:
   ```bash
   fastapi run app/main.py --host 0.0.0.0 --port 8000
   ```

## 🗄️ Database Models

### Product Model
```python
- id: Integer (Primary Key)
- name: String (Required)
- description: Text (Optional)
- price: Float (Required)
- stock_quantity: Integer (Default: 0)
- category: String (Optional)
- is_active: Boolean (Default: True)
- created_at: DateTime (Auto-generated)
- updated_at: DateTime (Auto-updated)
```

### Category Model
```python
- id: Integer (Primary Key)
- name: String (Required, Unique)
- description: Text (Optional)
- is_active: Boolean (Default: True)
- created_at: DateTime (Auto-generated)
```

### User Model
```python
- id: Integer (Primary Key)
- email: String (Required, Unique)
- username: String (Required, Unique)
- hashed_password: String (Required)
- full_name: String (Optional)
- is_active: Boolean (Default: True)
- created_at: DateTime (Auto-generated)
```

### Cart Model
```python
- id: Integer (Primary Key)
- user_id: Integer (Foreign Key to Users)
- product_id: Integer (Foreign Key to Products)
- quantity: Integer (Default: 1)
- created_at: DateTime (Auto-generated)
- updated_at: DateTime (Auto-updated)
```

## 🔗 API Endpoints

### Health & Status
- `GET /` - Basic health check
- `GET /health` - Database connectivity check

### Products
- `GET /products/` - List all active products
- `POST /products/` - Create a new product
- `GET /products/{id}` - Get product by ID
- `PUT /products/{id}` - Update product by ID
- `DELETE /products/{id}` - Delete product by ID

### API Documentation
- `GET /docs` - Interactive Swagger UI documentation
- `GET /redoc` - Alternative ReDoc documentation

## 🌐 CORS Configuration

The API includes CORS (Cross-Origin Resource Sharing) middleware to allow frontend applications to make requests from different origins.

### Allowed Origins
```python
# Configured in app/main.py
allow_origins=[
    "http://localhost:3000",    # React development server (Docker)
    "http://localhost:5173",    # Vite development server (local)
    "http://frontend:5173"      # Container-to-container communication
]
```

### CORS Settings
- **Allow Credentials**: `True` - Enables cookies and authentication headers
- **Allow Methods**: `["*"]` - All HTTP methods (GET, POST, PUT, DELETE, etc.)
- **Allow Headers**: `["*"]` - All request headers

### Testing CORS
```bash
# Test preflight request
curl -H "Origin: http://localhost:3000" \
     -H "Access-Control-Request-Method: GET" \
     -H "Access-Control-Request-Headers: Content-Type" \
     -X OPTIONS http://localhost:8000/products/

# Test actual request with origin
curl -H "Origin: http://localhost:3000" \
     -v http://localhost:8000/products/
```

### Troubleshooting CORS Issues

1. **Check allowed origins**: Ensure your frontend URL is in the `allow_origins` list
2. **Verify headers**: Look for `Access-Control-Allow-Origin` in response headers
3. **Browser console**: Check for CORS error messages in browser developer tools
4. **Restart backend**: After changing CORS settings, restart the backend container

## 📊 Database Operations

### Creating Database Migrations

1. **Generate a new migration**:
   ```bash
   docker exec -it cartify-app-backend-1 alembic revision --autogenerate -m "Description of changes"
   ```

2. **Apply migrations**:
   ```bash
   docker exec -it cartify-app-backend-1 alembic upgrade head
   ```

3. **Check migration history**:
   ```bash
   docker exec -it cartify-app-backend-1 alembic history
   ```

### Database Management

1. **Connect to PostgreSQL**:
   ```bash
   docker exec -it cartify-app-db-1 psql -U cartify_user -d cartify_db
   ```

2. **View tables**:
   ```sql
   \dt
   ```

3. **Check data**:
   ```sql
   SELECT * FROM products;
   SELECT * FROM categories;
   SELECT * FROM users;
   SELECT * FROM carts;
   ```

## 🧪 Testing the API

### Using cURL

1. **Create a product**:
   ```bash
   curl -X POST http://localhost:8000/products/ \
     -H "Content-Type: application/json" \
     -d '{
       "name": "Smartphone",
       "description": "Latest smartphone with advanced features",
       "price": 699.99,
       "stock_quantity": 50,
       "category": "Electronics"
     }'
   ```

2. **Get all products**:
   ```bash
   curl http://localhost:8000/products/
   ```

3. **Get specific product**:
   ```bash
   curl http://localhost:8000/products/1
   ```

4. **Update a product**:
   ```bash
   curl -X PUT http://localhost:8000/products/1 \
     -H "Content-Type: application/json" \
     -d '{
       "name": "Updated Smartphone",
       "price": 649.99
     }'
   ```

5. **Delete a product**:
   ```bash
   curl -X DELETE http://localhost:8000/products/1
   ```

### Using Interactive Documentation

Visit http://localhost:8000/docs to use the interactive Swagger UI for testing all endpoints.

## 🔧 Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://cartify_user:<YOUR_POSTGRES_PASSWORD>@db:5432/cartify_db` |
| `PYTHONPATH` | Python module search path | `/app` |

## 🐳 Docker Configuration

### Services in docker-compose.yaml

- **db**: PostgreSQL 15 database server
- **backend**: FastAPI application server
- **frontend**: React/Vite development server

### Docker Commands

1. **Build and start services**:
   ```bash
   docker compose up --build
   ```

2. **Start in detached mode**:
   ```bash
   docker compose up -d
   ```

3. **View logs**:
   ```bash
   docker compose logs backend
   docker compose logs db
   ```

4. **Stop and remove everything**:
   ```bash
   docker compose down --rmi all --volumes --remove-orphans
   ```

## 📦 Dependencies

### Core Dependencies
- `fastapi[standard]` - Web framework
- `sqlalchemy` - ORM and database toolkit  
- `psycopg2-binary` - PostgreSQL adapter
- `alembic` - Database migrations
- `pydantic-settings` - Configuration management

### Development Dependencies
- `uvicorn` - ASGI server (included in fastapi[standard])

## 🔍 Troubleshooting

### Common Issues

1. **Database connection error**:
   - Ensure PostgreSQL container is running
   - Check DATABASE_URL environment variable
   - Verify database credentials

2. **Migration errors**:
   - Check if database is accessible
   - Ensure migration files are valid
   - Run `alembic current` to check current state

3. **Import errors**:
   - Verify all dependencies are installed
   - Check Python path configuration
   - Ensure all required files are present

### Debugging

1. **Check container logs**:
   ```bash
   docker compose logs backend --tail=50
   ```

2. **Connect to running container**:
   ```bash
   docker exec -it cartify-app-backend-1 /bin/bash
   ```

3. **Test database connection**:
   ```bash
   docker exec -it cartify-app-db-1 pg_isready -U cartify_user
   ```

## 🚀 Deployment

### Production Considerations

1. **Security**:
   - Use secure passwords and secrets
   - Enable SSL/TLS encryption
   - Implement proper authentication
   - Configure CORS appropriately

2. **Performance**:
   - Enable connection pooling
   - Configure proper resource limits
   - Set up database indexing
   - Implement caching strategies

3. **Monitoring**:
   - Set up health checks
   - Configure logging
   - Monitor database performance
   - Track API metrics

## 📚 Additional Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [SQLAlchemy Documentation](https://docs.sqlalchemy.org/)
- [Alembic Documentation](https://alembic.sqlalchemy.org/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Docker Documentation](https://docs.docker.com/)

## 📄 License

This project is part of the Cartify microservices application.