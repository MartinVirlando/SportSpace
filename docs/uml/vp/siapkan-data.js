// Menyiapkan data/*.tsv untuk plugin Visual Paradigm (src/BuatDiagram.java).
//
// Isi diagram (nama, relasi, guard, multiplisitas, pesan) dibaca dari berkas sumber gambar acuan
// di docs/uml (*.puml dan *.dot). Posisi dan jalur garis dibaca dari SVG gambar acuan yang sama,
// supaya hasil di Visual Paradigm 1:1 dengan gambar acuan.
//
// Jalankan lewat jalankan.sh, atau: node docs/uml/vp/siapkan-data.js
const fs = require('fs');
const path = require('path');
const UML = path.join(__dirname, '..');
const baca = (f) => fs.readFileSync(f, 'utf8').replace(/\r\n/g, '\n');
const S_DOT = 1.1;        // skala koordinat Graphviz (satuan pt, huruf 11) ke Visual Paradigm (huruf 11)
const S_PUML = 1.1 / 1.5; // PlantUML dirender 144 dpi, jadi dibagi 1,5 lebih dulu

// ---------- Alat bantu ----------
const htmlBalik = (s) => s.replace(/&#45;/g, '-').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#160;|&nbsp;/g, ' ').replace(/&amp;/g, '&');
const bulat = (n) => Math.round(n);
class Berkas {
  constructor() { this.baris = []; }
  tambah(jenis, isi) {
    const kol = [jenis];
    for (const [k, v] of Object.entries(isi)) {
      if (v === undefined || v === null || v === '') continue;
      kol.push(`${k}=${String(v).replace(/\\/g, '\\\\').replace(/\n/g, '\\n').replace(/\t/g, ' ')}`);
    }
    this.baris.push(kol.join('\t'));
  }
  simpan(nama) { fs.writeFileSync(path.join(__dirname, 'data', nama + '.tsv'), this.baris.join('\n') + '\n'); console.log(`data/${nama}.tsv  ${this.baris.length} baris`); }
}
const titikStr = (ps) => ps.map((p) => `${bulat(p[0])},${bulat(p[1])}`).join(';');
// Memecah atribut path SVG menjadi titik awal + daftar kurva Bezier kubik.
function bacaPath(d) {
  const token = d.match(/[MCL]|-?\d+(?:\.\d+)?/g); const segmen = []; let i = 0, mode = 'M', kini = null, awal = null;
  const ambil = () => [parseFloat(token[i++]), parseFloat(token[i++])];
  while (i < token.length) {
    if (/[MCL]/.test(token[i])) { mode = token[i++]; continue; }
    if (mode === 'M') { kini = ambil(); if (!awal) awal = kini; mode = 'L'; }
    else if (mode === 'L') { const p = ambil(); segmen.push([kini, kini, p, p]); kini = p; }
    else { const a = ambil(), b = ambil(), c = ambil(); segmen.push([kini, a, b, c]); kini = c; }
  }
  return segmen;
}
const bezier = ([a, b, c, d], t) => [0, 1].map((k) => (1 - t) ** 3 * a[k] + 3 * (1 - t) ** 2 * t * b[k] + 3 * (1 - t) * t * t * c[k] + t ** 3 * d[k]);
// Titik-titik di sepanjang kurva dengan jarak kira-kira sama. "n" = jumlah titik tengah.
function contohKurva(segmen, n) {
  const halus = [segmen[0][0]]; for (const s of segmen) for (let k = 1; k <= 24; k++) halus.push(bezier(s, k / 24));
  const pj = [0]; for (let k = 1; k < halus.length; k++) pj.push(pj[k - 1] + Math.hypot(halus[k][0] - halus[k - 1][0], halus[k][1] - halus[k - 1][1]));
  const total = pj[pj.length - 1]; const hasil = [];
  for (let k = 0; k <= n + 1; k++) { const target = total * k / (n + 1); let j = pj.findIndex((v) => v >= target - 1e-6); if (j < 1) j = 1; const r = (target - pj[j - 1]) / ((pj[j] - pj[j - 1]) || 1); hasil.push([0, 1].map((q) => halus[j - 1][q] + (halus[j][q] - halus[j - 1][q]) * r)); }
  return { titik: hasil, panjang: total };
}
// Menyederhanakan: bila kurva praktis lurus, cukup dua titik.
function kurvaKeTitik(segmen, langkah) {
  const kasar = contohKurva(segmen, 9).titik; const a = kasar[0], b = kasar[kasar.length - 1]; const L = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1;
  const simpang = Math.max(...kasar.map((p) => Math.abs((b[0] - a[0]) * (a[1] - p[1]) - (a[0] - p[0]) * (b[1] - a[1])) / L));
  if (simpang < 2) return { titik: [a, b], lengkung: 0 };
  const { panjang } = contohKurva(segmen, 1); const n = Math.max(2, Math.min(9, Math.round(panjang / langkah)));
  return { titik: contohKurva(segmen, n).titik, lengkung: 1 };
}

// ---------- Graphviz ----------
function bacaDotSvg(nama) {
  const svg = baca(path.join(UML, 'png', nama + '.svg')); const t = svg.match(/translate\(([\d.]+) ([\d.]+)\)/); const [tx, ty] = [parseFloat(t[1]), parseFloat(t[2])];
  const pt = (x, y) => [(parseFloat(x) + tx) * S_DOT, (parseFloat(y) + ty) * S_DOT];
  const node = {}, edge = [], cluster = {};
  for (const m of svg.matchAll(/<g id="[^"]*" class="(node|edge|cluster)">\s*<title>([^<]*)<\/title>([\s\S]*?)<\/g>/g)) {
    const isi = m[3], id = htmlBalik(m[2]); const teks = [...isi.matchAll(/<text[^>]*x="([-\d.]+)" y="([-\d.]+)"[^>]*>([^<]*)<\/text>/g)].map((q) => ({ p: pt(q[1], q[2]), isi: htmlBalik(q[3]) }));
    if (m[1] === 'edge') {
      const jalur = [...isi.matchAll(/<path[^>]* d="([^"]+)"/g)].map((q) => bacaPath(q[1]).map((s) => s.map((p) => pt(p[0], p[1]))));
      const pol = isi.match(/<polygon[^>]*points="([^"]+)"/); const ujung = pol ? pt(...pol[1].split(' ')[1].split(',')) : null;
      const [a, b] = id.split(/->|--/); edge.push({ a, b, jalur, ujung, teks, putus: /dasharray/.test(isi) }); continue;
    }
    const xs = [], ys = []; for (const q of isi.matchAll(/points="([^"]+)"/g)) for (const r of q[1].trim().split(/\s+/)) { const p = pt(...r.split(',')); xs.push(p[0]); ys.push(p[1]); }
    for (const q of isi.matchAll(/ d="([^"]+)"/g)) for (const s of bacaPath(q[1])) for (const p of s) { const r = pt(p[0], p[1]); xs.push(r[0]); ys.push(r[1]); }
    for (const q of isi.matchAll(/<ellipse[^>]*cx="([-\d.]+)" cy="([-\d.]+)" rx="([\d.]+)" ry="([\d.]+)"/g)) { const p = pt(q[1], q[2]); xs.push(p[0] - q[3] * S_DOT, p[0] + q[3] * S_DOT); ys.push(p[1] - q[4] * S_DOT, p[1] + q[4] * S_DOT); }
    if (!xs.length && teks.length) { xs.push(...teks.map((q) => q.p[0])); ys.push(...teks.map((q) => q.p[1] - 4)); }
    const [x0, x1, y0, y1] = [Math.min(...xs), Math.max(...xs), Math.min(...ys), Math.max(...ys)];
    (m[1] === 'cluster' ? cluster : node)[id] = { x: x0, y: y0, w: x1 - x0, h: y1 - y0, cx: (x0 + x1) / 2, cy: (y0 + y1) / 2, teks: teks.map((q) => q.isi).join('\n'), lingkaran: /<ellipse/.test(isi) };
  }
  return { node, edge, cluster };
}

