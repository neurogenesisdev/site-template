---
name: de-legal-pages
description: What Impressum and Datenschutzerklärung must contain for a German Kleinunternehmer / freelancer website that has no cookies, tracking or third-party embeds. Use when creating, reviewing or changing the legal pages.
---

# German legal pages for a small static site

Scope: a natural person (Freiberufler or Gewerbetreibender, typically Kleinunternehmer nach § 19 UStG)
running an informational website in Germany. Static hosting, no cookies, no analytics, no forms,
no third-party embeds. Not legal advice; when in doubt the human asks a lawyer or uses a generator
(e.g. e‑recht24, IT-Recht Kanzlei) and pastes the result.

Both pages must be reachable from every page with at most two clicks, clearly labelled
("Impressum", "Datenschutzerklärung"), and not blocked by `robots` rules. This template puts them
in the footer of `src/layouts/Base.astro`.

## Impressum (§ 5 DDG, § 18 Abs. 2 MStV)

The Digitale-Dienste-Gesetz (DDG) replaced the TMG in May 2024. Cite § 5 DDG, not § 5 TMG.
Mandatory for a natural person offering a business service:

1. **Name** – full first and last name (no pseudonyms, no company name alone).
2. **Ladungsfähige Anschrift** – street, house number, postal code, city. A P.O. box is not enough.
   Country when the audience is international.
3. **Contact** – an e‑mail address and a second fast channel (phone number or contact form).
   E‑mail alone is usually accepted for tiny sites, but phone is safer. Never obfuscate the e‑mail
   with images; text or `mailto:` is fine.
4. **USt-IdNr.** (§ 27a UStG) – only if one exists. Kleinunternehmer often have none: then state
   "Kleinunternehmer im Sinne von § 19 UStG" and do NOT print the Steuernummer (it is not required
   and enables identity fraud).
5. **Regulated professions** – if applicable: Berufsbezeichnung, chamber, state that awarded the
   title, applicable Berufsordnung with link. Not needed for web developers, designers, copywriters.
6. **Handelsregister / Vereinsregister** – only if registered. A Kleinunternehmer / Freiberufler
   usually is not; omit the section instead of writing "keine".
7. **Verantwortlich für den Inhalt nach § 18 Abs. 2 MStV** – name and address, required when
   the site has journalistic‑editorial content (blog, news). Harmless to include always.
8. **Verbraucherstreitbeilegung (§ 36 VSBG)** – a statement whether one is willing/obliged to take
   part in dispute resolution before a Verbraucherschlichtungsstelle. For small businesses the
   standard is "nicht bereit und nicht verpflichtet".
   The EU ODR platform was shut down on 20 July 2025; do not link to `ec.europa.eu/consumers/odr`
   anymore.
9. Optional but customary: short Haftung für Inhalte / Links and Urheberrecht sections. They do not
   create liability shields but are expected by clients. Keep them short and cite § 7 Abs. 1 DDG.

Do not include: birth date, Steuernummer, bank details, personal ID numbers.

## Datenschutzerklärung (Art. 12–14 DSGVO, § 25 TDDDG)

Required even for a static site because the hoster processes IP addresses. Structure:

1. **Verantwortlicher** – same name/address/e‑mail as the Impressum.
   A Datenschutzbeauftragter is not required for a one-person business without sensitive processing;
   omit that section.
2. **Überblick** – state plainly: no cookies, no tracking, no third-party content, no forms.
   This is what makes a consent banner unnecessary (§ 25 TDDDG only bites when something is stored
   on or read from the device beyond what is strictly necessary).
3. **Hosting / Server-Logs** – name the hoster with address (Cloudflare, Inc. for Pages; mention
   Cloudflare Germany GmbH as EU contact), what is logged (IP, timestamp, URL, user agent, referrer,
   bytes), purpose (delivery, security), legal basis Art. 6 Abs. 1 lit. f DSGVO, Auftragsverarbeitung
   Art. 28 DSGVO, third-country transfer safeguard (EU‑US Data Privacy Framework certification and
   Standardvertragsklauseln), retention ("so lange erforderlich"). Link the hoster's privacy policy.
4. **Kontakt per E‑Mail** – data processed, legal basis Art. 6 Abs. 1 lit. b (pre‑contractual) or
   lit. f DSGVO, deletion when the matter is closed unless retention duties (HGB/AO) apply.
5. **Cookies / Analyse / Dritte** – explicit "none" statement.
6. **Betroffenenrechte** – Art. 15 Auskunft, 16 Berichtigung, 17 Löschung, 18 Einschränkung,
   20 Datenübertragbarkeit, 21 Widerspruch (highlight the Widerspruch against lit. f processing).
7. **Beschwerderecht** bei einer Aufsichtsbehörde, Art. 77 DSGVO, with a link to the list of German
   authorities (bfdi.bund.de).
8. **Keine automatisierte Entscheidungsfindung** (Art. 22 DSGVO).
9. **Änderungen** and a **Stand** date (update it whenever the page changes).

## When the site changes

Any of the following makes the current Datenschutzerklärung incomplete and may require consent
(§ 25 TDDDG, Art. 6 Abs. 1 lit. a DSGVO) plus a banner:

- web fonts from Google/Adobe CDNs (self-host instead),
- analytics of any kind (even "cookieless" ones need a section; Plausible/Umami self-hosted is the
  least invasive),
- embedded maps, videos, social widgets, reCAPTCHA,
- contact or booking forms (name the processor, add lit. b basis, retention),
- newsletter (double opt‑in, provider, revocation).

Agents must not add such features. Leave a `TODO-HUMAN` note and stop.

## Checklist before deploy

- [ ] No `TODO-CLIENT` left in `src/content/site.ts`.
- [ ] `ustId` either a real DE‑number or empty (then the Kleinunternehmer sentence renders).
- [ ] Footer links present on `/`, `/impressum/`, `/datenschutz/`, `/404`.
- [ ] `privacyUpdated` set to today's date.
- [ ] Page titles "Impressum" and "Datenschutzerklärung" unchanged (search engines and users expect them).
