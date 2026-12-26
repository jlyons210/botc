### Dependencies stage
FROM dhi.io/node:26.15.1-alpine3.23-dev@sha256:76e14dd31afe6535d82a953c812c7637416ae2ab9081a04a84ac0ec203819c62 AS deps

# Install dependencies for production stage
WORKDIR /usr/src/app
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts


### Production stage
FROM dhi.io/node:26.15.1-alpine3.23@sha256:2961e909c12466ebea9e9ab1a57e550d51a6cf8bf2e8c727a16151dafae12785 AS runtime
ENV NODE_ENV=production

LABEL org.opencontainers.image.authors="Jeremy Lyons <jlyons210@gmail.com>" \
      org.opencontainers.image.description="My most ambitious Discord bot yet." \
      org.opencontainers.image.source="https://github.com/jlyons210/botc"

# Copy production dependencies and TypeScript source
WORKDIR /app
COPY --chown=node:node --from=deps /usr/src/app/node_modules ./node_modules
COPY --chown=node:node --from=deps /usr/src/app/package.json .
COPY --chown=node:node src ./src

# Run as non-root user
USER node
ENTRYPOINT ["node"]
CMD ["src/app.ts"]
