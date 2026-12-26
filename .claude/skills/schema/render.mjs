#!/usr/bin/env node
// Rend un schéma décrit en JSON en PNG, dans la DA des vidéos (fyc-studio, render/kit/kit.css).
//   node render.mjs schema.json [...]   écrit schema.png à côté de chaque fichier
import fs from "fs";
import path from "path";
import { createRequire } from "module";
import puppeteer from "puppeteer";
import * as SI from "simple-icons";

const require = createRequire(import.meta.url);
const font = (pkg, file) => "data:font/woff2;base64," +
  fs.readFileSync(path.join(path.dirname(require.resolve(`@fontsource/${pkg}/package.json`)), "files", file)).toString("base64");
const faces = [["Inst", "instrument-sans", [400, 500, 600]], ["Plex", "ibm-plex-mono", [400, 500]]]
  .flatMap(([fam, pkg, ws]) => ws.map(w => `@font-face{font-family:${fam};font-weight:${w};src:url(${font(pkg, `${pkg}-latin-${w}-normal.woff2`)})}`)).join("\n");

const CSS = `${faces}
:root{--bg:#FDFDFC;--paper:#FFFFFF;--ink:#21201C;--muted:#63635E;--faint:#A3A29D;--line:#E9E8E6;--line-2:#DAD9D6;--chip:#F1F0EF;--accent:#4B2C6F;--accent-weak:rgba(75,44,111,.10)}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--ink);font:400 22px/1.4 Inst,sans-serif;letter-spacing:-.01em;-webkit-font-smoothing:antialiased}
#c{position:relative;overflow:hidden;background:var(--bg)}
svg{position:absolute;left:0;top:0;overflow:visible}
.n{position:absolute;background:var(--paper);border:1.5px solid var(--line-2);padding:18px 22px}
.n h3{text-wrap:balance;margin:0;font-size:25px;font-weight:500;letter-spacing:-.025em;line-height:1.2}
.n p{text-wrap:balance;margin:6px 0 0;color:var(--muted);font-size:21px;line-height:1.35}
.n code{display:inline-block;margin-top:10px;font:400 18px Plex,monospace;background:var(--chip);padding:3px 9px}
.n .tag{display:block;margin-bottom:8px;font:400 17px Plex,monospace;color:var(--faint)}
.n.ink{background:var(--ink);border-color:var(--ink);color:#FFF}
.n.ink p,.n.ink .tag{color:#C9C8C3}.n.ink code{background:#3A3933;color:#FFF}
.n.accent{border-color:var(--accent);border-top-width:5px}
.n.accent h3,.n.accent .tag{color:var(--accent)}
.n.ghost{background:transparent;border-style:dashed}
.n.center{text-align:center}
.pic{display:block;flex:none;width:34px;height:34px;color:var(--ink)}
.pic svg{position:static;width:100%;height:100%}
.pic.big{width:54px;height:54px;margin:2px auto 12px}
.n.ink .pic{color:#FFF}.n.accent .pic{color:var(--accent)}
.row{display:flex;align-items:center;gap:18px;text-align:left}
.t code{display:block;margin-top:5px;font:400 16px Plex,monospace;background:var(--chip);color:var(--ink);padding:3px 8px}
.num{display:inline-block;margin-right:8px;vertical-align:middle;width:28px;height:28px;background:var(--accent);color:#FFF;font:500 16px/28px Plex,monospace}
.g{position:absolute;border:1.5px dashed var(--line-2)}
.t{position:absolute;white-space:nowrap;font-size:19px;color:var(--muted);background:var(--bg);padding:1px 8px;line-height:1.35;text-align:center;transform:translate(-50%,-50%)}
.t.accent{color:var(--accent);font-weight:500}
.gl{position:absolute;font:400 18px Plex,monospace;color:var(--muted);background:var(--bg);padding:0 10px}
`;

// `logo` : marque d'un outil (simple-icons, couleur d'origine). `icon` : pictogramme au trait (lucide).
const LOGOS = Object.fromEntries(Object.values(SI).filter(i => i && i.slug).map(i => [i.slug, i]));
function picture(n) {
  if (n.logo) {
    const i = LOGOS[n.logo];
    if (!i) throw new Error(`logo inconnu : ${n.logo}`);
    return `<svg viewBox="0 0 24 24"><path fill="#${i.hex}" d="${i.path}"/></svg>`;
  }
  return fs.readFileSync(require.resolve(`lucide-static/icons/${n.icon}.svg`), "utf8")
    .replace(/<!--[\s\S]*?-->/, "").replace('stroke-width="2"', 'stroke-width="1.5"');
}

