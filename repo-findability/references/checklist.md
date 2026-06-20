# Findability Checklist & Snippets

Work top-to-bottom. Items are ordered by impact.

## Audit checklist

### Deployed site (search-engine surface)
- [ ] `sitemap.xml` exists, resolves at `/sitemap.xml`, and lists **every** indexable URL with the **real** domain
- [ ] `robots.txt` exists, allows crawling, and references the sitemap
- [ ] Each page has a unique `<title>` and `meta description`
- [ ] Site-wide `metadataBase` / canonical URL set to the deployed domain (not localhost)
- [ ] OpenGraph tags (`og:title`, `og:description`, `og:url`, `og:image`)
- [ ] Twitter card tags (`twitter:card`, `twitter:title`, `twitter:description`)
- [ ] (Optional) 1200×630 OG image for rich social previews
- [ ] **Footer signature** present on every page, approved by the user, links resolve (see snippet below)
- [ ] Content is server-rendered or prerendered (SPAs index poorly)

### GitHub repo (developer discovery)
- [ ] 5–12 relevant **topics**

### The 8 cross-cutting / manual high-impact items
- [ ] 1. **License** file exists (e.g. MIT)
- [ ] 2. **Description + website field** set, keyword-rich, points to live URL
- [ ] 3. **README** polish: value prop, screenshot/GIF, demo link, tech stack
- [ ] 4. Repo **pinned** on the GitHub profile *(manual)*
- [ ] 5. Sitemap submitted to **Google Search Console** *(manual, highest ROI)*
- [ ] 6. Sitemap submitted to **Bing Webmaster Tools** *(manual)*
- [ ] 7. **Backlinks / distribution**: subreddits, Show HN, dev.to, communities
- [ ] 8. **Custom OG image** + optional **analytics** (Plausible / provider analytics)

---

## Next.js (App Router) snippets

Set `SITE_URL` to the real deployed/custom domain in each file.

### `app/sitemap.ts`
```ts
import type { MetadataRoute } from 'next';
// import your data source for dynamic routes

const SITE_URL = 'https://example.com';

export default function sitemap(): MetadataRoute.Sitemap {
  const dynamicPages: MetadataRoute.Sitemap = /* items */ [].map((item: any) => ({
    url: `${SITE_URL}/path/${item.slug}`,
    changeFrequency: 'monthly',
    priority: 0.8,
  }));

  return [
    { url: SITE_URL, changeFrequency: 'weekly', priority: 1 },
    ...dynamicPages,
  ];
}
```

### `app/robots.ts`
```ts
import type { MetadataRoute } from 'next';

const SITE_URL = 'https://example.com';

export default function robots(): MetadataRoute.Robots {
  return {
    rules: { userAgent: '*', allow: '/' },
    sitemap: `${SITE_URL}/sitemap.xml`,
  };
}
```

### `app/layout.tsx` metadata
```ts
import type { Metadata } from 'next';

const SITE_URL = 'https://example.com';

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: { default: 'Site Name', template: '%s — Site Name' },
  description: 'Concise, keyword-rich description of the site.',
  keywords: ['keyword one', 'keyword two'],
  alternates: { canonical: '/' },
  openGraph: {
    type: 'website',
    siteName: 'Site Name',
    url: SITE_URL,
    title: 'Site Name',
    description: 'Concise description for social previews.',
    // images: ['/og.png'], // 1200×630 in /public
  },
  twitter: {
    card: 'summary_large_image',
    title: 'Site Name',
    description: 'Concise description for social previews.',
    // images: ['/og.png'],
  },
};
```

### Dynamic route segment — per-page SEO
```ts
export async function generateMetadata(
  { params }: { params: Promise<{ slug: string }> }
): Promise<Metadata> {
  const { slug } = await params;
  const item = getItemBySlug(slug);
  if (!item) return { title: 'Not found' };
  const title = item.name;            // title template appends the site name
  const description = item.summary;
  return { title, description, openGraph: { title, description } };
}
```

---

## Footer signature snippet

Template: `Created by {AUTHOR} · {LABEL_1} ({URL_1}) · {LABEL_2} ({URL_2})`. Add it once in the shared footer/layout. Verify both URLs return 200 and get user approval first.

React / JSX (in a shared footer):
```jsx
<p className={styles.signature}>
  Created by Ashutosh Sanzgiri{' '}&middot;{' '}
  <a href="https://sanzgiri.github.io/portfolio/" target="_blank" rel="noopener noreferrer">Portfolio</a>{' '}&middot;{' '}
  <a href="https://github.com/OWNER/REPO" target="_blank" rel="noopener noreferrer">Source</a>
</p>
```

Plain HTML:
```html
<p class="signature">
  Created by Ashutosh Sanzgiri &middot;
  <a href="https://sanzgiri.github.io/portfolio/">Portfolio</a> &middot;
  <a href="https://github.com/OWNER/REPO">Source</a>
</p>
```

Style it subordinate to the rest of the footer (muted color, ~0.8rem, links in the accent color).

---

## Static site (Vite SPA / plain HTML)

Place these in the published output (e.g. `public/`), and put OG/meta in `index.html`.

### `public/robots.txt`
```
User-Agent: *
Allow: /

Sitemap: https://example.com/sitemap.xml
```

### `public/sitemap.xml`
```xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://example.com/</loc><priority>1.0</priority></url>
  <!-- one <url> per page; generate this in a build step for many pages -->
</urlset>
```

### `index.html` head
```html
<title>Site Name</title>
<meta name="description" content="Concise, keyword-rich description." />
<link rel="canonical" href="https://example.com/" />
<meta property="og:title" content="Site Name" />
<meta property="og:description" content="Concise description." />
<meta property="og:url" content="https://example.com/" />
<meta property="og:image" content="https://example.com/og.png" />
<meta name="twitter:card" content="summary_large_image" />
```

---

## GitHub commands (`gh`)

```bash
# Topics (repeat --add-topic)
gh repo edit OWNER/REPO \
  --add-topic nextjs --add-topic typescript --add-topic <subject>

# Description + website
gh repo edit OWNER/REPO \
  --description "Concise keyword-rich summary" \
  --homepage https://example.com

# Verify
gh repo view OWNER/REPO --json description,homepageUrl,repositoryTopics,licenseInfo
```

Add a license by committing a `LICENSE` file (e.g. MIT) to the repo.
