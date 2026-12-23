import { useQuery } from "@tanstack/react-query";

import { getHealth } from "../lib/api/client";

export function StatusPage() {
  const health = useQuery({
    queryKey: ["health"],
    queryFn: ({ signal }) => getHealth(signal),
    retry: false,
  });

  return (
    <main className="mx-auto max-w-xl p-8">
      <h1 className="text-2xl font-semibold">{document.title}</h1>
      <p className="mt-3 text-slate-700" role="status">
        {health.isPending
          ? "Checking the API…"
          : health.data?.ok
            ? "API is running."
            : "API is unavailable."}
      </p>
    </main>
  );
}
