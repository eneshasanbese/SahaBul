#!/usr/bin/env node
// SahaBul wiki'sinin mekanik denetimi ve docs/ ile bağ kontrolü (wiki-lint skill'inin yardımcısı).
// Bağımlılık yoktur (Node 18+). Hiçbir dosyaya yazmaz; Markdown raporu stdout'a basar.
// Anlamsal kontroller (çelişki, kararın docs/ içinde doğru yazılıp yazılmadığı) ajanın işidir.
//
// Kullanım (depo kökünden):
//   node .agents/skills/wiki-lint/scripts/wiki-kontrol.mjs
//   node .agents/skills/wiki-lint/scripts/wiki-kontrol.mjs --oturumlar ~/.claude/projects/<proje-klasörü>
//   node .agents/skills/wiki-lint/scripts/wiki-kontrol.mjs --kati     (yüksek öncelikli bulgu varsa çıkış kodu 1)

import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';

const args = process.argv.slice(2);
const opt = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};

const gitAt = (cwd) => (...a) => execFileSync('git', a, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const ROOT = gitAt(process.cwd())('rev-parse', '--show-toplevel');
const git = gitAt(ROOT); // yollar her zaman depo köküne göre çözülür
const WIKI = path.join(ROOT, opt('--wiki') ?? 'wiki');
const rel = (p) => path.relative(ROOT, p).split(path.sep).join('/');

const CONTENT_DIRS = { sources: 'kaynak', decisions: 'karar', lessons: 'ders', topics: 'konu', archive: null };
const TURLER = ['kaynak', 'karar', 'ders', 'konu'];
const DURUMLAR = ['aktif', 'tamamlandi', 'beklemede', 'arsiv'];
const KARAR_VERENLER = ['kullanici', 'oneri'];
const BIDIRECTIONAL = ['decisions', 'lessons', 'topics'];

const findings = [];
const add = (level, kind, where, msg) => findings.push({ level, kind, where, msg });

// --- Dosyaları topla ----------------------------------------------------------------------
function walk(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, e.name);
    if (e.isDirectory()) {
      if (e.name === '.obsidian' || (dir === WIKI && e.name === 'raw')) continue;
      walk(full, out);
    } else if (e.name.endsWith('.md')) out.push(full);
  }
  return out;
}

