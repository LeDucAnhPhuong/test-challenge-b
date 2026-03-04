# ===================================================
# ⚡ CHALLENGE B — DOCKERFILE ĐÃ TỐI ƯU
# ===================================================
# Multi-stage build: Image cuối < 200MB
# ===================================================

# Stage 1: Builder (cài dependencies)
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files trước (để cache layer)
COPY package*.json ./

# Dùng npm ci thay vì npm install (nhanh hơn, deterministic)
RUN npm install --production && npm cache clean --force

# Copy source code
COPY . .

# Stage 2: Runtime (chỉ giữ files cần thiết)
FROM node:20-alpine

WORKDIR /app

# Copy chỉ node_modules và source từ builder
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/src ./src
COPY --from=builder /app/package.json ./

EXPOSE 3000

USER node

CMD ["node", "src/index.js"]
