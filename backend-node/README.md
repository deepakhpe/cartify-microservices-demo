# Cartify Backend - Node.js

Node.js/Express version of the Cartify e-commerce backend API, converted from Python FastAPI.

## Features

- **RESTful API** with Express.js
- **PostgreSQL Database** with Sequelize ORM
- **Input Validation** using Joi
- **CORS Support** for frontend integration
- **Rate Limiting** for API protection
- **Health Check** endpoint
- **Docker Support** with multi-stage builds
- **Kubernetes Ready** with proper configuration

## Project Structure

```
backend-node/
├── src/
│   ├── app.js              # Main application entry point
│   ├── config/
│   │   └── database.js     # Database configuration
│   ├── models/             # Sequelize models
│   │   ├── Product.js
│   │   ├── Category.js
│   │   ├── User.js
│   │   ├── Cart.js
│   │   └── index.js
│   ├── routes/             # API routes
│   │   ├── products.js
│   │   ├── categories.js
│   │   ├── users.js
│   │   └── cart.js
│   ├── controllers/        # Route controllers (future)
│   └── middleware/
│       └── validation.js   # Input validation middleware
├── Dockerfile
├── package.json
└── .env.example
```

## API Endpoints

### Products
- `GET /products` - List products with pagination
- `GET /products/:id` - Get single product
- `POST /products` - Create new product
- `PUT /products/:id` - Update product
- `DELETE /products/:id` - Delete product

### Categories
- `GET /categories` - List categories
- `GET /categories/:id` - Get single category
- `POST /categories` - Create new category
- `PUT /categories/:id` - Update category
- `DELETE /categories/:id` - Delete category

### Users
- `GET /users` - List users
- `GET /users/:id` - Get single user
- `POST /users` - Create new user
- `PUT /users/:id` - Update user
- `DELETE /users/:id` - Delete user

### Cart
- `GET /cart/:userId` - Get user's cart
- `POST /cart` - Add item to cart
- `PUT /cart/:id` - Update cart item quantity
- `DELETE /cart/:id` - Remove item from cart
- `DELETE /cart/user/:userId` - Clear user's cart

### System
- `GET /` - API info
- `GET /health` - Health check

## Environment Variables

Copy `.env.example` to `.env` and configure:

```env
POSTGRES_DB=cartify
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
DATABASE_HOST=localhost
DATABASE_PORT=5432
NODE_ENV=development
PORT=8000
FRONTEND_URL=http://localhost:5173
```

## Development

### Prerequisites
- Node.js 18+ 
- PostgreSQL
- npm or yarn

### Setup
```bash
# Install dependencies
npm install

# Copy environment file
cp .env.example .env

# Start development server
npm run dev
```

### Database
The application automatically creates tables and syncs the database schema on startup using Sequelize.

## Docker

### Build
```bash
docker build -t cartify-backend-node:latest .
```

### Run
```bash
docker run -p 8000:8000 \
  -e DATABASE_HOST=host.docker.internal \
  -e POSTGRES_DB=cartify \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  cartify-backend-node:latest
```

## Kubernetes Deployment

Update the Kubernetes manifests to use the Node.js image:

```yaml
spec:
  containers:
  - name: backend
    image: cartify-backend-node:latest
    # ... rest of configuration
```

## Migration from Python FastAPI

This Node.js backend maintains API compatibility with the original Python FastAPI version:

### Equivalent Features
- ✅ Same REST endpoints and response formats
- ✅ PostgreSQL database with equivalent schema
- ✅ Input validation (Joi instead of Pydantic)
- ✅ CORS configuration
- ✅ Health check endpoint
- ✅ Docker containerization
- ✅ Kubernetes deployment

### Key Differences
- **ORM**: Sequelize instead of SQLAlchemy
- **Validation**: Joi instead of Pydantic
- **Framework**: Express.js instead of FastAPI
- **Language**: JavaScript instead of Python

## Production Considerations

1. **Environment Variables**: Set proper production values
2. **Database**: Use managed PostgreSQL service
3. **Logging**: Configure structured logging
4. **Monitoring**: Add application metrics
5. **Security**: Review security headers and rate limits