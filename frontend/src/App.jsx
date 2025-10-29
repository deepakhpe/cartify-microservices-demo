import { useState, useEffect } from 'react'
import './App.css'
import Header from './components/Header'
import ProductList from './components/ProductList'
import ProductForm from './components/ProductForm'
import { getProducts } from './services/api'

function App() {
  const [products, setProducts] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [showForm, setShowForm] = useState(false)

  const fetchProducts = async () => {
    try {
      setLoading(true)
      console.log('Starting to fetch products...')
      const data = await getProducts()
      console.log('Received products data:', data)
      console.log('Products array length:', data.length)
      setProducts(data)
      setError(null)
    } catch (err) {
      console.error('Failed to fetch products:', err)
      setError('Failed to fetch products. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    fetchProducts()
  }, [])

  const handleProductAdded = () => {
    setShowForm(false)
    fetchProducts()
  }

  return (
    <div className="app">
      <Header />
      
      <main className="main-content">
        <div className="container">
          <div className="actions">
            <h2>Products</h2>
            <button 
              className="btn btn-primary"
              onClick={() => setShowForm(!showForm)}
            >
              {showForm ? 'Cancel' : 'Add Product'}
            </button>
          </div>

          {showForm && (
            <ProductForm 
              onProductAdded={handleProductAdded}
              onCancel={() => setShowForm(false)}
            />
          )}

          {error && (
            <div className="error-message">
              {error}
            </div>
          )}

          {/* Debug info */}
          <div style={{padding: '10px', background: '#f0f0f0', margin: '10px 0', fontSize: '12px'}}>
            <strong>Debug Info:</strong><br/>
            Products count: {products.length}<br/>
            Loading: {loading.toString()}<br/>
            Error: {error || 'none'}<br/>
            API URL: {import.meta.env.VITE_API_URL || '/api'}
          </div>

          <ProductList 
            products={products}
            loading={loading}
            onProductsChange={fetchProducts}
          />
        </div>
      </main>
    </div>
  )
}

export default App
