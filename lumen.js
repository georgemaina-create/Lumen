(() => {
"use strict";

/* ---------- content ---------- */
const ICON = {
  fork: '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2M7 2v20M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>',
  drop: '<path d="M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5s-3.5-4-4-6.5c-.5 2.5-2 4.9-4 6.5C6 11.1 5 13 5 15a7 7 0 0 0 7 7z"/>',
  bolt: '<path d="M13 2 3 14h9l-1 8 10-12h-9l1-8z"/>',
  flame: '<path d="M8.5 14.5A2.5 2.5 0 0 0 11 12c0-1.38-.5-2-1-3-1.07-2.14-.22-4.05 2-6 .5 2.5 2 4.9 4 6.5 2 1.6 3 3.5 3 5.5a7 7 0 1 1-14 0c0-1.15.43-2.29 1-3a2.5 2.5 0 0 0 2.5 2.5z"/>',
  brain: '<path d="M9.5 2A2.5 2.5 0 0 1 12 4.5v15a2.5 2.5 0 0 1-4.96.44 2.5 2.5 0 0 1-2.96-3.08 3 3 0 0 1-.34-5.58 2.5 2.5 0 0 1 1.32-4.24 2.5 2.5 0 0 1 4.44-1.04ZM14.5 2A2.5 2.5 0 0 0 12 4.5v15a2.5 2.5 0 0 0 4.96.44 2.5 2.5 0 0 0 2.96-3.08 3 3 0 0 0 .34-5.58 2.5 2.5 0 0 0-1.32-4.24 2.5 2.5 0 0 0-4.44-1.04Z"/>',
  cycle: '<path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16M3 21v-5h5M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8M21 3v5h-5"/>',
  spark: '<path d="M12 3l1.9 5.8L20 11l-6.1 2.2L12 19l-1.9-5.8L4 11l6.1-2.2zM19 3v4M21 5h-4"/>',
  muscle: '<path d="M6.5 6.5v11M17.5 6.5v11M3 9v6M21 9v6M6.5 12h11"/>',
  shield: '<path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>',
  timer: '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2 2M10 2h4"/>',
  body: '<circle cx="12" cy="5" r="2.5"/><path d="M12 8v6M8 22l4-8 4 8M6 11h12"/>',
  grid: '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
  chart: '<path d="M3 3v18h18M8 17V11M13 17V7M18 17v-4"/>',
  pencil: '<path d="M12 20h9M16.5 3.5a2.1 2.1 0 0 1 3 3L7 19l-4 1 1-4Z"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
};
const svgIcon = (k, extra = "") => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" ${extra}>${ICON[k]}</svg>`;

const STAGES = [
  { id: 0, name: "Digesting", headline: "Your body is using your last meal", h: 0, icon: "fork", color: "#e9a227",
    happening: ["Blood sugar rises as food is absorbed.", "Insulin is released to move glucose into cells.", "Extra energy is stored as glycogen in the liver and muscles, and as fat."],
    tips: ["Drink water. Black coffee and plain tea are fine during the fast."], evidence: "Well established physiology." },
  { id: 1, name: "Settling", headline: "Blood sugar is coming back down", h: 4, icon: "drop", color: "#ec7a2c",
    happening: ["Digestion winds down and blood sugar returns to baseline.", "Insulin falls, which unlocks access to stored energy.", "The liver starts releasing glycogen to keep glucose steady."],
    tips: ["You may feel hungry around your usual meal times. It passes in 15 to 20 minutes."], evidence: "Well established physiology." },
  { id: 2, name: "Glycogen burn", headline: "Running on stored sugar", h: 8, icon: "bolt", color: "#e5513f",
    happening: ["Liver glycogen is now the main fuel source.", "The hunger hormone ghrelin rises in waves, timed to your habits.", "Fat breakdown (lipolysis) begins to pick up."],
    tips: ["Stay busy. A walk helps hunger pass and speeds the switch to fat."], evidence: "Well established physiology." },
  { id: 3, name: "Fat burning", headline: "The metabolic switch", h: 12, icon: "flame", color: "#dc3f6e",
    happening: ["Glycogen stores are running low.", "Your body shifts toward burning fat for fuel.", "The liver starts turning fatty acids into ketones."],
    tips: ["Add a pinch of salt to your water if you feel light-headed."], evidence: "Strong human evidence. Timing varies from about 12 to 16 hours." },
  { id: 4, name: "Ketosis", headline: "Ketones are fuelling your brain", h: 18, icon: "brain", color: "#b8449f",
    happening: ["Blood ketones rise to a measurable level.", "The brain uses ketones for part of its energy.", "Many people notice steadier energy and fewer cravings."],
    tips: ["This is where 18:6 and 20:4 plans spend their last hours."], evidence: "Strong human evidence for the ketone rise. Effects on focus are mostly self-reported." },
  { id: 5, name: "Autophagy", headline: "Cellular clean-up ramps up", h: 24, icon: "cycle", color: "#8a55d6",
    happening: ["Liver glycogen is largely used up.", "Cells increase autophagy, recycling worn-out parts.", "Insulin is very low and fat burning is high."],
    tips: ["Electrolytes matter now: sodium, potassium and magnesium."], evidence: "Autophagy timing in humans is not well measured. Most data comes from animal studies." },
  { id: 6, name: "Deep ketosis", headline: "Fat is now your main fuel", h: 36, icon: "spark", color: "#5b66e5",
    happening: ["Ketone levels are high and still climbing.", "Insulin sensitivity is improving.", "Inflammation markers may begin to fall."],
    tips: ["Rest more. Avoid hard workouts and stand up slowly."], evidence: "Ketone and insulin changes are well documented. Inflammation effects are mixed." },
  { id: 7, name: "Growth hormone", headline: "Protecting muscle", h: 48, icon: "muscle", color: "#3b8ce8",
    happening: ["Growth hormone is several times higher than normal.", "This helps preserve lean muscle while fat is burned.", "Hunger often fades compared with day one."],
    tips: ["Plan your refeed: start small with soup, eggs or vegetables."], evidence: "Human studies show large growth hormone increases during multi-day fasts." },
  { id: 8, name: "Renewal", headline: "Immune system refresh", h: 72, icon: "shield", color: "#2aa9b3",
    happening: ["Old immune cells may be broken down and replaced after refeeding.", "Ketosis is at its deepest.", "The body is in full conservation mode."],
    tips: ["End the fast if you feel faint, confused or unwell. Refeed slowly."], evidence: "Early research, mostly in animals. Do not fast this long without medical advice." },
];
const stageAt = h => { let s = STAGES[0]; for (const x of STAGES) if (h >= x.h) s = x; return s; };
const nextStage = s => STAGES[s.id + 1] || null;

const KINDS = { daily: "Daily time-restricted eating", weekly: "Weekly plans", extended: "Extended fasts" };
const DIFF = ["", "Beginner", "Intermediate", "Advanced", "Expert"];
const PRESETS = [
  { id: "12-12", name: "Gentle start", fast: 12, eat: 12, kind: "daily", diff: 1, summary: "Mostly the overnight fast you already do. A good first week." },
  { id: "14-10", name: "Steady", fast: 14, eat: 10, kind: "daily", diff: 1, summary: "Push breakfast back a little. Easy to keep up long term." },
  { id: "16-8", name: "Classic 16:8", fast: 16, eat: 8, kind: "daily", diff: 2, summary: "The most popular plan. Skip breakfast or dinner and eat within 8 hours." },
  { id: "18-6", name: "Focused 18:6", fast: 18, eat: 6, kind: "daily", diff: 2, summary: "More time in fat burning. Usually two meals in a 6 hour window." },
  { id: "20-4", name: "Warrior 20:4", fast: 20, eat: 4, kind: "daily", diff: 3, summary: "One main meal plus a small one inside a 4 hour window." },
  { id: "omad", name: "One meal a day", fast: 23, eat: 1, kind: "daily", diff: 3, summary: "OMAD. A single nutrient-dense meal each day." },
  { id: "5-2", name: "5:2", fast: 24, eat: 0, kind: "weekly", diff: 2, days: 2, kcal: 500, summary: "Eat normally 5 days. On 2 non-consecutive days keep to about 500 to 600 kcal." },
  { id: "4-3", name: "Alternate day 4:3", fast: 24, eat: 0, kind: "weekly", diff: 3, days: 3, kcal: 500, summary: "Three low-calorie or fasting days a week, spread out." },
  { id: "24w", name: "24h weekly", fast: 24, eat: 0, kind: "weekly", diff: 3, days: 1, summary: "One full 24 hour fast once or twice a week, dinner to dinner." },
  { id: "36h", name: "36 hour fast", fast: 36, eat: 0, kind: "extended", diff: 4, summary: "Skip a full day of eating: dinner one day to breakfast two days later." },
  { id: "48h", name: "48 hour fast", fast: 48, eat: 0, kind: "extended", diff: 4, summary: "Two days of fasting. Plan electrolytes and a gentle refeed." },
  { id: "72h", name: "72 hour fast", fast: 72, eat: 0, kind: "extended", diff: 4, summary: "Three days. Only with experience and ideally medical supervision." },
];
const MOODS = [["great", "😄", "Great"], ["good", "🙂", "Good"], ["okay", "😐", "Okay"], ["tough", "😣", "Tough"], ["awful", "😫", "Awful"]];
const WEEKDAYS = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"];

/* ---------- helpers ---------- */
const H = 3600000;
const $ = s => document.querySelector(s);
const esc = s => String(s ?? "").replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const fmtH = h => (Math.round(h * 10) / 10).toString().replace(/\.0$/, "");
const pad = n => String(n).padStart(2, "0");
const clock = ms => { const t = Math.max(0, Math.floor(ms / 1000)); return `${Math.floor(t / 3600)}:${pad(Math.floor(t % 3600 / 60))}:${pad(t % 60)}`; };
const short = ms => { const m = Math.max(0, Math.floor(ms / 60000)), h = Math.floor(m / 60), r = m % 60; return h === 0 ? `${r}m` : r === 0 ? `${h}h` : `${h}h ${r}m`; };
const timeL = d => new Date(d).toLocaleTimeString([], { hour: "numeric", minute: "2-digit" });
const sameDay = (a, b) => new Date(a).toDateString() === new Date(b).toDateString();
const dayTime = d => {
  const now = Date.now();
  if (sameDay(d, now)) return `Today, ${timeL(d)}`;
  if (sameDay(d, now - 86400000)) return `Yesterday, ${timeL(d)}`;
  if (sameDay(d, now + 86400000)) return `Tomorrow, ${timeL(d)}`;
  return new Date(d).toLocaleString([], { weekday: "short", hour: "numeric", minute: "2-digit" });
};
const toLocalInput = ms => { const d = new Date(ms); return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`; };
const fromLocalInput = v => { const t = new Date(v).getTime(); return isNaN(t) ? null : t; };
const ratio = p => p.kind === "daily" ? `${fmtH(p.fast)}:${fmtH(p.eat)}` : p.kind === "weekly" ? `${7 - (p.days || 2)}:${p.days || 2}` : `${fmtH(p.fast)}h`;
const uid = () => Math.random().toString(36).slice(2, 10) + Date.now().toString(36);
const sIcon = (st, size = 44, opts = {}) => `<span class="sicon ${opts.dim ? "dim" : ""} ${opts.live ? "live" : ""}" style="--c:${st.color};--s:${size}px">${svgIcon(st.icon)}</span>`;

/* ---------- state ---------- */
const KEY = "lumen.v1";
const blank = () => ({ v: 1, activeFast: null, history: [], selectedPlanId: "16-8", customPlans: [], weeklyFastDays: [1, 4], acceptedSafety: false, updatedAt: 0 });
const normalize = s => Object.assign(blank(), s || {});
let state = blank();
try { const raw = localStorage.getItem(KEY); if (raw) state = normalize(JSON.parse(raw)); } catch (e) {}

let dbRef = null, writing = false, pending = false, writeTimer = null;
function persistLocal() { try { localStorage.setItem(KEY, JSON.stringify(state)); } catch (e) {} }
function save() { state.updatedAt = Date.now(); persistLocal(); queueWrite(); }
function queueWrite() { if (!dbRef) return; clearTimeout(writeTimer); writeTimer = setTimeout(flush, 600); }
async function flush() {
  if (!dbRef) return;
  if (writing) { pending = true; return; }
  writing = true;
  try { await dbRef.set({ state: JSON.parse(JSON.stringify(state)) }); setSync("cloud"); }
  catch (e) { setSync("local"); }
  writing = false;
  if (pending) { pending = false; flush(); }
}
let syncMode = "local";
function setSync(m) { syncMode = m; const el = $("#sync"); if (el) { el.dataset.s = m; el.lastElementChild.textContent = m === "cloud" ? "Synced to your account" : "Saved on this device"; } }

async function connectDb() {
  try {
    if (!window.claude || !window.claude.use) return;
    const [db, user] = await Promise.all([window.claude.use("db"), window.claude.use("user")]);
    if (!db || !user) return;
    const id = await user.id();
    if (!id) return;
    const ref = db.doc(`data/users/${id}/lumen/state`);
    let timedOut = false;
    const t = setTimeout(() => { timedOut = true; }, 10000);
    const snap = await ref.get();
    clearTimeout(t);
    if (timedOut) return;
    dbRef = ref;
    const remote = snap.exists ? snap.data()?.state : null;
    if (remote && (remote.updatedAt || 0) > (state.updatedAt || 0)) {
      state = normalize(remote); persistLocal(); render();
    } else if (state.updatedAt > ((remote && remote.updatedAt) || 0)) {
      queueWrite();
    }
    setSync("cloud");
  } catch (e) { setSync("local"); }
}

/* ---------- derived ---------- */
const allPlans = () => PRESETS.concat(state.customPlans);
const plan = () => allPlans().find(p => p.id === state.selectedPlanId) || PRESETS[2];
const isFastDay = (t = Date.now()) => plan().kind !== "weekly" || state.weeklyFastDays.includes(new Date(t).getDay());
const eatingEnd = () => {
  const p = plan(), last = state.history[0];
  if (state.activeFast || p.kind !== "daily" || !p.eat || !last) return null;
  const end = last.end + p.eat * H;
  return end > Date.now() ? end : null;
};
const recHours = r => Math.max(0, r.end - r.start) / H;
const reached = r => recHours(r) >= r.targetHours - 0.01;

/* ---------- actions ---------- */
function startFast(at = Date.now(), target) {
  const p = plan();
  state.activeFast = { start: Math.min(at, Date.now()), targetHours: target || p.fast, planId: p.id, planName: p.name };
  save(); render(); toast("Fast started");
}
function endFast(end, mood, note) {
  const f = state.activeFast; if (!f) return;
  state.history.unshift({ id: uid(), start: f.start, end: Math.max(f.start, Math.min(end, Date.now())), targetHours: f.targetHours, planName: f.planName, mood: mood || null, note: note || "" });
  state.history.sort((a, b) => b.start - a.start);
  state.activeFast = null; save(); render(); toast("Fast saved");
}

/* ---------- rendering ---------- */
let tab = "fast";
try { const h = location.hash.slice(1); if (["fast", "body", "plans", "progress"].includes(h)) tab = h; } catch (e) {}
const TABS = [["fast", "Fast", "timer"], ["body", "Body", "body"], ["plans", "Plans", "grid"], ["progress", "Progress", "chart"]];

function renderTabs() {
  $("#tabs").innerHTML = TABS.map(([id, label, ic]) => `<button data-tab="${id}" ${tab === id ? 'aria-current="page"' : ""}>${svgIcon(ic)}<span>${label}</span></button>`).join("");
}

function header(title) {
  return `<header class="top"><div class="brand">
    <svg viewBox="0 0 32 32" aria-hidden="true"><defs><linearGradient id="lg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f4a03a"/><stop offset=".5" stop-color="#e2456f"/><stop offset="1" stop-color="#8054e0"/></linearGradient></defs><rect width="32" height="32" rx="9" fill="url(#lg)"/><circle cx="16" cy="16" r="9" fill="none" stroke="#fff" stroke-opacity=".35" stroke-width="3"/><path d="M16 7a9 9 0 1 1-9 9" fill="none" stroke="#fff" stroke-width="3" stroke-linecap="round"/></svg>
    <h1>${title}</h1></div>
    <div class="sync" id="sync" data-s="${syncMode}"><i></i><span>${syncMode === "cloud" ? "Synced to your account" : "Saved on this device"}</span></div></header>`;
}

function ringSVG(progress, target, opts = {}) {
  const S = 300, c = S / 2, r = 128, w = 24, C = 2 * Math.PI * r;
  const p = Math.max(0, progress);
  let segs = "";
  if (opts.color) {
    const d = Math.min(p, 1) * C;
    segs = `<circle cx="${c}" cy="${c}" r="${r}" fill="none" style="stroke:${opts.color}" stroke-width="${w}" stroke-dasharray="${d} ${C}" />`;
  } else {
    const inT = STAGES.filter(s => s.h < target);
    inT.forEach((s, i) => {
      const a = s.h / target, b = Math.min(i + 1 < inT.length ? inT[i + 1].h / target : 1, 1);
      const drawn = Math.min(Math.max(p - a, 0), b - a);
      if (drawn > 0) segs += `<circle cx="${c}" cy="${c}" r="${r}" fill="none" stroke="${s.color}" stroke-width="${w}" stroke-dasharray="${drawn * C} ${C}" stroke-dashoffset="${-a * C}" />`;
    });
  }
  const tipCol = opts.color || stageAt(Math.min(p, 1) * target).color;
  const pt = f => { const ang = f * 2 * Math.PI; return [c + r * Math.sin(ang), c - r * Math.cos(ang)]; };
  let caps = "";
  if (p > 0.002) {
    const [sx, sy] = pt(0), [ex, ey] = pt(Math.min(p, 1));
    caps = `<circle cx="${sx}" cy="${sy}" r="${w / 2}" style="fill:${opts.color || STAGES[0].color}"/><circle cx="${ex}" cy="${ey}" r="${w / 2}" style="fill:${tipCol}"/>`;
  }
  let lap = "";
  if (p > 1) lap = `<g transform="rotate(-90 ${c} ${c})"><circle cx="${c}" cy="${c}" r="${r}" fill="none" stroke="#fff" stroke-opacity=".6" stroke-width="${w * .32}" stroke-linecap="round" stroke-dasharray="${Math.min(p - 1, 1) * C} ${C}"/></g>`;
  let marks = "";
  if (!opts.color) {
    STAGES.filter(s => s.h > 0 && s.h < target).forEach(s => {
      const [x, y] = pt(s.h / target), on = p * target >= s.h, R = 15;
      marks += `<g><circle cx="${x}" cy="${y}" r="${R}" style="fill:${on ? s.color : "var(--surface-2)"};stroke:var(--bg)" stroke-width="3"/>
        <g transform="translate(${x - 8} ${y - 8}) scale(.6667)" fill="none" style="stroke:${on ? "#fff" : "var(--muted)"}" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round">${ICON[s.icon]}</g></g>`;
    });
  }
  return `<svg viewBox="0 0 ${S} ${S}" role="img" aria-label="${Math.round(Math.min(p, 9.99) * 100)} percent of goal">
    <circle cx="${c}" cy="${c}" r="${r}" fill="none" style="stroke:var(--surface-2)" stroke-width="${w}"/>
    <g transform="rotate(-90 ${c} ${c})">${segs}</g>${caps}${lap}${marks}</svg>`;
}

