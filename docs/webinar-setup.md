# Free webinar page and private update signups

## Confirmed direction

Pact runs **six free webinars per year** to introduce useful ownership concepts and help visitors understand whether Pact consulting could help them. The public page is under Help > Webinars. The paid multi-day programme is not part of this page. Webinar attendance has no Stripe checkout; the separate consulting/payment setup is unchanged.

The page keeps the mint-first brand gradient, adds gentle scroll reveals and background movement, and uses the existing Pact logo and navigation. All public copy uses permanent `webinars.public.*` keys registered in `site_copy_catalog.dart`; published owner overrides continue to win. There are no stock people banners, course claims, invented dates, testimonials, seat counters or prices.

## Current signup scope

Dates/topics have not been supplied. The form therefore collects **interest in webinar announcements**, not reservations, tickets, attendance, consultations or a place in a dated event. Name and email are required; phone is optional. The person explicitly requests webinar email updates. Other marketing and contact sharing are not bundled into that permission. The two consulting calls to action open the Consultant page; the list does not book a consultation automatically.

A dated-event RSVP and attendance system is a later step once actual dates, session details, meeting platform and any capacity rules are confirmed. The existing Learning RSVP tables are not repurposed or reset by this change. No mass mailing or automatic six-event calendar has been activated.

## Private data and confirmation

Migration `supabase/migrations/20261228042142_webinar_updates.sql` creates `pact_private.webinar_updates` and a separate request-limit table. Both have RLS enabled, with no browser-role grants or direct mutation RPC access. Server handlers use the service role. Signup data is not placed in public profiles, anonymous briefs, public page copy, `site_content`, or the learning-personalization profile.

Requests create a pending record before sending confirmation email through Resend. A random 32-byte confirmation token is stored as a hash, expires after 24 hours, and appears only in the intended recipient's email link. Opening the link is read-only; the recipient presses a confirmation button to change state. A repeated confirmation is idempotent. An unsubscribed record cannot be revived by replaying its old confirmation link.

The unsubscribe capability is a separate random token stored privately for use in future webinar emails, with its hash indexed for lookup. Treat it as a secret: never expose the database row through public endpoints or analytics. Future announcement-sending tools must filter `status='confirmed'`, include that person's unsubscribe link, and honor the current status at send time. The signup endpoint does not send announcements or other marketing.

Repeated requests cannot replace already-confirmed contact details. New confirmation messages have a ten-minute resend cooldown. Initial limits are 20 requests per IP/hour and 3 per email/day. Rate keys are HMACs using a server secret; the app does not store raw IP addresses in these tables. Tune limits for legitimate shared office networks and observed abuse; use appropriate Cloudflare edge protections if required. Never log URL tokens, private form bodies or secrets.

If email delivery fails, the visitor sees an error rather than a successful signup claim. An optional owner notification is sent after first confirmation; the private database remains the durable lead record if that notification fails. No automatic notification retry worker is installed. Operators can inspect confirmed records in the private schema using authorized Supabase administration. Do not export token columns with contact lists.

## Cloudflare Pages server configuration

Set server-side variables/secrets, not Flutter defines:

- `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for the existing project.
- `RESEND_API_KEY`.
- `WEBINAR_FROM_EMAIL`: a sender authorized by the business's verified Resend domain.
- `WEBINAR_PUBLIC_ORIGIN`: the exact HTTPS site origin, with no trailing slash, e.g. `https://your-pact-domain.example`. It must match the browser origin; do not use an untrusted request Host header to construct email links.
- `WEBINAR_TOKEN_SECRET`: a long randomly generated secret, at least 32 characters, used only on the server to pseudonymize rate keys.
- Optional `WEBINAR_ADMIN_EMAIL`: the private business inbox receiving first-confirmation lead notifications.
- `WEBINAR_SIGNUP_ENABLED=true`, only after the migration, sender configuration and live delivery checks are complete.

Until setup is ready, the page shows a truthful signup-preparation message and a consulting path. It does not expose a submit button that pretends to register a visitor. Pausing `WEBINAR_SIGNUP_ENABLED` stops new requests; confirmation and unsubscribe remain available while the database/origin configuration is retained. Keep unsubscribe infrastructure available for as long as the list is used.

Set an explicit retention policy before sending announcements. Recommended starting proposal: review/delete abandoned unconfirmed requests after a short agreed period; retain confirmed contacts only for the requested purpose; retain only the minimal opt-out information needed to avoid future sends. Define the cleanup jobs and staff permissions before relying on them; no destructive retention sweep is part of this migration. Existing owner content/media is never reset.

## Endpoints

- `GET /api/webinar-signup`: availability flag only; no contact information.
- `POST /api/webinar-signup`: bounded JSON, exact-origin check, consent/field validation, private request limits and confirmation delivery.
- `GET /api/webinar/confirm?token=...`: confirmation page; no mutation.
- `POST /api/webinar/confirm`: validate capability and confirm interest.
- `GET /api/webinar/unsubscribe?token=...`: opt-out confirmation page; no mutation.
- `POST /api/webinar/unsubscribe`: stop webinar updates.

Confirmation pages use no-store, no-referrer and noindex headers and do not display contact details. No paid product, payment endpoint or Stripe key is introduced.

## Verification and launch checks

Automated tests cover page layout, consulting navigation, consent, failed-submit preservation, unavailable setup, private writes before email, duplicate handling, rate limits, delivery failure, read-only link GETs, idempotent confirmation and unsubscribe while signups are paused. Database tests run inside a rolled-back transaction and leave no contact fixtures.

Before enabling the flag on production: test a real confirmation email, correct sender and links, optional owner notification, unsubscribe, a repeated request and an expired confirmation. Confirm the exact public origin used by the site's custom domain and decide how preview domains should behave. Confirm that only opted-in contacts enter any announcement workflow. These checks cannot be proved by mocked API tests or the Flutter build.

References: [Resend Send Email API](https://resend.com/docs/api-reference/emails/send-email), [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security).
