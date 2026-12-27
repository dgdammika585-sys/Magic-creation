# MAGIC CREATIONS — Guest Gallery Source Security Audit
Date: 2026-12-27
Branch: `ceo/project-completion-2026-11-18`
Scope: static review of the guest upload Edge Function, owner moderation module, guest photo-link issuer, SQL proposal and staging runbook.

## Result

**Not ready to enable for customers.** The repository contains a thoughtful source-only design for private guest uploads, but its required database objects and private Storage bucket are still represented by a proposal, not by an executable tracked migration or verified live infrastructure.

No database, bucket, function deployment, secrets, production setting or customer data was changed during this review.

## Verified strengths

- `guest-gallery-upload` validates a 64-character token, hashes it, checks expiry/revocation, verifies the guest belongs to the token's invitation, and requires the invitation to be published.
- Upload bytes are streamed with an 8 MiB cap; accepted declared MIME types are JPEG, PNG and WebP, and the implementation checks basic file signatures.
- Uploads are written to the intended private bucket path using a server-side admin client; browser code receives no direct Storage write capability.
- New submissions are marked `pending`; the owner moderation module creates short-lived (300-second) signed previews.
- The SQL proposal enables RLS, grants authenticated owners only SELECT and limited status/reviewed_at UPDATE, and restricts the upload-rate-limit RPC to service_role.
- On a failed submission-row insert, the upload function attempts to remove the newly uploaded object.
- The staging runbook already defines cross-owner, invalid-token, expiry, rate-limit, oversize, MIME mismatch and cleanup test cases.

## Blocking gaps and risks

### P0 — infrastructure is not installed or verified
The upload function depends on:
- `public.guest_gallery_submissions`
- `public.guest_gallery_rate_limits`
- `public.mc_consume_guest_gallery_upload_attempt(text)`
- private Storage bucket `mc-guest-gallery-private`
- the owner-only `storage.objects` SELECT policy

These objects exist in `docs/PRIVATE_GUEST_GALLERY_DATABASE_MIGRATION_PROPOSAL_2026-11-20.sql`, not in the tracked `supabase/migrations/` chain. The bucket must be created through Storage Dashboard/API, not by inserting into `storage.buckets`. Do not enable the guest page until infrastructure and function deployment are verified together.

### P1 — image validation is signature-only
The Edge Function checks a few leading bytes and MIME agreement. It does not fully decode and re-encode the image, enforce pixel/dimension limits, or scan content. A matching short header is not proof that the complete image is safe or renderable. Keep submissions private and previews owner-only; before any public gallery display, add a trusted image-processing pipeline (decode, dimension/pixel cap, re-encode to a safe output format, metadata stripping, and appropriate abuse scanning).

### P1 — no complete end-to-end verification
The source does not establish that the private bucket, Data API exposure, RLS policies, Storage policies, Edge Function secrets and deployment configuration are present in the connected project. The connected Supabase project was last observed INACTIVE. Do not infer live readiness from repository files.

### P1 — operational cleanup needs verification
The upload function removes the object if the database insert fails, but there is no demonstrated scheduled reconciliation for orphaned objects if a process is interrupted after Storage upload and before row insertion. Add a safe owner/invitation-scoped cleanup job with an age threshold and audit logging before broad rollout; never delete objects based only on an untrusted client path.

### P1 — guest lookup is not protected by endpoint-specific throttling
`guest-lookup` validates a high-entropy token but does not call an endpoint-specific rate-limit RPC. This is a separate endpoint from the gallery upload throttle. Add bounded abuse protection and test it without logging raw tokens or personal guest details.

### P2 — moderation and lifecycle behavior
- Confirm whether owners may change a previously approved/rejected decision; if not, enforce an explicit state transition rule in SQL.
- Define retention and deletion behavior for rejected submissions, guest removal, invitation deletion, and account deletion.
- Ensure logs never contain raw guest tokens, signed URLs, uploaded image bytes, or unnecessary guest personal data.

## Required next implementation sequence

1. Keep guest uploads disabled.
2. Reconcile the proposal against the exact baseline migration and current Data API exposure settings.
3. Prepare a new ordered migration file in the source branch only; review RLS, grants, RPC privilege, indexes and deletion behavior.
4. Add an explicit deployment checklist for private bucket limits and MIME allowlist.
5. Harden image processing before any public gallery feature.
6. Add endpoint-specific throttling for guest lookup.
7. Implement and test orphan-object reconciliation and retention.
8. Run the existing staging runbook with synthetic owners, invitations and guests only.
9. Verify all Edge Function deployments and secrets without exposing secret values.
10. Require explicit production approval after staging evidence is complete.

## Approval and execution boundary

This is a source-only audit. No SQL was executed; no migration was applied; no bucket was created; no Edge Function was deployed; no secrets or production settings were changed; and no public guest upload was enabled.
