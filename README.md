Pactus production setup: [pactus.ca launch checklist](docs/pactus-launch-setup.md). Existing project names and data identifiers remain unchanged.

# Pactus Flutter app

DwellingIQ converts the Housing Moneyball workbook into an explainable, cross-platform Flutter application for homebuyers and property investors.

## MVP features

- Flutter source for web, iOS and macOS, following the same cross-platform approach as Climb On.
- Homebuyer and investor decision modes.
- Location-aware demo market profiles for Vancouver, Victoria, Kelowna, Calgary and Toronto.
- Twelve opportunity factors and ten risk factors from the workbook.
- Risk-adjusted score, outperformance probability, appreciation projection, mortgage cost, cap rate and investment cash flow.
- Explainable factor contributions and decision-specific diligence questions.
- Supabase magic-link authentication and user-owned saved analyses when configured.
- Safe device-local saving when Supabase is not configured.
- Free, template-based acquisition email and member newsletter tools in a dedicated Marketing Studio.
- A public membership overview and application for buyers, professionals and featured partners.
- Cloudflare Pages Functions and authenticated R2 upload endpoint.
- Supabase SQL migration with Row Level Security.

## Flutter development

```bash
flutter pub get
flutter run -d chrome
flutter test
```

To enable Supabase locally, copy `.env.flutter.example.json` to `.env.flutter.json`, add the Project URL and publishable key, then build with:

```bash
npm run build:flutter
```

The private `.env.flutter.json` file is ignored by Git. Never place a Supabase secret/service-role key in the Flutter build.

## Cloudflare deployment

Flutter is built locally and the static `dist/` bundle is committed for Cloudflare Pages. The Git-connected Cloudflare project uses:

- Repository: `ClimbOn-creator/Dwellings`
- Production branch: `main`
- Build command: `npm run build`
- Output directory: `dist`
- Pages project: `dwelling-iq-app`
- R2 binding: `PROPERTY_FILES` → `dwellings`

The Cloudflare build command verifies the committed Flutter bundle. Before pushing a Flutter source change, run `npm run build:flutter` so `dist/` stays synchronized.

### Consulting request email

The consulting form verifies the signed-in Supabase user and sends the request through Resend. Add these encrypted Cloudflare Pages variables:

- `RESEND_API_KEY`
- `CONSULTING_EMAIL` — the founder inbox
- `CONSULTING_FROM_EMAIL` — a sender on a Resend-verified domain

Requests include the authenticated user's name/email plus their supplied phone, consulting focus, desired outcome and current challenge.

### Member Studio private beta

Apply `supabase/migrations/202608200017_private_beta_operations.sql` for professional matching, private notifications, buyer shortlisting, audit history, and beta metrics. In-app notifications work through Supabase. To also deliver transactional email, configure:

- `SUPABASE_SERVICE_ROLE_KEY` — server-side only
- `RESEND_API_KEY`
- `AFFINITY_FROM_EMAIL` — a sender on a Resend-verified domain
- `APP_BASE_URL` — the production Affinity URL

The founding-member onboarding flow does not charge a card. Paid billing remains a separate, explicit activation step after the private beta.

Apply `supabase/migrations/202608310018_admin_member_studio_access.sql` and
`supabase/migrations/202609010019_professional_deal_matching.sql` after the
private-beta migration. The latter centralizes the recommendation score across
the Member Studio: requested profession (25 points), location (20), member
background and specialties (20), deal-type relevance (10), the deal’s
Affinity review score (20), and member experience/reputation (5). It also adds
the public-safe Deal Room team roster, turns accepted
pitches into Deal Room memberships, and prevents a second accepted member of
the same profession from contacting that buyer about the same deal.

Apply `supabase/migrations/202609010020_member_networking.sql` for the Member
Studio social layer: private one-to-one member conversations, unread and
last-message ordering, deal-context chat, member referrals, buyer/referral
notifications, and enforcement that referrals cannot bypass a filled deal
role.

Apply `supabase/migrations/202609030022_message_read_receipts.sql` after the
networking migration so profile-owned conversations follow members across
devices, message notifications clear when their conversation is viewed, and
outgoing messages show timestamped read receipts.