function parseFrontmatter(text) {
  const m = text.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n/);
  if (!m) return { fm: null, bodyStart: 0 };
  const fm = {};
  let key = null;
  for (const line of m[1].split(/\r?\n/)) {
    const item = line.match(/^\s+-\s+(.*)$/);
    if (item && key) {
      fm[key] = [...(Array.isArray(fm[key]) ? fm[key] : []), unquote(item[1])];
      continue;
    }
    const kv = line.match(/^([A-Za-z_]+):\s*(.*)$/);
    if (!kv) continue;
    key = kv[1];
    const v = kv[2].trim();
    fm[key] = v.startsWith('[') && v.endsWith(']') ? v.slice(1, -1).split(',').map((x) => unquote(x.trim())).filter(Boolean) : v === '' ? [] : unquote(v);
  }
  return { fm, bodyStart: m[0].split('\n').length - 1 };
}
const unquote = (s) => s.replace(/^["']|["']$/g, '');

// Kod blokları dışındaki satırlar. `line`: satır içi kod silinmiş (bağlantı taraması için);
// `heading`: satır içi kodun yalnız ters tırnakları silinmiş (başlık kimliği koddaki metni de içerir).
function proseLines(text) {
  const out = [];
  let fence = false;
  text.split(/\r?\n/).forEach((raw, i) => {
    if (/^\s*(```|~~~)/.test(raw)) {
      fence = !fence;
      return;
    }
    if (!fence) out.push({ no: i + 1, line: raw.replace(/`[^`]*`/g, ''), heading: raw.replace(/`([^`]*)`/g, '$1') });
  });
  return out;
}

// GitHub başlık kimliği (github-slugger yaklaşımı); Türkçe İ/I için iki varyant üretilir.
function slugVariants(heading) {
  const plain = heading.replace(/\[([^\]]*)\]\([^)]*\)/g, '$1');
  return [plain.toLowerCase(), plain.toLocaleLowerCase('tr')].map((s) => s.replace(/[^\p{L}\p{M}\p{N}_\- ]/gu, '').replace(/ /g, '-'));
}

function headingsOf(text) {
  const seen = new Map();
  const slugs = new Set();
  const titles = new Set();
  for (const { heading } of proseLines(text)) {
    const h = heading.match(/^#{1,6}\s+(.*?)\s*#*\s*$/);
    if (!h) continue;
    titles.add(h[1].trim().toLowerCase());
    for (const base of new Set(slugVariants(h[1].trim()))) {
      const n = seen.get(base) ?? 0;
      seen.set(base, n + 1);
      slugs.add(n === 0 ? base : `${base}-${n}`);
    }
  }
  return { slugs, titles };
}

const files = walk(WIKI);
const pages = files.map((full) => {
  const text = fs.readFileSync(full, 'utf8');
  const r = rel(full);
  const top = r.split('/')[1];
  const { fm } = parseFrontmatter(text);
  return { full, rel: r, base: path.basename(full, '.md').toLowerCase(), dir: top, isContent: top in CONTENT_DIRS, text, fm, prose: proseLines(text), links: [] };
});
const byBase = new Map();
for (const p of pages) byBase.set(p.base, [...(byBase.get(p.base) ?? []), p]);
const headingCache = new Map();
const headingsFor = (full) => {
  if (!headingCache.has(full)) headingCache.set(full, headingsOf(fs.readFileSync(full, 'utf8')));
  return headingCache.get(full);
};

// --- Biçim ve frontmatter -------------------------------------------------------------------
for (const [base, list] of byBase) if (list.length > 1) add('Y', 'çift-ad', list.map((p) => p.rel).join(', '), `"${base}" dosya adı birden çok kez var; [[${base}]] belirsiz`);

for (const p of pages.filter((x) => x.isContent)) {
  if (!p.fm) {
    add('Y', 'frontmatter', p.rel, 'frontmatter yok');
    continue;
  }
  for (const k of ['tur', 'durum', 'guncelleme', 'tags', 'kaynak']) if (p.fm[k] === undefined) add('Y', 'frontmatter', p.rel, `zorunlu alan eksik: ${k}`);
  if (p.fm.tur && !TURLER.includes(p.fm.tur)) add('Y', 'frontmatter', p.rel, `geçersiz tur: ${p.fm.tur}`);
  if (p.fm.durum && !DURUMLAR.includes(p.fm.durum)) add('Y', 'frontmatter', p.rel, `geçersiz durum: ${p.fm.durum}`);
  if (p.fm.guncelleme && !/^\d{4}-\d{2}-\d{2}$/.test(p.fm.guncelleme)) add('O', 'frontmatter', p.rel, `guncelleme YYYY-MM-DD değil: ${p.fm.guncelleme}`);
  const expected = CONTENT_DIRS[p.dir];
  if (expected && p.fm.tur && p.fm.tur !== expected) add('O', 'tür-klasör', p.rel, `${p.dir}/ altında tur=${p.fm.tur} (beklenen ${expected})`);
  if (p.dir === 'archive' && p.fm.durum !== 'arsiv') add('O', 'tür-klasör', p.rel, 'archive/ altında durum arsiv değil');
  if (p.fm.tur === 'karar') {
    for (const k of ['tarih', 'karar_veren', 'yetkili_kaynak']) if (!p.fm[k]?.length) add('Y', 'frontmatter', p.rel, `karar sayfasında ${k} eksik`);
    if (p.fm.karar_veren?.length && !KARAR_VERENLER.includes(p.fm.karar_veren)) add('Y', 'frontmatter', p.rel, `geçersiz karar_veren: ${p.fm.karar_veren}`);
    if (p.fm.karar_veren === 'oneri' && p.fm.durum === 'aktif') add('Y', 'karar', p.rel, 'öneri olduğu hâlde durum aktif; kullanıcı onayı yoksa beklemede olmalı');
  }
  if (p.rel.startsWith('wiki/sources/sessions/')) for (const k of ['oturum', 'ajan']) if (!p.fm[k]?.length) add('Y', 'frontmatter', p.rel, `oturum özetinde ${k} eksik`);
  const body = p.text;
  if (!/^# .+/m.test(body)) add('D', 'bölüm', p.rel, 'H1 başlık yok');
  if (!/^> .+/m.test(body)) add('D', 'bölüm', p.rel, 'tek satırlık özet (> …) yok');
  for (const s of ['## Bağlantılar', '## Kaynaklar']) if (!body.includes(`\n${s}`)) add('D', 'bölüm', p.rel, `"${s}" bölümü yok`);
}

// --- Bağlantılar ----------------------------------------------------------------------------
for (const p of pages) {
  for (const { no, line } of p.prose) {
    for (const m of line.matchAll(/\[\[([^\]|#]+)(?:#([^\]|]+))?(?:\|[^\]]*)?\]\]/g)) {
      const target = m[1].trim().toLowerCase();
      const hits = byBase.get(target);
      if (!hits) {
        add('Y', 'kırık-bağlantı', `${p.rel}:${no}`, `[[${m[1]}]] hedefi yok`);
        continue;
      }
      p.links.push(hits[0]);
      if (m[2] && !headingsFor(hits[0].full).titles.has(m[2].trim().toLowerCase())) add('O', 'kırık-başlık', `${p.rel}:${no}`, `[[${m[1]}#${m[2]}]] başlığı yok`);
    }
    for (const m of line.matchAll(/\]\((<[^>]+>|[^)\s]+)\)/g)) {
      let target = m[1].replace(/^<|>$/g, '');
      if (/^(https?:|mailto:)/.test(target)) continue;
      const [filePart, anchor] = target.split('#');
      let dest = filePart ? path.resolve(path.dirname(p.full), filePart) : p.full;
      if (filePart && !fs.existsSync(dest)) {
        try {
          dest = path.resolve(path.dirname(p.full), decodeURIComponent(filePart));
        } catch {}
      }
      if (!fs.existsSync(dest)) {
        add('Y', 'kırık-bağlantı', `${p.rel}:${no}`, `dosya yok: ${target}`);
        continue;
      }
      if (anchor && dest.endsWith('.md') && !headingsFor(dest).slugs.has(decodeURIComponent(anchor))) add('O', 'kırık-başlık', `${p.rel}:${no}`, `başlık kimliği yok: ${target}`);
    }
  }
}

// --- Yetim ve tek yönlü bağlantılar ---------------------------------------------------------
const index = pages.find((p) => p.rel === 'wiki/index.md');
const indexed = new Set((index?.links ?? []).map((x) => x.rel));
const inbound = new Map();
for (const p of pages.filter((x) => x.isContent)) for (const t of p.links) if (t !== p) inbound.set(t.rel, (inbound.get(t.rel) ?? 0) + 1);
for (const p of pages.filter((x) => x.isContent && x.dir !== 'archive')) {
  if (index && !indexed.has(p.rel)) add('O', 'yetim', p.rel, 'index.md bu sayfaya bağlantı vermiyor');
  if (!inbound.get(p.rel) && p.dir !== 'sources' && p.dir !== 'topics') add('D', 'yetim', p.rel, 'hiçbir içerik sayfasından bağlantı almıyor');
}
const reported = new Set();
for (const a of pages.filter((x) => BIDIRECTIONAL.includes(x.dir))) {
  for (const b of a.links) {
    if (b === a || !BIDIRECTIONAL.includes(b.dir) || b.links.includes(a)) continue;
    const key = `${a.rel}>${b.rel}`;
    if (reported.has(key)) continue;
    reported.add(key);
    add('D', 'tek-yönlü', a.rel, `[[${b.base}]] bağlantısı var; ${b.rel} geri bağlantı vermiyor`);
  }
}

// --- Kaynaklar ve docs/ bağı ---------------------------------------------------------------
const isIgnored = (k) => {
  try {
    git('check-ignore', '-q', '--', k);
    return true;
  } catch {
    return false;
  }
};
const referenced = new Set();
for (const p of pages.filter((x) => x.fm)) {
  for (const k of [].concat(p.fm.kaynak ?? [])) {
    referenced.add(k);
    if (fs.existsSync(path.join(ROOT, k))) continue;
    if (isIgnored(k)) add('B', 'yerel-kaynak', p.rel, `git dışı kaynak bu makinede yok: ${k}`);
    else add('Y', 'kaynak-yok', p.rel, `kaynak yolu yok: ${k}`);
  }
}
// Karar docs/'a işlenmediyse projeyi docs/'tan kuran kişi onu göremez.
for (const p of pages.filter((x) => x.dir === 'decisions' && x.fm?.tur === 'karar')) {
  const y = p.fm.yetkili_kaynak;
  if (!y?.length || y === 'gerekmez') continue;
  if (y === 'yok') {
    if (p.fm.durum === 'aktif') add('O', 'docs-eksik', p.rel, 'karar verilmiş ama docs/ içine işlenmemiş');
    continue;
  }
  for (const k of [].concat(y)) {
    const file = k.split('#')[0].trim();
    if (!file.startsWith('docs/')) add('Y', 'docs-bağı', p.rel, `yetkili_kaynak docs/ altında değil: ${k}`);
    else if (!fs.existsSync(path.join(ROOT, file))) add('Y', 'docs-bağı', p.rel, `yetkili_kaynak dosyası yok: ${file}`);
  }
}
// docs/ tek başına yeterli olmalıdır; wiki'ye bağlanmaz.
const docsDir = path.join(ROOT, 'docs');
if (fs.existsSync(docsDir))
  for (const full of walk(docsDir))
    fs.readFileSync(full, 'utf8').split(/\r?\n/).forEach((line, i) => {
      if (/(^|[^\w-])wiki\/|\[\[/.test(line)) add('O', 'docs-temizliği', `${rel(full)}:${i + 1}`, "docs/ içinde wiki'ye gönderme var");
    });
const rawDir = path.join(WIKI, 'raw');
if (fs.existsSync(rawDir)) {
  const rawFiles = [];
  (function walkRaw(d) {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const full = path.join(d, e.name);
      if (e.isDirectory()) walkRaw(full);
      else if (e.name !== '.gitkeep') rawFiles.push(rel(full));
    }
  })(rawDir);
  for (const r of rawFiles) if (!referenced.has(r)) add('O', 'işlenmemiş-kaynak', r, 'hiçbir sayfanın kaynak alanında yok (ingest edilmemiş)');
}
const sessionsDir = opt('--oturumlar');
if (sessionsDir && fs.existsSync(sessionsDir)) {
  const known = new Set(pages.map((p) => p.fm?.oturum).filter(Boolean));
  for (const f of fs.readdirSync(sessionsDir).filter((x) => x.endsWith('.jsonl'))) {
    const id = f.replace(/\.jsonl$/, '');
    if (!known.has(id)) add('B', 'işlenmemiş-oturum', f, 'bu oturum için özet sayfası yok (wiki-ingest adayı)');
  }
}

// --- Gizlilik kalıpları --------------------------------------------------------------------
function validTckn(s) {
  const d = [...s].map(Number);
  const d10 = ((d[0] + d[2] + d[4] + d[6] + d[8]) * 7 - (d[1] + d[3] + d[5] + d[7])) % 10;
  return (d10 + 10) % 10 === d[9] && d.slice(0, 10).reduce((a, b) => a + b, 0) % 10 === d[10];
}
const PRIVACY = [
  ['T.C. kimlik no', /\b[1-9]\d{10}\b/g, validTckn],
  ['telefon', /(?<![\d.])(?:\+90[\s-]?|0)5\d{2}[\s-]?\d{3}[\s-]?\d{2}[\s-]?\d{2}(?![\d.])/g],
  ['e-posta', /[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/g, (v) => !/\.(md|mjs|js|ts|json|java|sql|ya?ml)$/i.test(v)],
  ['gizli anahtar/token', /-----BEGIN [A-Z ]*PRIVATE KEY-----|\b(?:sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{35})\b/g],
];
for (const p of pages) {
  p.text.split(/\r?\n/).forEach((line, i) => {
    for (const [label, re, check] of PRIVACY) for (const m of line.matchAll(re)) if (!check || check(m[0])) add('Y', 'gizlilik', `${p.rel}:${i + 1}`, `${label} kalıbı (değer gösterilmez)`);
  });
}

// --- Bilgi --------------------------------------------------------------------------------
for (const p of pages.filter((x) => x.isContent && x.prose.some(({ line }) => /^\s*>\s*\[!conflict\]/i.test(line))))
  add('B', 'açık-çelişki', p.rel, 'işaretli çelişki var; karar kullanıcıda');

// --- Rapor --------------------------------------------------------------------------------
const content = pages.filter((p) => p.isContent).length;
const count = (l) => findings.filter((f) => f.level === l).length;
const today = new Date().toLocaleString('sv-SE', { timeZone: 'Europe/Istanbul' }).slice(0, 10);
console.log(`# Wiki mekanik denetimi — ${today}\n`);
console.log(`Taranan: ${pages.length} sayfa (${content} içerik sayfası) · Bulgu: Y:${count('Y')} O:${count('O')} D:${count('D')} · Bilgi: ${count('B')}\n`);
for (const [level, title] of [['Y', 'Yüksek'], ['O', 'Orta'], ['D', 'Düşük'], ['B', 'Bilgi']]) {
  const list = findings.filter((f) => f.level === level);
  if (!list.length) continue;
  console.log(`## ${title}\n`);
  for (const f of list) console.log(`- [${f.kind}] \`${f.where}\` — ${f.msg}`);
  console.log('');
}
if (!findings.length) console.log('Mekanik bulgu yok. Anlamsal kontrolleri (çelişki, docs/ ile içerik uyumu) ajan yapar.');
if (args.includes('--kati') && count('Y') > 0) process.exit(1);
