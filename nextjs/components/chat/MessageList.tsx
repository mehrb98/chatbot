"use client";

import { Message } from "./Message";
import { type Message as MessageType } from "@/lib/chat";

interface MessageListProps {
  messages: MessageType[];
}

export function MessageList({ messages }: MessageListProps) {
  return (
    <div
      role="log"
      data-slot="message-list"
      aria-label="Chat messages"
      className="flex flex-1 flex-col gap-4 overflow-y-auto p-4"
    >
      {messages.map((message, index) => (
        <Message key={message.id ?? `msg-${index}`} message={message} />
      ))}
    </div>
  );
}