Apply `supabase/migrations/202609010021_creator_marketplace_access.sql` to
provision the Affinity creator account as an owner/member, restrict its
recommendations to Victoria, and enable deal search, traffic-aware monthly
discovery, engagement counts, and owner reposting after 30 days.

### Google and Outlook calendar sync

Apply `supabase/migrations/202608150013_calendar_connections.sql`, then configure these encrypted Cloudflare Pages variables:

- `SUPABASE_SERVICE_ROLE_KEY` — server-side only; may contain Supabase's recommended `sb_secret_…` key or the legacy `service_role` key
- `APP_BASE_URL` — for example `https://dwellings-iq.pages.dev`
- `OAUTH_STATE_SECRET` — a long random value
- `CALENDAR_TOKEN_KEY` — a base64url-encoded random 32-byte key
- `GOOGLE_CALENDAR_CLIENT_ID` and `GOOGLE_CALENDAR_CLIENT_SECRET`
- `MICROSOFT_CALENDAR_CLIENT_ID` and `MICROSOFT_CALENDAR_CLIENT_SECRET`
- `MICROSOFT_TENANT_ID` — use `common` for multi-tenant Microsoft accounts

Register this exact redirect URI with both providers:

```text
https://YOUR_APP_DOMAIN/api/calendar/callback
```

In Google Cloud, enable the Google Calendar API, configure the OAuth consent screen, and add the Calendar scope. In Microsoft Entra, add delegated `Calendars.ReadWrite` permission and allow public users only if that matches the intended membership model. Provider refresh and access tokens are AES-GCM encrypted before being written to the server-only table; no client table policy is created.

For local Pages testing, use the local callback URL and copy `.dev.vars.example` to the ignored `.dev.vars` file. Generate a token-encryption key with a cryptographically secure 32-byte random source and base64url encode it.

## Supabase

Run `supabase/migrations/202608080001_initial_schema.sql` in the new project's SQL Editor. The migration creates profiles and property analyses with Row Level Security so each user can only access their own records.

Add the deployed Pages URL under Supabase Authentication URL Configuration for magic-link redirects.

## Important limitation

The included location profiles are illustrative seed data. Production use requires current and licensed sources for comparable sales, listings, zoning, permits, hazards, insurance, mortgage rates, demographics, employment, transit and rents. Model weights require historical calibration and out-of-sample testing.

DwellingIQ is a research and decision-support tool, not financial, mortgage, legal, tax, appraisal or insurance advice.


## Visual page editor

Verified `rw0882308@gmail.com` and `dfisch5@gmail.com` accounts can use **Edit this page** on the main pages, including Home, About us, the public Dashboard showcase and Member overview. The Learning dashboard and its tools are excluded from this visual editor for now. Click an outlined text block or image, choose **Edit**, then **Save**. Switch to **Done editing** to follow links and use ordinary controls. Content Studio now opens this visual workflow.

- Changes are published in Supabase and load on other devices, including a refresh every 30 seconds for open pages.
- Text edits support complete rewrites and line breaks. Live-value sentences expose placeholders rather than copying account data into public content. Empty text stays selectable in editing mode.
- JPG, PNG and WebP uploads are limited to 10 MB. Backgrounds have an **Edit background** control. **Restore original** removes the override.
- Saving checks the previously published value. A stale draft cannot overwrite another editor's change. Failed saves keep the draft and never appear as successful local publication.
- Business listing content uses its existing listing editor and permissions. Private records, messages, actual profile photos and calculated values retain their normal data workflows.

### Activate on the live app

Apply `supabase/migrations/202609110025_visual_site_editor.sql` after `202608190016_site_content_editor.sql`, then publish the rebuilt `dist/` through the existing Cloudflare Pages project. The migration creates the site-media bucket, restricts writes to content editors, and checks verified accounts at sign-in so future first-time sign-ins work too. Never put a service-role key in the web bundle.

### Verify

Run `flutter test --no-pub`. The persistence tests additionally run with a mock backend:

```sh
flutter test --no-pub --dart-define=SUPABASE_URL=https://editor.test --dart-define=SUPABASE_PUBLISHABLE_KEY=test-public-key test/site_editor_persistence_test.dart
```

Run `test/sql/site_visual_editor_test.mjs` with `PGLITE_MODULE` pointing to an installed `@electric-sql/pglite` module. This checks permissions, concurrent edits, resets and media policies without touching live data. Optional `EDITOR_SCREENSHOT_DIR` and `EDITOR_FONT_PATH` enable visual snapshots in the layout tests.

