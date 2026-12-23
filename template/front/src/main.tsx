import { QueryClient, QueryClientProvider } from "@tanstack/react-query";
import { createRoot } from "react-dom/client";

import { StatusPage } from "./routes";
import "./styles.css";

const root = document.getElementById("root");
if (!root) {
  throw new Error("Missing application root");
}

createRoot(root).render(
  <QueryClientProvider client={new QueryClient()}>
    <StatusPage />
  </QueryClientProvider>,
);