function renderFast() {
  const f = state.activeFast, now = Date.now(), p = plan();
  let html = header(f ? "Fasting" : "Lumen");
  if (!state.acceptedSafety) {
    html += `<section class="card tinted warnbox" style="--tint:var(--warn)">
      <h2>Before you start</h2>
      <p class="small">Talk to a doctor before fasting if you are pregnant or breastfeeding, under 18 or underweight, have diabetes or take medication for blood sugar or blood pressure, or have had an eating disorder. Lumen is not medical advice.</p>
      <button class="btn soft" data-act="accept">I understand</button></section>`;
  }
  if (f) {
    const el = now - f.start, h = el / H, st = stageAt(h), prog = el / (f.targetHours * H), end = f.start + f.targetHours * H;
    setGlow(st.color);
    html += `<div class="row" style="justify-content:center"><span class="pill" style="--c:${st.color}">${esc(f.planName)}</span></div>
      <div class="ring-wrap" id="ring" data-act="stage" data-id="${st.id}">${ringSVG(prog, f.targetHours)}<div class="ring-center" id="ringc"></div></div>
      <div class="seg" role="group" aria-label="Timer display" style="max-width:280px;width:100%;margin:0 auto">
        <button type="button" data-act="mode" data-id="elapsed" aria-pressed="${state.timerMode !== "remaining"}">Elapsed</button>
        <button type="button" data-act="mode" data-id="remaining" aria-pressed="${state.timerMode === "remaining"}">Remaining</button>
      </div>
      <div class="tiles">
        <button class="tile" data-act="edit-start"><span class="small muted">Started</span><b class="num">${dayTime(f.start)}</b><span class="tiny" style="color:var(--accent)">Edit</span></button>
        <button class="tile" data-act="edit-goal"><span class="small muted">Goal ${fmtH(f.targetHours)}h</span><b class="num">${dayTime(end)}</b><span class="tiny" style="color:var(--accent)">Change</span></button>
      </div>
      <button class="btn" id="endbtn" style="--btn:${st.color}" data-act="end">${prog >= 1 ? "End fast 🎉" : "End fast"}</button>
      <section class="card tinted" id="stagecard" style="--tint:${st.color}"></section>
      <section class="stack"><h2 style="padding-left:4px">Stages</h2><div class="strip" id="strip"></div></section>
      ${f.targetHours > 24 ? safetyCard() : ""}
      <button class="btn danger" data-act="cancel">Cancel fast</button>`;
  } else {
    const we = eatingEnd();
    setGlow(we ? "var(--eat)" : "var(--accent)");
    if (we) {
      html += `<div class="ring-wrap" id="ring">${ringSVG(0, 1, { color: "var(--eat)" })}<div class="ring-center" id="ringc"></div></div>`;
    } else {
      html += `<div class="ring-wrap">${ringSVG(0, p.fast)}<div class="ring-center">
        <span class="small muted" style="font-weight:600">Ready</span><span class="big">${ratio(p)}</span><span class="small muted">${esc(p.name)}</span></div></div>`;
    }
    if (p.kind === "weekly" && !isFastDay()) {
      html += `<section class="card tinted" style="--tint:var(--eat)"><p class="small">Today is a normal eating day on your ${esc(p.name)} plan. You can still start a fast.</p></section>`;
    }
    html += `<button class="btn" data-act="start">Start ${fmtH(p.fast)}h fast</button>
      <button class="btn ghost" data-act="start-earlier">I started earlier</button>
      <section class="card"><div class="stack"><h2>Your fast, stage by stage</h2><p class="small muted">What to expect on a ${fmtH(p.fast)} hour fast. Tap a stage to learn more.</p></div>
      ${STAGES.filter(s => s.h < p.fast).map(s => `<button class="row" style="border:0;background:none;padding:0;text-align:left" data-act="stage" data-id="${s.id}">${sIcon(s, 34)}<span class="stack grow"><b class="small">${s.name}</b><span class="tiny muted">${s.headline}</span></span><span class="tiny muted num">${fmtH(s.h)}h</span></button>`).join("")}
      </section>`;
    const last = state.history[0];
    if (last) {
      const ds = stageAt(recHours(last));
      html += `<section class="card"><div class="row"><div class="stack grow"><span class="tiny muted">Last fast</span><b style="font-size:20px;font-family:var(--display)">${short(last.end - last.start)}</b><span class="tiny" style="color:${ds.color};font-weight:600">Reached ${ds.name}</span></div>${sIcon(ds, 46)}</div></section>`;
    }
  }
  $("#app").innerHTML = html;
  lastSig = null; tickFast();
}

