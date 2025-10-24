FROM node:lts-alpine AS builder

WORKDIR /app

COPY package*.json ./

RUN npm ci --omit=dev

COPY . .

FROM node:lts-alpine AS runner

ENV NODE_ENV=production

RUN addgroup --system nodeuser && adduser --system --ingroup nodeuser nodeuser

WORKDIR /app

USER nodeuser

COPY --chown=nodeuser:nodeuser --from=builder /app/node_modules ./node_modules

COPY --chown=nodeuser:nodeuser --from=builder /app/package*.json ./

COPY --chown=nodeuser:nodeuser --from=builder /app .

EXPOSE 3000

CMD [ "node", "server.js" ]