Copy keys embedded in `SiteText`, `SiteCopyText`, `SiteImage` and `SiteBackground` are persistent IDs; do not renumber them. When adding data-driven interface labels, add source-owned fallback strings to `lib/services/site_copy_catalog.dart`. Do not add user-entered content to that catalog.

### Owner edits survive redesigns

Text keys and image slot keys are permanent and do not depend on wording, filenames or image bytes. Saved Supabase values always override bundled defaults. Changes to copy, layout or bundled assets must carry forward those same IDs. The persistence suite tests new text defaults, new asset paths and remounting the app while preserving the owner's saved text and image URL. See `AGENTS.md` for the standing owner instruction governing all future changes.

## Pebble app walkthrough

Pebble is a character-led, click-through guide to the dashboards, transaction room and other app tools. Completed training is saved to a signed-in account’s profile and stays hidden until replay is requested. No AI key or additional database migration is required. See [Pebble guide behaviour](docs/nova-setup.md).


### Buyer, seller and member paths

The landing page selects a navigation context; this is not an authorization role.
Shared deal and message permissions continue to be enforced by the backend.
The Affinity logo clears the selected path and returns to the landing page.

- Buyer: dashboard, resources, profile, transaction room, businesses for sale, deal comparison quiz.
- Seller: dashboard, transaction room, my posts and analytics, profile.
- Member: pricing, dashboard, profile, marketing.

Canonical previews include `?module=seller-posts`, `?module=seller-transaction-room`,
`?module=member-pricing`, and `?module=member-marketing`. Old network, property
calculator and game URLs return to the main landing; the old business calculator
URL opens the current buyer deal screen. Saved records and owner copy are retained.

Seller post analytics require the additive migration
`supabase/migrations/202610080001_seller_post_analytics.sql` on the hosted Supabase
project. Its authenticated RPC returns only the caller's own posts, including
archived posts and real current bookmark counts. It never exposes saver identities.
Until installed, the page displays a retryable load error rather than fabricated
analytics. Published paid membership prices are not configured; the Pricing page
compares existing plan descriptions and does not take payment.

Transaction Room in the main navigation opens the restored document learning library, including worked examples and editable templates. Private deal workspaces remain available from the dashboards.

## Learning Dashboard and private R2 media

The boxed **I want to learn** action opens a fourth, separate Learning workspace (`learning-dashboard`, `learning-seminars`, `learning-map`). Its menu contains Learning Dashboard, Live seminars, Buying & selling map, Deal comparison quiz, Transaction Room and Profile. Resources is embedded in the Learning dashboard sidebar. Saved lessons has been removed from the interface; historical saved records are retained. Anyone can read published lessons and explore the map; signed-in learners can like posts, comment, reply in threads, register for sessions and save concept progress. Eight buying stages and eight selling/transfer stages include explanations, related document guides and short understanding checks.

Only the confirmed creator account `rw0882308@gmail.com`, already an Affinity owner, can approve or revoke registered contributors under **Contributor approvals**. The approval is checked in database policies and again during R2 uploads. No example feed posts, public seminars or new accounts are seeded. Existing site copy, pictures and account data are preserved.

New pictures, videos, audio and PDF attachments use a dedicated **private** Cloudflare R2 bucket. For a new Cloudflare account, setup is:

```sh
npx wrangler login
npx wrangler r2 bucket create affinity-learning-media
```

`affinity-learning-media` has been created in the connected Cloudflare account. `wrangler.jsonc` binds it as `LEARNING_MEDIA`. Keep its public development URL and custom public domains disabled: downloads go through `/api/learning-media`, which reads Supabase metadata with the visitor's permissions before streaming R2 objects. Set the existing Pages variables `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` for both preview and production. No R2 access keys or service role key are exposed to the Flutter client. `/api/health` reports `learningMediaConfigured`.

Allow up to ten files per post, 90 MB per file: JPG/JPEG, PNG, WebP, GIF, MP4, WebM, MOV, MP3, WAV, M4A and PDF. Video/audio playback depends on the browser's codec support; MP4/WebM are preferable for browser video. PDF opens as a download. Larger video delivery and transcoding are not included. Storage remains private; approved published attachments are readable through the app endpoint. Failed uploads clean up only the new draft attachments. Existing Supabase learning attachments retain their storage backend and remain readable.

