// @ts-check
import { defineConfig } from "astro/config";
import sitemap from "@astrojs/sitemap";
import { site } from "./src/content/site";

// Static site, deployed to Cloudflare Pages by a human via ./deploy.sh.
// `site` (the public URL) lives in src/content/site.ts so that the sitemap,
// robots.txt and canonical links all agree.
export default defineConfig({
  site: site.url,
  output: "static",
  // Astro 7 defaults to `compressHTML: "jsx"`, which drops the whitespace
  // between text and an inline element across a line break (e.g. "E-Mail an\n<a>").
  // Keep the HTML-aware behaviour so prose in the legal pages stays intact.
  compressHTML: true,
  integrations: [sitemap()],
});
