# SA CREATE — Accounts + Credits

## Rules (as ordered)
- Account create / login with **email code** (6-digit OTP, no password).
- **Temp / disposable mail blocked** twice: in the page, and server-side by a
  trigger on `auth.users` (~380 disposable domains) so it cannot be bypassed.
- **Beautiful email template**: `email-template.html` (SA CREATE gradient, big code).
- Credits: **10 free daily** (Asia/Karachi date) + **5 on first account**
  = 15 on day one. **Referral: +10 to referrer and +10 to the new user.**
- **1 credit = 1 generation or 1 chat edit.** Credit is deducted before the AI
  call and **auto-refunded if generation fails**.
- Anti-abuse: referral once only, no self-referral, Gmail dot/plus aliases get
  no second signup/referral bonus, ledger unique keys stop double daily/signup/
  referral grants, max 3 generations/minute, 60s code-resend cooldown in UI,
  RLS: users see only their own profile/ledger.
- Admin: `admin.html` (sqaagency@gmail.com only) — users, balances, recent
  activity, manual credit adjust.

## Deploy steps (parent / browser)
1. Supabase project `vrguzimexivngemtffxe` → SQL Editor → run `setup.sql`.
2. Supabase → Authentication → Emails → **Magic Link** template:
   subject `Your SA CREATE login code: {{ .Token }}`, body = `email-template.html`.
   Paste the same into **Confirm signup**. (Default template sends a link;
   the code only appears after this step.)
3. Supabase → Authentication → URL Configuration: Site URL
   `https://sqaagency.github.io/sa-ai-builder/`.
   Note: built-in Supabase email is rate-limited (few emails/hour on free tier);
   for volume, add custom SMTP later.
4. Upload `index.html`, `admin.html`, `logo.png` to repo `sqaagency/sa-ai-builder`
   (GitHub account: sqaagency), wait for Pages, hard-refresh.
5. Live test: new email → code arrives with template → balance 15;
   generate → 14; invite link `?ref=CODE` second email → new user 25,
   referrer +10; temp mail (e.g. mailinator) → blocked message;
   admin.html login sqaagency@gmail.com → users list.

## Files
- `index.html` — updated site (login modal, credits pill, Invite +10, credit gate)
- `admin.html` — admin panel
- `setup.sql` — tables, RLS, temp-mail trigger, credit RPCs
- `email-template.html` — beautiful OTP email
- `auth-snippet.html` — source of the injected auth code (reference)
- `logo.png` — unchanged

## Tested locally
- JS syntax check pass (auth + main + admin scripts).
- Credit math: day one 15, with referral 25, referrer +10, generation −1.
- NOT live-tested: SQL run, OTP email delivery/template, referral end-to-end —
  needs Supabase dashboard + GitHub deploy (browser).
