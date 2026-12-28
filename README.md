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
