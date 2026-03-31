# ---- Stage 1: Install dependencies ----
FROM --platform=linux/amd64 node:20-alpine AS deps

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

# ---- Stage 2: Production image ----
FROM --platform=linux/amd64 node:20-alpine

WORKDIR /app

# Install only ts-node and typescript for running TypeScript directly
RUN npm install -g ts-node typescript

# Copy production dependencies from deps stage
COPY --from=deps /app/node_modules ./node_modules

# Copy source code
COPY package.json package-lock.json ./
COPY server.ts ./
COPY api/ ./api/
COPY db/ ./db/
COPY import/ ./import/

# Download AWS RDS TLS certificate
RUN wget https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/api/questions || exit 1

ENTRYPOINT ["ts-node", "server.ts"]