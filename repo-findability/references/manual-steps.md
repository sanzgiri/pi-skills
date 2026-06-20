# Instructions for manual & asset-dependent items

These are the items the agent **cannot fully complete itself** (they need the user's
logged-in accounts, a human action in a web UI, or an asset only the user can
provide). When running the skill, **paste the relevant section to the user** with
the real values (URL, repo, sitemap) filled in. Ordered by impact.

Throughout, substitute:
- `<SITE_URL>` — the live site, e.g. `https://tools-for-thinking.netlify.app`
- `<REPO>` — `owner/name`, e.g. `sanzgiri/thinking_tools`

---

## 3. README screenshot (agent adds structure; user supplies the image)

The agent adds the `![screenshot](docs/screenshot.png)` slot and tech-stack/demo
lines. The user provides the image:

1. Open the live site in a browser at a clean width (~1280px).
2. Take a screenshot of the homepage (macOS: `Cmd+Shift+4`; or full window `Cmd+Shift+4` then `Space`).
3. Save it to the repo at `docs/screenshot.png` (create the `docs/` folder).
4. Commit & push: `git add docs/screenshot.png && git commit -m "Add screenshot" && git push`.
5. Confirm it renders on the repo's GitHub page.

Tip: keep it < ~1 MB; a 1600px-wide PNG/JPG is plenty.

---

## 4. Pin the repo on your GitHub profile (manual — no API)

1. Go to your profile: `https://github.com/<your-username>`.
2. In the **Popular repositories** area, click **Customize your pins**.
3. Check the repo(s) you want pinned (up to 6), then **Save pins**.

There is no `gh`/API command for pins — this must be done in the web UI.

---

## 5. Google Search Console — submit the sitemap (highest ROI, manual)

This requires being logged into the Google account that should own the property.

1. Go to https://search.google.com/search-console and sign in.
2. **Add property** → choose **URL prefix**, enter `<SITE_URL>` → **Continue**.
3. **Verify ownership.** Easiest for most hosts: the **HTML tag** method —
   Google gives a `<meta name="google-site-verification" content="...">` tag.
   - The agent can add this tag to the site's `<head>` (root layout / `index.html`) if you paste the content value back. Then redeploy and click **Verify**.
   - Alternatives: DNS TXT record (for a custom domain), or HTML file upload.
4. After verification, open **Sitemaps** (left nav) → under "Add a new sitemap"
   enter `sitemap.xml` → **Submit**. (Full URL: `<SITE_URL>/sitemap.xml`.)
5. Status should become **Success** within minutes–days; indexing follows.

> Custom domain? Prefer the **Domain** property type + DNS verification so all
> subpaths/subdomains are covered.

---

## 6. Bing Webmaster Tools — submit the sitemap (manual)

1. Go to https://www.bing.com/webmasters and sign in (Microsoft account).
2. Fastest path: **Import** your site directly **from Google Search Console**
   (one click, carries over verification + sitemap). Otherwise **Add a site**
   manually and verify (meta tag / DNS / XML file — same options as Google).
3. If added manually: **Sitemaps** → **Submit sitemap** → `<SITE_URL>/sitemap.xml`.

---

## 7. Backlinks / distribution (manual — your accounts & voice)

Organic backlinks move search ranking more than on-page tweaks. The agent can
**draft the post copy**; you post it. High-value venues:

- **Hacker News** — "Show HN: <one-line description> (<SITE_URL>)". Post, then add
  a first comment explaining motivation and tech.
- **Reddit** — subreddits matching the topic (read each sub's self-promo rules first).
- **dev.to / Hashnode / Medium** — a short "I built X" write-up linking the site + repo.
- **Communities** — relevant Discord/Slack/forums; your own blog and social profiles.
- Link the site from your GitHub profile README and portfolio.

Drafting tip the agent should offer: produce a title + 2–3 sentence body tailored
to each venue, plus a suggested first comment for HN.

---

## 8. Custom OG image + analytics

### OG image (agent wires metadata; user supplies the image)
1. Create a **1200×630 PNG** (title + a visual; tools: Figma, Canva, or an OG-image generator).
2. Save it where the framework serves static files at the root:
   - Next.js / most: `public/og.png` (served at `/og.png`).
3. Confirm the metadata references it (the agent sets `openGraph.images` / `twitter.images` to `/og.png`).
4. Redeploy, then test the preview with:
   - https://www.opengraph.xyz/ or the platform's card validators
   - X/Twitter and LinkedIn post composers (paste the URL).

### Analytics (agent can fully add once you choose a provider)
Pick one and give the agent the ID/domain; the agent wires it in:
- **Plausible** (privacy-friendly, paid): add the script tag with your `data-domain`.
- **Netlify / Vercel Analytics**: enable in the provider dashboard (no code) or add the provider's analytics package.
- **Umami / GoatCounter**: self-host or hosted; add the script snippet.

Then redeploy and confirm hits register in the provider dashboard.
