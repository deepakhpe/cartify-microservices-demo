FROM node:22 AS base
WORKDIR /usr/local/app


# Create a non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser

FROM base AS frontend-base
COPY package.json yarn.lock ./
RUN yarn install
COPY eslint.config.js index.html vite.config.js ./
COPY public ./public
COPY src ./src

# Set ownership to appuser
RUN chown -R appuser:appuser /usr/local/app

FROM frontend-base AS frontend-dev
USER appuser
EXPOSE 5173
CMD ["yarn", "run", "dev", "--host", "0.0.0.0"]

FROM frontend-base AS frontend-prod
RUN yarn run build