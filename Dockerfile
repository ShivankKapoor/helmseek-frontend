# ─── Stage 1: Build ───────────────────────────────────────────────────────────
FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .

# .env is copied above and read automatically by Vite during build.
# PUBLIC_API_URL gets embedded in the JS bundle at this step.
RUN npm run build

# ─── Stage 2: Serve ───────────────────────────────────────────────────────────
FROM nginx:1.30-alpine AS runner

# Pick up Alpine security fixes released after the base image was built
RUN apk upgrade --no-cache

COPY --from=builder /app/build /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY security-headers.conf /etc/nginx/snippets/security-headers.conf

EXPOSE 3003

CMD ["nginx", "-g", "daemon off;"]
