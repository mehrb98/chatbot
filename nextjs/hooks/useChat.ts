"use client";

import { useCallback, useState } from "react";
import { API_URL } from "@/lib/api";
import { sendMessage, type Message } from "@/lib/chat";
import { connectSSE } from "@/lib/sse";

export function useChat(conversationId: number, initialMessages: Message[] = []) {
  const [messages, setMessages] = useState<Message[]>(initialMessages);
  const [isStreaming, setIsStreaming] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const appendToken = useCallback((token: string) => {
    setMessages((prev) => {
      const last = prev[prev.length - 1];
      if (last?.streaming) {
        return [
          ...prev.slice(0, -1),
          { ...last, content: last.content + token },
        ];
      }
      return [...prev, { role: "assistant", content: token, streaming: true }];
    });
  }, []);

  const send = useCallback(
    async (content: string) => {
      setError(null);
      const userMessage: Message = { role: "user", content };
      setMessages((prev) => [...prev, userMessage]);
      setIsStreaming(true);

      try {
        await sendMessage(conversationId, content);

        const disconnect = await connectSSE(
          `${API_URL}/api/v1/conversations/${conversationId}/messages/stream`,
          (event, data) => {
            if (event === "token") {
              appendToken(String(data.content || ""));
            } else if (event === "done") {
              setMessages((prev) =>
                prev.map((m) => (m.streaming ? { ...m, streaming: false } : m))
              );
              setIsStreaming(false);
            } else if (event === "error") {
              setError(String(data.message || "Stream error"));
              setIsStreaming(false);
            }
          },
          (err) => {
            setError(err.message);
            setIsStreaming(false);
          }
        );

        return disconnect;
      } catch (err) {
        setError(err instanceof Error ? err.message : "Failed to send message");
        setIsStreaming(false);
      }
    },
    [conversationId, appendToken]
  );

  return { messages, isStreaming, error, send, setError };
}
