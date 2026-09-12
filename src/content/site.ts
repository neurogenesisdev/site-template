/**
 * Client data used across the site (layout, footer, Impressum, Datenschutz).
 * Every TODO-CLIENT value must be replaced before the first deploy.
 * Keep the legal pages reading from here instead of hard-coding values there.
 */
export interface SiteConfig {
  url: string;
  name: string;
  description: string;
  owner: {
    name: string;
    street: string;
    zipCity: string;
    country: string;
    email: string;
    phone: string;
    ustId: string;
    profession: string;
  };
  hosting: {
    provider: string;
    address: string;
    euEntity: string;
    privacyUrl: string;
  };
  privacyUpdated: string;
}

export const site: SiteConfig = {
  /** Public URL of the deployed site, no trailing slash. Used for sitemap, robots.txt, canonical. */
  url: "https://TODO-CLIENT.example",
  /** Site / business name shown in header, title tag and footer. */
  name: "TODO-CLIENT Name",
  /** Default meta description (max. ~155 characters). */
  description: "TODO-CLIENT Kurzbeschreibung des Angebots in einem Satz.",
  /** Legal owner data for Impressum and Datenschutzerklärung. */
  owner: {
    /** Full name of the natural person responsible (Kleinunternehmer / Freiberufler). */
    name: "TODO-CLIENT Vorname Nachname",
    street: "TODO-CLIENT Straße Hausnummer",
    zipCity: "TODO-CLIENT PLZ Ort",
    country: "Deutschland",
    email: "TODO-CLIENT@example.com",
    /** Optional phone number; leave empty string to hide. */
    phone: "",
    /**
     * USt-IdNr. nach § 27a UStG. Many Kleinunternehmer do not have one:
     * then leave empty and the Impressum shows the Kleinunternehmer note instead.
     */
    ustId: "TODO-CLIENT DE000000000",
    /** Berufsbezeichnung / short description of the business, e.g. "Freiberuflicher Webentwickler". */
    profession: "TODO-CLIENT Berufsbezeichnung",
  },
  /** Hosting provider named in the Datenschutzerklärung. Cloudflare Pages by default. */
  hosting: {
    provider: "Cloudflare, Inc.",
    address: "101 Townsend St., San Francisco, CA 94107, USA",
    euEntity: "Cloudflare Germany GmbH, Rosental 7, 80331 München",
    privacyUrl: "https://www.cloudflare.com/privacypolicy/",
  },
  /** Date shown as "Stand" on the Datenschutzerklärung (ISO date). */
  privacyUpdated: "TODO-CLIENT 2026-01-01",
};
