FROM node:24-bookworm-slim AS front
WORKDIR /src/front
COPY front/package.json front/package-lock.json ./
RUN npm ci
COPY front/ ./
RUN npm run build

FROM golang:1.26-bookworm AS backend
WORKDIR /src/app
COPY app/go.mod app/go.sum ./
RUN go mod download
COPY app/ ./
RUN CGO_ENABLED=0 go build -trimpath -o /server ./cmd/server

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=backend /server /server
COPY --from=front /src/front/dist /srv/front
ENV STATIC_DIR=/srv/front
ENV PORT=8080
EXPOSE 8080
ENTRYPOINT ["/server"]
