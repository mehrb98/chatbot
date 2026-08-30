"use client";

import { Chip } from "@heroui/react";
import Link from "next/link";
import { useEffect, useState } from "react";
import { API_URL } from "@/lib/api";

interface ServiceHealth {
  name: string;
  status: "ok" | "error" | "loading";
}

export default function HomePage() {
  const [services, setServices] = useState<ServiceHealth[]>([
    { name: "Rails API", status: "loading" },
    { name: "AI Service", status: "loading" },
    { name: "Next.js", status: "ok" },
  ]);

  useEffect(() => {
    const check = async (name: string, url: string, index: number) => {
      try {
        const res = await fetch(url);
        const ok = res.ok;
        setServices((prev) => {
          const next = [...prev];
          next[index] = { name, status: ok ? "ok" : "error" };
          return next;
        });
      } catch {
        setServices((prev) => {
          const next = [...prev];
          next[index] = { name, status: "error" };
          return next;
        });
      }
    };

    check("Rails API", `${API_URL}/health`, 0);
    check("AI Service", "http://localhost:8000/health", 1);
  }, []);

  return (
    <main className="flex min-h-screen flex-col items-center justify-center gap-6 p-8">
      <h1 className="text-4xl font-bold">AI Chatbot Platform</h1>
      <p className="max-w-xl text-center text-neutral-600">
        Production-grade chatbot with Next.js, Rails API, and Python LangGraph AI service.
      </p>

      <div className="flex gap-3">
        {services.map((s) => (
          <Chip
            key={s.name}
            color={s.status === "ok" ? "success" : s.status === "loading" ? "default" : "danger"}
            variant="primary"
          >
            <Chip.Label>{s.name}: {s.status}</Chip.Label>
          </Chip>
        ))}
      </div>

      <div className="flex gap-4">
        <Link href="/login" className="rounded-lg bg-primary px-4 py-2 text-white">
          Sign in
        </Link>
        <Link href="/register" className="rounded-lg border px-4 py-2">
          Register
        </Link>
        <Link href="/dashboard" className="rounded-lg border px-4 py-2">
          Dashboard
        </Link>
      </div>
    </main>
  );
}
