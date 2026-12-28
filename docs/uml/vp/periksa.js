// Mencocokkan isi proyek Visual Paradigm (laporan.tsv yang ditulis plugin) langsung dengan sumber diagram
// (../*.puml dan ../*.dot), bukan dengan data/*.tsv, supaya salah baca di siapkan-*.js juga ketahuan.
//   node periksa.js <folder keluaran jalankan.sh>
const fs = require('fs'), path = require('path');
const UML = path.join(__dirname, '..'); const baca = (f) => fs.readFileSync(f, 'utf8').replace(/\r/g, '');
const lap = {}; for (const l of baca(path.join(process.argv[2], 'laporan.tsv')).split('\n')) { if (!l) continue; const k = l.split('\t'); (lap[k[0]] = lap[k[0]] || []).push(k); }
const ns = (s) => s.replace(/\\n/g, ' ').replace(/\s+/g, ' ').trim(); const ujung = (s) => ns(s.replace(/^[^:]*:/, '').replace(/@-?\d+,-?\d+$/, '')); const jenisUjung = (s) => s.slice(0, s.indexOf(':'));
let beda = 0;
function banding(nama, apa, harus, ada) {
  const h = harus.slice().sort(), a = ada.slice().sort(); const sisa = a.slice(); const kurang = []; for (const x of h) { const i = sisa.indexOf(x); if (i < 0) kurang.push(x); else sisa.splice(i, 1); }
  const ok = !kurang.length && !sisa.length; if (!ok) beda++; console.log(`${ok ? 'cocok' : 'BEDA '}  ${nama.padEnd(24)} ${apa.padEnd(22)} ${String(h.length).padStart(3)} di sumber, ${String(a.length).padStart(3)} di VP`); kurang.forEach((x) => console.log('        kurang di VP: ' + x)); sisa.forEach((x) => console.log('        lebih di VP : ' + x));
}
const bentuk = (n, ...j) => lap[n].filter((k) => k[1] === 'bentuk' && j.includes(k[2])); const garis = (n, ...j) => lap[n].filter((k) => k[1] === 'garis' && j.includes(k[2]));

// Activity: simpul, isi lajur, alur + guard
for (const n of ['ad1-mencari-lapangan', 'ad2-bergabung-aktivitas', 'ad3-reservasi']) {
  const s = baca(path.join(UML, n + '.dot')).replace(/^\s*\/\/.*$/gm, ''); const simpul = {}; for (const m of s.matchAll(/^\s*(\w+)\s*\[([^\n]*)\];/gm)) if (!/^(node|edge|graph)$/.test(m[1])) simpul[m[1]] = m[2];
  const teks = (id) => { const m = simpul[id].match(/label="((?:[^"\\]|\\.)*)"/); return m ? ns(m[1].replace(/\\"/g, '"')) : ''; }; const macam = (id) => /shape=note/.test(simpul[id]) ? 'NOTE' : /^D\d/.test(id) ? 'DecisionNode' : /^M\d/.test(id) ? 'MergeNode' : id === 'N0' ? 'InitialNode' : /doublecircle/.test(simpul[id]) ? 'ActivityFinalNode' : !/^g_/.test(id) && teks(id) && !/plaintext/.test(simpul[id]) ? 'ActivityAction' : null;
  const nyata = Object.keys(simpul).filter((id) => macam(id)); banding(n, 'simpul', nyata.map((id) => macam(id) + ':' + teks(id)), bentuk(n, 'ActivityAction', 'DecisionNode', 'MergeNode', 'InitialNode', 'ActivityFinalNode', 'NOTE').map((k) => k[2] + ':' + ns(k[3])));
  const keluar = {}, langsung = []; for (const b of s.split(/[;\n]/)) { if (/invis/.test(b) || !/->/.test(b)) continue; const r = b.replace(/\[.*$/, '').split('->').map((x) => x.trim().replace(/:\w+$/, '')); for (let i = 0; i + 1 < r.length; i++) langsung.push([r[i], r[i + 1]]); } langsung.forEach(([a, b]) => (keluar[a] = keluar[a] || []).push(b));
  const alur = []; for (const [a, b] of langsung) { if (!simpul[a] || !macam(a)) continue; if (/^g_/.test(b)) for (const c of keluar[b] || []) alur.push(`${macam(a)}:${teks(a)} -[${teks(b).replace(/^\[|\]$/g, '')}]-> ${macam(c)}:${teks(c)}`); else if (macam(b)) alur.push(`${macam(a)}:${teks(a)} -[]-> ${macam(b)}:${macam(b) === 'NOTE' ? 'catatan' : teks(b)}`); }
  banding(n, 'alur + guard', alur, garis(n, 'ControlFlow', 'Anchor').map((k) => `${jenisUjung(k[4])}:${ujung(k[4])} -[${ns(k[6])}]-> ${jenisUjung(k[5])}:${jenisUjung(k[5]) === 'NOTE' ? 'catatan' : ujung(k[5])}`));
  banding(n, 'lajur', [...s.matchAll(/label="([^"]+)"; color=black/g)].map((m) => m[1]), bentuk(n, 'ActivityPartitionHeader').map((k) => ns(k[3])));
}
// Use Case
{ const n = '3.4-use-case', s = baca(path.join(UML, n + '.puml')); const nm = { Pengguna: 'Pengguna', Mitra: 'Mitra' }; for (const m of s.matchAll(/usecase "([^"]+)" as (\w+)/g)) nm[m[2]] = m[1]; for (const m of s.matchAll(/usecase (\w+) as "(.+)/g)) nm[m[1]] = m[2];
  banding(n, 'aktor + use case', Object.values(nm), bentuk(n, 'Actor', 'UseCase').map((k) => ns(k[3]))); const h = [];
  for (const m of s.matchAll(/^(\w+) (<\|--|--|\.\.>) (\w+)(?: : <<(\w+)>>)?/gm)) h.push(m[2] === '<|--' ? `Generalization ${nm[m[1]]} -> ${nm[m[3]]}` : m[2] === '--' ? `Association ${nm[m[1]]} -> ${nm[m[3]]}` : m[4] === 'include' ? `Include<include> ${nm[m[1]]} -> ${nm[m[3]]}` : `Extend<extend> ${nm[m[3]]} -> ${nm[m[1]]}`);
  banding(n, 'relasi', h, garis(n, 'Generalization', 'Association', 'Include', 'Extend').map((k) => `${k[2]}${k[7] ? `<${k[7]}>` : ''} ${ujung(k[4])} -> ${ujung(k[5])}`)); }
