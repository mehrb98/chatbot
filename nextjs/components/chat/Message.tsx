"use client";

import { Chip } from "@heroui/react";
import { type Message as MessageType } from "@/lib/chat";

interface MessageProps {
  message: MessageType;
}

export function Message({ message }: MessageProps) {
  const roleLabel =
    message.role === "tool"
      ? "Tool"
      : message.role === "assistant"
        ? "Assistant"
        : message.role === "user"
          ? "You"
          : "System";

  return (
    <div
      data-slot="message"
      data-role={message.role}
      className="max-w-[80%] rounded-2xl px-4 py-3 text-sm"
      aria-live={message.streaming ? "polite" : undefined}
    >
      <div className="mb-1 flex items-center gap-2">
        <Chip size="sm" variant="secondary">
          <Chip.Label>{roleLabel}</Chip.Label>
        </Chip>
        
        {message.tool_calls && message.tool_calls.length > 0 && (
          <Chip size="sm" variant="soft" color="accent">
            <Chip.Label>{message.tool_calls.length} tool call(s)</Chip.Label>
          </Chip>
        )}
      </div>
      
      <p className="whitespace-pre-wrap">
        {message.content}
        {message.streaming && <span className="ml-1 animate-pulse">▍</span>}
      </p>
      
    </div>
  );
}
