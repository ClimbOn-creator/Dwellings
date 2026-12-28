# Pactus.ca website and webinar email setup

Target brand: **Pactus**. Target canonical origin: **https://pactus.ca**.
Existing Cloudflare Pages project: **dwelling-iq-app**. Existing Supabase project and all accounts, content keys, uploaded media and private webinar records stay in place.

## Current state — 28 December 2026

- The owner has purchased pactus.ca and says its DNS is managed in Cloudflare.
- At the initial read-only check, registry delegation still listed `ns31.domaincontrol.com` and `ns32.domaincontrol.com`; Google's resolver returned NXDOMAIN. This can reflect onboarding/propagation. Check Cloudflare's zone status and assigned nameservers before changing anything.
- Chrome has signed-in Cloudflare/GoDaddy tabs. Cloudflare confirms `codex/discover-file-box` generates previews while `main` is production. No provider configuration, key creation, DNS change or real email send is claimed complete.
- This morning’s webinar layout is in local commit `afd97a8`; the previously open `305ee52d` preview used earlier commit `693f654`. The branding build must include the morning commit before pushing. Separate in-app Cloudflare and Resend pages require their own sign-in; use the owner’s Chrome session when available.
- Bundled brand wording, browser/install name and email copy use Pactus. A transparent PACTUS text wordmark is the bundled fallback. Published owner text/images still override bundled values under the same permanent IDs; original logo assets and saved records are retained. The old financial-logo auto-publication hook is disabled so sign-in does not republish the retired bundled logo.
- Proposed sender: `Pactus <webinars@pactus.ca>`. The owner still needs to confirm the sender and notification/reply inboxes. A verified sending address does not by itself establish an inbox or forwarding route for replies.

## Editing and previewing after launch

Keep using the same repository and GitKraken. The custom domain does not move the source code or replace Cloudflare Pages.

1. Make changes locally on `codex/discover-file-box` or another working branch.
2. Rebuild the Flutter bundle with `npm run build:flutter` and include `dist` in the commit. This project deploys a checked-in web bundle, so source-only changes do not update the rendered preview.
3. Commit and push in GitKraken. Cloudflare creates a branch preview. Open the newest successful deployment; a URL beginning with an old deployment ID remains that old snapshot.
4. Review the preview. Merge the approved branch into `main` when it is ready for visitors; Cloudflare’s production deployment then updates pactus.ca after its custom domain is active.

The existing public content editor continues to work with the same saved content and media. Preview and production currently share the same backend; publishing text or image edits through that editor can affect both. Git branch previews isolate code changes, not the shared published-content database.

## 1. Connect the website in Cloudflare

Open **Workers & Pages → dwelling-iq-app → Custom domains → Set up a custom domain**, and add `pactus.ca`. Use the existing project, not a new empty project. Cloudflare's apex-domain workflow requires the domain zone in the same account and active Cloudflare nameservers. Follow the dashboard's assigned nameservers rather than inventing names.

If Cloudflare reports nameserver setup pending, compare its assigned nameservers with the registrar. Preserve existing DNS/mail records. Do not turn off DNSSEC or delete DS/MX records speculatively; inspect the actual onboarding instructions first.

Wait for the custom domain and HTTPS certificate to become active. Add `www.pactus.ca` if desired and configure a redirect to the canonical `https://pactus.ca` preserving paths/query strings. The webinar origin check uses the canonical origin, so avoid leaving a second booking origin unconfigured.

Source: [Cloudflare Pages custom domains](https://developers.cloudflare.com/pages/configuration/custom-domains/).

## 2. Verify the sending domain in Resend

Sign into the business's Resend account. Add `pactus.ca` under Domains for sending and copy the exact DNS records it provides into the active Cloudflare zone. Do not guess DKIM/SPF/MX values or replace unrelated existing email records. Resend also offers Domain Connect; granting that app DNS access is a separate permission action.

Wait until Resend shows the domain verified. Create a sending-access API key restricted to this domain and put it directly in Cloudflare as an encrypted secret. Keep it out of chat, source code and Flutter build defines.

Source: [Resend's Cloudflare guide](https://resend.com/docs/guides/dns/cloudflare), [Resend API key setup](https://resend.com/docs/create-an-api-key).

## 3. Configure Pages runtime values

Open **dwelling-iq-app → Settings → Variables and Secrets**. Set the Production environment for the live custom domain. Preview settings are separate; a preview origin must not pretend to be the live booking origin.

| Name | Value / handling |
|---|---|
| `APP_BASE_URL` | `https://pactus.ca` |
| `WEBINAR_PUBLIC_ORIGIN` | `https://pactus.ca`, with no trailing slash |
| `WEBINAR_FROM_EMAIL` | Proposed `Pactus <webinars@pactus.ca>`; confirm with owner |
| `WEBINAR_ADMIN_EMAIL` | Owner-selected inbox for confirmed signup contact notices |
| `WEBINAR_REPLY_TO` | Optional monitored inbox for attendee replies |
| `SUPABASE_URL` | Existing project URL; do not create a replacement database |
| `SUPABASE_SERVICE_ROLE_KEY` | Existing server-only key, encrypted secret |
| `RESEND_API_KEY` | Encrypted secret from Resend |
| `WEBINAR_TOKEN_SECRET` | Encrypted, unique random value of at least 32 characters |
| `WEBINAR_SIGNUP_ENABLED` | Keep `false` until sender and configuration are ready |

The checked-in [example](../config/pactus-cloudflare.env.example) documents values only; it does not change provider settings. No real secrets are present in it. Redeploy after setting the runtime values.

Source: [Cloudflare Pages variables and secrets](https://developers.cloudflare.com/pages/functions/bindings/#secrets).

## 4. Keep login and integrations working on the new domain

In the existing Supabase project, add the new production origin/path to the Auth redirect allow-list and set the production Site URL to `https://pactus.ca` when ready to cut over. Preserve the existing mobile callback and any still-needed old-site redirect entries. The Flutter app already derives its web auth redirect from the current origin.

For already-enabled external calendar OAuth applications, review the allowed web origin and `https://pactus.ca/api/calendar/callback` callback in the relevant provider consoles. Keep old callbacks while their old domain remains in use. Review existing Cal.com/Stripe URLs separately when those integrations are activated; this change does not create new payment accounts.

Source: [Supabase redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls).

## 5. Activate and test the webinar flow

After domain verification, HTTPS, runtime settings and the owner's inbox choice are complete, enable `WEBINAR_SIGNUP_ENABLED=true`, redeploy, and use an owner-controlled test email.

Check: join button → name/email/optional phone and permission → verification email → confirmed private contact record → owner notification. For a scheduled webinar, also check the joining receipt and cancellation link. Without a scheduled session, the dialog remains an announcement signup rather than promising a reservation.

Create the first real webinar in **Manage webinars · admin** with title, start/end, time zone and meeting link. After it ends, mark it Completed and record actual attendance; the public totals refresh within 30 seconds. Do not seed fictitious sessions or attendees.

Automatic reminders, calendar invitations and event-rescheduling notices remain future additions. See [webinar implementation details](webinar-setup.md).
