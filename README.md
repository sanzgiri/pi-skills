# pi-skills

Reusable [Agent Skills](https://agentskills.io/specification) for the
[pi coding agent](https://www.npmjs.com/package/@earendil-works/pi-coding-agent)
(also compatible with other harnesses that read the Agent Skills format).

## Skills

| Skill | Description |
|-------|-------------|
| [`repo-findability`](repo-findability/) | Improves the discoverability (SEO + GitHub findability) of a repo and its deployed web app on Vercel / Netlify / Render / Fly: audits and fixes `sitemap.xml`, `robots.txt`, site/page metadata (title, description, canonical, OpenGraph/Twitter), a footer attribution signature, GitHub topics/description/license/README, then provides step-by-step instructions for the manual high-impact items (Search Console & Bing sitemap submission, pinning, backlinks, OG image, analytics). |

## Usage with pi

Make the skills discoverable in one of two ways.

**Option A — symlink into pi's skills directory:**
```bash
ln -s "$PWD/repo-findability" ~/.pi/agent/skills/repo-findability
```

**Option B — add this repo to pi settings** (`~/.pi/agent/settings.json`):
```json
{
  "skills": ["~/pi-skills"]
}
```

Then start (or restart) a pi session and invoke with `/skill:repo-findability`,
or just describe the task (e.g. "improve my site's SEO and findability") and the
agent will load the skill on its own.

> Skills are scanned at startup, so a new/restarted session is needed to pick up
> changes.

## License

[MIT](LICENSE) © Ashutosh Sanzgiri.
