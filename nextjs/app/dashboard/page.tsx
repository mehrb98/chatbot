"use client";

import { Button } from "@heroui/react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { Sidebar } from "@/components/sidebar/Sidebar";
import { apiFetch } from "@/lib/api";
import { createConversation, listConversations, type Conversation } from "@/lib/chat";

export default function DashboardPage() {
  const router = useRouter();
  const [conversations, setConversations] = useState<Conversation[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    listConversations()
      .then(setConversations)
      .catch(() => router.push("/login"))
      .finally(() => setLoading(false));
  }, [router]);

  const handleNewChat = async () => {
    const conversation = await createConversation("New conversation");
    router.push(`/chat/${conversation.id}`);
  };

  const handleLogout = async () => {
    await apiFetch("/api/v1/auth/logout", { method: "POST" });
    router.push("/login");
  };

  if (loading) {
    return <main className="p-6">Loading...</main>;
  }

  return (
    <div className="flex min-h-screen">
      <Sidebar.Root className="w-72">
        <Sidebar.Section title="Conversations">
          {conversations.map((c) => (
            <Sidebar.Item key={c.id} as="a" href={`/chat/${c.id}`}>
              {c.title}
            </Sidebar.Item>
          ))}
        </Sidebar.Section>
        <div className="mt-auto space-y-2 p-3">
          <Button variant="primary" className="w-full" onClick={handleNewChat}>
            New conversation
          </Button>
          <Button variant="secondary" className="w-full" onClick={handleLogout}>
            Log out
          </Button>
        </div>
      </Sidebar.Root>

      <main className="flex flex-1 flex-col items-center justify-center p-6">
        <h1 className="mb-4 text-2xl font-bold">Dashboard</h1>
        <p className="mb-6 text-neutral-600">Select a conversation or start a new one.</p>
        <Button variant="primary" onClick={handleNewChat}>
          Start chatting
        </Button>
        <Link href="/" className="mt-4 text-sm underline">
          Back to home
        </Link>
      </main>
    </div>
  );
}
