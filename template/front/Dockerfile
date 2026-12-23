FROM node:24-alpine AS build
WORKDIR /front
COPY . ./
RUN npm ci && npm run build && npm prune --omit=dev

FROM node:24-alpine
WORKDIR /front
ENV NODE_ENV=production
ENV PORT=8080
COPY --from=build /front/node_modules ./node_modules
COPY --from=build /front/dist ./dist
COPY server.mjs ./
EXPOSE 8080
USER node
CMD ["node", "server.mjs"]