// ---------- exécuté dans la page
function draw(spec) {
  const C = document.getElementById("c"), NS = "http://www.w3.org/2000/svg";
  const W = spec.width || 1200, M = spec.margin ?? 40;
  C.style.width = W + "px";
  const svg = document.createElementNS(NS, "svg"); C.appendChild(svg);
  const warns = [];
  const el = (cls, html, parent = C) => { const d = document.createElement("div"); d.className = cls; d.innerHTML = html; parent.appendChild(d); return d; };
  const esc = s => String(s).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/ ([?!:;»])/g, "\u00a0$1").replace(/« /g, "«\u00a0").replace(/\n/g, "<br>");
  const body = n => n.svg && n.icon_left ? `<div class="row"><i class="pic">${n.svg}</i><div>${body({ ...n, svg: null })}</div></div>` :
    (n.svg ? `<i class="pic big">${n.svg}</i>` : "") + (n.tag ? `<span class="tag">${esc(n.tag)}</span>` : "") + (n.title ? `<h3>${esc(n.title)}</h3>` : "") +
    (n.text ? `<p>${esc(n.text)}</p>` : "") + (n.code ? `<code>${esc(n.code)}</code>` : "");
  const line = (pts, { dashed, accent, arrow = true } = {}) => {
    const col = accent ? "#4B2C6F" : "#21201C";
    const p = document.createElementNS(NS, "polyline");
    p.setAttribute("points", pts.map(q => q.join(",")).join(" "));
    Object.entries({ fill: "none", stroke: col, "stroke-width": accent ? 2.5 : 1.5 }).forEach(a => p.setAttribute(...a));
    if (dashed) p.setAttribute("stroke-dasharray", "7 6");
    svg.appendChild(p);
    if (!arrow) return;
    const [x1, y1] = pts.at(-2), [x2, y2] = pts.at(-1), a = Math.atan2(y2 - y1, x2 - x1);
    const h = document.createElementNS(NS, "path");
    h.setAttribute("d", `M${x2} ${y2}L${x2 - 11 * Math.cos(a - .45)} ${y2 - 11 * Math.sin(a - .45)}L${x2 - 11 * Math.cos(a + .45)} ${y2 - 11 * Math.sin(a + .45)}Z`);
    h.setAttribute("fill", col); svg.appendChild(h);
  };
  const box = d => ({ x: d.offsetLeft, y: d.offsetTop, w: d.offsetWidth, h: d.offsetHeight });
  const hit = (a, b) => a.x < b.x + b.w - 1 && b.x < a.x + a.w - 1 && a.y < b.y + b.h - 1 && b.y < a.y + a.h - 1;
  let H = 0;

  if (spec.kind === "sequence") {
    const A = spec.actors, step = (W - 2 * M) / A.length, x = Object.fromEntries(A.map((a, i) => [a.id, M + step * (i + .5)]));
    let y = M, headH = 0;
    A.forEach(a => { const d = el("n center " + (a.style || ""), body({ title: a.name, text: a.text, svg: a.svg })); Object.assign(d.style, { left: x[a.id] - (step - 24) / 2 + "px", top: y + "px", width: step - 24 + "px" }); headH = Math.max(headH, d.offsetHeight); });
    C.querySelectorAll(".n").forEach(d => d.style.height = headH + "px");
    y += headH + 30;
    const top = M + headH, later = [];
    for (const m of spec.messages) {
      if (m.note) {
        const ids = [].concat(m.on), l = Math.min(...ids.map(i => x[i])), r = Math.max(...ids.map(i => x[i]));
        const w = Math.max(r - l + 40, m.width || step);
        const d = el("n center " + (m.style || ""), `<p style="margin:0${m.style === "ink" ? "" : ";color:inherit"}">${esc(m.note)}</p>`);
        d.style.width = w + "px"; d.style.padding = "10px 16px";
        d.style.left = Math.min(W - M - w, Math.max(M, (l + r) / 2 - w / 2)) + "px"; d.style.top = y + "px";
        y += d.offsetHeight + 22;
      } else if (m.from === m.to) {
        const t = el("t " + (m.accent ? "accent" : ""), (m.num ? m.num + ". " : "") + esc(m.text)); t.style.transform = "none"; t.style.left = x[m.from] + 56 + "px"; t.style.top = y + "px";
        const h = Math.max(t.offsetHeight, 34);
        later.push([[[x[m.from], y], [x[m.from] + 44, y], [x[m.from] + 44, y + h], [x[m.from], y + h]], m]);
        y += h + 30;
      } else {
        const t = el("t " + (m.accent ? "accent" : ""), (m.num ? m.num + ". " : "") + esc(m.text));
        t.style.left = (x[m.from] + x[m.to]) / 2 + "px"; t.style.top = y + t.offsetHeight / 2 + "px";
        const ly = y + t.offsetHeight + 8;
        later.push([[[x[m.from], ly], [x[m.to], ly]], m]);
        y = ly + 26;
      }
    }
    A.forEach(a => line([[x[a.id], top], [x[a.id], y]], { dashed: true, arrow: false }));
    svg.querySelectorAll("polyline").forEach(p => p.setAttribute("stroke", "#DAD9D6"));
    later.forEach(([p, m]) => line(p, m));
    H = y + M;
  } else {
    // flux : une grille de colonnes et de lignes, les flèches sont à angles droits
    const cols = spec.cols || [1], gx = spec.gap_x ?? 60, gy = spec.gap_y ?? 56;
    const ML = spec.margin_left ?? M;
    const unit = (W - ML - M - gx * (cols.length - 1)) / cols.reduce((a, b) => a + b, 0);
    const colX = cols.map((c, i) => ML + cols.slice(0, i).reduce((a, b) => a + b, 0) * unit + gx * i);
    const N = {};
    for (const n of spec.nodes) {
      const d = el(`n ${n.style || ""} ${n.align === "left" ? "" : "center"}`, body(n)); d.dataset.id = n.id;
      const last = n.col + (n.span || 1) - 1;
      const full = colX[last] + cols[last] * unit - colX[n.col], w = n.width || full;
      Object.assign(d.style, { left: colX[n.col] + (full - w) / 2 + "px", width: w + "px" });
      if (n.height) Object.assign(d.style, { height: n.height + "px", display: "flex", flexDirection: "column", justifyContent: "center" });
      N[n.id] = { n, d };
    }
    const rows = [...new Set(spec.nodes.map(n => n.row))].sort((a, b) => a - b);
    let y = M + (spec.groups ? 20 : 0);
    for (const r of rows) {
      const inRow = Object.values(N).filter(o => o.n.row === r), h = Math.max(...inRow.map(o => o.d.offsetHeight));
      inRow.forEach(o => { o.d.style.top = y + (h - o.d.offsetHeight) * (spec.valign === "bottom" ? 1 : .5) + "px"; });
      y += h + ((spec.row_gaps || {})[r] ?? gy);
    }
    H = y - ((spec.row_gaps || {})[rows.at(-1)] ?? gy) + M;
    const G = {};
    for (const g of spec.groups || []) {
      const bs = g.nodes.map(i => box(N[i].d)), p = g.pad ?? 24;
      const l = Math.min(...bs.map(b => b.x)) - p, t = Math.min(...bs.map(b => b.y)) - p;
      const r = Math.max(...bs.map(b => b.x + b.w)) + p, b = Math.max(...bs.map(b => b.y + b.h)) + p;
      const gd = el("g", ""); if (g.id) G[g.id] = { d: gd };
      Object.assign(gd.style, { left: l + "px", top: t + "px", width: r - l + "px", height: b - t + "px" });
      if (g.label) Object.assign(el("gl", esc(g.label)).style, { left: l + 16 + "px", top: t - 13 + "px" });
      H = Math.max(H, b + M);
    }
    const side = (id, s, shift = 0) => {
      const b = box((N[id] || G[id]).d), cx = b.x + b.w / 2, cy = b.y + b.h / 2;
      return { top: [cx + shift, b.y], bottom: [cx + shift, b.y + b.h], left: [b.x, cy + shift], right: [b.x + b.w, cy + shift] }[s];
    };
    const out = { top: [0, -1], bottom: [0, 1], left: [-1, 0], right: [1, 0] };
    const labels = [];
    for (const e of spec.edges || []) {
      const [s1, s2] = [e.from_side || "bottom", e.to_side || "top"];
      const a = side(e.from, s1, e.from_shift), b = side(e.to, s2, e.to_shift);
      const v1 = out[s1][0] === 0, v2 = out[s2][0] === 0;
      let pts;
      if (s1 === s2) {
        const k = e.out ?? 30, i = v1 ? 1 : 0, lim = (out[s1][i] > 0 ? Math.max : Math.min)(a[i], b[i]) + out[s1][i] * k;
        pts = v1 ? [a, [a[0], lim], [b[0], lim], b] : [a, [lim, a[1]], [lim, b[1]], b];
      } else if (v1 && v2) { const m = e.mid ?? (a[1] + b[1]) / 2; pts = Math.abs(a[0] - b[0]) < 2 ? [a, b] : [a, [a[0], m], [b[0], m], b]; }
      else if (!v1 && !v2) { const m = e.mid ?? (a[0] + b[0]) / 2; pts = Math.abs(a[1] - b[1]) < 2 ? [a, b] : [a, [m, a[1]], [m, b[1]], b]; }
      else pts = v1 ? [a, [a[0], b[1]], b] : [a, [b[0], a[1]], b];
      line(pts, e);
      for (const [id, o] of Object.entries(N)) {
        const r = box(o.d);
        for (let i = 1; i < pts.length; i++) {
          const [p, q] = [pts[i - 1], pts[i]];
          if (hit(r, { x: Math.min(p[0], q[0]) - 1, y: Math.min(p[1], q[1]) - 1, w: Math.abs(p[0] - q[0]) + 2, h: Math.abs(p[1] - q[1]) + 2 })) warns.push(`flèche ${e.from}→${e.to} traverse ${id}`);
        }
      }
      if (e.label || e.code) {
        const len = i => Math.hypot(pts[i + 1][0] - pts[i][0], pts[i + 1][1] - pts[i][1]);
        const i = e.label_seg ?? [...pts.keys()].slice(0, -1).reduce((m, i) => len(i) > len(m) ? i : m, 0);
        const t = el("t " + (e.accent ? "accent" : ""), (e.label ? esc(e.label) : "") + (e.code ? `<code>${esc(e.code)}</code>` : ""));
        t.style.left = (pts[i][0] + pts[i + 1][0]) / 2 + (e.dx || 0) + "px"; t.style.top = (pts[i][1] + pts[i + 1][1]) / 2 + (e.dy || 0) + "px";
        if (e.num) t.innerHTML = `<b class="num">${e.num}</b>` + t.innerHTML;
        labels.push([t, `${e.from}→${e.to}`]);
      }
    }
    const rect = d => { const r = d.getBoundingClientRect(); return { x: r.x, y: r.y, w: r.width, h: r.height }; };
    const ns = Object.values(N);
    ns.forEach((o, i) => ns.slice(i + 1).forEach(p => hit(box(o.d), box(p.d)) && warns.push(`boîtes ${o.n.id} et ${p.n.id} superposées`)));
    labels.forEach(([t, k], i) => {
      const r = rect(t);
      ns.forEach(o => hit(r, rect(o.d)) && warns.push(`étiquette ${k} sur la boîte ${o.n.id}`));
      labels.slice(i + 1).forEach(([u, k2]) => hit(r, rect(u)) && warns.push(`étiquettes ${k} et ${k2} superposées`));
    });
  }
  C.style.height = H + "px";
  svg.setAttribute("width", W); svg.setAttribute("height", H);
  for (const d of C.querySelectorAll("div")) { const r = d.getBoundingClientRect(); if (r.left < -1 || r.right > W + 1 || r.top < -1 || r.bottom > H + 1) warns.push(`hors cadre : ${d.textContent.slice(0, 40)}`); }
  return { W, H: Math.ceil(H), warns: [...new Set(warns)] };
}

