import Link from "next/link";
import { ArrowUpRight, Heart, MessageCircle, Users, Shuffle, ShieldCheck, Sparkles } from "lucide-react";

const features = [
  { icon: Heart, title: "Find your people", text: "Discover profiles, share a like and make a match when the feeling is mutual." },
  { icon: MessageCircle, title: "Conversations that flow", text: "Keep up with your matches in simple, real-time private chats." },
  { icon: Shuffle, title: "A little spontaneity", text: "Meet someone new through text-first random chat, with skip and report controls." },
  { icon: Users, title: "Make it a group thing", text: "Create communities around the interests and things you love." }
];

export default function Home() {
  return <main className="min-h-screen overflow-hidden">
    <nav className="mx-auto flex max-w-7xl items-center justify-between px-6 py-6">
      <Link href="/" className="flex items-center gap-2 text-xl font-black tracking-tight"><span className="grid h-9 w-9 place-items-center rounded-xl bg-ink text-mint">c.</span> chatmate</Link>
      <div className="hidden items-center gap-8 text-sm text-slate-600 md:flex"><a href="#features">Features</a><a href="#safety">Your safety</a></div>
      <div className="flex gap-3"><Link href="/login" className="rounded-full px-4 py-2.5 text-sm font-semibold hover:bg-white">Log in</Link><Link href="/signup" className="rounded-full bg-ink px-5 py-2.5 text-sm font-semibold text-white shadow-soft">Join Chatmate <ArrowUpRight className="ml-1 inline" size={15}/></Link></div>
    </nav>

    <section className="mx-auto grid max-w-7xl items-center gap-12 px-6 pb-24 pt-16 md:grid-cols-[1.05fr_.95fr] md:pt-24">
      <div>
        <div className="mb-7 inline-flex items-center gap-2 rounded-full border border-emerald-100 bg-emerald-50 px-4 py-2 text-xs font-semibold text-emerald-800"><Sparkles size={14}/> A more human way to connect</div>
        <h1 className="max-w-2xl text-5xl font-semibold leading-[1.05] tracking-[-.055em] sm:text-6xl lg:text-7xl">Good people.<br/><span className="text-emerald-600">Great conversations.</span></h1>
        <p className="mt-7 max-w-lg text-lg leading-8 text-slate-500">Meet people who share your interests, find your next conversation and build connections at your own pace.</p>
        <div className="mt-9 flex flex-wrap gap-3"><Link href="/signup" className="rounded-full bg-ink px-7 py-4 text-sm font-semibold text-white shadow-soft">Create your free account <ArrowUpRight className="ml-2 inline" size={16}/></Link><a href="#features" className="rounded-full border border-slate-200 bg-white px-7 py-4 text-sm font-semibold">Explore features</a></div>
        <p className="mt-5 text-xs text-slate-400">Free to join · Your profile, your pace · Built with safety in mind</p>
      </div>
      <div className="relative mx-auto w-full max-w-xl">
        <div className="absolute -left-8 top-10 h-40 w-40 rounded-full bg-emerald-100 blur-3xl"/>
        <div className="absolute -right-4 bottom-0 h-48 w-48 rounded-full bg-violet-100 blur-3xl"/>
        <div className="relative rounded-[2rem] border border-white bg-white p-5 shadow-soft sm:p-7">
          <div className="flex items-center justify-between"><div><p className="text-xs font-semibold uppercase tracking-[.18em] text-slate-400">Your next connection</p><h2 className="mt-1 text-xl font-semibold">People to meet</h2></div><span className="rounded-full bg-emerald-50 px-3 py-1.5 text-xs font-semibold text-emerald-700">A fresh start</span></div>
          <div className="mt-6 grid grid-cols-2 gap-4">
            <div className="rounded-2xl bg-[#e9f3ed] p-4"><div className="grid aspect-[1.1] place-items-center rounded-xl bg-[#c6dfd0] text-5xl">🌿</div><p className="mt-3 font-semibold">Shared interests</p><p className="mt-1 text-xs text-slate-500">Start with what you love.</p></div>
            <div className="rounded-2xl bg-[#f1edfa] p-4"><div className="grid aspect-[1.1] place-items-center rounded-xl bg-[#dcd2ef] text-5xl">💬</div><p className="mt-3 font-semibold">Easy conversations</p><p className="mt-1 text-xs text-slate-500">Say hello when it feels right.</p></div>
          </div>
          <div className="mt-4 flex items-center gap-3 rounded-2xl bg-slate-50 p-4"><div className="grid h-11 w-11 place-items-center rounded-full bg-mint text-lg">✦</div><div className="flex-1"><p className="text-sm font-semibold">Your space to connect</p><p className="mt-1 text-xs text-slate-500">Discover · Match · Chat · Belong</p></div><Heart className="text-rose-400" size={20}/></div>
        </div>
      </div>
    </section>

    <section id="features" className="bg-white py-24"><div className="mx-auto max-w-7xl px-6"><p className="text-xs font-bold uppercase tracking-[.2em] text-emerald-700">Made for connection</p><h2 className="mt-4 max-w-xl text-4xl font-semibold tracking-tight">Everything you need to start a conversation.</h2><div className="mt-12 grid gap-5 sm:grid-cols-2 lg:grid-cols-4">{features.map(({icon:Icon,title,text})=><article key={title} className="rounded-3xl border border-slate-100 bg-[#fafbfc] p-6"><div className="grid h-11 w-11 place-items-center rounded-2xl bg-emerald-50 text-emerald-700"><Icon size={21}/></div><h3 className="mt-6 font-semibold">{title}</h3><p className="mt-2 text-sm leading-6 text-slate-500">{text}</p></article>)}</div></div></section>

    <section id="safety" className="mx-auto max-w-7xl px-6 py-20"><div className="flex flex-col gap-6 rounded-[2rem] bg-ink p-8 text-white sm:flex-row sm:items-center sm:justify-between sm:p-12"><div className="max-w-xl"><div className="flex items-center gap-2 text-mint"><ShieldCheck size={19}/><span className="text-xs font-bold uppercase tracking-[.18em]">Safety comes first</span></div><h2 className="mt-4 text-3xl font-semibold tracking-tight">Good connections need good boundaries.</h2><p className="mt-3 leading-7 text-slate-300">Blocking, reporting and thoughtful moderation are core parts of Chatmate—not afterthoughts.</p></div><Link href="/signup" className="w-fit rounded-full bg-mint px-6 py-3.5 text-sm font-bold text-ink">Get started <ArrowUpRight className="ml-2 inline" size={16}/></Link></div></section>
    <footer className="border-t border-slate-200 bg-white"><div className="mx-auto flex max-w-7xl flex-col gap-3 px-6 py-8 text-xs text-slate-400 sm:flex-row sm:justify-between"><span>© {new Date().getFullYear()} Chatmate. Made for better conversations.</span><span>Community guidelines · Privacy · Terms</span></div></footer>
  </main>;
}
