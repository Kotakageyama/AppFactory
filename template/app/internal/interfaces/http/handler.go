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

func NewHandler(staticDir string) http.Handler {
	api := generated.Handler(generated.NewStrictHandler(server{}, nil))

	mux := http.NewServeMux()
	mux.Handle("/healthz", api)
	mux.Handle("/api/", api)
	if staticDir != "" {
		mux.Handle("/", http.FileServer(http.Dir(staticDir)))
	}
	return mux
}
