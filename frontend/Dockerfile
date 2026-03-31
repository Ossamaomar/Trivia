# ---- Stage 1: Build the React app ----
FROM --platform=linux/amd64 node:20-alpine AS builder

WORKDIR /app

# Copy dependency files first for better Docker layer caching
COPY package.json package-lock.json ./
RUN npm ci

# Copy source code and build
COPY . .
RUN npm run build

# ---- Stage 2: Serve with Nginx ----
FROM --platform=linux/amd64 nginx:alpine

# Remove default nginx config
RUN rm /etc/nginx/conf.d/default.conf

# Copy our custom nginx config for serving the SPA
COPY --from=builder /app/dist /usr/share/nginx/html

# Nginx will be configured by the docker-compose nginx service,
# but we include a minimal fallback config for standalone usage
RUN echo 'server { \
    listen 80; \
    root /usr/share/nginx/html; \
    index index.html; \
    location / { \
        try_files $uri $uri/ /index.html; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
