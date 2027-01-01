# Google sign-in

Pactus now offers Google sign-in for both new and existing users. The Learning
entry points require a Google-linked account before mounting the workspace, and
remove that workspace when the user signs out. Google return navigation restores
the requested Learning destination after a browser redirect.

## Preview return URLs

Supabase's saved Site URL now points to the stable current Pactus branch preview:
`https://codex-discover-file-box.dwelling-iq-app.pages.dev/`.
The previous default production address served the older site.

The owner approved trusting this Cloudflare project's preview deployments. The
saved allowlist now includes both formats below, retaining the previous production,
mobile and specific-preview entries:

- `https://*.dwelling-iq-app.pages.dev`
- `https://*.dwelling-iq-app.pages.dev/**`

The bare-origin entry supports existing deployed clients. The path entry supports
root callbacks and the new explicit `?module=learning-dashboard` (or other allowed
Learning destination) callback. The wildcard is restricted to this project, not
all `pages.dev` sites. Treat deployments in this project as trusted application code.

`AuthReturnLocation.web` returns to the same browser origin, includes a root slash,
and carries only a fixed allowed Learning module. It strips unrelated query strings
and fragments. Keeping the originating host preserves the browser's PKCE verifier
and session storage. Native callback configuration remains unchanged. An explicit
callback module takes priority over the older stored navigation fallback.

Saved Supabase settings and callback construction have been verified. A complete
Google consent/login round trip still requires testing with the user's Google
account; no account or appointment is created by these configuration checks.

## Provider configuration

In the existing Supabase project, keep Google enabled and disable the Email
provider under [Authentication → Sign In / Providers](https://supabase.com/dashboard/project/tjcrxnqnzaheytzmbyri/auth/providers).
All other third-party providers and anonymous sign-in should remain disabled.
This blocks password and email-link sign-in at the authentication service as well
as removing them from the app UI. Do not delete existing users or their data.

The Email provider was still enabled when inspected during this change. Browser
automation could read the settings but could not change the switch; its controls
did not respond and coordinate input reported `noWindowsAvailable`. The provider
change is therefore still required. Google consent and a complete production
OAuth round trip have not been exercised with a real user account.

## Saved header logo

The supplied black PACTUS wordmark is bundled at
`assets/brand/pactus-wordmark.png`. On the next authorized content-editor sign-in,
the app uploads it and replaces only the exact legacy header logo recorded in
`RequestedPactusLogoUpdate.previous`, using the existing editor RPC's expected
value check. The footer and other published media remain untouched. Later owner
uploads always win. Failed publication retains the confirmed saved logo.

The transparent asset was prepared with the built-in image generation tool from
the owner's fourth screenshot. Prompt:

> Edit the attached PACTUS wordmark only: remove the white background completely,
> make it transparent alpha. Preserve the exact black letters PACTUS, their heavy
> Garet Ultra Bold shapes, spacing and proportions. No new graphic, no shadow, no
> extra text. Trim the canvas to the wordmark with minimal transparent padding.
> Output a crisp high resolution transparent logo, a wide short canvas.
