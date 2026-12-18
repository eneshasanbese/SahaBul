#!/usr/bin/env node
// Claude Code oturum transkriptini (JSONL) wiki INGEST'i için okunur metne çevirir.
// Bağımlılık yoktur (Node 18+). Kaynak dosyayı yalnız okur; hiçbir dosyaya yazmaz.
//
// Kullanım:
//   node oturum-oku.mjs <transkript.jsonl>               konuşma akışı (kullanıcı/ajan metni + araç çağrıları)
//   node oturum-oku.mjs <transkript.jsonl> --sonuclar    araç sonuçlarını da (kısaltılmış) göster
//   node oturum-oku.mjs <transkript.jsonl> --tam         hiçbir metni kısaltma
//   node oturum-oku.mjs <transkript.jsonl> --tara        yalnız gizli bilgi / kişisel veri taraması (değerler maskeli)
//   node oturum-oku.mjs --liste <~/.claude/projects/<proje-klasörü>>   oturumları tarih, boyut ve başlıkla listele
//
// Gizlilik: harness ekleri (attachment), <system-reminder> blokları ve ajanın düşünce blokları
// hiçbir zaman yazdırılmaz; tarama çıktısı bulunan değeri tekrar etmez.

import fs from 'node:fs';
import path from 'node:path';

const args = process.argv.slice(2);
const flag = (name) => args.includes(name);
const positional = args.filter((a) => !a.startsWith('--'));

function readJsonl(file) {
  return fs
    .readFileSync(file, 'utf8')
    .split('\n')
    .map((line, i) => {
      if (!line.trim()) return null;
      try {
        return { no: i + 1, o: JSON.parse(line) };
      } catch {
        return null; // yarım yazılmış son satır olabilir (oturum hâlâ açık)
      }
    })
    .filter(Boolean);
}

// Zamanlar proje kuralı gereği Europe/Istanbul yerel saatiyle gösterilir (transkriptte UTC'dir).
const fmtTime = (iso) =>
  iso ? new Date(iso).toLocaleString('sv-SE', { timeZone: 'Europe/Istanbul' }).slice(0, 19) : '';
const stripReminders = (s) => s.replace(/<system-reminder>[\s\S]*?<\/system-reminder>/g, '').trim();
const cut = (s, n) => (flag('--tam') || s.length <= n ? s : `${s.slice(0, n)} …[+${s.length - n} karakter]`);

function toolSummary(name, input = {}) {
  const pick = input.command ?? input.file_path ?? input.path ?? input.pattern ?? input.url ?? input.description ?? input.query;
  return `${name} ${cut(String(pick ?? JSON.stringify(input)), 240).replace(/\s+/g, ' ')}`;
}

function resultText(block) {
  const c = block.content;
  if (typeof c === 'string') return c;
  if (Array.isArray(c)) return c.map((x) => (x.type === 'text' ? x.text : `[${x.type}]`)).join('\n');
  return '';
}

function metadata(rows) {
  const stamps = rows.map((r) => r.o.timestamp).filter(Boolean).sort();
  const first = rows.find((r) => r.o.sessionId)?.o ?? {};
  const title = rows.filter((r) => r.o.type === 'ai-title').pop()?.o.aiTitle;
  const count = (t) => rows.filter((r) => r.o.type === t).length;
  return {
    oturum: first.sessionId,
    baslik: title,
    baslangic: fmtTime(stamps[0]),
    bitis: fmtTime(stamps[stamps.length - 1]),
    calisma_dizini: first.cwd,
    dal: rows.find((r) => r.o.gitBranch)?.o.gitBranch,
    surum: first.version,
    mesaj: `${count('user')} kullanıcı kaydı, ${count('assistant')} ajan kaydı`,
  };
}

function printConversation(file) {
  const rows = readJsonl(file);
  const meta = metadata(rows);
  console.log('# Oturum (saatler Europe/Istanbul)');
  for (const [k, v] of Object.entries(meta)) if (v) console.log(`- ${k}: ${v}`);
  console.log('');
  for (const { o } of rows) {
    if (o.type !== 'user' && o.type !== 'assistant') continue; // attachment, ai-title vb. atlanır
    const time = fmtTime(o.timestamp);
    const content = o.message?.content;
    const blocks = typeof content === 'string' ? [{ type: 'text', text: content }] : Array.isArray(content) ? content : [];
    for (const b of blocks) {
      if (b.type === 'text') {
        const text = stripReminders(b.text ?? '');
        if (text) console.log(`\n[${time}] ${o.type === 'user' ? 'KULLANICI' : 'AJAN'}:\n${cut(text, 4000)}`);
      } else if (b.type === 'tool_use') {
        console.log(`[${time}] → araç: ${toolSummary(b.name, b.input)}`);
      } else if (b.type === 'tool_result' && flag('--sonuclar')) {
        const text = stripReminders(resultText(b));
        if (text) console.log(`[${time}] ← sonuç${b.is_error ? ' (HATA)' : ''}: ${cut(text, 500).replace(/\n/g, '\n    ')}`);
      } else if (b.type === 'image') {
        console.log(`[${time}] [görsel]`);
      }
      // thinking blokları bilinçli olarak yazdırılmaz.
    }
  }
}

