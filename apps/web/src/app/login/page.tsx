import type { Metadata } from "next";
import { login } from "@/features/auth/actions";
import { LoginForm } from "@/features/auth/login-form";

export const metadata: Metadata = { title: "ログイン" };

export default function LoginPage() {
  return (
    <main className="flex min-h-dvh items-center justify-center px-4 py-12">
      <div className="w-full max-w-sm rounded-xl border border-slate-200 bg-white p-8 shadow-xs">
        <p className="text-sm text-slate-600">Customer Reliability Platform</p>
        <h1 className="mt-1 mb-6 text-xl font-semibold">ログイン</h1>
        <LoginForm action={login} />
      </div>
    </main>
  );
}
