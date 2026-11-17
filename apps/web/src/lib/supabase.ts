import { createClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

export function getSupabaseBrowserClient() {
  if (!url || !anonKey) throw new Error("Missing Supabase environment variables. Copy .env.example to .env.local and fill in your project values.");
  return createClient(url, anonKey);
}
