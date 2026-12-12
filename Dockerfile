ARG NODE_VERSION=26.12.1
FROM node:${NODE_VERSION}-alpine AS base

WORKDIR /app

RUN npm install -g pnpm

FROM base AS deps

COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

FROM deps AS builder

COPY . .

RUN npm install -g pnpm
RUN pnpm install

RUN pnpm exec next telemetry disable

RUN pnpm build

FROM node:${NODE_VERSION}-alpine AS runner

WORKDIR /app

ENV NODE_ENV=production
ENV HOSTNAME=0.0.0.0

COPY --from=builder --chown=10001:10001 /app/.next/standalone ./
COPY --from=builder --chown=10001:10001 /app/.next/static ./.next/static

COPY --from=builder --chown=10001:10001 /app/public ./public
COPY --from=builder --chown=10001:10001 /app/locales ./locales

USER 10001:10001

EXPOSE 3000

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=5 \
	CMD ["node", "-e", "fetch('http://127.0.0.1:3000/api/health').then(async (response) => { console.log(`HTTP ${response.status}`); process.exit(response.status === 200 ? 0 : 1); }).catch((error) => { console.error(error.message); process.exit(1); })"]

CMD ["node", "server.js"]