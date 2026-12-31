# site-template

Astro starter for small German client websites: one static site with the legally required pages in place, a verification gate, and a deploy script that only a human runs.

I clone it once per client and fill in their details. It is the first version of my client starter and is kept here as it was used; a reworked template is in progress.

## What is in it

- **Static Astro 7 site** with plain CSS. No UI framework, no CMS, no analytics, no third-party embeds, so no cookie banner is needed.
- **Impressum and Datenschutzerklärung** as fixed page structures. All client data comes from one file, `src/content/site.ts`; every value still to be supplied is marked `TODO-CLIENT`.
- **One layout** (`src/layouts/Base.astro`) that sets language, meta tags, canonical URL, header, footer and skip link for every page.
- **Sitemap and robots.txt** generated from the site URL.
- **Verification gate** (`npm run check`): build, `astro check`, then Lighthouse on `/`, `/impressum/` and `/datenschutz/` with a minimum score of 90.
- **Human-run deploy** (`./deploy.sh`) to the client's own Cloudflare Pages project. Secrets are read from a file outside the repository and the script refuses a secrets file with loose permissions.
- **Guide for coding agents** (`CLAUDE.md`, `AGENTS.md`) that states the conventions and what an agent must not touch, such as the legal wording and the deploy script.

## Use

Requires Node 22.19 or later.

```sh
npm install
npm run dev      # dev server on http://localhost:4321
npm run check    # build + astro check + Lighthouse
```

Before a deploy, replace every `TODO-CLIENT` in `src/content/site.ts`.

## Note on the legal pages

The Impressum and Datenschutzerklärung here are page structures, not legal advice. The text for a real site has to be checked for that business.

## Licence

[MIT](LICENSE): use it, change it, build client sites with it.

## Author

Luis Gordon, freelance web developer in Frankfurt am Main: [neurogenesis.dev](https://neurogenesis.dev)
