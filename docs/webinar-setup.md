# Free webinars: live totals and private registration

## Public programme and learning resources

The public page now features a proposed six-session 2027 programme based on the
Learning dashboard. Proposed dates are 21 January, 18 March, 20 May, 15 July,
16 September and 18 November, each 12–1 p.m. Pacific. Daniela Fischer leads the
first session; later speakers are unannounced. These are editable programme
proposals, not rows inserted into the confirmed schedule or bookable events.
The first session has three proposed learning takeaways. Real scheduled events
continue to replace the featured proposal using the existing snapshot.

Each confirmed event gets permanent copy slots
`webinars.session.<event UUID>.speaker` and
`webinars.session.<event UUID>.takeaway.0` through `.2`.
Editors can fill these on the featured card. A newly scheduled event never
inherits another event's speaker or takeaways.

The page includes six topic cards, three original fillable PDF worksheets, a
replay library and a four-question FAQ. Worksheets are served directly from
`web/worksheets/`; rebuild them with `tool/create_webinar_worksheets.py` using
ReportLab. The source deliverables are in `output/pdf/`. Completed forms stay on
the visitor's device; there is no form-submission endpoint.

There are no existing session recordings. After a session has been recorded and
approved for sharing, publish it to a suitable video host and copy its public
HTTPS viewing URL. In **Edit page**, the replay area provides three stable slots
for a title, summary and URL (`webinars.replay.0.*` through `.2.*`). A valid saved
URL reveals its Watch replay button; empty or invalid URLs never show a pretend
recording. Links open externally and no autoplay or embedded audio is added.
The editor does not upload video files or change the hosting service's sharing
permissions. All existing saved text and pictures retain priority.

## Confirmed direction

Pact runs **six free webinars per year** to introduce useful ownership concepts and help visitors understand whether Pact consulting could help them. The public page is under Connect > Webinars. The paid multi-day programme is not part of this page. Webinar attendance has no Stripe checkout; the separate consulting/payment setup is unchanged.

The page keeps the mint-first brand gradient, uses gentle scroll reveals over a still gradient, and uses the existing Pact logo and navigation. All public copy uses permanent `webinars.public.*` and `webinars.registration.*` keys registered in `site_copy_catalog.dart`; published owner overrides continue to win. There are no stock people banners, course claims, invented dates, testimonials, seat counters or prices.

## Page and live data

The featured session has one **Join a webinar now** button, opening a registration dialog. The inline signup card and both consulting promotions have been removed. The existing gradient, scroll animation, navigation and permanent content IDs remain.

