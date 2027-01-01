-- SA CREATE accounts + credits. Run once in Supabase SQL Editor (project vrguzimexivngemtffxe).
create extension if not exists pgcrypto;

create table if not exists public.sa_create_profiles(
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  normalized_email text not null,
  referral_code text not null unique,
  referred_by uuid references public.sa_create_profiles(id),
  balance int not null default 0 check(balance>=0),
  last_daily date,
  created_at timestamptz not null default now()
);
create index if not exists sa_create_profiles_norm_idx on public.sa_create_profiles(normalized_email);
create table if not exists public.sa_create_ledger(
  id bigint generated always as identity primary key,
  user_id uuid not null references public.sa_create_profiles(id) on delete cascade,
  amount int not null,
  reason text not null,
  ref text,
  created_at timestamptz not null default now()
);
create unique index if not exists sa_create_ledger_once
  on public.sa_create_ledger(user_id,reason,ref) where ref is not null;
alter table public.sa_create_profiles enable row level security;
alter table public.sa_create_ledger enable row level security;
drop policy if exists sa_create_profile_own on public.sa_create_profiles;
create policy sa_create_profile_own on public.sa_create_profiles for select to authenticated
  using(id=auth.uid() or (auth.jwt()->>'email')='sqaagency@gmail.com');
drop policy if exists sa_create_ledger_own on public.sa_create_ledger;
create policy sa_create_ledger_own on public.sa_create_ledger for select to authenticated
  using(user_id=auth.uid() or (auth.jwt()->>'email')='sqaagency@gmail.com');

