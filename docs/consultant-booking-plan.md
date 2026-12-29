# Consultation booking and private entitlement tracking

## Current implementation

The public Advisory page shows three packages and a **Find a time to chat** button. At the owner's request, this button now opens the saved Cal.com event directly in a new tab. Its permanent `consulting.booking.cal_url` slot and published owner overrides remain authoritative; the bundled fallback is `https://cal.com/daniela-fischer-f8pv1d/30min`. No contact details are prefilled or sent by the Pactus button.

This public handoff does not call the private entitlement-booking API described below. Availability, confirmation and any approval rules for this route are handled by the hosted Cal event. No appointment is created merely by clicking the link. The existing private ledger, API checks, staff tools and saved records remain intact.

The public packages offer a free 30-minute introduction, a follow-up advisory package and acquisition support. Follow-up and acquisition scope are dependent on availability; no paid checkout is enabled. The older API preparation for a 60-minute paid follow-up remains inactive.

The private ledger lives in `pact_private.consultation_clients`, `consultation_sessions` and append-only `consultation_audit`. No client information is stored in `site_content`. RLS is enabled; public and signed-in browser roles have no table or mutation-RPC privileges. Only server handlers using the service role can access the ledger. Server handlers verify the Supabase user and confirmed email for every request. Staff permission comes only from server-controlled `app_metadata.consultation_staff`, never editable user metadata.

## Launch requirements — free booking remains inactive until configured

This code does not change the consultant's Cal.com account settings or install Cloudflare secrets. Until the following setup and a real test appointment are complete, do not advertise the one-time rule as live on the existing external Cal.com URL.

1. In Daniela's Cal.com event, keep the duration at **30 minutes** and the price free. Require host confirmation **always**. API v2 must return `confirmationPolicy.type = "always"` and `disabled = false`. This requirement prevents requests made directly through the old public URL from becoming automatically confirmed appointments. Hiding an event or issuing private links alone does not revoke its ordinary URL. Never manually confirm an outside request without checking its Pact reservation. Prefer removing the old event from the public profile as well.
2. Because Pact verifies email before creating the booking, turn off Cal's separate booker email-verification challenge for this API flow. Verify the event's video location and notification settings. The hosted Cal calendar and confirmation emails remain responsible for meeting details, cancellation and rescheduling.
3. Configure Cloudflare Pages **server-side secrets/variables**, never Flutter defines: `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `CAL_API_KEY` (Daniela's account), and `CAL_INTRO_EVENT_TYPE_ID` (the numeric ID for the free event).
4. Give the intended consultant/staff account the server-controlled auth app-metadata flag `consultation_staff: true`. Merge with existing app metadata; do not replace existing authorization flags. Sign in again to refresh the account UI. Under the booking panel, staff see **Consultation management** with private totals, attendance controls and an existing-booking importer.
5. Import all earlier accepted free introductions using their Cal.com booking UIDs before allowing new free bookings. Imported entries are matched by provider attendee email, not a typed client identity. Mark attended past meetings completed. A verified Pact user with the same email is linked to an imported record when they check their status. Email/account conflicts go to review rather than issuing another free session.
6. Only after these checks, set `CONSULTATION_BOOKING_ENABLED=true`. Readiness is checked against the live Cal event before showing slots and again before creating bookings; incorrect duration or missing mandatory approval disables booking. Perform the live acceptance checks below before opening access broadly.

## Booking behavior

`GET /api/consultations/status` returns only the signed-in client's private state. `GET /slots` returns Cal availability within a bounded date range. `POST /book` ignores browser-supplied attendee identity, duration, price and event IDs; those values come from the verified account and server config.

Before contacting Cal, `pact_reserve_introduction` locks the client's row and reserves their credit atomically. A unique index permits only one non-cancelled introduction. Both account ID and normalized verified email protect against repeated reservations; this is not proof of one physical person across unrelated email accounts. Client-local storage is not used for entitlement decisions.

The server creates the appointment using Cal API v2, records its provider UID, and confirms that specific reservation. Other requests made directly through Cal remain unconfirmed and require staff review. Staff must not approve them outside the ledger. A browser success screen or elapsed meeting time never consumes the credit.

Refreshing consultation status reconciles cancellation or rescheduling directly from authenticated Cal API responses. Cancellation releases a reserved credit; rescheduling keeps the same Pact session and follows Cal's successor UIDs, without creating another free credit. Terminal completed and no-show records cannot be reset by stale provider responses. No-shows remain blocked pending an explicit owner policy; they do not unlock follow-ups. No attendance is inferred from meeting end time.

Staff explicitly mark an ended confirmed session **completed** or **no-show**. The server checks Cal's actual booking state and end time and records an audit event. Completion consumes the credit. Totals count completed sessions and distinct completed clients, not clicks, reservations or cancelled bookings.

## Failures and recovery

Any uncertain failure after reserving a credit stays reserved. The server does not retry creation or automatically expire reservations, as Cal could have created a real appointment before a response was lost. Staff can import the accepted Cal UID: if its provider metadata and attendee email match the pending Pact reservation, the importer recovers that existing session instead of creating another one. For a failed attempt with demonstrably no provider booking, a privileged operator must investigate the provider history before releasing the reservation; no blind public reset or automatic timeout release exists. Reconciliation is request-driven, not a webhook worker or scheduled attendance detector.

## Live acceptance checks still required

The automated suite mocks Cal; it cannot prove the consultant account configuration or deliver actual emails. With the gate configured, verify: signed-out and unverified users cannot create appointments; two concurrent requests create only one provider booking; repeat bookings through the original Cal URL stay unconfirmed; a real booking sends its confirmation and cancel/reschedule emails; a cancellation restores the credit; a reschedule preserves it and follows the new UID; staff attendance consumes it; an imported historical appointment blocks a duplicate; no paid session or checkout can be booked while Stripe and pricing are unset.

## Later Stripe activation

Create a separate 60-minute paid event in Cal, connect the company's Stripe account and bank details, set an explicit CAD price, then choose **Collect payment on booking**. Do not enable a paid link merely because a Stripe account exists. The future server flow must require the completed introduction, verify payment from trusted provider records/notifications, and keep payment/refund status distinct from attendance. Review cancellation, refund, tax and no-show policies before accepting live payments. No Stripe credentials are required or requested for the currently deferred phase.

## Official references

- [Cal.com API: create a booking](https://cal.com/docs/api-reference/v2/bookings/create-a-booking)
- [Cal.com API: available slots](https://cal.com/docs/api-reference/v2/slots/get-available-time-slots-for-an-event-type)
- [Cal.com API: get event type](https://cal.com/docs/api-reference/v2/event-types/get-an-event-type)
- [Cal.com API: confirm booking](https://cal.com/docs/api-reference/v2/bookings/confirm-a-booking)
- [Cal.com payment setup](https://cal.com/docs/features/event-type-pricing-and-add-ons)
- [Supabase row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security)