let lastSig = null;
function tickFast() {
  const f = state.activeFast, now = Date.now();
  if (f) {
    const el = now - f.start, h = el / H, st = stageAt(h), prog = el / (f.targetHours * H), end = f.start + f.targetHours * H;
    const ring = $("#ring"); if (!ring) return;
    ring.querySelector("svg").outerHTML = ringSVG(prog, f.targetHours);
    ring.dataset.id = st.id;
    const rem = state.timerMode === "remaining";
    const label = rem ? (prog >= 1 ? "Past goal" : "Remaining") : (prog >= 1 ? "Goal reached" : "Elapsed");
    const bigT = rem ? (prog >= 1 ? "+" + clock(now - end) : clock(end - now)) : clock(el);
    const subT = rem ? `${short(el)} fasted` : (prog >= 1 ? `+${short(now - end)} extra` : `${short(end - now)} to go`);
    $("#ringc").innerHTML = `<span class="small" style="font-weight:600;color:${prog >= 1 ? st.color : "var(--muted)"}">${label}</span>
      <span class="big">${bigT}</span>
      <span class="small muted">${subT}</span>
      <span class="pill num" style="--c:${st.color};font-size:12px;padding:3px 10px">${Math.round(Math.min(prog, 9.99) * 100)}%</span>`;
    const sig = st.id + "|" + (prog >= 1);
    if (sig !== lastSig) {
      lastSig = sig;
      setGlow(st.color);
      const btn = $("#endbtn"); btn.style.setProperty("--btn", st.color); btn.textContent = prog >= 1 ? "End fast 🎉" : "End fast";
      const card = $("#stagecard"); card.style.setProperty("--tint", st.color);
      card.innerHTML = `<div class="row">${sIcon(st, 52, { live: true })}<div class="stack"><span class="label" style="color:${st.color}">Right now</span><h2>${st.name}</h2><p class="small muted">${st.headline}</p></div></div>
        <ul class="bullets" style="--c:${st.color}">${st.happening.map(x => `<li class="small">${x}</li>`).join("")}</ul>
        <div id="nextbar"></div>
        <button class="btn ghost" style="color:${st.color};text-align:left;padding:0" data-act="stage" data-id="${st.id}">Learn more about ${st.name}</button>`;
      renderStrip(h, f.targetHours, st);
    }
    const nx = nextStage(st), nb = $("#nextbar");
    if (nb) nb.innerHTML = nx ? `<div class="stack" style="gap:6px"><div class="bar"><i style="width:${Math.max(4, Math.min(1, (h - st.h) / (nx.h - st.h)) * 100)}%;background:linear-gradient(90deg,${st.color},${nx.color})"></i></div>
      <div class="row between"><span class="tiny" style="font-weight:600">Next: ${nx.name}</span><span class="tiny muted num">in ${short((nx.h - h) * H)}</span></div></div>` : "";
  } else {
    const we = eatingEnd(), ring = $("#ring");
    if (!we) { if (ring) renderFast(); return; }
    if (!ring) return;
    const last = state.history[0], total = we - last.end;
    ring.querySelector("svg").outerHTML = ringSVG((now - last.end) / total, 1, { color: "var(--eat)" });
    $("#ringc").innerHTML = `<span class="small" style="font-weight:600;color:var(--eat)">Eating window</span><span class="big">${clock(we - now)}</span><span class="small muted">closes ${timeL(we)}</span>`;
  }
}

