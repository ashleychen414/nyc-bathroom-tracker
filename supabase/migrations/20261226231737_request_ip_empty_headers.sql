-- request_ip(): an empty request.headers setting means no address, not an error. After a
-- transaction that set the headers ends, Postgres leaves the setting as '' on that connection,
-- and casting '' to json fails, which would block the edit instead of just skipping the
-- per-network count. Found by supabase/tests/places_rls.sql.
create or replace function public.request_ip()
returns text
language sql
stable
set search_path = ''
as $$
  select nullif(trim(coalesce(
    h ->> 'cf-connecting-ip',
    (string_to_array(h ->> 'x-forwarded-for', ','))[array_length(string_to_array(h ->> 'x-forwarded-for', ','), 1)],
    '')), '')
  from (select nullif(current_setting('request.headers', true), '')::json as h) x
$$;
revoke execute on function public.request_ip() from public, anon, authenticated;
