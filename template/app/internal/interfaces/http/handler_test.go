package http

import (
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestHandlerRoutes(t *testing.T) {
	staticDir := t.TempDir()
	if err := os.WriteFile(filepath.Join(staticDir, "index.html"), []byte("frontend"), 0600); err != nil {
		t.Fatal(err)
	}
	handler := NewHandler(staticDir)

	tests := []struct {
		name   string
		method string
		path   string
		status int
		body   string
	}{
		{"frontend", http.MethodGet, "/", http.StatusOK, "frontend"},
		{"health", http.MethodGet, "/healthz", http.StatusOK, `{"ok":true}`},
		{"health method", http.MethodPost, "/healthz", http.StatusMethodNotAllowed, ""},
		{"missing API route", http.MethodGet, "/api/missing", http.StatusNotFound, ""},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			response := httptest.NewRecorder()
			handler.ServeHTTP(response, httptest.NewRequest(tt.method, tt.path, nil))
			if response.Code != tt.status {
				t.Errorf("status = %d, want %d", response.Code, tt.status)
			}
			if tt.body != "" && strings.TrimSpace(response.Body.String()) != tt.body {
				t.Errorf("body = %q, want %q", response.Body, tt.body)
			}
		})
	}
}