function renderStrip(h, target, cur) {
  const strip = $("#strip"); if (!strip) return;
  strip.innerHTML = STAGES.map(s => {
    const on = h >= s.h, beyond = s.h > target && !on;
    return `<button data-act="stage" data-id="${s.id}" style="opacity:${beyond ? .55 : 1}" aria-label="${s.name}, ${on ? "reached" : "not reached"}">${sIcon(s, 46, { dim: !on, live: s === cur })}<span class="nm">${s.name}</span><span class="tiny muted num">${fmtH(s.h)}h</span></button>`;
  }).join("");
  const el = strip.children[cur.id];
  if (el) strip.scrollLeft = Math.max(0, el.offsetLeft - strip.clientWidth / 2 + el.clientWidth / 2);
}

function safetyCard() {
  return `<section class="card tinted warnbox" style="--tint:var(--warn)"><p class="small"><b>Long fasts aren't for everyone.</b> Drink water, keep up electrolytes, and stop if you feel faint, confused or unwell. Talk to a doctor first if you take medication, are pregnant, or have diabetes or a history of eating disorders.</p></section>`;
}

function renderBody() {
  const f = state.activeFast, h = f ? (Date.now() - f.start) / H : null, cur = h == null ? null : stageAt(h);
  setGlow(cur ? cur.color : "var(--accent)");
  let html = header("Body stages") + `<p class="small muted">${h == null ? "What happens in your body as a fast goes on. Start a fast to see where you are." : `You're ${short(h * H)} in. Here's where you are.`}</p><div class="tl">`;
  STAGES.forEach((s, i) => {
    const on = h != null && h >= s.h, here = cur === s, nx = nextStage(s);
    const fill = h == null ? 1 : nx ? Math.min(1, Math.max(0, (h - s.h) / (nx.h - s.h))) : 0;
    html += `<div class="tl-row"><div class="tl-rail">${sIcon(s, 40, { dim: h != null && !on, live: here })}
      ${nx ? `<div class="tl-line"><i style="height:${fill * 100}%;background:linear-gradient(${s.color},${nx.color})"></i></div>` : ""}</div>
      <button class="tl-card ${here ? "here" : ""}" style="--c:${s.color}" data-act="stage" data-id="${s.id}">
        <span class="row between"><span class="row" style="gap:8px"><h3>${s.name}</h3>${here ? '<span class="here-tag">YOU ARE HERE</span>' : on ? `<span style="color:${s.color};display:inline-flex;width:18px">${svgIcon("check")}</span>` : ""}</span>
        <span class="small num" style="color:${s.color};font-weight:700">${s.h}h${s.h ? "+" : ""}</span></span>
        <span class="small muted">${s.headline}</span>
        ${here || h == null ? `<span class="small">${s.happening[0]}</span>` : ""}
      </button></div>`;
  });
  html += `</div><p class="tiny muted">Timings are typical averages. Yours depend on your last meal, activity and metabolism.</p>`;
  $("#app").innerHTML = html;
}

