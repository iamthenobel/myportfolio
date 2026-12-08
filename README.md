# Emmanuel Agada portfolio upgrade

This React/Vite portfolio uses Supabase for published projects, notes, media, and contact request records. Netlify runs the contact function, which stores submissions and emails **emmanuel@hashee.space** through Resend.

## Supabase setup

1. Create a Supabase project and run [`supabase/schema.sql`](supabase/schema.sql) in its SQL Editor.
2. Create an Auth user for the portfolio administrator. In the Supabase dashboard, set the user's **app metadata** to `{"is_admin": true}`. Do not use user-editable metadata for this role.
3. Add the values in [`client/.env.example`](client/.env.example) to Netlify and a local `client/.env` for development. The browser publishable key is protected by row level security.

The previous public client environment included a browser-side admin password. It is removed from this version; rotate that old credential anywhere else it was reused. Git history may still contain earlier copies, so remove sensitive history separately if the repository needs a full secret purge.

## Email and Netlify setup

Set the values in [`.env.netlify.example`](.env.netlify.example) in Netlify's function environment. Verify a sender domain with Resend and set `CONTACT_FROM_EMAIL` to that domain. Never expose the service role or Resend key in a `VITE_` variable. Deploy from the repository root; `netlify.toml` sets the client build directory, function path, CSP, and response headers.

## Included

- Minimal responsive portfolio with animated artwork, hover and scroll reveals, reduced-motion support, selected work, about, services, notes, contact, and project brief sections.
- `/admin` dashboard using Supabase Auth, admin claims, RLS, blog/project editing, rich text formatting, and image uploads.
- Supabase tables and storage policies for `posts`, `projects`, `contact_requests`, and `portfolio-media`.
- Netlify security headers, canonical URL, lazy-loaded Unsplash images, and immutable asset caching.

Unsplash images are remote visual placeholders. Replace them and the portrait image with your project photography. Replace the LinkedIn URL in `client/src/App.jsx` with your profile URL.
