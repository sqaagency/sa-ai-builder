-- SA CREATE payments + admin permission fix. Run once in Supabase SQL editor.
create extension if not exists pgcrypto;
alter table public.sa_create_profiles add column if not exists plan text not null default 'free';
alter table public.sa_create_profiles add column if not exists plan_expires_at timestamptz;

create table if not exists public.sa_create_payments(
 id uuid primary key default gen_random_uuid(),
 plan text not null check(plan in ('starter','pro','studio')),
 amount int not null check(amount in (499,999,1999)),
 customer_name text not null check(char_length(trim(customer_name)) between 2 and 100),
 email text not null check(email like '%@%'),
 whatsapp text not null check(char_length(trim(whatsapp)) between 7 and 20),
 method text not null check(method in ('EasyPaisa','JazzCash','Nayapay')),
 transaction_id text not null check(char_length(trim(transaction_id)) between 4 and 64),
 screenshot_path text not null check(screenshot_path like 'proofs/%'),
 status text not null default 'pending' check(status in ('pending','approved','rejected')),
 reviewed_at timestamptz, created_at timestamptz not null default now()
);
create unique index if not exists sa_create_payments_unique_trx on public.sa_create_payments(method,lower(trim(transaction_id)));
alter table public.sa_create_payments enable row level security;
drop policy if exists sa_create_payments_insert on public.sa_create_payments;
create policy sa_create_payments_insert on public.sa_create_payments for insert to anon,authenticated with check(status='pending');
drop policy if exists sa_create_payments_admin on public.sa_create_payments;
create policy sa_create_payments_admin on public.sa_create_payments for all to authenticated
 using(lower(auth.jwt()->>'email')='sqaagency@gmail.com') with check(lower(auth.jwt()->>'email')='sqaagency@gmail.com');
revoke all on public.sa_create_payments from anon; grant insert on public.sa_create_payments to anon;
grant select,insert,update,delete on public.sa_create_payments to authenticated;

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('sa-create-payments','sa-create-payments',false,5242880,array['image/jpeg','image/png','image/webp','image/gif'])
on conflict(id) do update set public=false,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif'];
drop policy if exists sa_create_pay_upload on storage.objects;
create policy sa_create_pay_upload on storage.objects for insert to anon,authenticated
 with check(bucket_id='sa-create-payments' and name like 'proofs/%');
drop policy if exists sa_create_pay_admin on storage.objects;
create policy sa_create_pay_admin on storage.objects for all to authenticated
 using(bucket_id='sa-create-payments' and lower(auth.jwt()->>'email')='sqaagency@gmail.com')
 with check(bucket_id='sa-create-payments' and lower(auth.jwt()->>'email')='sqaagency@gmail.com');

-- Permission denied fix: admin read policies + grants
grant select on public.sa_create_profiles,public.sa_create_ledger to authenticated;
drop policy if exists sa_create_profile_admin on public.sa_create_profiles;
create policy sa_create_profile_admin on public.sa_create_profiles for select to authenticated
 using(lower(auth.jwt()->>'email')='sqaagency@gmail.com');
drop policy if exists sa_create_ledger_admin on public.sa_create_ledger;
create policy sa_create_ledger_admin on public.sa_create_ledger for select to authenticated
 using(lower(auth.jwt()->>'email')='sqaagency@gmail.com');

create or replace function public.sa_create_admin_set_plan(p_email text,p_plan text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_target uuid; v_credits int; v_bal int;
begin
 if lower(auth.jwt()->>'email')<>'sqaagency@gmail.com' then raise exception 'Admin only'; end if;
 if p_plan not in ('free','starter','pro','studio') then raise exception 'Unknown plan'; end if;
 select id into v_target from public.sa_create_profiles where email=lower(trim(p_email));
 if v_target is null then raise exception 'User not found: %',p_email; end if;
 v_credits:=case p_plan when 'starter' then 100 when 'pro' then 300 when 'studio' then 800 else 0 end;
 update public.sa_create_profiles set plan=p_plan,plan_expires_at=case when p_plan='free' then null else now()+interval '30 days' end where id=v_target;
 if v_credits>0 then perform public.sa_create_grant(v_target,v_credits,'plan:'||p_plan,'plan:'||p_plan||':'||gen_random_uuid()::text); end if;
 select balance into v_bal from public.sa_create_profiles where id=v_target;
 return jsonb_build_object('plan',p_plan,'credits_added',v_credits,'balance',v_bal);
end $$;

create or replace function public.sa_create_admin_review_payment(p_id uuid,p_approve boolean)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_pay public.sa_create_payments; v_target uuid; v_credits int; v_bal int;
begin
 if lower(auth.jwt()->>'email')<>'sqaagency@gmail.com' then raise exception 'Admin only'; end if;
 select * into v_pay from public.sa_create_payments where id=p_id for update;
 if v_pay.id is null then raise exception 'Payment not found'; end if;
 if v_pay.status<>'pending' then raise exception 'Already %',v_pay.status; end if;
 if not p_approve then
   update public.sa_create_payments set status='rejected',reviewed_at=now() where id=p_id;
   return jsonb_build_object('status','rejected');
 end if;
 select id into v_target from public.sa_create_profiles where email=lower(trim(v_pay.email));
 if v_target is null then raise exception 'User account not found for %. Ask user to create account with same email first.',v_pay.email; end if;
 v_credits:=case v_pay.plan when 'starter' then 100 when 'pro' then 300 when 'studio' then 800 end;
 update public.sa_create_profiles set plan=v_pay.plan,plan_expires_at=now()+interval '30 days' where id=v_target;
 perform public.sa_create_grant(v_target,v_credits,'plan:'||v_pay.plan,'payment:'||p_id::text);
 update public.sa_create_payments set status='approved',reviewed_at=now() where id=p_id;
 select balance into v_bal from public.sa_create_profiles where id=v_target;
 return jsonb_build_object('status','approved','plan',v_pay.plan,'credits_added',v_credits,'balance',v_bal);
end $$;
revoke all on function public.sa_create_admin_set_plan(text,text),public.sa_create_admin_review_payment(uuid,boolean) from public,anon;
grant execute on function public.sa_create_admin_set_plan(text,text),public.sa_create_admin_review_payment(uuid,boolean) to authenticated;
