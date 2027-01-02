-- SA CREATE plans: run once in Supabase SQL editor (project vrguzimexivngemtffxe)
alter table public.sa_create_profiles add column if not exists plan text not null default 'free';
alter table public.sa_create_profiles add column if not exists plan_expires_at timestamptz;

create or replace function public.sa_create_admin_set_plan(p_email text,p_plan text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_target uuid; v_credits int; v_bal int;
begin
  if lower(auth.jwt()->>'email') <> 'sqaagency@gmail.com' then
    raise exception 'Admin only';
  end if;
  if p_plan not in ('free','starter','pro','studio') then
    raise exception 'Unknown plan: %', p_plan;
  end if;
  select id into v_target from public.sa_create_profiles where email=lower(trim(p_email));
  if v_target is null then raise exception 'User not found: %', p_email; end if;
  v_credits := case p_plan when 'starter' then 100 when 'pro' then 300 when 'studio' then 800 else 0 end;
  update public.sa_create_profiles
     set plan=p_plan,
         plan_expires_at=case when p_plan='free' then null else now()+interval '30 days' end
   where id=v_target;
  if v_credits > 0 then
    perform public.sa_create_grant(v_target, v_credits, 'plan:'||p_plan, 'plan:'||p_plan||':'||gen_random_uuid()::text);
  end if;
  select balance into v_bal from public.sa_create_profiles where id=v_target;
  return jsonb_build_object('plan',p_plan,'credits_added',v_credits,'balance',v_bal);
end $$;

revoke all on function public.sa_create_admin_set_plan(text,text) from public,anon;
grant execute on function public.sa_create_admin_set_plan(text,text) to authenticated;
