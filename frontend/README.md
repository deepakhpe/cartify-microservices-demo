# Cartify Frontend - React Application# React + Vite



A modern React frontend application for the Cartify e-commerce platform, built with Vite and integrated with the FastAPI backend.This template provides a minimal setup to get React working in Vite with HMR and some ESLint rules.



## 🚀 FeaturesCurrently, two official plugins are available:



- **Modern React**: Built with React 19 and functional components with hooks- [@vitejs/plugin-react](https://github.com/vitejs/vite-plugin-react/blob/main/packages/plugin-react) uses [Babel](https://babeljs.io/) for Fast Refresh

- **Vite Development**: Fast development server with hot module replacement- [@vitejs/plugin-react-swc](https://github.com/vitejs/vite-plugin-react/blob/main/packages/plugin-react-swc) uses [SWC](https://swc.rs/) for Fast Refresh

- **API Integration**: Complete integration with FastAPI backend using Axios

- **Responsive Design**: Mobile-friendly responsive layout## React Compiler

- **Real-time Health Monitoring**: Backend and database connectivity status

- **Product Management**: Full CRUD operations for productsThe React Compiler is not enabled on this template. To add it, see [this documentation](https://react.dev/learn/react-compiler/installation).

- **Professional UI**: Modern, clean interface with gradient designs

## Expanding the ESLint configuration

## 📁 Project Structure

If you are developing a production application, we recommend using TypeScript with type-aware lint rules enabled. Check out the [TS template](https://github.com/vitejs/vite/tree/main/packages/create-vite/template-react-ts) for information on how to integrate TypeScript and [`typescript-eslint`](https://typescript-eslint.io) in your project.

```
frontend/
├── src/
│   ├── components/
│   │   ├── Header.jsx           # Main header with health status
│   │   ├── ProductList.jsx      # Product display component  
│   │   └── ProductForm.jsx      # Product creation form
│   ├── services/
│   │   └── api.js               # API service layer with Axios
│   ├── App.jsx                  # Main application component
│   ├── App.css                  # Application styles
│   ├── main.jsx                 # Application entry point
│   └── index.css                # Global styles
├── public/
├── package.json                 # Dependencies and scripts
├── vite.config.js              # Vite configuration
├── Dockerfile                  # Container image definition
└── README.md                   # This file
```

## 🛠️ Technology Stack

- **React 19**: Modern JavaScript framework
- **Vite**: Fast build tool and development server
- **Axios**: HTTP client for API requests
- **CSS3**: Modern styling with gradients and animations
- **Docker**: Containerized deployment

## 📋 Prerequisites

- Node.js 18+ (for local development)
- Docker and Docker Compose (for containerized deployment)
- Running FastAPI backend service

## 🚀 Development Setup

### Using Docker (Recommended)

The frontend is configured to run as part of the Docker Compose setup:

```bash
# Start all services including frontend
docker compose up --build

# Start only frontend (requires backend to be running)
docker compose up frontend
```

### Local Development

1. **Install dependencies**:
   ```bash
   npm install
   # or
   yarn install
   ```

2. **Set environment variables**:
   ```bash
   # Create .env file
   VITE_API_URL=http://localhost:8000
   ```

3. **Start development server**:
   ```bash
   npm run dev
   # or
   yarn dev
   ```

4. **Access the application**:
   - Frontend: http://localhost:5173
   - With Docker: http://localhost:3000

## 🔗 API Integration

The frontend integrates with the FastAPI backend through the following endpoints:

### API Service (`src/services/api.js`)

- **Base Configuration**:
  - Base URL: `http://localhost:8000` (configurable via `VITE_API_URL`)
  - Content-Type: `application/json`

- **Available Methods**:
  ```javascript
  getProducts()           // GET /products/
  getProduct(id)          // GET /products/{id}
  createProduct(data)     // POST /products/
  updateProduct(id, data) // PUT /products/{id}
  deleteProduct(id)       // DELETE /products/{id}
  checkHealth()           // GET /health
  ```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `VITE_API_URL` | Backend API base URL | `http://localhost:8000` |

## 🎨 Components

### Header Component (`src/components/Header.jsx`)

- **Purpose**: Main application header with branding and health status
- **Features**:
  - Real-time backend health monitoring
  - Database connectivity status
  - Auto-refresh every 30 seconds
  - Visual status indicators

### ProductList Component (`src/components/ProductList.jsx`)

- **Purpose**: Display and manage products
- **Features**:
  - Grid layout with responsive design
  - Product cards with detailed information
  - Delete functionality with confirmation
  - Loading states and empty state handling
  - Price formatting and stock status indicators

### ProductForm Component (`src/components/ProductForm.jsx`)

- **Purpose**: Create new products
- **Features**:
  - Form validation with error messages
  - Real-time field validation
  - Loading states during submission
  - Responsive form layout
  - Success callbacks for parent component updates

## 🎯 Key Features

### 1. Real-time Health Monitoring

The header displays live status of:
- **Backend API**: Connection status
- **Database**: PostgreSQL connectivity
- **Auto-refresh**: Updates every 30 seconds

### 2. Product Management

- **View Products**: Grid display with all product details
- **Add Products**: Modal form with validation
- **Delete Products**: Confirmation dialog for safety
- **Responsive Design**: Works on mobile and desktop

### 3. User Experience

- **Loading States**: Spinners and skeleton loading
- **Error Handling**: User-friendly error messages  
- **Form Validation**: Real-time field validation
- **Responsive**: Mobile-first responsive design

## 📱 Usage Instructions

1. **View Products**: The main page displays all products in a grid layout
2. **Add Product**: Click "Add Product" button to open the creation form
3. **Fill Form**: Enter product details with validation
4. **Submit**: Save the product and see it appear in the list
5. **Delete Product**: Click delete button with confirmation dialog
6. **Monitor Health**: Check backend/database status in the header

## 🎨 Styling Features

- **Modern Design**: Linear gradients and smooth transitions
- **Responsive Layout**: Works on all screen sizes
- **Professional Cards**: Product cards with shadows and hover effects
- **Status Indicators**: Visual health status with colored dots
- **Form Validation**: Real-time error highlighting
- **Loading States**: Smooth loading animations

## 🧪 Testing the Application

### Manual Testing Checklist

1. **Health Status**:
   - ✅ Header shows backend status (healthy/unhealthy)
   - ✅ Database connectivity indicator
   - ✅ Status updates automatically every 30 seconds

2. **Product Operations**:
   - ✅ Load and display existing products
   - ✅ Add new product with form validation
   - ✅ Delete product with confirmation dialog
   - ✅ Handle API errors gracefully
   - ✅ Show loading states during operations

3. **Responsive Design**:
   - ✅ Mobile layout (< 768px)
   - ✅ Tablet layout (768px - 1024px)  
   - ✅ Desktop layout (> 1024px)

4. **Error Handling**:
   - ✅ API connection errors display user-friendly messages
   - ✅ Form validation shows field-specific errors
   - ✅ Loading states prevent duplicate submissions

## 🚀 Quick Start

```bash
# Clone and start the entire application
git clone <repository>
cd cartify-app
docker compose up --build

# Access the application
open http://localhost:3000
```

The frontend will automatically:
- Connect to the FastAPI backend at http://localhost:8000
- Display the product management interface
- Show real-time health monitoring in the header
- Enable full CRUD operations for products

## 🔧 API Endpoints Used

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/` | Basic health check |
| GET | `/health` | Detailed health status |
| GET | `/products/` | List all products |
| POST | `/products/` | Create new product |
| GET | `/products/{id}` | Get specific product |
| PUT | `/products/{id}` | Update product |
| DELETE | `/products/{id}` | Delete product |

## 📱 Screenshots & Features

### Main Dashboard
- Clean header with Cartify branding
- Real-time health status indicator
- Product grid with professional card design
- Add Product button for easy access

### Product Cards
- Product name and description
- Price formatting with currency
- Stock quantity with status indicators
- Category tags
- Creation date
- Delete button with confirmation

### Add Product Form
- Responsive form layout
- Real-time validation
- Required field indicators
- Loading states during submission
- Success feedback

### Health Monitoring
- Backend API connection status
- Database connectivity indicator
- Color-coded status (green=healthy, red=unhealthy)
- Auto-refresh every 30 seconds

## 📄 Next Steps

This frontend provides a solid foundation for the Cartify e-commerce platform. Future enhancements could include:

- User authentication and login
- Shopping cart functionality  
- Product categories management
- Search and filtering
- Product images and galleries
- Order management
- Payment integration
- User profiles and preferences

The current implementation demonstrates the core patterns and architecture needed for these advanced features.