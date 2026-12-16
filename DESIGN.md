# Design System — OTW Off The World

The site follows the OTW design system package (`Branding/DS.zip`,
`otw-ds-package`). Its `readme.md` is the source of truth. This file records
how the site maps onto it. Do not invent new colours, fonts or radii.

## Where it lives in the code
- `src/styles/ds/` — the DS tokens and fonts, copied verbatim from the
  package (`styles.css` is the entry point). Update these only by re-copying
  from a newer package.
- `src/styles/site.css` — every site component, built only on those tokens.
- `public/logos/` — the 56 supplied SVG logos. Always use these; never retype
  or recolour the logo.
- `src/components/ui.jsx` — `HalfWorld`, `Icon` (inlined Lucide, 2px, square
  caps), `Logo`.

## Entities and routes
One master identity, three entities. `data-entity` on a wrapper switches
`--accent`. `src/lib/routes.js` maps every route to one entity.

| Entity | Colour | Routes |
| --- | --- | --- |
| Master | gold `#D4AA4C` | home, about |
| Events | green `#8FBF5A` | events (nights + production), services, packages, quote |
| Academy | coral `#FF5A3C` | academy, artists, join |
| Records | teal `#5CC8D4` | records (formerly "Label"; `#label` still resolves) |

The header shows the current entity's horizontal logo; the active nav item
gets a 16×8 half-world in its entity colour. "Get a quote" always uses the
Events accent.

## Rules applied (from the DS readme)
- Ink `#0F1113` site, white text, 2px white rules between sections, cells,
  rows and cards. Flush left, no centred copy.
- 0 radius everywhere. The half-world is the only curve.
- No shadows, gradients, blur or transparency. No emoji.
- Headlines: Archivo Expanded 800, caps, 0.92 leading. Labels: Expanded 700,
  12–14px, 0.14em tracking. Body: Archivo 400, 16–18px. Unbounded is logo only
  (served via the SVGs).
- Buttons: primary (accent fill, ink label, inverts on hover), secondary (2px
  border), ghost (text + →). 48px / 40px. Disabled 45%.
- Photography grayscale at rest, colour on hover/focus. Release artwork is the only always-colour image.
- Motion: 120–200ms colour transitions; hero half-world rises on load (400ms,
  off under `prefers-reduced-motion`).
- Copy: short, "we"/"you", no exclamation marks, middle dot ` · ` between
  facts, dates as `SAT 14 NOV`, 24-hour times.

## Components
Header, Footer, Button, Tag (also used as toggle chips in the quote builder),
EventCard, CtaBar, TextField/Select (2px bottom border), ruled cells,
half-world list, entity bands (full accent fields on home), accent field
block (quote recommendation).

Academy/Records: CourseCard (coral rule, Starts/Length/Level ruled cells,
price, ENROL →), ScheduleTable (next open row in accent fill), EnrolForm
(details → payment step), ReleaseCard (square colour artwork), FAQ (ruled
details rows, half-world marker lights up when open), ArtistsGrid (shared by
Artists, Academy and Events).

Home: split hero (copy left, grayscale photo right with the half-world
rising), three entity doors, Events block (occasion tags that pre-fill the
quote, supply cells, stats, packages/next-night row), proof (logos,
testimonials), Academy (certified DJs, next courses, class→club path),
Records (featured release), sticky mobile quote button.

Academy packages: TierCard (three tiers per track; the featured one gets a 2px accent frame, Recommended tag-fill, accent price and the primary button), compare table inside a FAQ row, add-on rows, FirstCallForm. On screens up to 900px one tier shows at a time: a ruled row of three price chips above it (selected chip in accent fill, the featured one marked with a half-world) opens on the featured tier. On Academy the sticky mobile button is "Book a first call" in the Academy accent instead of "Get a quote".

Not built yet: course and release detail pages, Tracklist.

