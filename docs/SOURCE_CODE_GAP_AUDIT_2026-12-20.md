# MAGIC CREATIONS — Source Code Gap Audit
Date: 20 December 2026
Branch reviewed: `ceo/project-completion-2026-11-18`
Scope: Static source review of the public site, dashboard, workspace, template library, authentication, cloud sync, media, guest APIs, and tracked Supabase migrations.

## Audit conclusion

**NO-GO for production release.** This review confirms substantial front-end and backend source exists, including real HTML invitation templates, customer authentication source, owner-scoped cloud-save source, and a public invitation resolver. It does not establish that these services are deployed or operational. PR #1 remains open and unmerged; the connected Supabase project was last checked as INACTIVE; Cloudflare preview builds have failed; and browser end-to-end tests have not been completed.

This is a source inspection, not a live browser, penetration, SQL execution, or deployment test.

## Confirmed and high-confidence gaps

### P0 — Release and hosting
- The development branch is not merged into `main`; the public GitHub Pages URL is not confirmed to serve this branch.
- The Cloudflare build failure still needs its exact first error block and build/root/output settings. Do not guess a fix or publish the repository root wholesale.
- No successful automated build/test or full browser acceptance run is established.
- The connected Supabase project was last checked as INACTIVE. Authentication, cloud save, public resolver, guest APIs, Storage and migrations cannot be treated as live-verified.

### P1 — Guest Gallery backend prerequisites are incomplete
- `guest-photo-upload.html` calls `/functions/v1/guest-lookup` and `/functions/v1/guest-gallery-upload`.
- `guest-gallery-upload/index.ts` calls RPC `mc_consume_guest_gallery_upload_attempt`.
- That RPC is not present in the five tracked migrations in this branch.
- The tracked migrations also do not create `guest_gallery_submissions` or the private `mc-guest-gallery-private` bucket. The owner moderation module expects both.
- Therefore the guest photo upload/moderation flow cannot be considered deployable from the tracked migration set. Do not enable the page or issue links until the database migration, private bucket/policies, Edge Functions, UI integration and tests are complete.
- The image endpoint checks file signatures, but does not fully decode/re-encode images or scan for malware. Add safe image processing before any public display.

### P1 — Guest Lookup protection
- The `guest-lookup` Edge Function validates a high-entropy token but has no endpoint-specific rate limit in its current implementation.
- A rate-limit design proposal exists, but it is not an executable migration and is not deployed.
- Implement and test atomic server-side throttling before production use.

### P1 — RSVP idempotency correctness
- The current `submit_guest_rsvp` SQL treats any duplicate `request_id` as an idempotent success. It does not verify that the existing request belongs to the same guest, invitation and response.
- A reused request ID can therefore produce a false success response for a different RSVP request. Update the function to compare the stored identity and response; return a conflict for mismatches; add retry and concurrency tests.
- The RSVP rate-limit SQL also needs tests proving that retries and conflicts are handled consistently.

### P1 — Invitation media privacy and server enforcement
- The existing `mc-invitation-media` bucket is public. It must only contain intentionally public invitation media, never private guest photos or confidential files.
- The browser upload module validates MIME type and file size, but client checks alone are not an enforcement boundary. Set and verify server-side Storage MIME and size limits and owner-scoped policies.
- Confirm deletion, orphan cleanup, cross-account access and playback on mobile before release.

### P1 — Migration preflight
- `20261119060449_function_access_rls_tuning.sql` creates policies on `public.mc_events` and `public.mc_guests`.
- The branch baseline migration defines `public.invitations` and `public.guests`, not those two legacy table names. Verify the target database really has `mc_events` and `mc_guests` before applying this migration; otherwise the migration will fail. Reconcile the schema and migration order before any live SQL execution.
- No migration has been applied to the connected project. Repository SQL is not proof of live schema state.

