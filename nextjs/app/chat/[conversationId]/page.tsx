"use client";

import { Trash } from "lucide-react";
import { Button } from "@heroui/react";
import { useEffect, useState } from "react";
import { Sidebar } from "@/components/sidebar/Sidebar";
import { useParams, useRouter } from "next/navigation";
import { ChatWindow } from "@/components/chat/ChatWindow";
import { getConversation, listConversations, type Conversation } from "@/lib/chat";

export default function ChatPage() {
  const params = useParams();
  const router = useRouter();
  const conversationId = Number(params.conversationId);
  const [conversations, setConversations] = useState<Conversation[]>([]);
  const [conversation, setConversation] = useState<Conversation | null>(null);

  useEffect(() => {
    Promise.all([getConversation(conversationId), listConversations()])
      .then(([conv, list]) => {
        setConversation(conv);
        setConversations(list);
      })
      .catch(() => router.push("/login"));
  }, [conversationId, router]);

  if (!conversation) {
    return <main className="p-6">Loading conversation...</main>;
  }

  return (
    <div className="flex h-screen">
      <Sidebar.Root className="w-72">
        <Sidebar.Section title="Conversations">
          {conversations.map((c) => (
            <Sidebar.Item
              key={c.id}
              as="a"
              href={`/chat/${c.id}`}
              active={c.id === conversationId}
            >
              {c.title}
              
              <Button variant="secondary" className="w-full" onClick={() => router.push("/dashboard")}>
                <Trash className="w-4 h-4" />
              </Button>
              
            </Sidebar.Item>
          ))}
        </Sidebar.Section>
        <div className="p-3">
          <Button variant="secondary" className="w-full" onClick={() => router.push("/dashboard")}>
            Dashboard
          </Button>
        </div>
      </Sidebar.Root>

      <div className="flex flex-1 flex-col">
        <ChatWindow
          conversationId={conversationId}
          initialMessages={conversation.messages || []}
          title={conversation.title}
        />
      </div>
    </div>
  );
}
