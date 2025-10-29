#!/bin/bash

# Wait for database to be ready
echo "Waiting for PostgreSQL to be ready..."
# Use environment variable for database host, default to 'db' for Docker Compose
DB_HOST=${DATABASE_HOST:-db}
while ! pg_isready -h $DB_HOST -U cartify_user; do
    echo "Waiting for database..."
    sleep 2
done

echo "PostgreSQL is ready!"

# Run database migrations
echo "Running database migrations..."
cd /app
alembic upgrade head

# Start the FastAPI application
echo "Starting FastAPI application..."
exec fastapi run app/main.py --host 0.0.0.0 --port 8000