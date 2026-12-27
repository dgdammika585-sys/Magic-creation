begin;

revoke all on function public.is_magic_creations_admin() from public, anon;
grant execute on function public.is_magic_creations_admin() to authenticated;

drop policy if exists "public read approved wishes" on public.guestbook_entries;
drop policy if exists "invitation owners read guestbook submissions" on public.guestbook_entries;
create policy "anon read approved wishes" on public.guestbook_entries
for select to anon using (approved = true);
create policy "authenticated read approved or owned wishes" on public.guestbook_entries
for select to authenticated
using (
  approved = true
  or exists (
    select 1 from public.invitations i
     where i.id = invitation_id and i.owner_id = (select auth.uid())
  )
  or public.is_magic_creations_admin()
);

-- This repository contains two historical schema generations:
--   * current baseline: public.invitations / public.guests
--   * legacy starter:   public.mc_events / public.mc_guests
-- Do not make the legacy tables mandatory for installations using the current
-- baseline. If both legacy tables exist, retain their owner-scoped policies.
-- If only one exists, fail clearly rather than leave a partial legacy schema.
do $migration$
declare
  has_legacy_events boolean := to_regclass('public.mc_events') is not null;
  has_legacy_guests boolean := to_regclass('public.mc_guests') is not null;
  has_event_owner boolean;
  has_guest_owner boolean;
  has_guest_event_id boolean;
begin
  if has_legacy_events <> has_legacy_guests then
    raise exception
      'Incomplete legacy Magic Creations schema: public.mc_events and public.mc_guests must either both exist or both be absent.';
  end if;

  if has_legacy_events then
    select exists (
      select 1 from information_schema.columns
       where table_schema = 'public' and table_name = 'mc_events'
         and column_name = 'owner_id'
    ) into has_event_owner;

    select exists (
      select 1 from information_schema.columns
       where table_schema = 'public' and table_name = 'mc_guests'
         and column_name = 'owner_id'
    ) into has_guest_owner;

    select exists (
      select 1 from information_schema.columns
       where table_schema = 'public' and table_name = 'mc_guests'
         and column_name = 'event_id'
    ) into has_guest_event_id;

    if not (has_event_owner and has_guest_owner and has_guest_event_id) then
      raise exception
        'Legacy Magic Creations tables are missing required owner_id/event_id columns; review the schema before applying RLS policies.';
    end if;

    execute 'drop policy if exists "Owners manage their events" on public.mc_events';
    execute $policy$
      create policy "Owners manage their events" on public.mc_events
      for all to authenticated
      using ((select auth.uid()) = owner_id)
      with check ((select auth.uid()) = owner_id)
    $policy$;

    execute 'drop policy if exists "Owners manage their guests" on public.mc_guests';
    execute $policy$
      create policy "Owners manage their guests" on public.mc_guests
      for all to authenticated
      using ((select auth.uid()) = owner_id)
      with check (
        (select auth.uid()) = owner_id
        and exists (
          select 1 from public.mc_events e
           where e.id = event_id and e.owner_id = (select auth.uid())
        )
      )
    $policy$;
  end if;
end
$migration$;

commit;
