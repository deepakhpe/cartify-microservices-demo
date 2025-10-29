import { useState, useEffect } from 'react'
import { checkHealth } from '../services/api'

function Header() {
  const [healthStatus, setHealthStatus] = useState(null)

  useEffect(() => {
    const checkBackendHealth = async () => {
      try {
        const health = await checkHealth()
        setHealthStatus(health)
      } catch {
        setHealthStatus({ status: 'unhealthy', database: 'disconnected' })
      }
    }

    checkBackendHealth()
    const interval = setInterval(checkBackendHealth, 30000)
    return () => clearInterval(interval)
  }, [])

  return (
    <header className="header">
      <div className="container">
        <div className="header-content">
          <h1 className="logo">🛒 Cartify</h1>
          <p className="tagline">Your E-commerce Solution</p>
        </div>
        
        <div className="header-status">
          {healthStatus && (
            <div className={`status ${healthStatus.status === 'healthy' ? 'healthy' : 'unhealthy'}`}>
              <span className="status-dot"></span>
              <span className="status-text">
                Backend: {healthStatus.status} | DB: {healthStatus.database}
              </span>
            </div>
          )}
        </div>
      </div>
    </header>
  )
}

export default Header