### P2 — Product features and customer journey
- Orders, payment processing, protected admin workflows and billing are not complete production services.
- Guest Book owner moderation and RSVP dashboard synchronization need full live verification.
- Guest Gallery QR/mobile verification and the owner-to-guest upload journey remain incomplete.
- The public invitation resolver and `/i/{slug}` route exist in source, but a real published invitation has not been tested end-to-end.
- The public landing page has a Sinhala/English switch; customer login, dashboard and parts of the workspace remain predominantly English or only partly translated. Complete and review all customer-facing Sinhala/English text.
- Verify that all 12 template-library preview links and “Use this template” routes load the correct real HTML template and transfer the selected template into a new invitation.

## Required test matrix before release

1. New account signup, email confirmation, sign-in, password reset, sign-out and expired-session handling.
2. Account A/B isolation: create, edit, delete, publish and unpublish; verify no cross-account reads or writes.
3. Cloud save: offline edits, concurrent edits, slug collisions, stale revision conflicts and account switching.
4. Publish a real invitation; open `/i/{slug}` on desktop/mobile; verify only sanitized published fields are visible; unpublish and verify access is denied.
5. Each template: full preview, use-template flow, editor hydration, Sinhala/English, mobile layout and media playback.
6. Image/video/audio uploads: server-side type/size enforcement, owner isolation, public URL behavior, delete and orphan cleanup.
7. Guest token issue/revoke/expiry, guest lookup throttling, RSVP accept/decline, idempotent retries and request-ID mismatch conflicts.
8. Guest Gallery: private upload, rate limiting, invalid image payloads, owner-only moderation, signed URL expiry, QR/mobile verification and approved gallery display.
9. Guest Book: public submission, pending state, owner approve/reject, and only approved entries visible publicly.
10. Orders/admin authorization, backup/restore, accessibility, performance, security headers and deployment rollback.
11. Cloudflare/GitHub Pages production build and all public routes from the exact release commit.

## Recommended next order

1. Obtain the Cloudflare build error and settle one hosting path.
2. Restore/verify the intended Supabase project as ACTIVE; inspect actual migration history and schema.
3. Reconcile the migration preflight and fix RSVP idempotency.
4. Complete Guest Lookup and Gallery rate-limit/private-storage prerequisites.
5. Harden invitation media Storage limits and privacy.
6. Complete customer journey, bilingual and mobile tests.
7. Only then request release approval and deploy.

## Actions deliberately not taken

No PR merge, deployment, Supabase migration, bucket creation, Edge Function deployment, secret change, paid resource creation, or production setting change was performed during this audit.


## Follow-up correction — 27 December 2026

A deeper review of the complete migration sequence corrects two findings above:

- **RSVP idempotency:** The initial migration `20261119060313_guest_tokens_rsvp.sql` contains the unsafe first version. However, the later migration `20261119060356_security_hardening.sql` replaces `public.submit_guest_rsvp` with the corrected implementation: it checks the existing request's invitation, guest and response, returns `conflict: true` for mismatches, and returns idempotent success only for an exact replay. The Edge Function `supabase/functions/guest-rsvp/index.ts` already maps this conflict to HTTP 409. Therefore this is **not a missing source-code patch** in the current branch. The remaining blocker is to verify that the complete migration sequence was applied to the intended live project and run the documented concurrency/replay tests. The connected project was last observed as INACTIVE, so live status remains unverified.
- **Legacy RLS migration:** `20261119060449_function_access_rls_tuning.sql` does not unconditionally require `mc_events` and `mc_guests`. It checks whether both legacy tables exist, skips the legacy policies when both are absent, and fails clearly if only one exists or required columns are missing. This is a deliberate compatibility guard for the current `invitations` / `guests` baseline. The live schema still needs verification before applying migrations.

### Updated disposition

- Remove the claim that the latest source migration sequence still has the RSVP request-ID collision defect.
- Keep the live migration-history and end-to-end RSVP verification as release gates.
- No SQL was executed, no migration was applied, and no Edge Function was deployed during this follow-up.