function planRow(pl) {
  const st = stageAt(pl.fast), sel = pl.id === state.selectedPlanId;
  return `<button class="plan" aria-pressed="${sel}" data-act="pick-plan" data-id="${esc(pl.id)}">
    <span class="ratio" style="--c:${st.color}">${ratio(pl)}</span>
    <span class="stack grow"><span><b>${esc(pl.name)}</b><span class="dots" aria-label="${DIFF[pl.diff]}">${[1, 2, 3, 4].map(d => `<i class="${d <= pl.diff ? "on" : ""}"></i>`).join("")}</span></span>
    <span class="tiny muted">${esc(pl.summary)}</span><span class="tiny" style="color:${st.color};font-weight:600">Reaches ${st.name}</span></span>
    <span style="width:22px;color:${sel ? "var(--accent)" : "var(--line)"}">${sel ? svgIcon("check", 'stroke-width="3"') : ""}</span></button>`;
}

function renderPlans() {
  setGlow("var(--accent)");
  let html = header("Plans");
  if (state.activeFast) html += `<section class="card"><p class="small muted">A new plan applies from your next fast. To change the current fast, use Change on the Fast tab.</p></section>`;
  for (const k of ["daily", "weekly", "extended"]) {
    html += `<div class="section-title"><h2>${KINDS[k]}</h2>${k === "extended" ? '<p class="tiny muted">Fasts over 24 hours should only be done with experience and, ideally, medical advice.</p>' : k === "weekly" ? '<p class="tiny muted">On your chosen fast days Lumen runs a 24 hour timer.</p>' : ""}</div>
      <div class="list">${PRESETS.filter(p => p.kind === k).map(planRow).join("")}</div>`;
    if (k === "weekly") html += weeklyDaysCard();
  }
  html += `<div class="section-title"><h2>Your plans</h2><p class="tiny muted">Any fasting length, from a 13 hour overnight fast to multi-day fasts, or your own weekly pattern.</p></div>
    <div class="list">${state.customPlans.map(pl => `<div class="stack" style="gap:6px">${planRow(pl)}<div class="row" style="justify-content:flex-end;gap:8px"><button class="chip" data-act="edit-plan" data-id="${esc(pl.id)}">Edit</button><button class="chip" data-act="del-plan" data-id="${esc(pl.id)}">Delete</button></div></div>`).join("")}</div>
    <button class="btn soft" data-act="new-plan">+ Create custom plan</button>`;
  $("#app").innerHTML = html;
}