const files = process.argv.slice(2);
if (!files.length) { console.error("usage : node render.mjs schema.json [...]"); process.exit(2); }
// Chrome déjà installé s'il y en a un (ou variable CHROME), sinon celui téléchargé par puppeteer
const chrome = [process.env.CHROME, "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", "/usr/bin/google-chrome", "/usr/bin/chromium",
  "C:/Program Files/Google/Chrome/Application/chrome.exe"].find(p => p && fs.existsSync(p));
const browser = await puppeteer.launch({ executablePath: chrome, headless: true, args: ["--force-color-profile=srgb", "--font-render-hinting=none", ...(process.env.SCHEMA_NO_SANDBOX ? ["--no-sandbox"] : [])] });
let bad = 0;
try {
  const page = await browser.newPage();
  for (const f of files) {
    const spec = JSON.parse(fs.readFileSync(f, "utf8"));
    for (const n of [...(spec.nodes || []), ...(spec.actors || [])]) if (n.logo || n.icon) n.svg = picture(n);
    await page.setViewport({ width: spec.width || 1200, height: 800, deviceScaleFactor: 2 });
    await page.setContent(`<!DOCTYPE html><meta charset="utf-8"><style>${CSS}</style><div id="c"></div>`);
    await page.evaluate(() => Promise.all([...document.fonts].map(f => f.load())));
    const { W, H, warns } = await page.evaluate(draw, spec);
    const png = f.replace(/(\.schema)?\.json$/, "") + ".png";
    await page.setViewport({ width: W, height: H, deviceScaleFactor: 2 });
    await page.screenshot({ path: png });
    console.log(`${png} (${W}×${H})`);
    warns.forEach(w => { console.log("  attention : " + w); bad++; });
  }
} finally { await browser.close(); }
process.exit(bad ? 1 : 0);
