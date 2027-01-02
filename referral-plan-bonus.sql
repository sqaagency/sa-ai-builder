-- SA CREATE v7: referral plan bonus (+50) + custom domain table.
-- Run once in Supabase SQL editor (project vrguzimexivngemtffxe), AFTER payment-setup.sql.
-- Rule: referred friend kabhi bhi (2 saal baad bhi) pehla paid plan BUY kare
-- (payment proof admin approve) to referrer ko +50 credits, sirf ek dafa
-- per referred user, sirf pehli paid purchase par.
-- Admin manual plan activation (sa_create_admin_set_plan) par bonus NAHI milta.
-- Signup referral +10/+10 pehle jaisa hi hai (sa_create_ensure_profile unchanged).

-- 1) Custom domains (paid users only, server-side check)
create table if not exists public.sa_create_domains(
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.sa_create_profiles(id) on delete cascade,
 domain text not null check(domain ~ '^(www\.)?[a-z0-9-]+(\.[a-z0-9-]+)+$'),
 hosting text not null default 'GitHub Pages',
 created_at timestamptz not null default now(),
 unique(user_id,domain)
);
alter table public.sa_create_domains enable row level security;
drop policy if exists sa_create_domains_own on public.sa_create_domains;
create policy sa_create_domains_own on public.sa_create_domains for all to authenticated
 using(user_id=auth.uid())
 with check(user_id=auth.uid() and exists(
   select 1 from public.sa_create_profiles p
   where p.id=auth.uid() and p.plan in ('starter','pro','studio')
     and (p.plan_expires_at is null or p.plan_expires_at>now())));
grant select,insert,update,delete on public.sa_create_domains to authenticated;

-- 2) Payment approve RPC: same as payment-setup.sql + referral +50 once.
create or replace function public.sa_create_admin_review_payment(p_id uuid,p_approve boolean)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_pay public.sa_create_payments; v_target uuid; v_credits int; v_bal int;
        v_referrer uuid; v_bonus boolean := false;
begin
 if lower(auth.jwt()->>'email')<>'sqaagency@gmail.com' then raise exception 'Admin only'; end if;
 select * into v_pay from public.sa_create_payments where id=p_id for update;
 if v_pay.id is null then raise exception 'Payment not found'; end if;
 if v_pay.status<>'pending' then raise exception 'Already %',v_pay.status; end if;
 if not p_approve then
   update public.sa_create_payments set status='rejected',reviewed_at=now() where id=p_id;
   return jsonb_build_object('status','rejected');
 end if;
 select id, referred_by into v_target, v_referrer
   from public.sa_create_profiles where email=lower(trim(v_pay.email));
 if v_target is null then raise exception 'User account not found for %. Ask user to create account with same email first.',v_pay.email; end if;
 v_credits:=case v_pay.plan when 'starter' then 100 when 'pro' then 300 when 'studio' then 800 end;
 update public.sa_create_profiles set plan=v_pay.plan,plan_expires_at=now()+interval '30 days' where id=v_target;
 perform public.sa_create_grant(v_target,v_credits,'plan:'||v_pay.plan,'payment:'||p_id::text);
 update public.sa_create_payments set status='approved',reviewed_at=now() where id=p_id;
 -- Referral bonus: pehli paid purchase par referrer ko +50, ek dafa per referred user.
 -- Ledger unique index (user_id,reason,ref) double grant rokta hai; ref referred user par fixed hai,
 -- is liye dusri purchase / dobara approve par bonus phir nahi milega. Koi expiry nahi.
 if v_referrer is not null and v_referrer<>v_target then
   v_bonus := public.sa_create_grant(v_referrer,50,'referral_plan_bonus','refplan:'||v_target::text);
 end if;
 select balance into v_bal from public.sa_create_profiles where id=v_target;
 return jsonb_build_object('status','approved','plan',v_pay.plan,'credits_added',v_credits,
   'balance',v_bal,'referral_bonus_50',v_bonus);
end $$;
revoke all on function public.sa_create_admin_review_payment(uuid,boolean) from public,anon;
grant execute on function public.sa_create_admin_review_payment(uuid,boolean) to authenticated;
-- NOTE: sa_create_admin_set_plan (manual activation) intentionally unchanged: no referral bonus.
