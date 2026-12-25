# First-Project

Looseleaf is a simple public article site. Visitors can read published articles; signed-in writers can publish articles with images and maintain a profile.

## Connect Supabase

The site is static and uses Supabase for accounts, public article data, and image storage.

1. Create a Supabase project on the free plan.
2. In the Supabase dashboard, open **SQL Editor**, paste in [`supabase-schema.sql`](supabase-schema.sql), and run it.
3. In **Project Settings → API**, copy the **Project URL** and the **publishable key** (or legacy **anon** key). Never use a `service_role` or secret key in this website.
4. In `index.html`, replace `YOUR_SUPABASE_PROJECT_URL` and `YOUR_SUPABASE_PUBLIC_ANON_KEY` with those two values.
5. Commit the changes to `main`. Vercel will redeploy the site.
6. In Supabase **Authentication → URL Configuration**, set the Site URL to your Vercel site URL. Then open the site, create an account, and confirm the email if Supabase asks.

Articles, profile details, and uploaded images are public. Account credentials are managed by Supabase. Each writer can edit their own profile and delete their own articles.
