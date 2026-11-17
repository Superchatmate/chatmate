"use client";
import Link from "next/link";
import { FormEvent, useState } from "react";
import { getSupabaseBrowserClient } from "@/lib/supabase";

export default function LoginPage() {
  const [email,setEmail] = useState(""); const [message,setMessage] = useState(""); const [busy,setBusy] = useState(false);
  async function submit(e:FormEvent) { e.preventDefault(); setBusy(true); setMessage(""); try { const supabase=getSupabaseBrowserClient(); const {error}=await supabase.auth.signInWithOtp({email, options:{emailRedirectTo: `${window.location.origin}/auth/callback`}}); if(error) throw error; setMessage("Check your email for your secure sign-in link."); } catch(err) { setMessage(err instanceof Error ? err.message : "Unable to sign in."); } finally { setBusy(false); } }
  return <main className="grid min-h-screen place-items-center px-5"><div className="w-full max-w-md rounded-3xl border border-slate-100 bg-white p-8 shadow-soft"><Link href="/" className="font-black">chatmate</Link><h1 className="mt-8 text-3xl font-semibold tracking-tight">Welcome back</h1><p className="mt-2 text-sm text-slate-500">Sign in with the email linked to your username.</p><form onSubmit={submit} className="mt-7 space-y-4"><label className="block text-sm font-medium">Email address<input required type="email" value={email} onChange={e=>setEmail(e.target.value)} className="mt-2 w-full rounded-xl border border-slate-200 px-4 py-3 outline-none focus:border-emerald-500" placeholder="you@example.com"/></label><button disabled={busy} className="w-full rounded-full bg-ink px-5 py-3.5 text-sm font-semibold text-white disabled:opacity-50">{busy?"Sending link…":"Email me a sign-in link"}</button></form>{message&&<p role="status" className="mt-4 rounded-xl bg-emerald-50 p-3 text-sm text-emerald-800">{message}</p>}<p className="mt-6 text-sm text-slate-500">New to Chatmate? <Link className="font-semibold text-emerald-700" href="/signup">Create an account</Link></p></div></main>;
}
