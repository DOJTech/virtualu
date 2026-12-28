# VIRTUAL-U website

## Setup
1. Supabase: create a project. Run supabase/setup.sql. Add your user under Authentication > Users, then run the last line of the SQL with your email. Turn off new user sign-ups.
2. GitHub: create a repository and upload the CONTENTS of this folder.
3. Netlify: Add new site > Import from GitHub. Add the two variables below, then deploy.
4. Open yoursite/admin.html to sign in, add contacts and replace pictures.

## Variables
| Where | Name | Value |
|---|---|---|
| Netlify | SUPABASE_URL | Supabase > Project Settings > API > Project URL |
| Netlify | SUPABASE_ANON_KEY | Same page: anon or publishable key |
| Render | none | Render is not needed |
| GitHub | none | Netlify builds from the repository |
| Supabase | none | Only the SQL and your admin user |

Never put the service_role or secret key, or the database password, in Netlify, GitHub or the site.

## Chat, spam protection, email alerts, testimonials
1. Run supabase/02_update.sql.
2. Netlify: add TURNSTILE_SITE_KEY, then redeploy.
3. Supabase > Edge Functions > Secrets: TURNSTILE_SECRET_KEY, RESEND_API_KEY, EMAIL_FROM, ADMIN_EMAIL, ANTHROPIC_API_KEY, SITE_URL (your exact site address, no trailing slash). CHAT_MODEL is optional.
4. Deploy: supabase functions deploy submit ; supabase functions deploy chat (JWT verification off, see config.toml).
5. Set a monthly spend limit on your Anthropic account. Say in your privacy notice that chat messages are processed by Anthropic.
