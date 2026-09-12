# Site template – guide for coding agents

Small static website for a German client (Kleinunternehmer / freelancer). Read this file fully before changing anything.

## Stack

- Astro 7 (static output, `output: "static"`, `compressHTML: true` to keep HTML-aware whitespace), Node 22.19+ (Astro 7 needs 22.12+, Lighthouse 13 needs 22.19+). Upgrade Astro majors only together with Node and after reading the official upgrade guide.
- `@astrojs/sitemap` for `sitemap-index.xml`; `src/pages/robots.txt.ts` generates `robots.txt` from `site.url`.
- Plain CSS in `src/styles/global.css` plus scoped `<style>` blocks. No framework, no UI library.
- No CMS, no analytics, no third-party embeds, no cookie banner. Adding any of these is a product decision for the human, not for an agent.
- Deployed to the client's Cloudflare Pages by a human with `./deploy.sh`.

## Commands

| Command             | What it does                                                            |
| ------------------- | ----------------------------------------------------------------------- |
| `npm install`       | install dependencies (once)                                             |
| `npm run dev`       | dev server on <http://localhost:4321>                                   |
| `npm run build`     | static build into `dist/`                                               |
| `npm run preview`   | serve `dist/` locally                                                   |
| `npm run check`     | full gate: build + `astro check` + Lighthouse (see "How to verify")     |

Astro 7 detects agent sessions (e.g. `CLAUDECODE`) and then runs `astro dev` / `astro preview` as background daemons: the command returns immediately and prints JSON. Use `npx astro dev stop` / `npx astro preview stop` (or `status`, `logs`) to manage them. `scripts/check.sh` opts out of this so its preview server stays in the foreground.

## Layout of the repo

- `src/content/site.ts` – all client data (name, address, e‑mail, USt-IdNr., public URL). Single source of truth; every `TODO-CLIENT` there must be filled in before deploy.
- `src/content/pages/*.md` – editorial page content (frontmatter `title`, `description`). Schema in `src/content.config.ts`.
- `src/layouts/Base.astro` – the one layout: `<html lang="de">`, meta, canonical, favicon, header, footer, skip link.
- `src/components/` – one component per file (`Header.astro`, `Footer.astro`).
- `src/pages/` – `index`, `impressum`, `datenschutz`, `404`, `robots.txt.ts`.
- `public/` – static files (favicon placeholder).
- `.agents/skills/` – agent skills (also reachable as `.claude/skills`, a symlink).

## Conventions

- One component per file. No god components.
- No inline `style=""` attributes. Use `global.css` or a scoped `<style>` in the component.
- Content lives in `src/content` (Markdown for text, `site.ts` for structured client data). Pages and components only render it.
- German UI text (`lang="de"`), formal "Sie".
- Every page goes through `Base.astro` and passes `title` and `description`.
- New pages must keep the footer links to Impressum and Datenschutzerklärung (they come from the layout; do not build pages outside it).
- Anything that loads a third-party resource (fonts, maps, videos, forms, scripts) changes the privacy situation. Do not add it; leave a note for the human instead.
- Keep dependencies minimal. Adding one needs a reason in the commit message.
- Never write secrets, tokens or real client data that has not been provided into the repo. Placeholders are always written as `TODO-CLIENT`.

## Do not touch

- `deploy.sh` – human-run deployment. Do not edit, do not execute.
- `.agents/` – skills are maintained by the human. You may read them and should follow them.
- The structure of `src/pages/impressum.astro` and `src/pages/datenschutz.astro`: headings, sections and the wording that cites laws. Fill in data via `src/content/site.ts` only. If the legal text must change, read `.agents/skills/de-legal-pages/SKILL.md` and propose the change to the human instead of making it.
- Git remotes, branch protection, CI configuration, Cloudflare settings.

## How to verify

Run before every commit:

```sh
npm run build          # must succeed, no warnings about missing `site`
npm run check          # build + astro check + Lighthouse >= 90 on /, /impressum/, /datenschutz/
```

`scripts/check.sh` exits 2 when no Chrome/Chromium is installed for Lighthouse; it prints what to install. On the CI-less dev box you may only be able to run `npm run build` and `npx astro check`; say so in the commit or PR message.

Also grep for `TODO-CLIENT` in `src/` and `public/` before a deploy (`deploy.sh` refuses to run while placeholders remain in deployable content; docs and scripts may mention the marker).

## Git workflow

- Agents work on a branch (`feat/...`, `fix/...`, `content/...`), never directly on `main`.
- Agents commit with clear messages. Agents **never push and never deploy**.
- A human reviews, pushes, and runs `./deploy.sh`.
