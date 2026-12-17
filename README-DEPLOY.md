# PRODUCT LAB — Deploy & Cloud Sync Setup

This is a static website. Netlify hosts the site; Supabase provides sign-in and private cross-device data sync.

## What this setup gives you

- A live `*.netlify.app` website you can open on desktop, tablet, and phone.
- Email/password account access through Supabase Auth.
- Learning data stored in a private Supabase row tied to your account.
- The same account can be used on multiple devices.
- A local browser copy remains available as a fallback.

**Important sync limitation:** PRODUCT LAB currently synchronizes the complete learning workspace as one saved state. It is designed for one person and normal sequential use, not simultaneous editing on multiple devices. Avoid editing the same workspace on two devices at the same time. Keep using Settings → Export full backup (JSON) for periodic independent backups.

## Step 1 — Create your Supabase project

1. Open https://supabase.com/ and create a project.
2. Save the database password somewhere secure; PRODUCT LAB does not need it.
3. Open **SQL Editor** in your Supabase project.
4. Open `supabase-schema.sql` from this folder, copy the entire file, paste it into the SQL Editor, and run it.
5. Confirm that the `public.product_lab_state` table exists under **Table Editor**.

The SQL enables Row Level Security and gives authenticated users permission to read and write only the row whose `user_id` matches their authenticated user ID.

## Step 2 — Add your Supabase public browser configuration

1. In Supabase, open your project **Connect** panel or **Project Settings → API Keys**.
2. Copy the **Project URL**.
3. Copy the **Publishable key** (usually starts with `sb_publishable_`) or the legacy `anon` public key.
4. Open `config.js` in a text editor.
5. Replace the two placeholders:

```js
window.PRODUCT_LAB_CONFIG = {
  supabaseUrl: "https://YOUR-PROJECT.supabase.co",
  supabaseAnonKey: "sb_publishable_YOUR_PUBLIC_KEY"
};
```

Use your real values. Keep the quotation marks. Save the file.

**Never use a Supabase `service_role` or secret key in `config.js`.** Browser keys are visible to visitors by design; the database RLS policies are what protect each user's data. Do not remove or disable those policies.

## Step 3 — Deploy the website with Netlify Drop

1. Extract the `product_lab` folder if you downloaded a ZIP.
2. Sign in at https://app.netlify.com/ (or create a free account).
3. Open https://app.netlify.com/drop.
4. Drag the entire `product_lab` folder — not just `index.html` — onto the drop area.
5. Netlify will publish the site and give you a URL ending in `.netlify.app`.
6. In the Netlify site dashboard, use **Site configuration / Domain management** to rename the site if you want a cleaner URL.

The site URL is public. The account sign-in screen protects access to your personal learning data; do not share your account password.

## Step 4 — Configure Supabase Auth for the deployed URL

1. Copy your new Netlify URL, for example `https://your-product-lab.netlify.app`.
2. In Supabase, open **Authentication → URL Configuration**.
3. Set **Site URL** to your Netlify URL.
4. Add the same URL to **Redirect URLs** if you later enable email-link or OAuth sign-in.
5. In **Authentication → Providers**, ensure Email is enabled.

For password sign-in, the app uses the Supabase email/password authentication method. If email confirmation is enabled, create your account, confirm the email using the message Supabase sends, then return to PRODUCT LAB and sign in. Keep email confirmation enabled for better account security.

## Step 5 — Sign in and verify cloud sync

1. Open your Netlify URL.
2. Create an account with your email and a strong unique password.
3. If asked, confirm your email, then sign in.
4. PRODUCT LAB uploads the current browser workspace to your private account if no cloud backup exists yet.
5. The cloud icon in the top bar shows the sync state. A green dot means the most recent save synced successfully.
6. Open the same Netlify URL on another device and sign in with the same account. Your lessons, notes, assignments, projects, flashcards, and learning history will load from the cloud.

## Step 6 — Updating the website later

When you edit the website:

1. Keep the whole `product_lab` folder together.
2. Drag the updated folder to the production deploy area on your Netlify site, or connect a Git repository for automatic deployments.
3. If you change `config.js`, redeploy the folder so every device receives the same project configuration.

## Troubleshooting

- **The page stays on the sign-in screen:** check that the Supabase URL and publishable/anon key in `config.js` are correct, then redeploy.
- **Login works but sync fails:** make sure `supabase-schema.sql` ran successfully and that RLS is enabled on `product_lab_state`.
- **Email confirmation does not arrive:** check spam and the Supabase Auth email settings. You can temporarily configure email confirmation according to your own security preference, but do not disable RLS.
- **One device does not show recent edits:** check the cloud icon, ensure that device is online, and press Sync now from the cloud menu.
- **You need to move or restore your data:** use Settings → Export full backup (JSON). Keep a backup before changing accounts or resetting browser data.

## Privacy and security notes

- The hosted front-end files are publicly downloadable. Do not put passwords, database credentials, service-role keys, or private API secrets in them.
- Your learning data is stored in Supabase and protected by the included row-level security policies.
- Anyone can reach the public website URL, but they must authenticate to access the cloud workspace.
- This is a personal learning tool, not a certified backup or enterprise-grade multi-user collaboration platform.
