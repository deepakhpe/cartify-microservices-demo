import { deleteProduct } from '../services/api'

function ProductList({ products, loading, onProductsChange }) {
  const handleDelete = async (productId) => {
    if (window.confirm('Are you sure you want to delete this product?')) {
      try {
        await deleteProduct(productId)
        onProductsChange() // Refresh the product list
      } catch (error) {
        alert('Failed to delete product. Please try again.')
        console.error('Error deleting product:', error)
      }
    }
  }

  const formatPrice = (price) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD'
    }).format(price)
  }

  const formatDate = (dateString) => {
    return new Date(dateString).toLocaleDateString()
  }

  if (loading) {
    return (
      <div className="loading">
        <div className="spinner"></div>
        <p>Loading products...</p>
      </div>
    )
  }

  if (products.length === 0) {
    return (
      <div className="empty-state">
        <h3>No products found</h3>
        <p>Add your first product to get started!</p>
      </div>
    )
  }

  return (
    <div className="product-list">
      <div className="products-grid">
        {products.map((product) => (
          <div key={product.id} className="product-card">
            <div className="product-header">
              <h3 className="product-name">{product.name}</h3>
              <span className={`status-badge ${product.is_active ? 'active' : 'inactive'}`}>
                {product.is_active ? 'Active' : 'Inactive'}
              </span>
            </div>
            
            <div className="product-details">
              {product.description && (
                <p className="product-description">{product.description}</p>
              )}
              
              <div className="product-info">
                <div className="info-item">
                  <span className="label">Price:</span>
                  <span className="value price">{formatPrice(product.price)}</span>
                </div>
                
                <div className="info-item">
                  <span className="label">Stock:</span>
                  <span className={`value stock ${product.stock_quantity > 0 ? 'in-stock' : 'out-of-stock'}`}>
                    {product.stock_quantity} units
                  </span>
                </div>
                
                {product.category && (
                  <div className="info-item">
                    <span className="label">Category:</span>
                    <span className="value category">{product.category}</span>
                  </div>
                )}
                
                <div className="info-item">
                  <span className="label">Created:</span>
                  <span className="value date">{formatDate(product.created_at)}</span>
                </div>
              </div>
            </div>
            
            <div className="product-actions">
              <button 
                className="btn btn-danger btn-sm"
                onClick={() => handleDelete(product.id)}
              >
                Delete
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}

export default ProductList