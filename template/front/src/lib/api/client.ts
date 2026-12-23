import createClient from "openapi-fetch";

import type { paths } from "./generated";

const client = createClient<paths>();

export async function getHealth(signal: AbortSignal) {
  const { data, response } = await client.GET("/healthz", { signal });
  if (!data) {
    throw new Error(`Health check failed (${response.status})`);
  }
  return data;
}
