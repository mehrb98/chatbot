"use client";

import { Button, TextArea, Tooltip } from "@heroui/react";
import { useState, type FormEvent, type KeyboardEvent } from "react";

interface MessageInputProps {
  onSend: (content: string) => void;
  disabled?: boolean;
}

export function MessageInput({ onSend, disabled }: MessageInputProps) {
  const [content, setContent] = useState("");

  const submit = () => {
    const trimmed = content.trim();
    if (!trimmed || disabled) return;
    onSend(trimmed);
    setContent("");
  };

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    submit();
  };

  const handleKeyDown = (e: KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault();
      submit();
    }
  };

  return (
    <form
      data-slot="message-input"
      onSubmit={handleSubmit}
      className="flex items-end gap-2 border-t border-neutral-200 p-4 dark:border-neutral-800"
    >
      <TextArea
        value={content}
        onChange={(e) => setContent(e.target.value)}
        onKeyDown={handleKeyDown}
        placeholder="Type a message..."
        disabled={disabled}
        className="flex-1"
        rows={2}
      />
      <Tooltip delay={0}>
        <Button type="submit" variant="primary" isDisabled={disabled || !content.trim()}>
          {disabled ? "Streaming..." : "Send"}
        </Button>
        <Tooltip.Content>
          <p>Enter to send, Shift+Enter for new line</p>
        </Tooltip.Content>
      </Tooltip>
    </form>
  );
}