function weeklyDaysCard() {
  const p = plan(), n = p.kind === "weekly" ? (p.days || 0) : 0, c = state.weeklyFastDays.length;
  return `<section class="card"><div class="stack"><h3>Your fast days</h3><p class="tiny muted">${n && c !== n ? `Your plan suggests ${n} fast day${n === 1 ? "" : "s"} a week. You've picked ${c}. Keep them non-consecutive if you can.` : "Used by 5:2, 4:3 and your own weekly plans."}</p></div>
    <div class="days">${WEEKDAYS.map((d, i) => `<button aria-pressed="${state.weeklyFastDays.includes(i)}" data-act="toggle-day" data-id="${i}">${d}</button>`).join("")}</div></section>`;
}

function streak() {
  const days = new Set(state.history.filter(reached).map(r => new Date(r.end).toDateString()));
  let d = new Date(); d.setHours(12, 0, 0, 0);
  if (!days.has(d.toDateString())) d = new Date(d.getTime() - 86400000);
  let n = 0;
  while (days.has(d.toDateString())) { n++; d = new Date(d.getTime() - 86400000); }
  return n;
}

function weekChart() {
  const goal = plan().fast, today = new Date(); today.setHours(12, 0, 0, 0);
  const days = [...Array(7)].map((_, i) => {
    const d = new Date(today.getTime() - (6 - i) * 86400000);
    const best = state.history.filter(r => sameDay(r.end, d)).reduce((m, r) => recHours(r) > (m ? recHours(m) : -1) ? r : m, null);
    return { d, h: best ? recHours(best) : 0, ok: best ? reached(best) : false };
  });
  const maxH = Math.max(goal * 1.15, ...days.map(x => x.h), 4);
  const W = 320, Hh = 170, top = 16, bot = 22, left = 30, cw = (W - left) / 7, sc = v => top + (Hh - top - bot) * (1 - v / maxH);
  const step = maxH > 48 ? 24 : maxH > 24 ? 12 : maxH > 12 ? 6 : 4;
  let g = "";
  for (let v = 0; v <= maxH; v += step) g += `<line x1="${left}" x2="${W}" y1="${sc(v)}" y2="${sc(v)}" style="stroke:var(--line)"/><text x="${left - 6}" y="${sc(v) + 4}" text-anchor="end">${v}h</text>`;
  const bars = days.map((x, i) => {
    const bw = cw * .56, bx = left + i * cw + (cw - bw) / 2, y = sc(x.h), col = x.ok ? stageAt(x.h).color : "var(--surface-2)";
    return `${x.h > 0 ? `<rect x="${bx}" y="${y}" width="${bw}" height="${Math.max(2, sc(0) - y)}" rx="5" style="fill:${col}"/>` : ""}<text x="${bx + bw / 2}" y="${Hh - 5}" text-anchor="middle">${x.d.toLocaleDateString([], { weekday: "narrow" })}</text>`;
  }).join("");
  const gy = sc(goal);
  return `<svg class="chart" viewBox="0 0 ${W} ${Hh}" width="100%" role="img" aria-label="Fasting hours for the last 7 days">${g}${bars}
    <line x1="${left}" x2="${W}" y1="${gy}" y2="${gy}" style="stroke:var(--accent)" stroke-dasharray="4 4" stroke-width="1.5"/>
    <text x="${W}" y="${gy - 5}" text-anchor="end" style="fill:var(--accent);font-weight:600">Goal ${fmtH(goal)}h</text></svg>`;
}

function renderProgress() {
  setGlow("var(--accent)");
  const hs = state.history, n = hs.length, ok = hs.filter(reached).length;
  const avg = n ? hs.reduce((a, r) => a + (r.end - r.start), 0) / n : 0, longest = n ? Math.max(...hs.map(r => r.end - r.start)) : 0;
  const total = hs.reduce((a, r) => a + recHours(r), 0), s = streak();
  let html = header("Progress") + `<div class="stats">
    <div class="stat"><span class="tiny muted">Streak</span><b class="num">${s} day${s === 1 ? "" : "s"}</b></div>
    <div class="stat"><span class="tiny muted">Goals hit</span><b class="num">${ok} / ${n}</b></div>
    <div class="stat"><span class="tiny muted">Average fast</span><b class="num">${short(avg)}</b></div>
    <div class="stat"><span class="tiny muted">Longest fast</span><b class="num">${short(longest)}</b></div></div>
    <section class="card"><div class="row between"><h2>Last 7 days</h2><span class="small muted num">${Math.round(total)} h total</span></div>${weekChart()}</section>
    <section class="card"><div class="row between"><h2>History</h2><button class="chip" data-act="add-past">+ Log a fast</button></div>
    ${n ? `<div>${hs.map(r => { const ds = stageAt(recHours(r)), m = MOODS.find(x => x[0] === r.mood);
      return `<button class="hist" data-act="edit-rec" data-id="${r.id}">${sIcon(ds, 40)}<span class="stack grow"><span class="row" style="gap:6px"><b>${short(r.end - r.start)}</b>${reached(r) ? `<span style="width:16px;color:var(--accent);display:inline-flex">${svgIcon("check", 'stroke-width="3"')}</span>` : ""}${m ? `<span>${m[1]}</span>` : ""}</span>
        <span class="tiny muted">${new Date(r.start).toLocaleString([], { month: "short", day: "numeric", hour: "numeric", minute: "2-digit" })} · ${esc(r.planName)}</span>${r.note ? `<span class="tiny muted" style="white-space:nowrap;overflow:hidden;text-overflow:ellipsis">${esc(r.note)}</span>` : ""}</span>
        <span class="small num" style="font-weight:600;color:${reached(r) ? "var(--accent)" : "var(--muted)"}">${Math.round(recHours(r) / Math.max(r.targetHours, .1) * 100)}%</span></button>`; }).join("")}</div>`
      : `<p class="small muted">Finished fasts show up here. Started one without the app? Use Log a fast.</p>`}</section>
    <section class="card"><h2>Backup</h2><p class="small muted">Copy your data to keep a backup, or paste one to restore it. You'll be able to move it into the iPhone app later.</p>
      <div class="row"><button class="btn soft" data-act="backup">Copy backup</button><button class="btn soft" data-act="restore">Restore</button></div>
      <button class="btn danger" data-act="reset">Delete all data</button></section>
    <p class="tiny muted">Lumen has no ads or paywall. Body stage timings are typical averages based on published research and are not medical advice.</p>`;
  $("#app").innerHTML = html;
}

function render() {
  renderTabs();
  ({ fast: renderFast, body: renderBody, plans: renderPlans, progress: renderProgress })[tab]();
}
function setGlow(c) { $("#glow").style.setProperty("--glow", c); }

/* ---------- sheets ---------- */
function sheet(title, body, onMount) {
  $("#sheet-root").innerHTML = `<div class="scrim" data-act="close-scrim"><div class="sheet" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <div class="grabber"></div><div class="sheet-head"><h2>${esc(title)}</h2><button class="x" data-act="close" aria-label="Close">×</button></div>${body}</div></div>`;
  const sh = $(".sheet");
  onMount && onMount(sh);
  document.body.style.overflow = "hidden";
}
function closeSheet() { $("#sheet-root").innerHTML = ""; document.body.style.overflow = ""; }
function toast(msg) {
  $("#toast-root").innerHTML = `<div class="toast" role="status">${esc(msg)}</div>`;
  clearTimeout(toast.t); toast.t = setTimeout(() => { $("#toast-root").innerHTML = ""; }, 2200);
}

function stageSheet(s) {
  sheet(s.name, `<div class="stack" style="align-items:center;text-align:center;gap:10px">${sIcon(s, 88, { live: true })}
    <span class="pill" style="--c:${s.color}">${s.h === 0 ? "From your last bite" : `From about ${s.h} hours`}</span><p style="font-size:18px;font-family:var(--display)">${s.headline}</p></div>
    <section class="card tinted" style="--tint:${s.color}"><h3 style="color:${s.color}">What's happening in your body</h3><ul class="bullets" style="--c:${s.color}">${s.happening.map(x => `<li>${x}</li>`).join("")}</ul></section>
    <section class="card tinted" style="--tint:${s.color}"><h3 style="color:${s.color}">Tips</h3><ul class="bullets" style="--c:${s.color}">${s.tips.map(x => `<li>${x}</li>`).join("")}</ul></section>
    <section class="card"><h3>How sure is the science?</h3><p class="small muted">${s.evidence}</p></section>
    <div class="row between">${s.id > 0 ? `<button class="chip" data-act="stage" data-id="${s.id - 1}">← ${STAGES[s.id - 1].name}</button>` : "<span></span>"}${nextStage(s) ? `<button class="chip" data-act="stage" data-id="${s.id + 1}">${nextStage(s).name} →</button>` : ""}</div>`);
}

function moodHTML(sel) { return `<div class="moods" id="moods">${MOODS.map(([k, e, l]) => `<button type="button" data-mood="${k}" aria-pressed="${sel === k}"><span>${e}</span>${l}</button>`).join("")}</div>`; }
function wireMoods(sh, get, set) {
  sh.querySelector("#moods").addEventListener("click", e => {
    const b = e.target.closest("[data-mood]"); if (!b) return;
    set(get() === b.dataset.mood ? null : b.dataset.mood);
    sh.querySelectorAll("[data-mood]").forEach(x => x.setAttribute("aria-pressed", x.dataset.mood === get()));
  });
}

function endSheet() {
  const f = state.activeFast; let mood = null;
  const summary = end => { const d = Math.max(0, end - f.start), st = stageAt(d / H), ok = d / H >= f.targetHours - .01;
    return `<div class="stack" style="align-items:center;text-align:center;gap:8px">${sIcon(st, 72, { live: true })}<span class="big">${short(d)}</span>
      <p class="small muted">${ok ? "Goal reached. Great work!" : `You fasted ${Math.round(d / H / f.targetHours * 100)}% of your ${fmtH(f.targetHours)}h goal.`}</p>
      <span class="pill" style="--c:${st.color}">Deepest stage: ${st.name}</span></div>`; };
  sheet("End fast", `<div id="endsum">${summary(Date.now())}</div>
    <div class="field"><label for="end-time">Ended</label><input class="input" type="datetime-local" id="end-time" value="${toLocalInput(Date.now())}" min="${toLocalInput(f.start)}" max="${toLocalInput(Date.now())}"></div>
    <div class="field"><label>How did it feel?</label>${moodHTML(null)}</div>
    <div class="field"><label for="end-note">Notes</label><textarea class="input" id="end-note" placeholder="Hunger, energy, what you ate after…"></textarea></div>
    ${f.targetHours > 24 ? `<section class="card"><h3>Breaking a long fast</h3><p class="small">Start with something small and gentle such as broth, eggs, yogurt or cooked vegetables. Wait an hour before a full meal.</p></section>` : ""}
    <button class="btn" id="end-save">Save fast</button><button class="btn ghost" data-act="close">Keep going</button>`, sh => {
    wireMoods(sh, () => mood, v => mood = v);
    const inp = sh.querySelector("#end-time");
    inp.addEventListener("change", () => { const t = fromLocalInput(inp.value); if (t) sh.querySelector("#endsum").innerHTML = summary(Math.min(Math.max(t, f.start), Date.now())); });
    sh.querySelector("#end-save").addEventListener("click", () => {
      const t = fromLocalInput(inp.value) || Date.now();
      endFast(t, mood, sh.querySelector("#end-note").value.trim()); closeSheet();
    });
  });
}

function timeSheet(title, initial, onSave) {
  sheet(title, `<div class="field"><label for="t-in">Start time</label><input class="input" type="datetime-local" id="t-in" value="${toLocalInput(initial)}" max="${toLocalInput(Date.now())}"></div>
    <p class="small muted" id="t-info"></p><button class="btn" id="t-save">Save</button>`, sh => {
    const inp = sh.querySelector("#t-in"), info = sh.querySelector("#t-info");
    const upd = () => { const t = fromLocalInput(inp.value); info.textContent = t ? (t > Date.now() ? "That time is in the future." : `Fasting for ${short(Date.now() - t)}`) : ""; };
    inp.addEventListener("input", upd); upd();
    sh.querySelector("#t-save").addEventListener("click", () => { const t = fromLocalInput(inp.value); if (!t) return; onSave(Math.min(t, Date.now())); closeSheet(); });
  });
}

function stepperHTML(id, val, unit) { return `<div class="stepper"><button type="button" data-step="-1" data-for="${id}" aria-label="Less">−</button><span class="val num" id="${id}">${val}${unit}</span><button type="button" data-step="1" data-for="${id}" aria-label="More">+</button></div>`; }

function goalSheet() {
  let h = state.activeFast.targetHours;
  const info = () => { const st = stageAt(h); return `<span class="pill" style="--c:${st.color}">At ${fmtH(h)}h you'll reach ${st.name}</span>`; };
  sheet("Change goal", `${stepperHTML("g-val", fmtH(h), "h")}<div class="chips" id="g-chips">${[12, 14, 16, 18, 20, 23, 24, 36, 48, 72].map(x => `<button class="chip" data-h="${x}" aria-pressed="${x === h}">${x}h</button>`).join("")}</div>
    <div id="g-info">${info()}</div><button class="btn" id="g-save">Save goal</button>`, sh => {
    const upd = () => { sh.querySelector("#g-val").textContent = fmtH(h) + "h"; sh.querySelector("#g-info").innerHTML = info(); sh.querySelectorAll("[data-h]").forEach(b => b.setAttribute("aria-pressed", +b.dataset.h === h)); };
    sh.addEventListener("click", e => {
      const s = e.target.closest("[data-step]"); if (s) { h = Math.min(168, Math.max(1, h + +s.dataset.step)); upd(); }
      const c = e.target.closest("[data-h]"); if (c) { h = +c.dataset.h; upd(); }
    });
    sh.querySelector("#g-save").addEventListener("click", () => { state.activeFast.targetHours = h; save(); closeSheet(); render(); });
  });
}