The additive migrations `20261012182447_learning_dashboard.sql` and `20261012185317_learning_media_r2.sql` introduce learning tables, approval policies and storage metadata. They have been applied to the configured project. `test/sql/learning_access.sql` tests privacy and approval rules with temporary fixtures inside a transaction ending in ROLLBACK. Run `node --test test/learning_media_api_test.mjs` for upload validation, draft privacy and video range requests.

Live seminars use the approved host's external HTTPS meeting link (for example Zoom) and optional replay. The app schedules sessions, RSVPs and calendar downloads; it does not broadcast video itself.

Map concepts are informed by BDC's [buying steps](https://www.bdc.ca/en/articles-tools/start-buy-business/buy-business/what-are-steps-buying-business), [due diligence](https://www.bdc.ca/en/articles-tools/start-buy-business/buy-business/buying-business-conducting-due-diligence), and [negotiating a sale](https://www.bdc.ca/en/articles-tools/change-ownership/sell-business/how-to-negotiate-the-sale-of-your-business).

### Nearby social feed and Pebble

Learning posts require a community selected by the approved publisher. Learners choose their community or explicitly request device location to find a nearby community. Device coordinates are discarded; only the community's broad coordinates rounded to 0.1 degree are used. Signed-in area preferences are private to the account through RLS. Guests keep their selection on the device. Coordinates with finer precision are rejected by the database. Posts without an area remain stored but do not enter the local feed.

The server filters published posts from currently approved contributors to a 200 km radius using the community area coordinates. Recommended order uses logarithmic likes and active comment counts, recency decay and a small proximity weight. The Newest option keeps the same radius and sorts by date. No follows graph is used. The radius is approximate because community areas are coarse; at most 100 ranked posts are fetched per refresh.

Comments are readable on published, approved posts. Signed-in learners may add comments and nested replies (up to eight reply levels), including learners who cannot publish posts. Cross-post replies and author impersonation are prevented by database rules. Twenty comments per five minutes is the posting limit. The author or creator may remove a comment; text is cleared and a tombstone preserves replies. The comment sheet fetches 100 comments initially and can load more. The transaction-only verification is in `test/sql/learning_social_access.sql`. The migration `20261013161150_learning_local_feed_comments.sql` has been applied to the configured project.

Pebble's small button is fixed at the bottom left across scroll, except on the landing page. Its X returns the help button to the header; requesting help there restores Pebble. Page-specific walkthroughs and profile completion behavior remain available.

### Canada community event map

Live Seminars now includes a Canada map with all 13 provinces and territories. Approved learning contributors can place seminars, meetings, information sessions and workshops by selecting a Canadian community. The event form requires a hosting organization, town, date/time and a JPG/PNG/WebP cover (maximum 5 MB). New events require an HTTPS event/company website. Online and hybrid events also require an HTTPS meeting link; in-person and hybrid events also ask for a public venue. All start times are stored in UTC and shown with the visitor's local time zone.

Hover over a pin (or tap on a phone) for the picture, title, organization, date and time. Nearby points cluster to avoid overlap; zooming separates them. Town/organization search helps find events without an event-type or community filter row. **Visit website** opens the host’s event/company website. A hovered single pin also opens it on click; on touch, tap to preview first. Meeting links remain separate from the information website. Published events and cover changes update through Supabase Realtime, with a 30-second refresh fallback for reconnects, cancellations and revoked hosts. Cancelled and ended events do not appear on the map. Existing replay controls remain in the event list.