// ---------- Activity Diagram ----------
// Koreksi jalur yang di gambar acuan menempel atau berhimpit; isi dan arah alur tidak berubah.
function buatActivity(nama, judul, koreksi = {}) {
  const { node, edge, cluster } = bacaDotSvg(nama); const dot = baca(path.join(UML, nama + '.dot')); const b = new Berkas();
  b.tambah('diagram', { jenis: 'ActivityDiagram', nama: judul, berkas: nama });
  const isDiamond = (id) => /^[MD]\d+$/.test(id), isAwal = (id) => /^N\d+$/.test(id), isAkhir = (id) => /^F\d+[a-z]?$/.test(id), isCatatan = (id) => /^n[A-Z]/.test(id), isGuard = (id) => /^g_/.test(id);
  // Lajur: dibuat bersebelahan, batasnya di tengah celah antar-cluster gambar acuan.
  const urut = Object.entries(cluster).map(([id, c]) => ({ id, ...c })).sort((p, q) => p.x - q.x); const batas = [urut[0].x]; for (let i = 1; i < urut.length; i++) batas.push((urut[i - 1].x + urut[i - 1].w + urut[i].x) / 2); batas.push(urut[urut.length - 1].x + urut[urut.length - 1].w);
  const atas = urut[0].y, tinggi = urut[0].h;
  b.tambah('lajur', { id: 'LAJUR', x: bulat(batas[0]), y: bulat(atas), w: bulat(batas[batas.length - 1] - batas[0]), h: bulat(tinggi), kolom: urut.map((c, i) => `${c.teks}|${bulat(batas[i])}|${bulat(batas[i + 1])}`).join(';') });
  const lajurDari = (n) => { for (let i = 0; i < urut.length; i++) if (n.cx < batas[i + 1]) return i; return urut.length - 1; };
  for (const [id, n] of Object.entries(node)) {
    if (isGuard(id) || /^(atas|bawah)/.test(id)) continue;
    if (koreksi.geser && koreksi.geser[id]) { const [dx, dy] = koreksi.geser[id]; n.x += dx; n.cx += dx; n.y += dy; n.cy += dy; }
    let jenis = 'aksi'; if (isDiamond(id)) jenis = id[0] === 'M' ? 'merge' : 'decision'; else if (isAwal(id)) jenis = 'awal'; else if (isAkhir(id)) jenis = 'akhir'; else if (isCatatan(id)) jenis = 'catatan';
    b.tambah('bentuk', { id, jenis, x: bulat(n.x), y: bulat(n.y), w: bulat(n.w), h: bulat(n.h), nama: n.teks, lajur: lajurDari(n) });
  }
  const sudut = (e) => { const ps = [e.jalur[0][0][0], ...e.jalur[0].map((s) => s[3])]; if (e.ujung) ps.push(e.ujung); return ps; };
  // Membuang titik ganda/segaris dan menambah sudut bila dua titik tidak sejajar.
  const rapikan = (ps) => {
    let o = [ps[0].slice()];
    for (const p of ps.slice(1)) { const q = o[o.length - 1]; const dx = Math.abs(p[0] - q[0]), dy = Math.abs(p[1] - q[1]); if (dx < 0.6 && dy < 0.6) continue; if (dx > 0.6 && dy > 0.6) { const r = o[o.length - 2]; const datang = r ? (Math.abs(r[0] - q[0]) < 0.6 ? 'v' : 'h') : (dy > dx ? 'v' : 'h'); o.push(datang === 'v' ? [q[0], p[1]] : [p[0], q[1]]); } o.push(p.slice()); }
    for (let k = 1; k < o.length - 1;) { const [a, c, d] = [o[k - 1], o[k], o[k + 1]]; if ((Math.abs(a[0] - c[0]) < 0.6 && Math.abs(c[0] - d[0]) < 0.6) || (Math.abs(a[1] - c[1]) < 0.6 && Math.abs(c[1] - d[1]) < 0.6)) o.splice(k, 1); else k++; }
    return o;
  };
  // Menempelkan ujung garis ke tepi bentuk; untuk belah ketupat dan lingkaran ke titik sudutnya.
  const tempel = (ps, id, ujung) => {
    const n = node[id]; if (ujung) ps.reverse(); const p = ps[0], q = ps[1]; const tegak = Math.abs(p[0] - q[0]) < 0.6; const pusat = isDiamond(id) || isAwal(id) || isAkhir(id);
    if (tegak) { if (pusat) { p[0] = n.cx; if (ps.length > 2) q[0] = n.cx; } p[1] = q[1] > n.cy ? n.y + n.h : n.y; } else { if (pusat) { p[1] = n.cy; if (ps.length > 2) q[1] = n.cy; } p[0] = q[0] > n.cx ? n.x + n.w : n.x; }
    if (ujung) ps.reverse(); return ps;
  };
  const kirim = (dari, ke, ps, guard, label) => {
    const kunci = `${dari}>${ke}`; let titik = rapikan(ps); if (koreksi.jalur && koreksi.jalur[kunci]) titik = koreksi.jalur[kunci](node, titik); else { titik = tempel(titik, dari, false); titik = tempel(titik, ke, true); if (titik.length === 2 && Math.abs(titik[0][0] - titik[1][0]) > 0.6 && Math.abs(titik[0][1] - titik[1][1]) > 0.6) { const x = isDiamond(dari) || isAwal(dari) ? titik[0][0] : titik[1][0]; if (Math.abs(titik[0][1] - titik[1][1]) > Math.abs(titik[0][0] - titik[1][0])) { titik[0][0] = x; titik[1][0] = x; } } }
    if (koreksi.label && koreksi.label[kunci]) label = koreksi.label[kunci](node, titik);
    b.tambah('garis', { jenis: 'alur', dari, ke, guard: guard && guard.replace(/^\[|\]$/g, ''), titik: titikStr(titik), label: label && label.map(bulat).join(',') });
  };
  for (const e of edge) {
    if (/^(atas|bawah)/.test(e.a) || /^(atas|bawah)/.test(e.b) || isGuard(e.a)) continue;
    if (isCatatan(e.b)) { const ps = [e.jalur[0][0][0], ...e.jalur[0].map((s) => s[3])]; b.tambah('garis', { jenis: 'jangkar', dari: e.a, ke: e.b, titik: titikStr(koreksi.jalur && koreksi.jalur[`${e.a}>${e.b}`] ? koreksi.jalur[`${e.a}>${e.b}`](node, ps) : tempel(tempel(rapikan(ps), e.a, false), e.b, true)) }); continue; }
    if (isGuard(e.b)) { const g = node[e.b]; const l = edge.find((q) => q.a === e.b); const p1 = sudut(e), p2 = sudut(l); const u = p1[p1.length - 1], v = p2[0]; const tengah = []; if (Math.abs(u[0] - v[0]) > 0.6 && Math.abs(u[1] - v[1]) > 0.6) tengah.push([u[0], g.cy], [v[0], g.cy]); kirim(e.a, l.b, [...p1, ...tengah, ...p2], g.teks, [g.cx, g.cy]); continue; }
    kirim(e.a, e.b, sudut(e));
  }
  b.simpan(nama); return { node };
}