-- Disposable / temp-mail domains: blocked at account creation (server side).
create or replace function public.sa_create_block_temp_mail() returns trigger
language plpgsql security definer set search_path=public as $$
declare d text := lower(split_part(new.email,'@',2));
begin
  if d in ('mailinator.com','tempmail.com','temp-mail.org','10minutemail.com','10minutemail.net',
    'guerrillamail.com','guerrillamail.net','sharklasers.com','yopmail.com','yopmail.fr','throwawaymail.com',
    'getnada.com','nada.email','maildrop.cc','dispostable.com','fakeinbox.com','trashmail.com','trashmail.net',
    'mintemail.com','mohmal.com','tempinbox.com','emailondeck.com','mytemp.email','tempmailo.com','tempmail.plus',
    'burnermail.io','inboxkitten.com','mailnesia.com','mailcatch.com','spamgourmet.com','deadaddress.com',
    'mailnull.com','discard.email','discardmail.com','jetable.org','anonymbox.com','binkmail.com','bobmail.info',
    'chammy.info','devnullmail.com','dontsendmespam.de','dumpmail.de','e4ward.com','emailias.com','emkei.cz',
    'enterto.com','fastacura.com','filzmail.com','gishpuppy.com','haltospam.com','ieatspam.eu','ihateyoualot.info',
    'imails.info','incognitomail.org','ip6.pp.ua','kasmail.com','killmail.com','klassmaster.com','klzlk.com',
    'kurzepost.de','lackmail.net','lags.us','lhsdv.com','lookugly.com','lopl.co.cc','lr78.com','maboard.com',
    'mailbidon.com','mailblocks.com','mailbucket.org','mailcat.biz','maildx.com','maileater.com','mailexpire.com',
    'mailfreeonline.com','mailin8r.com','mailinator.net','mailinator2.com','mailincubator.com','mailismagic.com',
    'mailme.lv','mailmetrash.com','mailmoat.com','mailnator.com','mailorg.org','mailpick.biz','mailrock.biz',
    'mailscrap.com','mailshell.com','mailsiphon.com','mailslite.com','mailspoofing.com','mailzilla.com',
    'meltmail.com','messagebeamer.de','misterpinball.de','mymail-in.net','mymailoasis.com','netmails.net',
    'netmails.com','neverbox.com','no-spam.ws','nobulk.com','noclickemail.com','nogmailspam.info','nomail.xl.cx',
    'nomail2me.com','nomorespamemails.com','nospam.ze.tc','nospam4.us','nospamfor.us','nowmymail.com','nurfuerspam.de',
    'objectmail.com','obobbo.com','odnorazovoe.ru','oneoffemail.com','onewaymail.com','onlatedotcom.info',
    'online.ms','opayq.com','ordinaryamerican.net','otherinbox.com','ourklips.com','outlawspam.com','ovpn.to',
    'owlpic.com','pancakemail.com','pcusers.otherinbox.com','pecinan.com','pecinan.net','pepbot.com','pfui.ru',
    'pjjkp.com','plexolan.de','politikerclub.de','poofy.org','pookmail.com',
    'privatdemail.net','proxymail.eu','prtnx.com','punkass.com','put2.net','putthisinyourspamdatabase.com',
    'quickinbox.com','rcpt.at','realtyalerts.ca','recursor.net','regbypass.com','rejectmail.com',
    'reliable-mail.com','rhyta.com','rklips.com','rmqkr.net','rppkn.com','rtrtr.com','s0ny.net',
    'safe-mail.net','safetypost.de','sandelf.de','saynotospams.com','schafmail.de','schmeissweg.tk','schoolmail.com',
    'schrott-email.de','secretemail.de','secure-mail.biz','selfdestructingmail.com','sendspamhere.com',
    'senseless-entertainment.com','services391.com','sharklasers.com','shieldemail.com','shiftmail.com',
    'shitmail.me','shitmail.org','shmeriously.com','shortmail.net','sibmail.com','skeefmail.com',
    'slapsfromlastnight.com','slaskpost.se','slopsbox.com','smashmail.de','smellfear.com','snakemail.com',
    'sneakemail.com','snkmail.com','sofimail.com','sogetthis.com','sohus.cn','solvemail.info','spamail.de',
    'spamarrest.com','spamavert.com','spambob.com','spambob.net','spambob.org','spambog.com','spambog.de',
    'spambog.net','spambog.ru','spambox.info','spambox.irishspringrealty.com','spambox.us','spamcannon.com',
    'spamcannon.net','spamcon.org','spamcorptastic.com','spamcowboy.com','spamcowboy.net','spamcowboy.org',
    'spamday.com','spamdecoy.net','spamex.com','spamfighter.cf','spamfighter.ga','spamfighter.gq','spamfighter.ml',
    'spamfighter.tk','spamfree.eu','spamfree24.com','spamfree24.de','spamfree24.eu','spamfree24.info',
    'spamfree24.net','spamfree24.org','spamgoes.in','spamgourmet.com','spamgourmet.net','spamgourmet.org',
    'spamherelots.com','spamhereplease.com','spamhole.com','spamify.com','spaminator.de','spamkill.info',
    'spaml.com','spaml.de','spammotel.com','spamobox.com','spamoff.de','spamomni.com','spamorg.com','spampro.de',
    'spamproof.com','spamsalad.in','spamslicer.com','spamspot.com','spamstack.net','spamthis.co.uk',
    'spamthisplease.com','spamtrail.com','spamtroll.net','spamwc.cf','spamwc.ga','spamwc.gq','spamwc.ml',
    'spamwc.tk','speed.1s.fr','spikio.com','spoofmail.de','squizzy.de','sry.li','ssl.tls.cloudns.asia',
    'startkeys.com','stinkefinger.net','stop-my-spam.pp.ua','stuffmail.de','super-auswahl.de','supergreatmail.com',
    'supermailer.jp','suremail.info','talkinator.com','teewars.org','teleosaurs.xyz','teleworm.com','teleworm.us',
    'temp-mail.com','temp-mail.io','temp-mail.ru','tempail.com','tempalias.com','tempemail.biz','tempemail.com',
    'tempemail.net','tempinbox.co.uk','tempinbox.com','tempmail.eu','tempmail.it','tempmail2.com','tempmaildemo.com',
    'tempmailer.com','tempmailer.de','tempmailgen.com','tempmailin.com','tempmailo.com','tempmailplus.com',
    'tempmailpro.com','tempmailx.com','tempmailx.net','tempmailx.org','tempmailxyz.com','tempomail.fr',
    'temporarily.de','temporaryemail.net','temporaryemail.us','temporaryforwarding.com','temporaryinbox.com',
    'temporarymailaddress.com','tempsky.com','tempymail.com','thanksnospam.info','thankyou2010.com',
    'thisisnotmyrealemail.com','thismail.net','throwam.com','throwaway.email','throwawaymail.com','tilien.com',
    'tittbit.in','tizi.com','tmail.com','tmail.ws','tmailinator.com','toiea.com','toomail.biz','topranklist.de',
    'tormail.org','tradermail.info','trash-amil.com','trash-mail.at','trash-mail.com','trash-mail.de',
    'trash-mail.ga','trash-mail.gq','trash-mail.ml','trash-mail.tk','trash2009.com','trash2010.com',
    'trash2011.com','trashcanmail.com','trashdevil.com','trashdevil.de','trashemail.de','trashimail.com',
    'trashinbox.com','trashmail.at','trashmail.com','trashmail.de','trashmail.me','trashmail.net','trashmail.org',
    'trashmail.ws','trashmailer.com','trashymail.com','trashymail.net','trialmail.de','trillianpro.com',
    'trollmail.com','trollmail.net','trollmail.org','trungtamthoitrang.com','ttirv.com','turual.com','twinmail.de',
    'tyldd.com','uggsrock.com','umail.net','uroid.com','us.af','venompen.com','veryrealemail.com','viditag.com',
    'viewcastmedia.com','viewcastmedia.net','viewcastmedia.org','vomoto.com','vsimcard.com','vubby.com',
    'walala.org','walkmail.net','walkmail.ru','wasteland.rfc822.org','watch-harry-potter.com','webm4il.info',
    'wegwerf-email-addressen.de','wegwerf-email.de','wegwerf-emails.de','wegwerfadresse.de','wegwerfemail.com',
    'wegwerfemail.de','wegwerfmail.de','wegwerfmail.info','wegwerfmail.net','wegwerfmail.org','wegwerfsadresse.de',
    'wetrainbayarea.com','wetrainbayarea.org','wh4f.org','whopy.com','whyspam.me','willhackforfood.biz',
    'willselfdestruct.com','winemaven.info','wolfsmail.tk','wollan.info','writeme.us',
    'wronghead.com','wuzup.net','wuzupmail.net','www.e4ward.com','www.mailinator.com','wwwnew.eu','x.ip6.li',
    'xagloo.com','xemaps.com','xents.com','xmaily.com','xoxy.net','xyzfree.net','yapped.net',
    'yep.it','yogamaven.com','yopmail.com','yopmail.fr','yopmail.net','yopmail.org','yopmail.pp.ua',
    'yopmail.xyz','you-spam.com','youmailr.com','ypmail.webarnak.fr','yuurok.com',
    'z1p.biz',
    'zehnminuten.de','zehnminutenmail.de','zepp.dk','zetmail.com','zhaowei.net','zippymail.info','zoaxe.com',
    'zoemail.com','zoemail.net','zoemail.org','zomg.info','zxcv.com','zxcvbnm.com','zzz.com')
  then raise exception 'Temporary email addresses are not allowed on SA CREATE.';
  end if;
  return new;