The app reads `pact_public_webinar_snapshot` using its existing publishable Supabase client and refreshes every 30 seconds while the page is active. Live values use editable template placeholders, never saved contact data or calculated values in the public copy store. No email configuration is needed for these reads. An optional `GET /api/webinars` fallback requires server-side `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.

- **Webinars offered** counts completed webinars, not future dates or a hardcoded annual target.
- **People helped** counts distinct attendee email addresses across completed webinars, with attendance explicitly recorded. Registrations and update subscribers do not increase it.
- The next webinar text uses the earliest scheduled future event, including its title, date, time and IANA timezone. Joining links remain private.
- Empty history shows genuine zeros. No scheduled event shows that the next date has not been announced. Unavailable initial data shows dashes rather than invented counts.

The sender inbox and confirmed webinar dates/details remain unconfigured; the proposed programme above does not enable email delivery or registration. No fictional events or attendees are seeded, and email signup remains unavailable until configured. With no event scheduled, the dialog explains the optional announcement list; it never promises a dated reservation. With a scheduled event, it instead registers that specific event. Name and email are required; phone is optional. Event registration does not subscribe someone to other marketing or book consulting.

## Schedule and attendance administration

Migration `supabase/migrations/20261228050954_webinar_schedule_registration.sql` creates private `pact_private.public_webinars` and `pact_private.webinar_registrations` tables with RLS. Only the fixed public aggregate is browser-accessible. Its privileged helper is deliberately in the private schema and returns counts and public event details only. No contacts, registration IDs, tokens or joining links are returned.

### Webinar manager

Sign in with an existing Pact administrator account, open Connect > Webinars and choose **Manage webinars · admin** below the join button. The manager also opens at `/?module=webinar-admin`, or from the private Review Desk. Ordinary visitors do not see the management link, and opening its URL without admin access shows a locked screen.

On desktop the page has a session list on the left and registrations/attendance on the right; mobile stacks the same cards. The top shows the two public totals and a **Create webinar** button. The inline editor contains a title, start/end date and time pickers, an IANA time zone, private HTTPS meeting link and draft/scheduled/completed/cancelled status.

1. Create a draft. Supply dates and a meeting link, then save it as **Scheduled** to show it as the next future event publicly.
2. Select the session to search its registrations by name, email or phone. Contacts are paged in groups of 50. Pending, confirmed and cancelled states remain separate. Private confirmation/cancellation tokens are never included in this list.
3. After the webinar ends, edit its status to **Completed**. This increases the public webinar tally. Tick **Attended** beside each confirmed participant to update the unique-attendee tally. Untick it to correct a mistake. Repeat participants count once across the series.

The manager uses the signed-in user's Supabase session, with the existing `affinity_admins` allow-list checked on every operation. New management RPCs delegate to a private, explicitly authorized function; browser roles receive no raw table access. Auth changes clear private records immediately, permission checks repeat while the page is open, and late responses from a prior session are discarded. Event revisions and expected attendance values prevent stale edits overwriting another admin's work. A private audit table records who created/updated a session or changed attendance. Nothing is deleted or reset.

Migration `supabase/migrations/20261228052737_webinar_admin_manager.sql` adds this access layer and audit history. The manager works independently of the email sender, which remains deferred. Scheduling does not by itself enable signup email delivery or send announcements.

The server-only administration RPCs also remain available for authorized operations:

- `pact_save_public_webinar`: create/update an event with its title, start/end timestamps, IANA timezone, HTTPS meeting link and status (`draft`, `scheduled`, `completed`, `cancelled`). Scheduling requires a joining link. Only completed past events increase the webinar tally.
- `pact_record_webinar_attendance`: mark a confirmed registration as attended after its webinar is completed. Repeated attendance by the same email counts once across the series. No automatic attendance import from a meeting platform is installed.
- Private confirmed registrations are the durable contact records. Staff can retrieve authorized contact fields without exporting secret token columns.

Changing a confirmed event's time, timezone or joining link, or cancelling it, is blocked by the save RPC until a separate attendee-notification workflow exists. The manager also blocks title changes and unpublishing confirmed sessions, and completed/cancelled sessions cannot be reopened. Do not bypass that restriction with direct edits. Set actual dates later; this change does not create a six-event calendar or send announcements.

## Private data and confirmation

Migration `supabase/migrations/20261228042142_webinar_updates.sql` creates `pact_private.webinar_updates` and a separate request-limit table. Both have RLS enabled, with no browser-role grants or direct mutation RPC access. Server handlers use the service role. Signup data is not placed in public profiles, anonymous briefs, public page copy, `site_content`, or the learning-personalization profile.

Requests create a pending record before sending confirmation email through Resend. A random 32-byte confirmation token is stored as a hash, expires after 24 hours, and appears only in the intended recipient's email link. Opening the link is read-only; the recipient presses a confirmation button to change state. A repeated confirmation is idempotent. An unsubscribed record cannot be revived by replaying its old confirmation link.

The unsubscribe capability is a separate random token stored privately for use in future webinar emails, with its hash indexed for lookup. Treat it as a secret: never expose the database row through public endpoints or analytics. Future announcement-sending tools must filter `status='confirmed'`, include that person's unsubscribe link, and honor the current status at send time. The signup endpoint does not send announcements or other marketing.

Repeated requests cannot replace already-confirmed contact details. New confirmation messages have a ten-minute resend cooldown. Initial limits are 20 requests per IP/hour and 3 per email/day. Rate keys are HMACs using a server secret; the app does not store raw IP addresses in these tables. Tune limits for legitimate shared office networks and observed abuse; use appropriate Cloudflare edge protections if required. Never log URL tokens, private form bodies or secrets.

If email delivery fails, the visitor sees an error rather than a successful signup claim. An optional owner notification is sent after first confirmation; the private database remains the durable lead record if that notification fails. No automatic notification retry worker is installed. Operators can inspect confirmed records in the private schema using authorized Supabase administration. Do not export token columns with contact lists.

## Information needed to launch signup

- Business sending domain, attendee-facing sender address and the inbox receiving confirmed signup notices.
- Access to the email provider and that domain's DNS/Cloudflare settings so the sender can be verified and server secrets configured securely. Never paste API keys into chat.
- The production website address used in confirmation/cancellation links.
- The first webinar's title, date, start/end time, IANA time zone and HTTPS joining link. These can be entered through the Webinar manager.

The implemented flow is join button → private details/permission → email verification → joining confirmation and optional owner notice → cancellation link → staff-recorded attendance. Automatic reminders, calendar invitations and mass reschedule/cancellation notices are separate additions; none should be described as active yet. Recommended future reminders are 24 hours and 1 hour before the session.

## Cloudflare Pages server configuration

Set server-side variables/secrets, not Flutter defines:

- `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` for the existing project.
- `RESEND_API_KEY`.
- `WEBINAR_FROM_EMAIL`: a sender authorized by the business's verified Resend domain.
- `WEBINAR_PUBLIC_ORIGIN`: the exact HTTPS site origin, with no trailing slash, e.g. `https://your-pact-domain.example`. It must match the browser origin; do not use an untrusted request Host header to construct email links.
- `WEBINAR_TOKEN_SECRET`: a long randomly generated secret, at least 32 characters, used only on the server to pseudonymize rate keys.
- Optional `WEBINAR_ADMIN_EMAIL`: the private business inbox receiving first-confirmation lead notifications.
- `WEBINAR_SIGNUP_ENABLED=true`, only after the migration, sender configuration and live delivery checks are complete.

