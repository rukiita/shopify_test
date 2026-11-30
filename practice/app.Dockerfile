# Production build of the app for the practice setup (practice/compose.yaml).
# The build context is the repository root.
FROM node:24.22.1-bookworm-slim

# Prisma's query engine needs OpenSSL.
RUN apt-get update \
  && apt-get install -y --no-install-recommends openssl \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json package-lock.json .npmrc* ./
COPY prisma ./prisma
RUN npm ci

COPY . .
RUN npx prisma generate && npm run build

ENV NODE_ENV=production
EXPOSE 3000

# The SQLite file is created inside the container, so `docker compose down` resets it.
CMD ["sh", "-c", "npx prisma migrate deploy && npm start"]