// --- Gizli bilgi / kişisel veri taraması -------------------------------------------------
function validTckn(s) {
  if (!/^[1-9]\d{10}$/.test(s)) return false;
  const d = [...s].map(Number);
  const d10 = ((d[0] + d[2] + d[4] + d[6] + d[8]) * 7 - (d[1] + d[3] + d[5] + d[7])) % 10;
  const d11 = d.slice(0, 10).reduce((a, b) => a + b, 0) % 10;
  return (d10 + 10) % 10 === d[9] && d11 === d[10];
}

const PATTERNS = [
  ['T.C. kimlik no', /\b[1-9]\d{10}\b/g, validTckn],
  ['telefon (TR)', /(?<![\d.])(?:\+90[\s-]?|0)5\d{2}[\s-]?\d{3}[\s-]?\d{2}[\s-]?\d{2}(?![\d.])/g],
  ['e-posta', /[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/g, (v) => !/\.(md|mjs|js|ts|tsx|json|java|sql|ya?ml|txt|html|css)$/i.test(v)],
  ['özel anahtar', /-----BEGIN [A-Z ]*PRIVATE KEY-----/g],
  ['erişim anahtarı/token', /\b(?:sk-[A-Za-z0-9_-]{20,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16}|xox[baprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{35})\b/g],
  ['parola/sır ataması', /\b(?:password|passwd|parola|şifre|secret|token|api[_-]?key)\b["']?\s*[:=]\s*["']?[^\s"',;]{4,}/gi],
];

const mask = (v) => (v.length <= 6 ? '***' : `${v.slice(0, 2)}***${v.slice(-2)}`);

function scan(file) {
  const rows = readJsonl(file);
  const found = new Map();
  for (const { no, o } of rows) {
    if (o.type === 'attachment') continue; // harness bağlamı wiki'ye hiç taşınmaz
    const text = JSON.stringify(o.message ?? o);
    for (const [label, re, check] of PATTERNS) {
      for (const m of text.matchAll(re)) {
        if (check && !check(m[0])) continue;
        if (!found.has(label)) found.set(label, []);
        found.get(label).push(`satır ${no}: ${mask(m[0])}`);
      }
    }
  }
  console.log(`# Gizlilik taraması: ${path.basename(file)}`);
  if (!found.size) return console.log('Kalıp bulunmadı. (Tarama sezgiseldir; özetlerken yine de dikkat edin.)');
  for (const [label, hits] of found) {
    const unique = [...new Set(hits)];
    console.log(`- ${label}: ${unique.length} eşleşme → ${unique.slice(0, 8).join(' · ')}${unique.length > 8 ? ' …' : ''}`);
  }
  console.log('\nBu değerler wiki sayfalarına yazılmaz; gerekirse rol veya sahte değer kullanın (wiki/AGENTS.md → Gizlilik süzgeci).');
}

function list(dir) {
  const files = fs.readdirSync(dir).filter((f) => f.endsWith('.jsonl'));
  const out = files.map((f) => {
    const full = path.join(dir, f);
    const st = fs.statSync(full);
    const meta = metadata(readJsonl(full));
    return { f, mtime: fmtTime(st.mtime.toISOString()).slice(0, 16), kb: Math.round(st.size / 1024), meta };
  });
  out.sort((a, b) => b.mtime.localeCompare(a.mtime));
  for (const r of out) console.log(`${r.mtime}  ${String(r.kb).padStart(6)} KB  ${r.f}  ${r.meta.baslik ?? ''}`);
}

if (flag('--liste')) {
  list(positional[0] ?? '.');
} else if (!positional[0]) {
  console.error('Kullanım: node oturum-oku.mjs <transkript.jsonl> [--sonuclar] [--tam] [--tara] | --liste <klasör>');
  process.exit(2);
} else if (flag('--tara')) {
  scan(positional[0]);
} else {
  printConversation(positional[0]);
}
