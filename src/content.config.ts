import { defineCollection, z } from "astro:content";
import { glob } from "astro/loaders";

/** Editorial page content lives in src/content/pages/*.md. */
const pages = defineCollection({
  loader: glob({ pattern: "**/*.md", base: "./src/content/pages" }),
  schema: z.object({
    title: z.string(),
    description: z.string().max(160),
  }),
});

export const collections = { pages };