// ---------- ERD ----------
function buatErd() {
  const nama = '3.20-erd'; const { node, edge } = bacaDotSvg(nama); const dot = baca(path.join(UML, nama + '.dot')); const b = new Berkas(); b.tambah('diagram', { jenis: 'ChenNotationERD', nama: 'Gambar 3.20 ERD Aplikasi', berkas: nama });
  const lemahEnt = new Set(['PermintaanGabung', 'ForumKomentar', 'Favorit']), lemahRel = new Set(['R_memilikiPermintaan', 'R_memilikiKomentar', 'R_menyimpan']);
  const jenisAtribut = {}; for (const m of dot.matchAll(/^\s*(A_\w+) \[([^\n]*)\];/gm)) jenisAtribut[m[1]] = /STYLE="dashed"/.test(m[2]) ? 'kunciParsial' : /<u>/.test(m[2]) ? 'kunci' : /peripheries=2/.test(m[2]) ? 'multivalued' : /style=dashed/.test(m[2]) ? 'derived' : 'atribut';
  const namaNode = (id) => id.startsWith('A_') ? id.split('_').slice(2).join('_') : id.startsWith('R_') ? node[id].teks : id; const entDari = {}; for (const e of edge) if (e.b.startsWith('A_')) entDari[e.b] = e.a;
  for (const [id, n] of Object.entries(node)) { if (id.startsWith('R_') && n.teks.includes('\n')) { n.x -= 9; n.w += 18; n.y -= 8; n.h += 16; n.besar = true; } /* nama dua baris butuh ketupat lebih besar di VP */ const jenis = id.startsWith('R_') ? (lemahRel.has(id) ? 'relasiLemah' : 'relasi') : id.startsWith('A_') ? jenisAtribut[id] : lemahEnt.has(id) ? 'entitasLemah' : 'entitas'; b.tambah('bentuk', { id, jenis, x: bulat(n.x), y: bulat(n.y), w: bulat(n.w), h: bulat(n.h), nama: namaNode(id), induk: id.startsWith('A_') ? 'Atribut ' + entDari[id] : id.startsWith('R_') ? 'Relasi ' + id.slice(2) : undefined }); }
  for (const e of edge) {
    let seg = e.jalur[0]; const ganda = e.jalur.length > 1; let k = kurvaKeTitik(seg, 110);
    if (ganda) { const n = k.titik.length - 2; const lain = contohKurva(e.jalur[e.jalur.length - 1], n).titik; const satu = contohKurva(seg, n).titik; k = { titik: satu.map((p, i) => [(p[0] + lain[i][0]) / 2, (p[1] + lain[i][1]) / 2]), lengkung: k.lengkung }; }
    const teks = e.teks[0]; const relDiB = e.b.startsWith('R_'); const [ent, rel] = relDiB ? [e.a, e.b] : [e.b, e.a]; const titik = relDiB ? k.titik : k.titik.slice().reverse();
    if (rel.startsWith('R_') && node[rel].besar) { const n = node[rel], cx = n.x + n.w / 2, cy = n.y + n.h / 2, p = titik[titik.length - 1], t = 1 / (Math.abs(p[0] - cx) / (n.w / 2) + Math.abs(p[1] - cy) / (n.h / 2)); titik[titik.length - 1] = [cx + (p[0] - cx) * t, cy + (p[1] - cy) * t]; } // ujung garis ditempelkan ke tepi ketupat yang diperbesar
    if (e.b.startsWith('A_')) b.tambah('garis', { jenis: 'garisAtribut', dari: e.a, ke: e.b, titik: titikStr(k.titik), lengkung: k.lengkung });
    else b.tambah('garis', { jenis: ganda ? 'total' : lemahRel.has(rel) ? 'parsialLemah' : 'parsial', dari: ent, ke: rel, kardinal: teks.isi, titik: titikStr(titik), lengkung: k.lengkung, label: `${bulat(teks.p[0])},${bulat(teks.p[1] - 4.5)}` });
  }
  b.simpan(nama);
}

module.exports = { baca, Berkas, bacaPath, contohKurva, kurvaKeTitik, titikStr, bulat, htmlBalik, buatActivity, buatErd, S_PUML, UML };
if (require.main === module) { require('./siapkan-puml.js'); }