## Decisions Log
| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-09-21 | First-pass amber/violet system | Superseded |
| 2026-09-26 | Adopted the OTW DS package in full | Official brand system now exists |
| 2026-09-26 | Label renamed Records | Matches DS entity |
| 2026-09-26 | Artists roster + Join moved under Academy | DS has three entities; artists sit with training |
| 2026-09-26 | Events = public nights + production/quote flow | Keeps the revenue flow and adds the DS events listing |
| 2026-09-26 | Bubble field and flip hero removed | Round bubbles, glow and emoji break the DS rules (one curve, no gradients, no emoji). Replaced by ruled category rows and tag toggles |
| 2026-09-26 | New `events` table (migration 003) | Nights live in Supabase like all other content |
| 2026-09-26 | Events page leads with event management and DJ booking; OTW nights moved lower | The site's job is winning clients; nights are secondary |
| 2026-09-26 | Academy: courses, schedule, enrol + payment placeholder, artists spotlight | Academy sells courses and showcases the roster |
| 2026-09-26 | Courses can link out via `booking_url` (e.g. Plug The Jack) or book on-site | DJ courses are also sold through Plug The Jack |
| 2026-09-26 | Payment is a placeholder (`src/lib/payments.js`); bookings save as pending_payment, paid by bank transfer | No payment provider yet |
| 2026-09-26 | Home order: Events → proof → Academy (DJs, courses) → Records | Events is the main revenue line; Academy artists feed it |
| 2026-09-26 | Proof sections (stats, clients, testimonials) render only with real rows (migration 005) | No placeholder claims on a live site |
| 2026-09-26 | OTW CERTIFIED tag driven by `djs.certified` | Certification must be a real, per-artist decision |
| 2026-09-30 | Internal ops page at `#ops` (not in nav): Supabase Auth logins, bookings list, per-booking checklist grouped Sell it / Run it / Learn from it | Turns the event management SOP into something tracked per booking; same DS components (ruled rows, tags, 2px square checkboxes, accent progress bars) |
| 2026-10-12 | Private DJ link `#add-dj/<token>` publishes straight to Artists (migration 012). Genre multi-select dropdown (`.multi`) built from check-rows | Roster growth without review; contact details stay team-only in `dj_contacts` |
| 2026-10-12 | Photos stay grayscale but turn colour on hover/focus; the selected artist stays in colour | DJs asked to be seen in colour; keeps the mono look at rest |
| 2026-10-18 | Newsletter, contact and "register interest" are real forms (`MessageForm`, `site_messages`, migration 013); About gets a contact form; footer links to a Privacy page (`#privacy`) | Every interaction becomes a lead in #ops; GDPR notice before launch. Same field/inline-form components, no new styles |
| 2026-10-18 | Languages: EN default, FR + NL planned. UI copy in `src/i18n/*.js` via `useLang().t()`; database content via `translations` jsonb + `loc()` (migration 014). Header EN/FR/NL switch (`.lang-switch`, ruled underline, no new tokens) hidden until a second language is marked ready | One place per language for copy; no half-translated language reaches visitors |
| 2026-10-19 | Academy sells one-to-one packages: three tiers per track (DJ, Production) behind a DJ / Production tab, plus add-ons (migration 015, new `courses` columns: kind, tier_label, price_note, value_note, outcome, excludes, audience, featured, compare). Placeholder group courses, 1:1 Mentorship and the weekly timetable are unpublished. Buttons book a free first call (`course_bookings.status = 'call_requested'`, lead text "First call: …"), no payment step. Home shows two track doors with "From" prices; Records links to production courses. Brochure PDFs in `public/brochures/` | Packages built so the middle tier is the obvious choice; the first call sells the package before any payment |
| 2026-10-19 | Academy mobile: tier chips + one full card instead of a swipe row | The swipe row clipped the neighbouring cards and read as broken on phones |
| 2026-12-14 | Hidden event pages as static files in `public/events/<slug>/index.html` (first: `/events/altitude/`, 001 — Altitude, Lebanon). Own look from the event invite, noindex, not linked from the site. Pay by Wish Money or cash, confirm on WhatsApp | One-off ticket pages shared by link; kept outside the app and the DS so they can match each event's artwork |
| 2026-12-16 | Invite-only nights: `events.invite_only` + `events.timezone` (migration 020). Card shows a "By invitation" tag and "Request an invite →" (same tab) to `ticket_url`; Home's nights slot links straight to it. Times render in the event's own zone. First row: Altitude, Chouf → `/events/altitude/apply/` | Altitude (001) is invite-only and in Lebanon; existing tag/button components, no new styles |
