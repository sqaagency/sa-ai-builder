
(function(){
"use strict";
var SUPABASE_URL="https://vrguzimexivngemtffxe.supabase.co";
var SUPABASE_KEY="sb_publishable_y8SE08yxx42L0ZnGAH-yxg_i87uZpO0";
var TEMP=["mailinator.com","tempmail.com","temp-mail.org","temp-mail.io","10minutemail.com","guerrillamail.com","sharklasers.com","yopmail.com","throwawaymail.com","getnada.com","maildrop.cc","dispostable.com","fakeinbox.com","trashmail.com","mintemail.com","mohmal.com","tempinbox.com","emailondeck.com","mytemp.email","tempmailo.com","burnermail.io","inboxkitten.com","mailnesia.com","spamgourmet.com","discard.email","jetable.org","tempail.com","tempmail.plus","mailcatch.com","deadaddress.com","anonymbox.com","binkmail.com","meltmail.com","spambox.us","tempmailx.com","temporaryemail.net","throwaway.email","tmail.com","trashymail.com","wegwerfmail.de","yopmail.fr","mailnator.com","inboxkitten.com","luxusmail.org","fakemail.net","generator.email","emailfake.com","temp-mail.com","tempmailaddress.com","minuteinbox.com","mail.tm","mail.gw","guerrillamail.net","grr.la","pokemail.net","spam4.me","bccto.me","chacuo.net","027168.com","zainmax.net","vomoto.com","rhyta.com","dayrep.com","einrot.com","fleckens.hu","gustr.com","jourrapide.com","superrito.com","teleworm.us","armyspy.com","cuvox.de","e-recht24.de","frapmail.com","getairmail.com","harakirimail.com","imgof.com","inoutmail.de","inoutmail.eu","inoutmail.info","inoutmail.net","kasmail.com","kiois.com","klzlk.com","kurzepost.de","lags.us","lookugly.com","maboard.com","mailbidon.com","mailbucket.org","maildx.com","maileater.com","mailfreeonline.com","mailin8r.com","mailincubator.com","mailismagic.com","mailme.lv","mailmetrash.com","mailmoat.com","mailorg.org","mailpick.biz","mailrock.biz","mailscrap.com","mailshell.com","mailsiphon.com","mailslite.com","mailzilla.com","messagebeamer.de","mymail-in.net","netmails.net","neverbox.com","no-spam.ws","nobulk.com","noclickemail.com","nomail.xl.cx","nomail2me.com","nospam4.us","nowmymail.com","objectmail.com","oneoffemail.com","onewaymail.com","opayq.com","otherinbox.com","owlpic.com","pancakemail.com","pecinan.com","pepbot.com","pfui.ru","plexolan.de","pookmail.com","proxymail.eu","punkass.com","quickinbox.com","rcpt.at","rejectmail.com","rklips.com","s0ny.net","safe-mail.net","sandelf.de","saynotospams.com","schafmail.de","secretemail.de","secure-mail.biz","selfdestructingmail.com","sendspamhere.com","shieldemail.com","shiftmail.com","shitmail.me","shortmail.net","slapsfromlastnight.com","smashmail.de","snakemail.com","sneakemail.com","snkmail.com","sofimail.com","sohus.cn","spamail.de","spamarrest.com","spambob.com","spambog.com","spambox.info","spamcannon.com","spamcon.org","spamcowboy.com","spamday.com","spamex.com","spamfree24.com","spamgoes.in","spamherelots.com","spamhole.com","spamify.com","spaminator.de","spaml.com","spammotel.com","spamoff.de","spampro.de","spamproof.com","spamslicer.com","spamspot.com","spamthis.co.uk","spamtrail.com","spamtroll.net","speed.1s.fr","spikio.com","spoofmail.de","squizzy.de","startkeys.com","stinkefinger.net","stuffmail.de","supergreatmail.com","suremail.info","talkinator.com","teewars.org","teleworm.com","temp-mail.ru","tempalias.com","tempemail.biz","tempemail.com","tempemail.net","tempinbox.co.uk","tempmail.eu","tempmail.it","tempmail2.com","tempmaildemo.com","tempmailer.com","tempmailer.de","tempmailgen.com","tempmailin.com","tempmailplus.com","tempmailpro.com","tempmailxyz.com","tempomail.fr","temporarily.de","temporaryemail.us","temporaryforwarding.com","temporaryinbox.com","temporarymailaddress.com","tempsky.com","tempymail.com","thisisnotmyrealemail.com","thismail.net","throwam.com","tilien.com","tizi.com","tmail.ws","tmailinator.com","toiea.com","toomail.biz","topranklist.de","tormail.org","trash-amil.com","trash-mail.at","trash-mail.com","trash-mail.de","trash2009.com","trashcanmail.com","trashdevil.com","trashemail.de","trashimail.com","trashinbox.com","trashmail.at","trashmail.de","trashmail.me","trashmail.net","trashmail.org","trashmail.ws","trashmailer.com","trashymail.net","trialmail.de","trollmail.com","turual.com","twinmail.de","uggsrock.com","umail.net","uroid.com","venompen.com","veryrealemail.com","viditag.com","viewcastmedia.com","vomoto.com","vsimcard.com","vubby.com","walala.org","walkmail.net","webm4il.info","wegwerf-email.de","wegwerfadresse.de","wegwerfemail.com","wegwerfemail.de","wegwerfmail.info","wegwerfmail.net","wegwerfmail.org","wh4f.org","whopy.com","whyspam.me","willselfdestruct.com","wolfsmail.tk","wollan.info","writeme.us","wronghead.com","wuzup.net","wuzupmail.net","xagloo.com","xemaps.com","xents.com","xmaily.com","xoxy.net","xyzfree.net","yapped.net","yep.it","yogamaven.com","yopmail.net","yopmail.org","yopmail.xyz","you-spam.com","youmailr.com","yuurok.com","z1p.biz","zehnminuten.de","zehnminutenmail.de","zepp.dk","zetmail.com","zippymail.info","zoaxe.com","zoemail.com","zomg.info","zxcv.com","zzz.com"];
var sb=null, user=null, profile=null, pendingEmail="", cooldownUntil=0, listeners=[];
function notify(){listeners.forEach(function(f){try{f(user,profile);}catch(e){}});}
try{ sb=window.supabase.createClient(SUPABASE_URL,SUPABASE_KEY); }catch(e){}
function $(id){return document.getElementById(id);}
function toast(msg){var t=$("toast"); if(!t)return; t.textContent=msg; t.classList.add("on"); setTimeout(function(){t.classList.remove("on");},3200);}
function isTemp(email){var d=(email.split("@")[1]||"").toLowerCase().trim(); return TEMP.indexOf(d)>-1;}
function refFromUrl(){try{return new URLSearchParams(location.search).get("ref")||localStorage.getItem("sa-create-ref")||"";}catch(e){return "";}}
function render(){
  var area=$("authArea"); if(!area)return;
  if(!user){area.innerHTML='<a class="btn small" href="login.html" style="text-decoration:none">Log in</a><a class="btn small primary" href="login.html" style="text-decoration:none">Get started</a>'; notify(); return;}
  var bal=profile?profile.balance:"…";
  var plan=(profile&&profile.plan)?profile.plan:'free';
  area.innerHTML='<span class="pill" title="Credits"><i></i>'+bal+' credits · '+plan+'</span>'+
    '<button class="btn small" id="logoutBtn" type="button">Logout</button>';
  $("logoutBtn").onclick=function(){sb.auth.signOut().then(function(){user=null;profile=null;render();toast("Logged out");});};
}
function openModal(msg){
  var m=$("authModal"); if(!m){location.href="login.html";return;} m.classList.add("on");
  var r=refFromUrl(); if(r&&$("authRef"))$("authRef").value=r;
  if(msg)$("authMsg").textContent=msg;
  setTimeout(function(){$("authEmail").focus();},50);
}
function closeModal(){var m=$("authModal"); if(m)m.classList.remove("on");}
function ensureProfile(){
  if(!user)return Promise.resolve(null);
  var ref=refFromUrl()||null;
  return sb.rpc("sa_create_ensure_profile",{p_referral:ref}).then(function(res){
    if(res.error)throw res.error;
    profile=res.data;
    try{localStorage.removeItem("sa-create-ref");}catch(e){}
    render(); notify();
    if(profile.is_new)toast("Welcome! Credits added: 10 daily + 5 new account"+(ref?" + 10 referral":""));
    return profile;
  });
}
function sendCode(){
  var email=$("authEmail").value.trim().toLowerCase();
  var ref=$("authRef").value.trim().toUpperCase();
  if(!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email)){$("authMsg").textContent="Enter a valid email address.";return;}
  if(isTemp(email)){$("authMsg").textContent="Temporary email is not allowed. Use your real Gmail / Outlook / Yahoo email.";return;}
  if(Date.now()<cooldownUntil){$("authMsg").textContent="Wait a few seconds before requesting another code.";return;}
  if(ref){try{localStorage.setItem("sa-create-ref",ref);}catch(e){}}
  $("authMsg").textContent="Sending code…"; $("sendCodeBtn").disabled=true;
  sb.auth.signInWithOtp({email:email,options:{shouldCreateUser:true}}).then(function(res){
    $("sendCodeBtn").disabled=false;
    if(res.error){$("authMsg").textContent=res.error.message;return;}
    pendingEmail=email; cooldownUntil=Date.now()+60000;
    $("codeRow").style.display="block";
    $("authMsg").textContent="Code sent to "+email+". Check inbox (and spam).";
    $("authCode").focus();
  });
}
function verifyCode(){
  var code=$("authCode").value.trim();
  if(!pendingEmail){$("authMsg").textContent="Send a code first.";return;}
  if(!/^\d{6}$/.test(code)){$("authMsg").textContent="Enter the 6-digit code from your email.";return;}
  $("authMsg").textContent="Verifying…"; $("verifyBtn").disabled=true;
  sb.auth.verifyOtp({email:pendingEmail,token:code,type:"email"}).then(function(res){
    $("verifyBtn").disabled=false;
    if(res.error){$("authMsg").textContent=res.error.message;return;}
    user=res.data.user;
    ensureProfile().then(function(){closeModal();toast("Logged in — "+(profile?profile.balance:0)+" credits");
      if(document.body.getAttribute("data-page")==="login"){var n=new URLSearchParams(location.search).get("next");location.href=(n&&/^[a-z-]+\.html$/.test(n))?n:"dashboard.html";}})
      .catch(function(e){$("authMsg").textContent=e.message||"Profile setup failed";});
  });
}
window.SA_AUTH={
  isTemp:isTemp,
  requireCredit:function(){
    if(!sb)return Promise.reject(new Error("Accounts service unavailable. Retry in a moment."));
    if(!user){openModal("Login or create a free account to generate. You get 10 free credits daily + 5 on signup.");return Promise.reject(new Error("LOGIN_REQUIRED"));}
    var ref="gen:"+Date.now()+":"+Math.random().toString(36).slice(2,10);
    return sb.rpc("sa_create_spend",{p_ref:ref}).then(function(res){
      if(res.error)throw new Error(res.error.message);
      if(profile)profile.balance=res.data.balance;
      render();
      return ref;
    });
  },

  generate:function(system,userPrompt){
    if(!sb)return Promise.reject(new Error("Accounts service unavailable. Retry in a moment."));
    if(!user){openModal("Login or create a free account to generate. You get 10 free credits daily + 5 on signup.");return Promise.reject(new Error("LOGIN_REQUIRED"));}
    return sb.auth.getSession().then(function(res){
      var session=res.data.session;
      if(!session)throw new Error("LOGIN_REQUIRED");
      return fetch(SUPABASE_URL+"/functions/v1/sa-create-ai",{
        method:"POST",
        headers:{"Content-Type":"application/json","apikey":SUPABASE_KEY,"Authorization":"Bearer "+session.access_token},
        body:JSON.stringify({system:system,user:userPrompt})
      });
    }).then(function(res){
      return res.text().then(function(text){
        var data=null; try{data=JSON.parse(text);}catch(e){}
        if(data&&typeof data.balance==="number"&&profile){profile.balance=data.balance;render();}
        if(!res.ok){
          if(res.status===401)throw new Error("LOGIN_REQUIRED");
          throw new Error((data&&data.error)||("AI service error (HTTP "+res.status+"). Your credit was refunded."));
        }
        if(!data||!data.html)throw new Error("The AI returned an empty reply. Your credit was refunded \u2014 please retry.");
        return data.html;
      });
    },function(err){
      if(err&&err.message==="LOGIN_REQUIRED")throw err;
      throw new Error("Could not reach the AI service. Check your internet connection and retry.");
    });
  },
  refund:function(ref){
    if(!ref||!user)return;
    sb.rpc("sa_create_refund",{p_ref:ref}).then(function(res){
      if(!res.error&&profile){profile.balance=res.data.balance;render();}
    });
  },
  balance:function(){return profile?profile.balance:null;},
  isPremium:function(){if(!profile)return false;var pl=(profile.plan||"free").toLowerCase();if(["starter","pro","studio"].indexOf(pl)<0)return false;if(profile.plan_expires_at&&new Date(profile.plan_expires_at).getTime()<=Date.now())return false;return true;},
  user:function(){return user;},
  client:function(){return sb;},
  profile:function(){return profile;},
  onChange:function(f){listeners.push(f); f(user,profile);}
};
document.addEventListener("DOMContentLoaded",function(){
  render();
  if($("authClose"))$("authClose").onclick=closeModal;
  if($("authModal"))$("authModal").addEventListener("click",function(e){if(e.target.id==="authModal")closeModal();});
  if($("sendCodeBtn"))$("sendCodeBtn").onclick=sendCode;
  if($("verifyBtn"))$("verifyBtn").onclick=verifyCode;
  if($("authCode"))$("authCode").addEventListener("keydown",function(e){if(e.key==="Enter")verifyCode();});
  if($("authEmail"))$("authEmail").addEventListener("keydown",function(e){if(e.key==="Enter")sendCode();});
  var r0=refFromUrl(); if(r0&&$("authRef"))$("authRef").value=r0;
  var r=refFromUrl(); if(r){try{localStorage.setItem("sa-create-ref",r);}catch(e){}}
  if(sb){
    sb.auth.getSession().then(function(res){
      user=res.data.session?res.data.session.user:null;
      render();
      var gate=document.body.getAttribute("data-require-login");
      if(gate&&!user){location.href="login.html?next="+encodeURIComponent(gate);return;}
      if(user)ensureProfile().catch(function(){});
    });
    sb.auth.onAuthStateChange(function(_e,session){
      var was=user; user=session?session.user:null;
      if(user&&(!was||was.id!==user.id))ensureProfile().catch(function(){});
      if(!user){profile=null;render();}
    });
  }
});
})();
