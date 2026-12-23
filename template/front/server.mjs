import { fileURLToPath } from "node:url";

import express from "express";
import { GoogleAuth } from "google-auth-library";
import { createProxyMiddleware } from "http-proxy-middleware";

const backend = new URL(process.env.BACKEND_URL ?? "http://127.0.0.1:8080");
if (process.env.K_SERVICE && backend.protocol !== "https:") {
  throw new Error("Cloud Run requires an HTTPS BACKEND_URL");
}

const auth = process.env.K_SERVICE
  ? await new GoogleAuth().getIdTokenClient(backend.origin)
  : undefined;
const proxy = createProxyMiddleware({
  target: backend.origin,
  changeOrigin: true,
});
const dist = fileURLToPath(new URL("./dist/", import.meta.url));
const app = express();

app.disable("x-powered-by");
app.use(async (request, response, next) => {
  if (request.path !== "/healthz" && request.path !== "/api" && !request.path.startsWith("/api/")) {
    return next();
  }

  delete request.headers["x-serverless-authorization"];
  if (auth) {
    const headers = await auth.getRequestHeaders();
    const token = headers.get("authorization");
    if (!token) {
      return response.sendStatus(502);
    }
    request.headers["x-serverless-authorization"] = token;
  }
  return proxy(request, response, next);
});
app.use(express.static(dist));
app.get("/{*path}", (request, response, next) => {
  if (!request.accepts("html") || request.path.split("/").pop()?.includes(".")) {
    return next();
  }
  return response.sendFile("index.html", { root: dist });
});
app.listen(Number(process.env.PORT || 8080), "0.0.0.0");
