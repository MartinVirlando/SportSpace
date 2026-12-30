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
  const objek = ada.flatMap((k) => { const buat = k[7] === 'create';   // pesan create menuju kepala objek, pesan lain menuju batang
     return [[k[4], 0], [k[5], buat]].filter(([u]) => jenisUjung(u) !== 'InteractionActor').map(([u, kepala]) => [k[6].split('|')[0] + ' ' + ujung(u), kepala ? 'InteractionLifeLine' : 'Activation', jenisUjung(u)]); });
  banding(n, 'ujung di batang aktivasi', objek.map((x) => x[0] + ' ' + x[1]), objek.map((x) => x[0] + ' ' + x[2]));
  banding(n, 'lifeline + aktor', Object.values(nm), bentuk(n, 'InteractionActor', 'InteractionLifeLine').map((k) => ns(k[3]))); banding(n, 'fragmen + guard', frag, [...bentuk(n, 'CombinedFragment').map((k) => k[3]), ...bentuk(n, 'InteractionOperand').map((k) => '[' + ns(k[3]) + ']')]);
}
// Isi catatan pada diagram PlantUML
for (const n of ['3.4-use-case', '3.7b-class-mvvm', 'sd1-mencari-lapangan', 'sd2-bergabung-aktivitas', 'sd3-reservasi']) { const s = baca(path.join(UML, n + '.puml')); banding(n, 'catatan', [...s.matchAll(/^\s*note (?!as)[^\n:]*\n([\s\S]*?)\n\s*end note/gm)].map((m) => ns(m[1])), bentuk(n, 'NOTE').map((k) => ns(k[3]))); }
// ERD bentuk tabel (sejak 28 Des sore): atribut dari 3.20b, relasi dari 3.20a, tipe data dari Class Diagram 3.7a (SlotBooking tidak punya kelas)
if (lap['3.20-erd']) { const n = '3.20-erd', A = [], tipe = {}; for (const m of baca(path.join(UML, '3.20b-erd-atribut.dot')).matchAll(/^  (\w+?)__(\w+) \[label=(.*?)\];/gm)) A.push(m[1] + '.' + m[2] + (/<u>|dashed">/.test(m[3]) ? ' PK' : ''));
  const keTipe = (t) => /^List/.test(t) ? 'array' : /^Map/.test(t) ? 'map' : ({ String: 'string', int: 'number', double: 'number', bool: 'boolean', DateTime: 'timestamp' })[t]; const PUML = baca(path.join(UML, '3.7a-class-model.puml'));
  for (const k of PUML.matchAll(/^class (\w+)Model <<Model>> \{\n([\s\S]*?)\n\}/gm)) for (const m of k[2].matchAll(/^  \+ (\w+): (.+)$/gm)) tipe[(k[1] === 'User' ? 'Users' : k[1]) + '.' + m[1]] = keTipe(m[2]);
  const kolom = bentuk(n, 'DBTable').flatMap((k) => k[5].split('~').filter(Boolean).map((x) => { const m = x.match(/^(\w+):(\w+)(.*)$/); return { id: k[3] + '.' + m[1], tipe: m[2], pk: / PK/.test(m[3]) }; }));
  banding(n, 'atribut + PK', A, kolom.map((k) => k.id + (k.pk ? ' PK' : ''))); const ada = kolom.filter((k) => tipe[k.id]); banding(n, 'tipe data', ada.map((k) => k.id + ' ' + tipe[k.id]), ada.map((k) => k.id + ' ' + k.tipe));
  const dot = baca(path.join(UML, '3.20a-erd-relasi.dot')).replace(/^\s*\/\/.*$/gm, ''), nama = {}, induk = {}, R = []; for (const m of dot.matchAll(/^\s*(R_\w+)\s*\[[^\n]*?label="([^"]+)"/gm)) nama[m[1]] = ns(m[2]);
  // Partisipasi total di sisi anak = induknya wajib (1); parsial = 0..1; sisi M = 1..*
  for (const m of dot.matchAll(/^\s*(\w+) -- (\w+) \[label="(\w)"([^\n]*)\]/gm)) { if (m[2].startsWith('R_')) induk[m[2]] = [m[1], m[3]]; else { const [i, k] = induk[m[1]]; R.push(`${i} -- ${m[2]} ${nama[m[1]]} ${k === 'M' ? '1..*' : /invis/.test(m[4]) ? '1' : '0..1'}|0..*`); } }
  banding(n, 'relasi + kardinalitas', R, garis(n, 'DBForeignKey').map((k) => `${ujung(k[4])} -- ${ujung(k[5])} ${ns(k[3])} ${k[6].split('|').slice(0, 2).join('|')}`)); }
console.log(beda ? `\n${beda} kelompok BEDA` : '\nSemua kelompok cocok dengan sumber.'); process.exit(beda ? 1 : 0);
