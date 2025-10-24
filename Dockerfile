FROM node:lts-alpine AS builder

WORKDIR /app

COPY package*.json ./
RUN npm ci --omit=dev --loglevel=error

COPY . .

RUN npm run build

FROM node:lts-alpine AS runner

WORKDIR /app

RUN addgroup --system --gid 1001 nodejs \
    && adduser --system --uid 1001 --ingroup nodejs nodejs

COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/dist ./dist
# If your application serves static files (e.g., from a 'public' directory)
# or uses templates (e.g., from a 'views' directory) that are not part of the 'dist' output,
# uncomment and copy them here.
# COPY --from=builder /app/public ./public
# COPY --from=builder /app/views ./views

RUN chown -R nodejs:nodejs /app

USER nodejs

EXPOSE 3000

ENV NODE_ENV=production
ENV PORT=3000

CMD ["npm", "start"]