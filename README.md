# MAGIC CREATIONS — Digital Invitations

MAGIC CREATIONS is a Sri Lankan digital-invitation platform project. This repository contains the public website prototype, customer dashboard and invitation workspace source, real HTML invitation designs, and Supabase integration/backend source.

## Public links

- Current public GitHub Pages URL (may serve the older `main` branch): https://dgdammika585-sys.github.io/Magic-creation/
- Development repository: https://github.com/dgdammika585-sys/Magic-creation
- Development branch: `ceo/project-completion-2026-11-18`
- Platform completion pull request: https://github.com/dgdammika585-sys/Magic-creation/pull/1

**Release warning:** The development branch has not been merged. The public GitHub Pages URL is not confirmed to serve this branch. Do not use it as a production customer platform or store confidential guest/customer data until the release gates below are completed.

## What is present in the development source

- Sinhala/English public marketing page and WhatsApp enquiry links.
- Customer login and dashboard source.
- Event workspace and invitation editor source.
- A library of actual HTML invitation templates with full-page previews (not just static template cards).
- Supabase authentication and owner-scoped invitation cloud-save integration source.
- Public invitation slug resolver for the `/i/{slug}` route and sanitized published invitation data.
- Owner media upload source for the existing public invitation-media bucket.
- Guest Management, RSVP, guest-token, Guest Book and Guest Gallery-related source and database work.

These are source-code capabilities, not a statement that every feature is deployed or production-tested. Some pages may still use sample/local data until the relevant backend services and real-user tests are complete.

## Current release status — 20 December 2026

- PR #1 is open and not merged; GitHub reported it as mergeable during the 20 December audit.
- The PR has received additional documentation-only commits during the audit; check the live PR for the current head SHA and file/commit totals.
- The latest queried commit-status and workflow-run lists were empty. No successful automated build/test is established.
- Cloudflare preview builds repeatedly reported **Failed**, including the build associated with commit `957ad3d`. The exact Cloudflare build error has not been retrieved, so the immediate cause is not confirmed.
- The branch has no root `package.json`, `wrangler.toml`, or `wrangler.jsonc`. The previous reported command `npx wrangler deploy` therefore has no repository Wrangler configuration to read.
- The Supabase project connected to this source was last checked as `INACTIVE`; database operations and Edge Function deployment must wait until the project is active and verified.
- Browser end-to-end, cross-account, mobile, public-link, upload/playback and full customer-journey tests remain outstanding.

## Important incomplete features and safety limits

- Guest Gallery is not production-ready. Private bucket/policies, verified guest upload service, guest QR/mobile verification, workspace wiring and end-to-end tests remain outstanding.
- Guest Book moderation and RSVP dashboard synchronization need full live verification.
- Orders, payment processing and protected admin workflows are not complete production services.
- The existing invitation media bucket is public. Do not use it for private guest photos or confidential files.
- Guest token lookup rate limiting and RSVP idempotency improvements have design proposals only; they are not applied database migrations.
- Supabase migrations in the repository are not proof that the live project has the same schema. Verify migration history and schema before applying anything.
- The browser client must contain only a publishable key. Never commit a Supabase secret/service-role key or expose it to browser code.
- Do not merge, deploy, change production settings, create billable resources, apply database migrations, or change secrets without the project owner's explicit approval.

## Hosting decision required

The repository contains a static website plus private development and backend material. Do not publish the repository root wholesale as static assets.

Choose and verify one hosting path before release:

1. **GitHub Pages:** confirm the Pages source branch/folder, merge only after review, then verify the actual deployed pages and routes.
2. **Cloudflare Workers static assets:** create a dedicated public output directory containing only required public assets, exclude docs/backend/SQL/secrets, add a current Wrangler static-assets configuration, and pass preview/security checks before production rollout.

Do not guess a Wrangler configuration or move the whole repository into a public output directory.

## Local preview

Serve the development branch with a local static HTTP server (not `file://`) so ES modules, relative assets and routes work. Open `index.html`, then test the template library, login, dashboard and workspace. A real published invitation and active backend are required to verify a public `/i/{slug}` link.

## Support

WhatsApp enquiries: +94 75 957 9143

---

This README distinguishes source implementation from verified deployment. Update the release status only after checking the live GitHub, hosting and Supabase state.
