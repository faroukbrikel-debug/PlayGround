#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || { echo "Invalid PORT: $PORT" >&2; exit 1; }
BUILD_DIR="$PROJECT_DIR/dist"

run_timed() { /usr/bin/time -p "$@"; }
run_timed mkdir -p "$BUILD_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
    run_timed npm ci --no-audit --no-fund
  else
    run_timed npm install --no-audit --no-fund
  fi
  if node -e "const p=require('./package.json');process.exit(p.scripts?.build?0:1)"; then
    run_timed npm run build
  fi
  if [[ ! -f "$BUILD_DIR/index.html" ]]; then
    for candidate in "$PROJECT_DIR/build" "$PROJECT_DIR/out" "$PROJECT_DIR/public"; do
      if [[ -f "$candidate/index.html" && "$candidate" != "$BUILD_DIR" ]]; then
        run_timed cp -a "$candidate/." "$BUILD_DIR/"
        break
      fi
    done
  fi
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  run_timed cp "$PROJECT_DIR/index.html" "$BUILD_DIR/index.html"
elif [[ ! -f "$BUILD_DIR/index.html" ]]; then
  # A self-contained static fallback keeps a fresh, source-less checkout runnable.
  run_timed tee "$BUILD_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#090e18"><title>APEX//RUSH — Street Circuit</title>
