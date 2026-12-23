-- 0044_promo_codes_must_be_capped.sql
--
-- Makes every promo code have a finite use cap at the database boundary.
-- The values of individual codes remain live data and are not committed.

do $$
begin
  if not exists (
    select 1 from pg_constraint
     where conrelid = 'public.skin_codes'::regclass
       and conname  = 'skin_codes_max_uses_capped'
  ) then
    alter table public.skin_codes
      add constraint skin_codes_max_uses_capped
      check (max_uses is not null and max_uses >= 0)
      not valid;
    raise notice 'added constraint skin_codes_max_uses_capped (uncapped codes can no longer be created)';
  else
    raise notice 'constraint skin_codes_max_uses_capped already present';
  end if;
end
$$;

alter table public.skin_codes alter column max_uses drop default;

do $$
begin
  alter table public.skin_codes validate constraint skin_codes_max_uses_capped;
  raise notice 'constraint validated - no uncapped promo code exists';
exception when check_violation then
  raise warning 'constraint NOT validated: at least one EXISTING promo code is uncapped.';
  raise warning 'new codes are already blocked. Cap the existing offenders and re-run this migration to validate.';
end
$$;

