import { createClient } from "npm:@supabase/supabase-js@2.45.4";
const env = (k: string) => Deno.env.get(k) ?? "";
const db = createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"));
const cors = { "Access-Control-Allow-Origin": env("SITE_URL").replace(/\/+$/, ""), "Access-Control-Allow-Headers": "apikey, content-type" };
const out = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
const FACTS = `Vision: to become a recognised digital skills and career-support academy that helps people gain practical skills and access employment. Values: quality, integrity, consistency, excellence, lifelong learning. Instagram @virtualu.academy, email virtual.uworld@gmail.com.
VIRTUAL-U is an online digital skills and career-support academy for beginners, graduates and job seekers. Motto: Learn. Earn. Work From Anywhere.
Six courses are planned; Video Editing and Graphic Design are named so far. Proposed duration 8 weeks. Students need a laptop or desktop, reliable internet and time for scheduled sessions.
Admission: apply online, review, decision with dates and fees, confirm place. Fees, dates and career-support packages are not confirmed.
Career support is a separate service for eligible paying students and external applicants; no job, interview or visa is guaranteed. Tutors apply on the Become a tutor page.`;
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: cors });
  try {
    const { messages } = await req.json();
    const clean = messages.slice(-8).map((m: any) => ({ role: m.role === "assistant" ? "assistant" : "user", content: String(m.content).slice(0, 800) }));
    while (clean[0]?.role === "assistant") clean.shift();
    const ip = (req.headers.get("x-forwarded-for") ?? "unknown").split(",")[0];
    const since = new Date(Date.now() - 86400000).toISOString();
    const count = () => db.from("chat_hits").select("*", { count: "exact", head: true }).gte("at", since);
    const [mine, all] = await Promise.all([count().eq("ip", ip), count()]);
    if ((mine.count ?? 0) >= 30 || (all.count ?? 0) >= 500) return out({ error: "Limit reached" }, 429);
    await db.from("chat_hits").insert({ ip });
    const { data: s } = await db.from("settings").select("key,value").in("key", ["whatsapp", "email", "instagram"]);
    const r = await fetch("https://api.anthropic.com/v1/messages", { method: "POST",
      headers: { "x-api-key": env("ANTHROPIC_API_KEY"), "anthropic-version": "2023-06-01", "content-type": "application/json" },
      body: JSON.stringify({ model: env("CHAT_MODEL") || "claude-haiku-5-5", max_tokens: 600, messages: clean,
        system: `You are customer care for VIRTUAL-U. Always be upbeat, encouraging and respectful; answer the question directly and suggest a helpful next step. Be warm and brief, in plain text, in the visitor's language. General questions about digital skills and job applications are welcome. For anything about VIRTUAL-U use only these facts and never invent prices, dates or policies; if unsure, send the person to the team.\n${FACTS}\nIf a question is deep, detailed, personal, about an individual application or payment, a complaint, or not covered by the facts, give what you safely can in one sentence and direct the person to WhatsApp: https://wa.me/2347072090139\nTeam contacts: ${JSON.stringify(s)}` }) });
    if (!r.ok) return out({ error: "Unavailable" }, 502);
    const j = await r.json();
    return out({ reply: j.content.filter((c: any) => c.type === "text").map((c: any) => c.text).join("") });
  } catch { return out({ error: "Invalid" }, 400); }
});
