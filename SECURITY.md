# Security Configuration Guide

⚠️ **IMPORTANT SECURITY NOTICE** ⚠️

This repository contains placeholder values for sensitive configuration. You MUST replace these with your actual secure values before deployment.

## Required Security Configuration

### 1. Kubernetes Secrets (`k8s/01-namespace-config.yaml`)

Replace the following placeholders:

```yaml
data:
  POSTGRES_PASSWORD: <BASE64_ENCODED_PASSWORD>
  DATABASE_URL: <BASE64_ENCODED_DATABASE_URL>
```

**How to generate:**
```bash
# For password
echo -n 'your_secure_password' | base64

# For database URL
echo -n 'postgresql://username:password@host:5432/database' | base64
```

### 2. Environment Variables

#### Node.js Backend (`.env`)
```env
POSTGRES_PASSWORD=your_secure_password
JWT_SECRET=your_jwt_secret_key_minimum_32_characters
```

#### Generate JWT Secret
```bash
# Generate a secure 32+ character secret
openssl rand -base64 32
```

### 3. External Service Keys

Replace these placeholders with your actual API keys:

- `<YOUR_STRIPE_PUBLISHABLE_KEY>` - Stripe publishable key
- `<YOUR_STRIPE_SECRET_KEY>` - Stripe secret key  
- `<YOUR_SENDGRID_API_KEY>` - SendGrid API key
- `<YOUR_DATABASE_PASSWORD>` - Database password
- `<YOUR_REDIS_PASSWORD>` - Redis password

## Security Best Practices

### ✅ DO:
- Use strong, randomly generated passwords (minimum 20 characters)
- Generate JWT secrets with at least 32 characters
- Use different secrets for different environments (dev/staging/prod)
- Store secrets in secure secret management systems
- Rotate secrets regularly
- Use environment variables, never hardcode secrets

### ❌ DON'T:
- Commit real secrets to version control
- Use default or weak passwords
- Share secrets in plain text
- Reuse secrets across different services
- Use production secrets in development

## Secret Management Options

### For Development:
1. **Local `.env` files** (git-ignored)
2. **Docker secrets** for Docker Compose
3. **Kubernetes secrets** for local clusters

### For Production:
1. **AWS Secrets Manager**
2. **HashiCorp Vault**
3. **Azure Key Vault**
4. **Google Secret Manager**
5. **Kubernetes External Secrets Operator**

## Environment Setup Commands

```bash
# 1. Copy environment template
cp backend-node/.env.example backend-node/.env

# 2. Generate secure JWT secret
echo "JWT_SECRET=$(openssl rand -base64 32)" >> backend-node/.env

# 3. Set database password
echo "POSTGRES_PASSWORD=$(openssl rand -base64 20)" >> backend-node/.env

# 4. Create Kubernetes secret
kubectl create secret generic cartify-secrets \
  --from-literal=POSTGRES_PASSWORD="$(openssl rand -base64 20)" \
  --namespace=cartify
```

## Verification

Before deployment, ensure:
- [ ] All `<PLACEHOLDER>` values are replaced
- [ ] No real secrets are committed to git
- [ ] `.env` files are in `.gitignore`
- [ ] Secrets are properly base64 encoded for Kubernetes
- [ ] Different secrets are used for each environment

---

**Remember**: This is a learning/demo project. In production environments, always follow your organization's security policies and use enterprise-grade secret management solutions.