end $$;
drop trigger if exists sa_create_block_temp_mail_trg on auth.users;
create trigger sa_create_block_temp_mail_trg before insert on auth.users
  for each row execute function public.sa_create_block_temp_mail();

create or replace function public.sa_create_normalize_email(e text) returns text
language sql immutable as $$
  select case when split_part(lower(e),'@',2) in ('gmail.com','googlemail.com')
    then replace(split_part(split_part(lower(e),'@',1),'+',1),'.','')||'@gmail.com'
    else split_part(lower(e),'@',1)||'@'||split_part(lower(e),'@',2) end
$$;

create or replace function public.sa_create_grant(p_user uuid,p_amount int,p_reason text,p_ref text)
returns boolean language plpgsql security definer set search_path=public as $$
begin
  insert into public.sa_create_ledger(user_id,amount,reason,ref) values(p_user,p_amount,p_reason,p_ref)
    on conflict(user_id,reason,ref) where ref is not null do nothing;
  if not found then return false; end if;
  update public.sa_create_profiles set balance=balance+p_amount where id=p_user;
  return true;
end $$;

-- Creates profile on first login: +5 new-account, +10 daily (PKT date),
-- referral: +10 to new user and +10 to referrer (once, no self-referral,
-- no bonus if same normalized email already had an account).
create or replace function public.sa_create_ensure_profile(p_referral text default null)
returns jsonb language plpgsql security definer set search_path=public as $$
declare
  v_uid uuid := auth.uid(); v_email text := lower(auth.jwt()->>'email');
  v_prof public.sa_create_profiles; v_ref public.sa_create_profiles;
  v_today date := (now() at time zone 'Asia/Karachi')::date; v_is_new boolean := false;
  v_dup boolean;