The map geometry is bundled from [Natural Earth's public-domain Canadian province boundaries](https://github.com/nvkelso/natural-earth-vector/blob/master/geojson/ne_50m_admin_1_states_provinces.geojson), projected into a Lambert conformal conic map. There are no third-party map keys or paid tile dependencies. The asset is `assets/images/canada_event_map.json`.

The applied additive migration `20261013164356_learning_canada_events.sql` adds metadata, private draft visibility and R2 image records. `20261013173714_learning_event_websites_realtime.sql` adds organizer websites and enables RLS-filtered realtime event/image updates. New events remain private until their cover upload succeeds and the approved host publishes. Cover files use `events/<host>/<event>/<random filename>` inside the existing private `LEARNING_MEDIA` R2 bucket, served via `/api/learning-event-image`. RLS protects drafts and revoked hosts; image replacement is restricted to the event's own approved host. A failed registration removes only the newly uploaded file, and a successful replacement removes the old cover only after the new metadata is saved. Existing published visibility and session data are preserved.

Verification: `test/canada_event_map_test.dart` covers projection, hover/tap, pin grouping, cancellation and phone/desktop previews; `node --test test/learning_event_image_api_test.mjs` checks uploads and R2 access; `test/sql/learning_canada_event_access.sql` tests permissions and draft visibility with temporary records rolled back at the end.

Learning previews: empty Learning Feeds show four labelled illustrative lessons; the Canada map shows four matching labelled sample pins. Examples use bundled artwork and never write to Supabase. Sample posts support preview likes and threaded comments; sample map events have no real registration actions. The map event-type/community filter row and the feed hero/ranking copy have been removed; their permanent copy records are retained.

The learning feed now shows all approved public posts newest-first, without area, topic, sorting or search controls. Pictures are larger; reactions sit above the description. Example likes and threaded comments are interactive for the current preview session and never write to Supabase. The Canada map always includes its four labelled sample events alongside any published events.

The Learning Dashboard includes a visible Deal comparison quiz tab (`?module=learning-quiz`). It embeds the existing authenticated comparison quiz, retaining the coloured cards and shrink/slide animations. All eight selected and alternative businesses remain visible below the results with annual cash-flow and return calculations and operating trade-offs. Switching dashboard tabs preserves the current quiz and review. The buyer standalone quiz remains available. Existing owner copy IDs and account preference saves are preserved.

Pipeline is a dedicated Buyer dashboard view and a Learning dashboard tab (`?module=buyer-pipeline` and `?module=learning-pipeline`). Both reuse the same private deal loader, stage columns, search and deal cards; the embedded learning view has no nested page header or scroll view. The landing Learn button uses clearer Arial typography and the Start my path header action is removed; saved copy records remain intact.

Member dashboard entry points now show the membership pricing page first, with a separate Continue to Member dashboard action. The landing page shares the same permanent plan title, description and price slots. Membership is $149 CAD per month. Buyer, Seller and Learning dashboards remain free. New professional applications offer the single Professional membership; existing tier records are retained. Personal consulting is available in every role menu and from the landing page. Consulting photos retain their permanent image keys and parallax settings while using larger frames, wider columns and closer spacing.

## About us animated redesign

The public **About us** navigation and footer links open the redesigned page at `?module=about-us`. The previous `?module=design-preview` link remains compatible. White backgrounds, forest-green type and the Home/Dashboards pastel accents retain the approved spacing, herringbone opening, text reveals, parallax, hover effects and smooth section jumps. The seven section links are Purpose, Our story, Team, Water conservation, Our approach, Community and What’s next. The desktop index follows native scrolling. Motion is always on for visitors, with no pause, play or replay controls; inline editing holds content steady for selection.

Existing `about.story.*` purpose/pledge/team copy and `image.about.team.0` through `.2`, `image.about.river`, `image.about.workshop` and `image.about.watershed` slots carry through. The original About introduction and approach details keep their `footer.page.approach.*` IDs. Earlier `preview.*` and `image.design-preview.project.*` IDs remain permanent; retired records and their saved values remain recoverable. Published owner overrides always win over bundled defaults. The 1% water-conservation statement is the owner’s pledge, not a claim of donations already made. Existing illustrative photographs and portrait placeholders are not represented as verified staff photography. Pika remains hidden under the shared public-page policy.

## Retired X2 homepage candidate

X2 has been removed from public navigation and routing. Its permanent `x2.*`, `navigation.organizer.x2` and `image.x2.*` content IDs and published records remain reserved and recoverable.

## Learning Home

The Learning sidebar uses the mint, blue, lilac and coral brand gradient, matching the three Home topic buttons. Its black bold navigation rows spread evenly across the available height and scroll on short screens. Only the `dashboard.header.learning` title is mounted; the retired `learning.nav.workspace` copy record remains recoverable. Public navigation pills use equal-width tabs and equal-width dropdown columns with matching insets.

The Learning workspace opens on **Home**, before **First steps**. Home fills the workspace with an animated question and Buying a Business, Succession and Transfer pill choices. Choosing a track opens Discover and changes the seven teaching stages: Discover, Prepare, Search and screen, Evaluate, Validate, Acquire, then Manage and grow. Navigation starts with Home and ends with Resources. The gap between the Home question and the topic buttons is 240 logical pixels, doubled from 120. The retired First steps desk is saved in [archive/learning-first-steps](archive/learning-first-steps/README.md); its reusable components, saved content IDs and media remain recoverable. The chosen track survives navigation and is remembered on the same browser. Each track and section has independent permanent `learning.track.<track>.<section>.*` published copy slots. The retired welcome card’s content IDs remain reserved. Pika is disabled throughout Learning under the shared visibility policy; Buyer, Seller and Member availability is unchanged.

## Consultant booking — free introduction and deferred paid follow-ups

The consulting page uses a private, verified-account booking gate. One free 30-minute introduction is reserved atomically per Pact client/verified email. Staff record attendance explicitly; completion unlocks eligibility for future paid follow-ups. Existing appointments can be imported from Cal by staff so prior free sessions count. Published owner copy and media are preserved.

Follow-ups are **one hour in CAD**, with the **price unset and Stripe/payment collection disabled** at the owner's request. No Stripe account or bank information is needed for this preparation phase.

Apply `supabase/migrations/20261223210148_consultation_entitlements.sql` and configure the Cal.com approval settings and server variables in [the booking setup guide](docs/consultant-booking-plan.md). **Live gated booking remains inactive until Cal's mandatory confirmation setting, server credentials and enable flag are configured and tested.** The public Advisory chat button now opens the owner-approved Cal.com event directly, as requested. That handoff uses the hosted event’s availability and confirmation rules; it does not call the private entitlement-booking API. Existing ledger records and API safeguards remain intact.

Run server tests with `node --test test/consultation_api_test.mjs`. Run `test/sql/consultation_entitlements_test.sql` inside a transaction after the migration and roll it back; it verifies duplicate blocking, repeated-email protection, cancellations, staff completion, terminal-state protection, historical imports, reschedules and no-shows without retaining fixture data. The guide records the remaining real-account acceptance checks and later Stripe activation steps.

## Public webinars

Help > Webinars presents the six-times-a-year **free** webinar series with live completed-webinar and unique-attendee totals, the next scheduled date and one join button opening a dialog. Scheduled events support private name/email/optional-phone registration, confirmation and joining emails, owner contact notifications and cancellation. Without a date, the dialog offers webinar updates rather than a seat reservation. Attendance must be recorded by authorized staff; signups do not increase the attendee tally. The paid multi-day programme and Stripe checkout are not included on this free page.

Signed-in Pact administrators can use **Manage webinars · admin** on the public page or `/?module=webinar-admin` to create sessions, schedule dates, view private registrations and mark actual attendance. Completed sessions and unique recorded attendees feed the live totals.

See [webinar setup](docs/webinar-setup.md) for the private migration, server email configuration, live acceptance checks, schedule administration and attendance recording. The sender inbox and first event details are deferred at the owner’s request. Signup remains inactive until its server configuration is ready; editable public copy stays under permanent `webinars.public.*` IDs and contact information never enters the copy store.

### Learning lessons and private profiles

The Learning workspace now supports scrolling stage navigation with expandable lesson subsections, a shared lesson/reflection template, and account-linked private answers. Buying → Discover now follows the supplied Questions and Answers document: six stops, 29 question screens and an editable profile summary. One question appears at a time, with answer explanations on hover, keyboard focus or tap and relevant reading opened in an overlay on the right. The original ten article slots and nine canonical profile question IDs remain intact. Other stages have overview/reflection scaffolds ready for their own reviewed content.

See [the Learning authoring template](docs/learning-section-authoring-template.md) for lesson structure, permanent copy/question IDs, signal mapping and matching boundaries. Apply `supabase/migrations/20261229184652_private_learning_profile_responses.sql` to any new environment before enabling answer saves. Personalization starts off, progress is separate from preferences, and live deal/professional ranking is not enabled by this change. Private answers must never be published in `site_content` or a member profile.
