package http

import (
	"context"
	"net/http"

	"app.local/scaffold/internal/api/generated"
)

type server struct{}

func (server) Health(_ context.Context, _ generated.HealthRequestObject) (generated.HealthResponseObject, error) {
	return generated.Health200JSONResponse{Ok: true}, nil
}

func NewHandler() http.Handler {
	return generated.Handler(generated.NewStrictHandler(server{}, nil))
}
