import { apiFetch } from "./api";

export interface Message {
  id?: number;
  role: "user" | "assistant" | "system" | "tool";
  content: string;
  tool_calls?: Array<Record<string, unknown>>;
  created_at?: string;
  streaming?: boolean;
}

export interface Conversation {
  id: number;
  title: string;
  status: string;
  organization_id: number;
  messages?: Message[];
}

export async function listConversations(): Promise<Conversation[]> {
  const res = await apiFetch<Conversation[]>("/api/v1/conversations");
  return res.data || [];
}

export async function getConversation(id: number): Promise<Conversation> {
  const res = await apiFetch<Conversation>(`/api/v1/conversations/${id}`);
  return res.data!;
}

export async function createConversation(title?: string): Promise<Conversation> {
  const res = await apiFetch<Conversation>("/api/v1/conversations", {
    method: "POST",
    body: JSON.stringify({ title }),
  });
  return res.data!;
}

export async function sendMessage(conversationId: number, content: string): Promise<Message> {
  const res = await apiFetch<Message>(`/api/v1/conversations/${conversationId}/messages`, {
    method: "POST",
    body: JSON.stringify({ content }),
  });
  return res.data!;
}