function planSheet(existing) {
  const d = existing || { name: "My plan", kind: "daily", fast: 17, days: 2, kcal: 0 };
  let kind = d.kind, fast = d.fast, days = d.days || 2, kcal = d.kcal || 0;
  const body = () => {
    let s = "";
    if (kind === "daily") s = `<div class="field"><label>Fasting hours</label>${stepperHTML("p-fast", fmtH(fast), "h")}<p class="small muted center" id="p-eat" style="text-align:center">Eating window ${fmtH(24 - fast)}h</p></div>`;
    else if (kind === "weekly") s = `<div class="field"><label>Fast days per week</label>${stepperHTML("p-days", days, "")}</div>
      <div class="field"><label>Calories on fast days</label>${stepperHTML("p-kcal", kcal ? "≤ " + kcal : "Water only", kcal ? " kcal" : "")}</div><p class="tiny muted">Pick which days in the weekly section of Plans.</p>`;
    else s = `<div class="field"><label>Length</label>${stepperHTML("p-fast", fmtH(fast), "h")}</div>${safetyCard()}`;
    const hh = kind === "weekly" ? 24 : fast, st = stageAt(hh);
    return s + `<section class="card"><h3>What you'll reach</h3><div class="row" style="flex-wrap:wrap;gap:8px">${STAGES.filter(x => x.h < hh).map(x => sIcon(x, 32)).join("")}</div><span class="pill" style="--c:${st.color}">Up to ${st.name}</span></section>`;
  };
  sheet(existing ? "Edit plan" : "New plan", `<div class="field"><label for="p-name">Name</label><input class="input" id="p-name" value="${esc(d.name)}" maxlength="40"></div>
    <div class="seg" id="p-kind">${[["daily", "Daily"], ["weekly", "Weekly"], ["extended", "Long fast"]].map(([k, l]) => `<button type="button" data-kind="${k}" aria-pressed="${k === kind}">${l}</button>`).join("")}</div>
    <div id="p-body" class="stack" style="gap:14px">${body()}</div><button class="btn" id="p-save">Save plan</button>`, sh => {
    const redraw = () => { sh.querySelector("#p-body").innerHTML = body(); sh.querySelectorAll("[data-kind]").forEach(b => b.setAttribute("aria-pressed", b.dataset.kind === kind)); };
    sh.addEventListener("click", e => {
      const k = e.target.closest("[data-kind]");
      if (k) { kind = k.dataset.kind; if (kind === "daily") fast = Math.min(fast, 23.5); if (kind === "extended") fast = Math.max(fast, 36); redraw(); }
      const s = e.target.closest("[data-step]");
      if (s) {
        const dir = +s.dataset.step, f = s.dataset.for;
        if (f === "p-fast") fast = kind === "daily" ? Math.min(23.5, Math.max(1, fast + dir * .5)) : Math.min(168, Math.max(24, fast + dir * 4));
        if (f === "p-days") days = Math.min(4, Math.max(1, days + dir));
        if (f === "p-kcal") kcal = Math.min(800, Math.max(0, kcal + dir * 50));
        redraw();
      }
    });
    sh.querySelector("#p-save").addEventListener("click", () => {
      const name = sh.querySelector("#p-name").value.trim(); if (!name) { toast("Give your plan a name"); return; }
      const hh = kind === "weekly" ? 24 : fast;
      const summary = kind === "daily" ? `Fast ${fmtH(hh)}h, eat within ${fmtH(24 - hh)}h.` : kind === "weekly" ? `${days} fast day${days === 1 ? "" : "s"} a week${kcal ? `, up to ${kcal} kcal.` : ", water only."}` : `A ${fmtH(hh)} hour fast.`;
      const pl = { id: existing ? existing.id : "custom-" + uid(), name, fast: hh, eat: kind === "daily" ? 24 - hh : 0, kind, diff: hh <= 14 ? 1 : hh <= 18 ? 2 : hh <= 24 ? 3 : 4, summary, days: kind === "weekly" ? days : undefined, kcal: kind === "weekly" && kcal ? kcal : undefined, custom: true };
      const i = state.customPlans.findIndex(p => p.id === pl.id);
      if (i >= 0) state.customPlans[i] = pl; else state.customPlans.push(pl);
      state.selectedPlanId = pl.id; save(); closeSheet(); render(); toast("Plan saved");
    });
  });
}

