# Consultant booking and free-introduction tracking

Selected starting setup: Cal.com Free for the single consultant, using a hosted event-link handoff from the public consulting page. The website entry is implemented but stays inactive until the real Cal.com event URL is configured. Calendar setup, availability and notification settings belong to the consultant’s Cal.com account. Stripe can be connected there later for paid event types.

The private Pact booking ledger and once-only introduction enforcement described below are proposed follow-up work, not implemented by the booking-link handoff. Opening the calendar does not count as booking, attendance or use of a free session.

Activation: create the free Cal.com account, connect the consultant’s calendar, set availability and buffers, create a free 30-minute event, test confirmation/cancel/reschedule emails, then publish its `https://cal.com/username/event` URL in the page editor’s `consulting.booking.cal_url` slot. The public `CAL_CONSULTATION_URL` build define is an alternative default; a saved override always wins.

## Provider comparison

| Option | Fit for 1–5 consultants | Main tradeoff |
| --- | --- | --- |
| Cal.com | Individual plan supports one user and payments; Teams supports shared availability, round robin, routing, analytics and APIs. Teams lists $12/user/month billed yearly or $16 monthly. Five annual-plan seats total $60/month, before payment-processing fees. | Best fit when booking needs to connect to Pact accounts and a custom free-introduction entitlement. |
| Calendly | Standard lists $10/seat/month annually with payments; Teams lists $16 with round robin. Five Teams seats total $80/month annually, before payment-processing fees. | Strong hosted scheduling alternative, but the free-consult entitlement still needs Pact-side enforcement. |
| Acuity | Standard supports six calendars; supports integrated payments, intake forms and client appointment history. | Worth considering for a predominantly standalone scheduling practice. A once-per-email coupon is convenient but does not establish one free consultation per Pact client. |

## Client experience

1. Sign in to Pact for the free introduction. Verify the email address.
2. Select a consultant, or choose the next available consultant through a shared team event.
3. Offer a 30-minute introduction if the account has an available entitlement. Present paid follow-up sessions otherwise.
4. Let the scheduler handle availability, time zones, calendar conflicts, confirmation messages and rescheduling. Collect paid-session payments with Stripe at booking.
5. Keep upcoming appointments and consultation history available privately to the client and authorized staff.

## The free 30 minutes

Use one entitlement across the entire team, not one per consultant. Store `available`, `reserved` and `consumed` states against the authenticated Pact client ID, with a verified-email reference for review of possible duplicate accounts.

Reserve the entitlement atomically on the server when accepting a free booking. Allow only one active reservation per client. A public free-booking link or shareable coupon alone cannot enforce the entitlement. Use a gated server booking flow; do not expose an unrestricted free event as the only control.

A reschedule keeps the same reservation. An eligible cancellation releases it. A consultant explicitly marks the session completed before the entitlement becomes consumed: a calendar end time or meeting-ended webhook alone does not prove attendance. Keep no-shows separate until the owner chooses a policy. Authorized administrators can restore a credit with an audit reason.

Process authenticated provider webhooks idempotently, using unique provider event and booking IDs. Confirm payments from verified provider notifications; never trust a browser success screen alone. Reconcile delayed or missing notifications. Keep refunds and attendance separate.

## Private records and totals

Keep client identity, assigned consultant, appointment time/duration, booking status, attendance, payment/refund state, provider IDs and free-entitlement state in private application tables. Apply client ownership and staff authorization. Never place this information in `public.site_content` or public page copy.

An admin view should show unique clients consulted, completed sessions, free introductions completed, free reservations outstanding, paid sessions, cancellations, no-shows and payment/refund totals. Count completed sessions rather than every booking-created event, so cancellations, retries and reschedules do not inflate the figures. Keep an audit history for manual changes.

## Decisions before implementation

Confirm the provider account, consultant calendars, session lengths, prices and currency, payment recipient, cancellation/refund/no-show rules, whether clients choose a consultant or use round robin, and whether “free 30 minutes” means one 30-minute session or an accumulated time balance. Recommended starting rule: one completed 30-minute introductory session per client, shared across all consultants.

## Official sources

- [Cal.com pricing](https://cal.com/pricing)
- [Cal.com webhooks](https://site.cal.com/features/webhooks)
- [Calendly pricing](https://calendly.com/pricing/)
- [Calendly Stripe integration](https://calendly.com/integration/stripe)
- [Acuity pricing](https://acuityscheduling.com/pricing)
- [Acuity coupon limits](https://help.acuityscheduling.com/hc/en-us/articles/16676933307789-Creating-coupons-for-appointments-and-packages-in-Acuity-Scheduling)
- [Acuity client appointment history](https://help.acuityscheduling.com/hc/en-us/articles/16676934966157-Using-an-Acuity-Scheduling-client-account)
