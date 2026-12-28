import { createClient } from "npm:@supabase/supabase-js@2.45.4";
const env = (k: string) => Deno.env.get(k) ?? "";
const db = createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"));
const cors = { "Access-Control-Allow-Origin": env("SITE_URL").replace(/\/+$/, ""), "Access-Control-Allow-Headers": "apikey, content-type" };
const out = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: cors });
  try {
    const { kind, data, token } = await req.json();
    if (!["application", "enquiry", "expression of interest", "testimonial"].includes(kind) || !data || JSON.stringify(data).length > 6000) return out({ error: "Invalid" }, 400);
    const check = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body: new URLSearchParams({ secret: env("TURNSTILE_SECRET_KEY"), response: token ?? "" }) });
    if (!(await check.json()).success) return out({ error: "Spam check failed" }, 403);
    const { error } = await db.from("submissions").insert({ kind, data });
    if (error) return out({ error: "Not saved" }, 500);
    const mail = await fetch("https://api.resend.com/emails", { method: "POST", headers: { Authorization: `Bearer ${env("RESEND_API_KEY")}`, "Content-Type": "application/json" },
      body: JSON.stringify({ from: env("EMAIL_FROM"), to: env("ADMIN_EMAIL"), reply_to: data["Email"] ?? data["Email (not shown)"], subject: `New VIRTUAL-U ${kind}`, text: Object.entries(data).map(([k, v]) => `${k}: ${v}`).join("\n") }) }).catch(console.error);
    if (mail && !mail.ok) console.error("Email not sent", await mail.text());
    return out({ ok: true });
  } catch { return out({ error: "Invalid" }, 400); }
});