Until setup is ready, the dialog shows a truthful registration-preparation message. It does not expose a submit button that pretends to register a visitor. Pausing `WEBINAR_SIGNUP_ENABLED` stops new requests; confirmation and unsubscribe remain available while the database/origin configuration is retained. Keep unsubscribe infrastructure available for as long as the list is used.

Set an explicit retention policy before sending announcements. Recommended starting proposal: review/delete abandoned unconfirmed requests after a short agreed period; retain confirmed contacts only for the requested purpose; retain only the minimal opt-out information needed to avoid future sends. Define the cleanup jobs and staff permissions before relying on them; no destructive retention sweep is part of this migration. Existing owner content/media is never reset.

## Dated-event confirmation

Passing `webinar_id` to the signup endpoint uses a separate event registration record, not the announcements list. The first email shows the session time and asks the recipient to verify their email. Confirmation sends a joining receipt with the meeting and cancellation links, and optionally sends the owner's inbox the contact details. Receipt/owner sends are stamped independently; retrying the confirmation link retries an undelivered receipt without recreating the registration. Failed delivery is reported honestly. No automatic retry worker is installed. Cancellation remains available when new signups are paused. Unconfirmed registrations close at the event start or token expiry.

## Endpoints

- `GET /api/webinars`: narrow live public summary, no contacts or joining links.
- `GET /api/webinar-signup`: availability flag only; no contact information.
- `POST /api/webinar-signup`: bounded JSON, exact-origin check, consent/field validation, private request limits and confirmation delivery.
- `GET /api/webinar/confirm?token=...`: confirmation page; no mutation.
- `POST /api/webinar/confirm`: validate capability and confirm interest.
- `GET /api/webinar/unsubscribe?token=...`: opt-out confirmation page; no mutation.
- `POST /api/webinar/unsubscribe`: stop webinar updates.
- `GET /api/webinar/registration-confirm?token=...`: read-only confirmation form for a dated event.
- `POST /api/webinar/registration-confirm`: confirm and deliver joining details privately.
- `GET /api/webinar/registration-cancel?token=...`: read-only cancellation form.
- `POST /api/webinar/registration-cancel`: cancel before the session starts.

Confirmation pages use no-store, no-referrer and noindex headers and do not display contact details. No paid product, payment endpoint or Stripe key is introduced.

## Verification and launch checks

Automated tests cover mobile/desktop layout, live refresh, genuine empty totals, next-event text, one join button and dialog, consent, failed-submit preservation, unavailable setup, private writes before email, duplicate handling, rate limits, delivery failure, read-only link GETs, idempotent confirmation and unsubscribe while signups are paused. Database tests check admin/nonadmin authorization, stale edit protection, DST gap rejection, private audit writes, attendance corrections, unique actual attendance, service-only mutations, private joining details, cancellation and event-update restrictions inside a rolled-back transaction, leaving no contact fixtures.

Before enabling the flag on production: test a real confirmation email, correct sender and links, optional owner notification, unsubscribe, a repeated request and an expired confirmation. Confirm the exact public origin used by the site's custom domain and decide how preview domains should behave. Confirm that only opted-in contacts enter any announcement workflow. These checks cannot be proved by mocked API tests or the Flutter build.

References: [Resend Send Email API](https://resend.com/docs/api-reference/emails/send-email), [Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security).

The public page also includes an editable explanation of how webinars connect Learning dashboard concepts with practical ownership, succession and transfer questions. New copy uses stable `webinars.public.explanation.*` keys; existing owner edits remain authoritative.

The explanation section uses a small offset architectural photo on the left and a narrower, more widely spaced text column on the right. Mobile stacks the photo above the text. The editable photo slot is permanently `image.webinars.explanation`; changing its bundled fallback must preserve published overrides under that ID.