begin
  if v_uid is null or v_email is null then raise exception 'Login required'; end if;
  select * into v_prof from public.sa_create_profiles where id=v_uid;
  if not found then
    v_is_new := true;
    v_dup := exists(select 1 from public.sa_create_profiles
      where normalized_email=public.sa_create_normalize_email(v_email));
    insert into public.sa_create_profiles(id,email,normalized_email,referral_code)
    values(v_uid,v_email,public.sa_create_normalize_email(v_email),
      upper(substr(md5(v_uid::text||random()::text),1,8)))
    returning * into v_prof;
    if not v_dup then
      perform public.sa_create_grant(v_uid,5,'signup_bonus','signup');
      if p_referral is not null and trim(p_referral)<>'' then
        select * into v_ref from public.sa_create_profiles
          where referral_code=upper(trim(p_referral)) and id<>v_uid;
        if found and v_ref.normalized_email<>v_prof.normalized_email then
          update public.sa_create_profiles set referred_by=v_ref.id where id=v_uid;
          perform public.sa_create_grant(v_uid,10,'referral_bonus','ref:'||v_ref.id::text);
          perform public.sa_create_grant(v_ref.id,10,'referral_reward','ref:'||v_uid::text);
        end if;
      end if;
    end if;
  end if;
  if v_prof.last_daily is distinct from v_today then
    if public.sa_create_grant(v_uid,10,'daily','daily:'||v_today::text) then
      update public.sa_create_profiles set last_daily=v_today where id=v_uid;
    end if;
  end if;
  select * into v_prof from public.sa_create_profiles where id=v_uid;
  return jsonb_build_object('email',v_prof.email,'balance',v_prof.balance,
    'referral_code',v_prof.referral_code,'is_new',v_is_new);
end $$;

create or replace function public.sa_create_spend(p_ref text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_bal int; v_recent int;
begin
  if v_uid is null then raise exception 'Login required'; end if;
  select count(*) into v_recent from public.sa_create_ledger
    where user_id=v_uid and reason='generation' and created_at>now()-interval '1 minute';
  if v_recent>=3 then raise exception 'Too fast. Wait a minute and retry.'; end if;
  update public.sa_create_profiles set balance=balance-1
    where id=v_uid and balance>=1 returning balance into v_bal;
  if not found then raise exception 'No credits left. Come back tomorrow for 10 free credits, or invite a friend for +10.'; end if;
  insert into public.sa_create_ledger(user_id,amount,reason,ref) values(v_uid,-1,'generation',p_ref);
  return jsonb_build_object('balance',v_bal);
end $$;

create or replace function public.sa_create_refund(p_ref text)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_uid uuid:=auth.uid(); v_bal int;
begin
  if v_uid is null then raise exception 'Login required'; end if;
  if not exists(select 1 from public.sa_create_ledger where user_id=v_uid and reason='generation' and ref=p_ref)
    then raise exception 'Nothing to refund'; end if;
  perform public.sa_create_grant(v_uid,1,'refund','refund:'||p_ref);
  select balance into v_bal from public.sa_create_profiles where id=v_uid;
  return jsonb_build_object('balance',v_bal);
end $$;

create or replace function public.sa_create_admin_adjust(p_email text,p_amount int)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_target uuid; v_bal int;
begin
  if lower(auth.jwt()->>'email')<>'sqaagency@gmail.com' then raise exception 'Admin only'; end if;
  select id into v_target from public.sa_create_profiles where email=lower(trim(p_email));
  if v_target is null then raise exception 'User not found'; end if;
  perform public.sa_create_grant(v_target,p_amount,'admin_adjust','admin:'||gen_random_uuid()::text);
  select balance into v_bal from public.sa_create_profiles where id=v_target;
  return jsonb_build_object('balance',v_bal);
end $$;

revoke all on function public.sa_create_grant(uuid,int,text,text) from public,anon,authenticated;
grant execute on function public.sa_create_ensure_profile(text) to authenticated;
grant execute on function public.sa_create_spend(text) to authenticated;
grant execute on function public.sa_create_refund(text) to authenticated;
grant execute on function public.sa_create_admin_adjust(text,int) to authenticated;