function recordSheet(rec, isNew) {
  const r = Object.assign({}, rec); let mood = r.mood || null;
  sheet(isNew ? "Log a fast" : "Edit fast", `
    <div class="field"><label for="r-start">Started</label><input class="input" type="datetime-local" id="r-start" value="${toLocalInput(r.start)}" max="${toLocalInput(Date.now())}"></div>
    <div class="field"><label for="r-end">Ended</label><input class="input" type="datetime-local" id="r-end" value="${toLocalInput(r.end)}" max="${toLocalInput(Date.now())}"></div>
    <div class="field"><label>Goal</label>${stepperHTML("r-goal", fmtH(r.targetHours), "h")}</div>
    <div class="field"><label>How did it feel?</label>${moodHTML(mood)}</div>
    <div class="field"><label for="r-note">Notes</label><textarea class="input" id="r-note">${esc(r.note)}</textarea></div>
    <p class="small" id="r-err" style="color:#d33" hidden></p>
    <button class="btn" id="r-save">Save</button>${isNew ? "" : '<button class="btn danger" id="r-del">Delete this fast</button>'}`, sh => {
    wireMoods(sh, () => mood, v => mood = v);
    sh.addEventListener("click", e => { const s = e.target.closest("[data-step]"); if (s) { r.targetHours = Math.min(168, Math.max(1, r.targetHours + +s.dataset.step)); sh.querySelector("#r-goal").textContent = fmtH(r.targetHours) + "h"; } });
    sh.querySelector("#r-save").addEventListener("click", () => {
      const st = fromLocalInput(sh.querySelector("#r-start").value), en = fromLocalInput(sh.querySelector("#r-end").value), err = sh.querySelector("#r-err");
      if (!st || !en || en <= st) { err.hidden = false; err.textContent = "The end time needs to be after the start time."; return; }
      Object.assign(r, { start: st, end: Math.min(en, Date.now()), mood, note: sh.querySelector("#r-note").value.trim() });
      if (isNew) state.history.push(r); else state.history = state.history.map(x => x.id === r.id ? r : x);
      state.history.sort((a, b) => b.start - a.start); save(); closeSheet(); render(); toast(isNew ? "Fast logged" : "Fast updated");
    });
    const del = sh.querySelector("#r-del");
    del && del.addEventListener("click", () => confirmSheet("Delete this fast?", "It will be removed from your history.", "Delete", () => { state.history = state.history.filter(x => x.id !== r.id); save(); render(); }));
  });
}

function confirmSheet(title, msg, label, onYes) {
  sheet(title, `<p class="small muted">${esc(msg)}</p><button class="btn" style="--btn:#d33" id="c-yes">${esc(label)}</button><button class="btn ghost" data-act="close">Cancel</button>`,
    sh => sh.querySelector("#c-yes").addEventListener("click", () => { closeSheet(); onYes(); }));
}

function backupSheet() {
  const data = JSON.stringify(state);
  sheet("Copy backup", `<textarea class="input" id="b-txt" rows="6" readonly>${esc(data)}</textarea><button class="btn" id="b-copy">Copy to clipboard</button><p class="tiny muted">Paste it into a note or email to yourself.</p>`, sh => {
    sh.querySelector("#b-copy").addEventListener("click", () => {
      const ta = sh.querySelector("#b-txt");
      const sel = () => { ta.focus(); ta.select(); toast("Selected. Use Copy from the menu."); };
      try { navigator.clipboard.writeText(data).then(() => toast("Backup copied"), sel); } catch (e) { sel(); }
    });
  });
}
function restoreSheet() {
  sheet("Restore backup", `<textarea class="input" id="rs-txt" rows="6" placeholder="Paste your backup here"></textarea><p class="small" id="rs-err" style="color:#d33" hidden></p><button class="btn" id="rs-go">Restore</button><p class="tiny muted">This replaces everything currently in Lumen.</p>`, sh => {
    sh.querySelector("#rs-go").addEventListener("click", () => {
      try { const s = JSON.parse(sh.querySelector("#rs-txt").value); if (!s || !Array.isArray(s.history)) throw 0; state = normalize(s); save(); closeSheet(); render(); toast("Backup restored"); }
      catch (e) { const er = sh.querySelector("#rs-err"); er.hidden = false; er.textContent = "That doesn't look like a Lumen backup. Copy the whole text and try again."; }
    });
  });
}

/* ---------- events ---------- */
document.addEventListener("click", e => {
  const tb = e.target.closest("[data-tab]");
  if (tb) { tab = tb.dataset.tab; try { history.replaceState(null, "", "#" + tab); } catch (er) {} render(); window.scrollTo(0, 0); return; }
  const a = e.target.closest("[data-act]"); if (!a) return;
  const act = a.dataset.act, id = a.dataset.id;
  if (act === "close-scrim" && e.target !== a) return;
  switch (act) {
    case "close": case "close-scrim": closeSheet(); break;
    case "accept": state.acceptedSafety = true; save(); render(); break;
    case "mode": state.timerMode = id; save(); render(); break;
    case "start": startFast(); break;
    case "start-earlier": timeSheet("When did you stop eating?", Date.now() - H, t => startFast(t)); break;
    case "end": endSheet(); break;
    case "edit-start": timeSheet("When did you start?", state.activeFast.start, t => { state.activeFast.start = t; save(); render(); }); break;
    case "edit-goal": goalSheet(); break;
    case "cancel": confirmSheet("Cancel this fast?", "It won't be added to your history. To save it, use End fast instead.", "Cancel fast without saving", () => { state.activeFast = null; save(); render(); }); break;
    case "stage": stageSheet(STAGES[+id]); break;
    case "pick-plan": state.selectedPlanId = id; save(); render(); toast(`${plan().name} selected`); break;
    case "toggle-day": { const d = +id, s = new Set(state.weeklyFastDays); s.has(d) ? s.delete(d) : s.add(d); state.weeklyFastDays = [...s].sort(); save(); render(); break; }
    case "new-plan": planSheet(null); break;
    case "edit-plan": planSheet(state.customPlans.find(p => p.id === id)); break;
    case "del-plan": confirmSheet("Delete this plan?", "Your past fasts stay in your history.", "Delete plan", () => { state.customPlans = state.customPlans.filter(p => p.id !== id); if (state.selectedPlanId === id) state.selectedPlanId = "16-8"; save(); render(); }); break;
    case "add-past": { const p = plan(); recordSheet({ id: uid(), start: Date.now() - p.fast * H, end: Date.now(), targetHours: p.fast, planName: p.name, mood: null, note: "" }, true); break; }
    case "edit-rec": recordSheet(state.history.find(r => r.id === id), false); break;
    case "backup": backupSheet(); break;
    case "restore": restoreSheet(); break;
    case "reset": confirmSheet("Delete all data?", "This removes every fast, custom plan and setting.", "Delete everything", () => { const acc = state.acceptedSafety; state = blank(); state.acceptedSafety = acc; save(); render(); toast("All data deleted"); }); break;
  }
});
document.addEventListener("keydown", e => { if (e.key === "Escape") closeSheet(); });
window.addEventListener("hashchange", () => { const h = location.hash.slice(1); if (TABS.some(t => t[0] === h) && h !== tab) { tab = h; render(); } });
document.addEventListener("visibilitychange", () => { if (!document.hidden) render(); });

setInterval(() => {
  if (tab === "fast") tickFast();
  else if (tab === "body" && state.activeFast && Date.now() % 30000 < 1000) renderBody();
}, 1000);

render();
connectDb();
})();

