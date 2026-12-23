import "@typespec/http";
import "@typespec/openapi";

using TypeSpec.Http;
using TypeSpec.OpenAPI;

@service(#{title: "Application API"})
namespace Application;

model HealthStatus {
  ok: boolean;
}

@route("/healthz")
@get
@operationId("health")
op health(): HealthStatus;
