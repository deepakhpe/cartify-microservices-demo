FROM node:22-alpine AS base

# Install dependencies for node-gyp and native modules
RUN apk add --no-cache python3 make g++

WORKDIR /app

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

FROM base AS deps
# Copy package files
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

FROM base AS build
# Copy package files and source code
COPY package*.json ./
RUN npm ci
COPY src ./src
# No build step needed for basic Express app

FROM base AS runtime
WORKDIR /app

# Copy node_modules from deps stage
COPY --from=deps --chown=nodejs:nodejs /app/node_modules ./node_modules
COPY --from=build --chown=nodejs:nodejs /app/src ./src
COPY --chown=nodejs:nodejs package*.json ./

# Create startup script
COPY --chown=nodejs:nodejs <<EOF /app/start.sh
#!/bin/sh
set -e

echo "🔍 Checking database connection..."

# Database connection check
DB_HOST=\${DATABASE_HOST:-localhost}
DB_PORT=\${DATABASE_PORT:-5432}

# Wait for database to be ready
echo "⏳ Waiting for database at \$DB_HOST:\$DB_PORT..."
while ! nc -z \$DB_HOST \$DB_PORT; do
  echo "Database not ready, waiting 2 seconds..."
  sleep 2
done

echo "✅ Database is ready!"

# Run database migrations/sync
echo "🔄 Syncing database..."
node -e "
const { sequelize } = require('./src/config/database');
sequelize.authenticate()
  .then(() => console.log('Database authenticated'))
  .then(() => sequelize.sync({ alter: process.env.NODE_ENV === 'development' }))
  .then(() => console.log('Database synced'))
  .catch(err => { console.error('Database error:', err); process.exit(1); });
"

echo "🚀 Starting application..."
exec node src/app.js
EOF

RUN chmod +x /app/start.sh

# Install netcat for database connection check
RUN apk add --no-cache netcat-openbsd

# Switch to non-root user
USER nodejs

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8000/health || exit 1

EXPOSE 8000

CMD ["/app/start.sh"]