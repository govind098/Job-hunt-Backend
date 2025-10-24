FROM node:lts-alpine AS builder

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci --prefer-offline --no-audit --progress=false

COPY . .

FROM node:lts-alpine AS final

ARG NODE_ENV=production
ENV NODE_ENV=${NODE_ENV}

RUN addgroup --system appgroup && \
    adduser --system --ingroup appgroup appuser

WORKDIR /app

COPY --from=builder /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev --prefer-offline --no-audit --progress=false

COPY --from=builder --chown=appuser:appgroup /app .

RUN chown -R appuser:appgroup /app

USER appuser

EXPOSE 3000

CMD ["npm", "start"]