// Class
for (const n of ['3.7a-class-model', '3.7b-class-mvvm']) {
  const s = baca(path.join(UML, n + '.puml')); const isi = [], nama = []; for (const m of s.matchAll(/^class (\w+)(?: <<\w+>>)?(?: \{\n([\s\S]*?)\n\})?/gm)) { nama.push(m[1]); if (m[2]) for (const l of m[2].split('\n')) if (/^\s*[+-]/.test(l)) isi.push(m[1] + ' ' + l.trim()); }
  banding(n, 'kelas', nama, bentuk(n, 'Class').map((k) => ns(k[3]))); const punya = new Set(isi.map((x) => x.split(' ')[0]));
  banding(n, 'atribut + operasi', isi, bentuk(n, 'Class').filter((k) => punya.has(k[3])).flatMap((k) => k[5].split('~').filter(Boolean).map((x) => k[3] + ' ' + x))); const h = [];
  for (const m of s.matchAll(/^(\w+) (?:"([^"]+)" )?(--|\*--|-->|\.\.>|<\|--)(?: "([^"]+)")? (\w+)(?: : (.+))?$/gm)) { const t = (m[6] || '').replace(/ >$/, '').trim(); h.push(m[3] === '<|--' ? `Generalization ${m[1]} -> ${m[5]}` : m[3] === '..>' ? `Dependency ${t} ${m[1]} -> ${m[5]}` : `Association ${t} ${m[1]} ${m[2]} -> ${m[4]} ${m[5]}${m[3] === '*--' ? ' komposisi' : ''}${m[3] === '-->' ? ' berarah' : ''}`); }
  banding(n, 'relasi', h, garis(n, 'Generalization', 'Dependency', 'Association').map((k) => { if (k[2] === 'Generalization') return `Generalization ${ujung(k[4])} -> ${ujung(k[5])}`; if (k[2] === 'Dependency') return `Dependency <<${k[7]}>> ${ujung(k[4])} -> ${ujung(k[5])}`; const [a, b, g, arah] = k[6].split('|'); const nm = ns(k[3]); return `Association ${nm} ${ujung(k[4])} ${a} -> ${b} ${ujung(k[5])}${/^compos/i.test(g) ? ' komposisi' : ''}${arah === '0' ? ' berarah' : ''}`; }));
}
// Sequence: pesan berurutan (nomor, nama, dari, ke, jenis), fragmen + guard, lifeline
for (const n of ['sd1-mencari-lapangan', 'sd2-bergabung-aktivitas', 'sd3-reservasi']) {
  const s = baca(path.join(UML, n + '.puml')).split('\n').map((l) => l.trim()); const nm = {}; const pesan = [], frag = []; let no = 0, cat = false;
  for (const l of s) { let m; if (l === 'end note') { cat = false; continue; } if (cat || l.startsWith("'")) continue; if (/^note (over|left|right)/.test(l) && !/ : /.test(l)) { cat = true; continue; }
    if ((m = l.match(/^(?:actor|participant) "([^"]+)" as (\w+)/))) nm[m[2]] = m[1]; else if ((m = l.match(/^actor (\w+)$/))) nm[m[1]] = m[1]; else if ((m = l.match(/^(alt|opt|loop|else) (.+)$/))) { if (m[1] !== 'else') frag.push(m[1]); frag.push('[' + m[2] + ']'); }
    else if ((m = l.match(/^(\w+) (->|-->)(\*\*)? ?(\w+)(?: \*\*)?\s*: (.+)$/)) && nm[m[1]]) { no++; const t = m[5].replace(/^<<create>>\s*/, ''); pesan.push({ no, t, a: nm[m[1]], b: nm[m[4]], balik: m[2] === '-->', diri: m[1] === m[4], buat: /<<create>>/.test(m[5]) }); } }
  const ada = garis(n, 'Message', 'SelfMessage', 'CreateMessage', 'RecursiveMessage'); banding(n, 'pesan', pesan.map((p) => `${p.no}. ${p.a} -> ${p.b}: ${ns(p.t)}${p.balik && !p.buat ? ' (balik)' : ''}${p.buat ? ' (create)' : ''}`), ada.map((k) => { const [q, , akt] = k[6].split('|'); return `${q}. ${ujung(k[4])} -> ${ujung(k[5])}: ${ns(k[3])}${/Return/.test(akt) ? ' (balik)' : ''}${/create/.test(k[7]) ? ' (create)' : ''}`; }));
  banding(n, 'lifeline + aktor', Object.values(nm), bentuk(n, 'InteractionActor', 'InteractionLifeLine').map((k) => ns(k[3]))); banding(n, 'fragmen + guard', frag, [...bentuk(n, 'CombinedFragment').map((k) => k[3]), ...bentuk(n, 'InteractionOperand').map((k) => '[' + ns(k[3]) + ']')]);
}
// Isi catatan pada diagram PlantUML
for (const n of ['3.4-use-case', '3.7b-class-mvvm', 'sd1-mencari-lapangan', 'sd2-bergabung-aktivitas', 'sd3-reservasi']) { const s = baca(path.join(UML, n + '.puml')); banding(n, 'catatan', [...s.matchAll(/^\s*note (?!as)[^\n:]*\n([\s\S]*?)\n\s*end note/gm)].map((m) => ns(m[1])), bentuk(n, 'NOTE').map((k) => ns(k[3]))); }
// ERD
{ const n = '3.20-erd', s = baca(path.join(UML, n + '.dot')).replace(/^\s*\/\/.*$/gm, ''); const lb = {}; for (const m of s.matchAll(/(?<!-- )\b(\w+)\s*\[((?:"(?:[^"\\]|\\.)*"|<<.*?>>|[^\]"])*)\]/g)) if (!/^(node|edge|graph)$/.test(m[1])) { const q = m[2].match(/label="((?:[^"\\]|\\.)*)"/); lb[m[1]] = m[1].startsWith('A_') ? m[1].split('_').slice(2).join('_') : q ? ns(q[1]) : m[1]; }
  const h = [], at = []; for (const m of s.matchAll(/(\w+) -- (\w+)(?: \[([^\]]*)\])?;/g)) { if (/invis\]|style=invis/.test(m[3] || '')) continue; const nm = (x) => lb[x] || x; if (m[2].startsWith('A_')) { at.push(`${nm(m[1])} -- ${nm(m[2])}`); continue; } const [e, r] = m[2].startsWith('R_') ? [m[1], m[2]] : [m[2], m[1]]; h.push(`${nm(e)} -- ${nm(r)} ${m[3].match(/label="(\w)"/)[1]} ${/black:invis:black/.test(m[3]) ? 'total' : 'parsial'}`); }
  const kard = { 2: '1', 3: 'N', 4: 'M' }; banding(n, 'relasi + kardinalitas', h, garis(n, 'ChenERDTotalParticipation', 'ChenERDOptionalParticipation', 'GenericConnector').map((k) => `${ujung(k[4])} -- ${ujung(k[5])} ${k[2] === 'GenericConnector' ? ns(k[3]) : kard[k[6]]} ${/Total/.test(k[2]) ? 'total' : 'parsial'}`));
  banding(n, 'atribut', at, garis(n, 'ChenERDAttributeLink').map((k) => `${ujung(k[4])} -- ${ujung(k[5])}`)); }
console.log(beda ? `\n${beda} kelompok BEDA` : '\nSemua kelompok cocok dengan sumber.'); process.exit(beda ? 1 : 0);
