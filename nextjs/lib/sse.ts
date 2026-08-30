export type SSEHandler = (event: string, data: Record<string, unknown>) => void;

export async function connectSSE(
  url: string,
  onEvent: SSEHandler,
  onError?: (error: Error) => void
): Promise<() => void> {
  const response = await fetch(url, {
    credentials: "include",
    headers: { Accept: "text/event-stream" },
  });

  if (!response.ok || !response.body) {
    throw new Error(`SSE connection failed: ${response.status}`);
  }

  const reader = response.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  let currentEvent = "message";
  let cancelled = false;

  const process = async () => {
    try {
      while (!cancelled) {
        const { done, value } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split("\n");
        buffer = lines.pop() || "";

        for (const line of lines) {
          if (line.startsWith("event:")) {
            currentEvent = line.slice(6).trim();
          } else if (line.startsWith("data:")) {
            const raw = line.slice(5).trim();
            try {
              const data = JSON.parse(raw) as Record<string, unknown>;
              onEvent(currentEvent, data);
            } catch {
              onEvent(currentEvent, { content: raw });
            }
          }
        }
      }
    } catch (err) {
      if (!cancelled) {
        onError?.(err instanceof Error ? err : new Error(String(err)));
      }
    }
  };

  process();

  return () => {
    cancelled = true;
    reader.cancel();
  };
}
