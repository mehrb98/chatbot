"use client";

import { Alert, Button } from "@heroui/react";
import { MessageInput } from "./MessageInput";
import { MessageList } from "./MessageList";
import { useChat } from "@/hooks/useChat";
import { type Message as MessageType } from "@/lib/chat";

interface ChatWindowProps {
  conversationId: number;
  initialMessages?: MessageType[];
  title?: string;
}

export function ChatWindow({ conversationId, initialMessages = [], title }: ChatWindowProps) {
  const { messages, isStreaming, error, send, setError } = useChat(conversationId, initialMessages);

  return (
    <div data-slot="chat-window" className="flex h-full flex-col">
      {title && (
        <header className="border-b border-neutral-200 px-4 py-3 dark:border-neutral-800">
          <h1 className="text-lg font-semibold">{title}</h1>
        </header>
      )}

      <MessageList messages={messages} />

      {error && (
        <div className="px-4 pb-2">
          <Alert status="danger">
            <Alert.Content>
              <Alert.Title>Stream error</Alert.Title>
              <Alert.Description>{error}</Alert.Description>
              
              <Button className="mt-2" size="sm" variant="danger" onPress={() => setError(null)}>
                Dismiss
              </Button>
              
            </Alert.Content>
          </Alert>
        </div>
      )}

      <MessageInput onSend={send} disabled={isStreaming} />
    </div>
  );
}