<style>
:root{color-scheme:dark;--ink:#f4f7ff;--muted:#9ca9bd;--lime:#d9ff49;--cyan:#53e5e3;--panel:rgba(13,21,34,.86)}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% -20%,#23364e 0,transparent 53%),#090e18;color:var(--ink);font-family:Inter,ui-sans-serif,system-ui,-apple-system,Segoe UI,sans-serif;overflow:hidden}.grain{position:fixed;inset:0;pointer-events:none;opacity:.13;background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 180 180' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.9' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='.25'/%3E%3C/svg%3E")}.wrap{height:100dvh;min-height:560px;display:grid;grid-template-rows:auto 1fr auto;max-width:1440px;margin:auto;padding:24px clamp(18px,4vw,58px) 20px;gap:14px}.top{display:flex;justify-content:space-between;align-items:center;z-index:2}.brand{display:flex;align-items:center;gap:11px;font-size:13px;font-weight:900;letter-spacing:.17em}.mark{width:34px;height:34px;border:1px solid #d9ff4970;color:var(--lime);display:grid;place-items:center;transform:skew(-10deg);font-size:18px}.status{font-size:10px;color:var(--muted);letter-spacing:.14em;text-transform:uppercase}.status b{color:var(--lime);margin-right:8px}.stage{min-height:0;position:relative;display:grid;grid-template-columns:minmax(230px,1fr) minmax(260px,390px) minmax(100px,1fr);align-items:center;gap:clamp(8px,2vw,30px)}.intro{align-self:center;z-index:2}.eyebrow{color:var(--lime);font-weight:800;font-size:10px;letter-spacing:.28em;margin-bottom:18px}.intro h1{font-size:clamp(42px,7vw,96px);line-height:.82;letter-spacing:-.075em;margin:0 0 21px;font-weight:950}.intro h1 span{color:transparent;-webkit-text-stroke:1px #c8d1df;display:block}.intro p{max-width:325px;color:#a7b2c4;line-height:1.65;font-size:13px;margin:0 0 23px}.actions{display:flex;gap:10px;align-items:center;flex-wrap:wrap}.start{background:var(--lime);border:0;color:#111709;padding:15px 22px;font-weight:950;letter-spacing:.12em;text-transform:uppercase;cursor:pointer;clip-path:polygon(0 0,92% 0,100% 30%,100% 100%,8% 100%,0 70%);transition:transform .16s,filter .16s}.start:hover{transform:translateY(-2px);filter:brightness(1.08)}.hint{color:#8592a6;font-size:10px;letter-spacing:.08em}.track-shell{height:min(66vh,590px);min-height:350px;max-height:600px;position:relative;isolation:isolate;filter:drop-shadow(0 22px 40px #0009)}canvas{width:100%;height:100%;display:block;border:1px solid #78839935;background:#101a28}.track-glow{position:absolute;z-index:-1;inset:8% -15%;background:radial-gradient(ellipse,#34dad31e,transparent 68%);filter:blur(12px)}.side{align-self:center;justify-self:end;text-align:right;z-index:2}.side-label{font-size:9px;color:#8997aa;letter-spacing:.2em;text-transform:uppercase}.bigscore{font-size:38px;font-weight:900;letter-spacing:-.06em;margin:5px 0 24px}.best{color:var(--lime);font-size:11px;letter-spacing:.12em}.side-line{width:46px;height:2px;background:var(--cyan);margin:12px 0 12px auto}.side p{font-size:11px;line-height:1.7;color:#92a0b3;max-width:125px;margin:0}.bottom{display:flex;justify-content:space-between;align-items:end;color:#768398;font-size:9px;letter-spacing:.15em;text-transform:uppercase}.keys{display:flex;gap:5px;align-items:center}.key{border:1px solid #5461767a;padding:5px 7px;color:#aeb9c9;font-size:9px;min-width:22px;text-align:center}.live-hud{position:absolute;left:12px;right:12px;top:12px;display:flex;justify-content:space-between;pointer-events:none;text-shadow:0 2px 7px #000}.hudbox{font-size:9px;letter-spacing:.14em;color:#b9c5d4}.hudbox strong{display:block;font-size:20px;color:#fff;letter-spacing:-.03em}.overlay{position:absolute;inset:0;display:grid;place-items:center;background:linear-gradient(180deg,#080e18b0,#080e1870);text-align:center;padding:20px}.overlay[hidden]{display:none}.overlay-card{max-width:240px}.overlay h2{font-size:28px;letter-spacing:-.04em;margin:0 0 7px}.overlay p{font-size:11px;color:#abb7c9;line-height:1.6;margin:0}.mobile-controls{display:none;position:absolute;bottom:13px;left:12px;right:12px;justify-content:space-between;pointer-events:none}.touch{pointer-events:auto;width:55px;height:47px;background:#0a111bc9;border:1px solid #a9b7c366;color:white;font-size:18px;touch-action:none}.toast{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%);color:white;font-size:12px;font-weight:800;letter-spacing:.18em;text-shadow:0 2px 12px #000;pointer-events:none}.toast:empty{display:none}
@media(max-width:800px){.wrap{padding:15px 17px 14px;gap:8px;grid-template-rows:auto 1fr auto}.stage{grid-template-columns:1fr auto;grid-template-rows:auto 1fr;gap:8px}.intro{grid-column:1;grid-row:1}.intro .eyebrow{font-size:8px;margin-bottom:7px}.intro h1{font-size:clamp(34px,9vw,61px);margin-bottom:8px}.intro p{display:none}.actions{gap:7px}.start{padding:11px 15px;font-size:10px}.hint{font-size:8px}.track-shell{grid-column:1/3;grid-row:2;width:min(100%,430px);height:min(55vh,480px);min-height:270px;justify-self:center}.side{grid-column:2;grid-row:1}.bigscore{font-size:25px;margin:1px 0 3px}.best{font-size:8px}.side-line,.side p{display:none}.top{font-size:10px}.brand{font-size:10px}.mark{width:27px;height:27px}.status{font-size:8px}.bottom{font-size:8px}.desktop-hint{display:none}.mobile-controls{display:flex}.wrap{min-height:490px}}
</style></head>
<body><div class="grain"></div><main class="wrap"><header class="top"><div class="brand"><div class="mark">A</div><span>APEX<span style="color:var(--lime)">//</span>RUSH</span></div><div class="status"><b>●</b>Street Circuit · Night Run</div></header>
<section class="stage"><div class="intro"><div class="eyebrow">01 / NEON DISTRICT</div><h1>OWN THE<br><span>ROAD.</span></h1><p>Thread the traffic. Chase the green line. One clean run is all it takes to own the night.</p><div class="actions"><button class="start" id="start">Start Game&nbsp; ↗</button><span class="hint">NO BRAKES. NO MERCY.</span></div></div>
<div class="track-shell"><div class="track-glow"></div><canvas id="game" aria-label="Top-down arcade racing game"></canvas><div class="live-hud"><div class="hudbox">DISTANCE<strong id="distance">0000</strong></div><div class="hudbox" style="text-align:right">SPEED<strong><span id="speed">0</span><small style="font-size:10px"> KM/H</small></strong></div></div><div class="overlay" id="overlay"><div class="overlay-card"><h2 id="message">READY?</h2><p id="submessage">Dodge traffic and collect the neon chips. Use ← → or A / D.</p></div></div><div class="toast" id="toast"></div><div class="mobile-controls"><button class="touch" data-dir="-1" aria-label="Steer left">←</button><button class="touch" data-dir="1" aria-label="Steer right">→</button></div></div>
<div class="side"><div class="side-label">YOUR BEST</div><div class="bigscore" id="best">0000</div><div class="best">▲ &nbsp;NEW RECORDS ONLY</div><div class="side-line"></div><p>Clean driving earns more. A single hit ends the run.</p></div></section>
<footer class="bottom"><span>APEX MOTOR CLUB &nbsp;·&nbsp; EST. 2025</span><span class="keys"><span class="desktop-hint">STEER</span><span class="key">←</span><span class="key">→</span><span class="desktop-hint">OR</span><span class="key">A</span><span class="key">D</span></span></footer></main>
<script>
(()=>{const c=document.querySelector('#game'),ctx=c.getContext('2d'),start=document.querySelector('#start'),overlay=document.querySelector('#overlay'),msg=document.querySelector('#message'),sub=document.querySelector('#submessage'),distanceEl=document.querySelector('#distance'),speedEl=document.querySelector('#speed'),bestEl=document.querySelector('#best'),toast=document.querySelector('#toast');let W=0,H=0,dpr=1,active=false,last=0,dist=0,speed=0,best=Number(localStorage.apexBest||0),player=1,items=[],lines=0,flash=0,held={};bestEl.textContent=String(best).padStart(4,'0');function resize(){const r=c.getBoundingClientRect();dpr=Math.min(devicePixelRatio||1,2);W=r.width;H=r.height;c.width=Math.round(W*dpr);c.height=Math.round(H*dpr);ctx.setTransform(dpr,0,0,dpr,0,0)}new ResizeObserver(resize).observe(c);resize();function road(){let rw=W*.72,l=(W-rw)/2;ctx.fillStyle='#111a24';ctx.fillRect(0,0,W,H);ctx.fillStyle='#1a242d';ctx.fillRect(0,0,l,H);ctx.fillRect(l+rw,0,W-l-rw,H);for(let i=0;i<30;i++){let y=(i*48+lines*2)%H;ctx.fillStyle=i%2?'#23313a':'#d9ff49';ctx.fillRect(l-5,y,3,24);ctx.fillRect(l+rw+2,y,3,24)}ctx.fillStyle='#27323a';ctx.fillRect(l,H*.07,rw,H*.86);ctx.fillStyle='#dce8dd';ctx.fillRect(l+rw/3-1,H*.08,2,H*.84);ctx.fillRect(l+rw*2/3-1,H*.08,2,H*.84);for(let i=0;i<2;i++){for(let y=-34+(lines*1.7)%68;y<H;y+=68){ctx.fillStyle='#d5dfe0';ctx.fillRect(l+rw*(i+1)/3-2,y,4,33)}}ctx.fillStyle='#18251e';ctx.fillRect(l-18,0,10,H);ctx.fillRect(l+rw+8,0,10,H);for(let i=0;i<5;i++){let y=(i*130+lines*3)%H;ctx.fillStyle='#d9ff49';ctx.globalAlpha=.2+Math.sin(lines/12+i)*.1;ctx.fillRect(l-32,y,6,2);ctx.fillRect(l+rw+25,y+30,7,2)}ctx.globalAlpha=1;return {l,rw}}
function car(x,y,color,scale=1,playerCar=false){let w=W*.105*scale,h=w*1.54;ctx.save();ctx.translate(x,y);ctx.shadowColor=color;ctx.shadowBlur=playerCar?18:8;ctx.fillStyle='#080b0e';ctx.fillRect(-w*.56,-h*.34,w*.18,h*.31);ctx.fillRect(w*.38,-h*.34,w*.18,h*.31);ctx.fillRect(-w*.56,h*.12,w*.18,h*.31);ctx.fillRect(w*.38,h*.12,w*.18,h*.31);ctx.shadowBlur=playerCar?14:0;ctx.fillStyle=color;ctx.beginPath();ctx.moveTo(-w*.36,h*.5);ctx.lineTo(-w*.45,-h*.23);ctx.quadraticCurveTo(-w*.44,-h*.48,-w*.2,-h*.5);ctx.lineTo(w*.2,-h*.5);ctx.quadraticCurveTo(w*.44,-h*.48,w*.45,-h*.23);ctx.lineTo(w*.36,h*.5);ctx.closePath();ctx.fill();ctx.fillStyle=playerCar?'#122333':'#202a32';ctx.beginPath();ctx.moveTo(-w*.27,-h*.18);ctx.lineTo(-w*.18,-h*.39);ctx.lineTo(w*.18,-h*.39);ctx.lineTo(w*.27,-h*.18);ctx.closePath();ctx.fill();ctx.fillStyle=playerCar?'#71edeb':'#a6b7c0';ctx.fillRect(-w*.29,h*.26,w*.12,h*.08);ctx.fillRect(w*.17,h*.26,w*.12,h*.08);ctx.restore()}
function draw(t){let {l,rw}=road(),laneW=rw/3;items.forEach(o=>{let x=l+laneW*(o.lane+.5);if(o.type==='chip'){ctx.save();ctx.translate(x,o.y);ctx.rotate(t/300);ctx.fillStyle='#d9ff49';ctx.shadowColor='#d9ff49';ctx.shadowBlur=15;ctx.beginPath();ctx.moveTo(0,-9);ctx.lineTo(8,0);ctx.lineTo(0,9);ctx.lineTo(-8,0);ctx.closePath();ctx.fill();ctx.restore()}else car(x,o.y,o.color,.72,false)});let px=l+laneW*(player+.5);car(px,H*.78,'#e8ff4d',.92,true);if(flash>0){ctx.fillStyle=`rgba(255,74,59,${flash*.28})`;ctx.fillRect(0,0,W,H);flash-=.05}}
function spawn(){let lane=Math.floor(Math.random()*3),coin=Math.random()>.69;items.push({lane,y:-30,type:coin?'chip':'car',color:['#f45a67','#6879ff','#ff9c48','#f1f5fa'][Math.floor(Math.random()*4)]})}function frame(t){if(!active)return;let dt=Math.min((t-last)/16.67||1,2);last=t;speed=Math.min(190,92+dist/18);dist+=speed*dt*.035;lines+=dt*(2+speed/35);if(Math.random()<.025*dt)spawn();let steer=(held.ArrowLeft||held.a?-1:0)+(held.ArrowRight||held.d?1:0);player=Math.max(0,Math.min(2,player+steer*.09*dt));for(const o of items)o.y+=(speed/85+2.1)*dt;let {l,rw}=road(),px=l+rw/3*(player+.5);items=items.filter(o=>{if(o.y>H+30)return false;if(o.y>H*.68&&o.y<H*.86){let ox=l+rw/3*(o.lane+.5);if(Math.abs(px-ox)<W*.095){if(o.type==='chip'){dist+=180;toast.textContent='+180';setTimeout(()=>toast.textContent='',500);return false}else{end();return false}}}return true});draw(t);distanceEl.textContent=String(Math.floor(dist)).padStart(4,'0');speedEl.textContent=Math.floor(speed);if(active)requestAnimationFrame(frame)}function begin(){active=true;dist=0;speed=100;items=[];lines=0;player=1;overlay.hidden=true;start.textContent='Restart Run ↗';last=performance.now();requestAnimationFrame(frame)}function end(){active=false;flash=1;let score=Math.floor(dist);if(score>best){best=score;localStorage.apexBest=best;bestEl.textContent=String(best).padStart(4,'0')}msg.textContent='RUN OVER';sub.textContent=`Distance ${String(score).padStart(4,'0')} · Hit Start Game to race again.`;overlay.hidden=false;start.textContent='Race Again ↗'}start.addEventListener('click',begin);window.addEventListener('keydown',e=>{if(['ArrowLeft','ArrowRight',' '].includes(e.key))e.preventDefault();held[e.key]=true;if(!active&&e.key==='Enter')begin()});window.addEventListener('keyup',e=>held[e.key]=false);document.querySelectorAll('.touch').forEach(b=>{const key=b.dataset.dir<0?'ArrowLeft':'ArrowRight';b.addEventListener('pointerdown',e=>{e.preventDefault();held[key]=true});for(const ev of ['pointerup','pointercancel','pointerleave'])b.addEventListener(ev,()=>held[key]=false)});document.addEventListener('visibilitychange',()=>{if(document.hidden&&active){active=false;msg.textContent='PAUSED';sub.textContent='Return to the track when you are ready.';overlay.hidden=false}});})();
</script></body></html>
HTML
fi

[[ -f "$BUILD_DIR/index.html" ]] || { echo "Build failed: $BUILD_DIR/index.html was not produced." >&2; exit 1; }
BUILD_DIR="$(run_timed realpath "$BUILD_DIR")"
WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
run_timed mkdir -p "$WEB_DIR"
run_timed node -e 'const fs=require("node:fs");const [file,project,directory]=process.argv.slice(1);fs.writeFileSync(file,JSON.stringify({project,directory},null,2)+"\n")' "$WEB_DIR/deployment-output.json" "$PROJECT_DIR" "$BUILD_DIR"

# Built-in static server: no project dependency or external runtime is required.
run_timed node --input-type=module - "$BUILD_DIR" "$PORT" <<'NODE'
import { createServer } from 'node:http';
import { createReadStream, statSync } from 'node:fs';
import { extname, resolve, join } from 'node:path';
const root = resolve(process.argv[2]);
const port = Number(process.argv[3]);
const mime = {'.html':'text/html; charset=utf-8','.js':'text/javascript; charset=utf-8','.css':'text/css; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp','.ico':'image/x-icon'};
const server = createServer((req,res) => {
  try {
    const url = new URL(req.url, 'http://localhost');
    const file = resolve(root, '.' + decodeURIComponent(url.pathname));
    if (file !== root && !file.startsWith(root + '/')) { res.writeHead(403); res.end('Forbidden'); return; }
    const target = statSync(file).isDirectory() ? join(file, 'index.html') : file;
    res.writeHead(200, {'Content-Type':mime[extname(target)] || 'application/octet-stream','Cache-Control':'no-cache'});
    createReadStream(target).on('error', () => { if (!res.headersSent) res.writeHead(404); res.end('Not found'); }).pipe(res);
  } catch { res.writeHead(404); res.end('Not found'); }
});
server.listen(port, '0.0.0.0', () => console.log(`Serving ${root} at http://0.0.0.0:${port}`));
for (const signal of ['SIGINT','SIGTERM']) process.once(signal, () => server.close(() => process.exit(0)));
NODE
