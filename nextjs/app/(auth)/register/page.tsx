"use client";

import { Button, Input, Label, TextField } from "@heroui/react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";
import { apiFetch } from "@/lib/api";

export default function RegisterPage() {
  const router = useRouter();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [orgName, setOrgName] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);
    try {
      await apiFetch("/api/v1/auth/register", {
        method: "POST",
        body: JSON.stringify({ email, password, org_name: orgName }),
      });
      router.push("/dashboard");
    } catch (err) {
      setError(err instanceof Error ? err.message : "Registration failed");
    } finally {
      setLoading(false);
    }
  };

  return (
    <main className="flex min-h-screen items-center justify-center p-6">
      <form onSubmit={handleSubmit} className="w-full max-w-md space-y-4 rounded-2xl border p-6">
        <h1 className="text-2xl font-bold">Create account</h1>
        <TextField isRequired name="org_name" value={orgName} onChange={setOrgName}>
          <Label>Organization</Label>
          <Input placeholder="Acme Corp" />
        </TextField>
        <TextField isRequired name="email" type="email" value={email} onChange={setEmail}>
          <Label>Email</Label>
          <Input placeholder="you@example.com" />
        </TextField>
        <TextField isRequired name="password" type="password" value={password} onChange={setPassword}>
          <Label>Password</Label>
          <Input placeholder="••••••••" />
        </TextField>
        {error && <p className="text-sm text-red-600">{error}</p>}
        <Button type="submit" variant="primary" fullWidth isDisabled={loading}>
          {loading ? "Creating..." : "Register"}
        </Button>
        <p className="text-center text-sm">
          Already have an account? <Link href="/login" className="underline">Sign in</Link>
        </p>
      </form>
    </main>
  );
}
