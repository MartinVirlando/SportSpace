// Bagian siapkan-data.js untuk sumber PlantUML: Use Case, Class (a)(b), dan Sequence.
// Butuh SVG hasil "plantuml -tsvg" di folder ACUAN_SVG (dibuat oleh jalankan.sh).
const path = require('path');
const { baca, Berkas, bacaPath, kurvaKeTitik, titikStr, bulat, htmlBalik, buatActivity, buatErd, S_PUML, UML } = require('./siapkan-data.js');
const SVG = process.env.ACUAN_SVG;
const S = S_PUML;
const num = (s, k) => { const m = s.match(new RegExp(` ${k}="([-\\d.]+)"`)); return m ? parseFloat(m[1]) * S : undefined; };
const semuaTeks = (s) => [...s.matchAll(/<text ([^>]*)>([^<]*(?:<(?!\/text)[^<]*)*)<\/text>/g)].map((m) => ({ x: num(' ' + m[1], 'x'), y: num(' ' + m[1], 'y'), w: num(' ' + m[1], 'textLength') || 6, isi: htmlBalik(m[2]) }));
const skala = (seg) => seg.map((s) => s.map((p) => [p[0] * S, p[1] * S]));

// Membaca entity dan link dari SVG; urutan link dicocokkan lewat nomor baris sumber.
function bacaGraf(nama) {
  const svg = baca(path.join(SVG, nama + '.svg')); const ent = {}, link = {}, catatan = [];
  for (const m of svg.matchAll(/<g class="(entity|cluster)" data-qualified-name="([^"]*)" id="([^"]*)"[^>]*>([\s\S]*?)<\/g>/g)) {
    const s = m[4]; const e = { nama: m[2], teks: semuaTeks(s) }; const r = s.match(/<rect ([^>]*)>/), l = s.match(/<ellipse ([^>]*)>/), p = s.match(/<path d="([^"]+)"/);
    if (r) { const a = ' ' + r[1]; Object.assign(e, { x: num(a, 'x'), y: num(a, 'y'), w: num(a, 'width'), h: num(a, 'height') }); }
    else if (l) { const a = ' ' + l[1]; const [cx, cy, rx, ry] = ['cx', 'cy', 'rx', 'ry'].map((k) => num(a, k)); if (p) Object.assign(e, { x: cx - 19.5 * S, y: cy - ry, w: 39 * S, h: 87.75 * S }); else Object.assign(e, { x: cx - rx, y: cy - ry, w: 2 * rx, h: 2 * ry }); }
    else if (p) { const ps = skala(bacaPath(p[1].replace(/A[\d.]+,[\d.]+ \d+ \d+ \d+ /g, 'L '))).flat(); const xs = ps.map((q) => q[0]).filter((v) => v >= ps[0][0]), ys = ps.map((q) => q[1]); const tip = ps.find((q) => q[0] < ps[0][0]); /* tip = ujung penunjuk catatan */ Object.assign(e, { tip, x: Math.min(...xs), y: Math.min(...ys), w: Math.max(...xs) - Math.min(...xs), h: Math.max(...ys) - Math.min(...ys), catatan: true }); }
    ent[m[3]] = e;
  }
  for (const m of svg.matchAll(/<g class="link" data-entity-1="([^"]*)" data-entity-2="([^"]*)" id="[^"]*" data-source-line="(\d+)"[^>]*>([\s\S]*?)<\/g>/g)) {
    const seg = skala(bacaPath(m[4].match(/<path d="([^"]+)"/)[1])); const tip = [...m[4].matchAll(/<polygon points="([^"]+)"/g)].map((q) => q[1].split(',').map((v) => parseFloat(v) * S)); link[m[3]] = { a: m[1], b: m[2], seg, tip, teks: semuaTeks(m[4]), isi: m[4] };
  }
  return { ent, link };
}
// Ujung kurva di SVG berhenti di pangkal kepala panah; disambung ke ujung kepala panah bila ada.
function jalurPenuh(l, langkah, balik) {
  const k = kurvaKeTitik(l.seg, langkah); const ps = k.titik.map((p) => p.slice());
  for (const t of l.tip) { const [x, y] = [t[0], t[1]]; for (const i of [0, ps.length - 1]) if (Math.hypot(ps[i][0] - x, ps[i][1] - y) < 24) ps[i] = [x, y]; }
  return { titik: balik ? ps.reverse() : ps, lengkung: k.lengkung };
}
// Menempelkan ujung ke tepi kotak (kelas) supaya tidak ada celah.
function tepi(p, e) {
  const d = [Math.abs(p[0] - e.x), Math.abs(p[0] - e.x - e.w), Math.abs(p[1] - e.y), Math.abs(p[1] - e.y - e.h)]; const i = d.indexOf(Math.min(...d)); const q = p.slice();
  if (i === 0) q[0] = e.x; else if (i === 1) q[0] = e.x + e.w; else if (i === 2) q[1] = e.y; else q[1] = e.y + e.h; q[0] = Math.max(e.x, Math.min(e.x + e.w, q[0])); q[1] = Math.max(e.y, Math.min(e.y + e.h, q[1])); return q;
}

// ---------- Gambar 3.4 Use Case ----------
function buatUseCase() {
  const nama = '3.4-use-case', src = baca(path.join(UML, nama + '.puml')).split('\n'); const { ent, link } = bacaGraf(nama); const b = new Berkas(); b.tambah('diagram', { jenis: 'UseCaseDiagram', nama: 'Gambar 3.4 Use Case Diagram Sport Space', berkas: nama });
  const label = {}; src.forEach((l) => { let m = l.match(/usecase "([^"]+)" as (\w+)/); if (m) label[m[2]] = m[1]; m = l.match(/usecase (\w+) as "(.+)$/); if (m) label[m[1]] = m[2]; });
  const id = {}; for (const [k, e] of Object.entries(ent)) { const pendek = e.nama.split('.').pop(); id[k] = pendek; const p = { x: bulat(e.x), y: bulat(e.y), w: bulat(e.w), h: bulat(e.h) };
    if (e.nama === 'Sport Space') b.tambah('bentuk', { id: 'SISTEM', jenis: 'sistem', ...p, nama: 'Sport Space' }); else if (/^UC/.test(pendek)) b.tambah('bentuk', { id: pendek, jenis: 'usecase', ...p, nama: label[pendek], ekstensi: pendek === 'UC06' ? 'Beri Rating;Ajukan Reservasi' : undefined }); else b.tambah('bentuk', { id: pendek, jenis: 'aktor', ...p, nama: pendek }); }
  src.forEach((l, i) => { const m = l.match(/^(\w+) (<\|--|--|\.\.>) (\w+)(?: : <<(\w+)>>)?/); if (!m) return; const g = Object.values(link).length && link[String(i)] || link[String(i + 1)]; const k = jalurPenuh(cari(link, i, id, m[1], m[3]), 90, false); let ps = k.titik; void g;
    const pusatA = Object.entries(ent).find(([q]) => id[q] === m[1])[1]; const jauh = (p, e) => Math.hypot(p[0] - e.x - e.w / 2, p[1] - e.y - e.h / 2); if (jauh(ps[0], pusatA) > jauh(ps[ps.length - 1], pusatA)) ps = ps.slice().reverse();
    // Empat garis bertemu di satu titik di atas Pengguna; ujungnya direnggangkan supaya segitiga generalisasi terbaca.
    const renggang = { 'Pengguna>UC06': -13, 'Pengguna>Mitra': -2, 'Pengguna>UC01': 6, 'Pengguna>UC02': 15, 'Pengguna>UC03': 8 }[m[1] + '>' + m[3]]; if (renggang) ps = ps.map((p) => [p[0] + renggang * Math.max(0, Math.min(1, (p[1] - 460) / 300)), p[1]]);
    const lk = cari(link, i, id, m[1], m[3]); const t = lk.teks.find((q) => /«/.test(q.isi)); const lab = t && `${bulat(t.x + t.w / 2)},${bulat(t.y - 4)}`;
    if (m[2] === '<|--') { ps = ps.filter((p) => p[1] > 250).concat([[112, 214], [122, 184], [134, 152]]); /* berhenti di samping Mitra, tidak menindih tulisannya */ b.tambah('garis', { id: 'GEN', jenis: 'generalisasi', dari: m[1], ke: m[3], titik: titikStr(ps), lengkung: k.lengkung }); }
    else if (m[2] === '--') b.tambah('garis', { jenis: 'asosiasi', dari: m[1], ke: m[3], titik: titikStr(ps), lengkung: k.lengkung });
    else if (m[4] === 'include') b.tambah('garis', { jenis: 'include', dari: m[1], ke: m[3], titik: titikStr(ps), lengkung: k.lengkung, label: lab });
    else b.tambah('garis', { id: 'EXT_' + m[1], jenis: 'extend', dari: m[3], ke: m[1], titik: titikStr(ps.slice().reverse()), lengkung: k.lengkung, label: lab, titikEkstensi: m[1] === 'UC07' ? 'Beri Rating' : 'Ajukan Reservasi', syarat: m[1] === 'UC08' ? '[lapangan mitra]' : undefined }); });
  const l8 = Object.values(link).find((l) => /condition:/.test(l.isi)); const cp = [...l8.isi.matchAll(/<path d="([^"]+)"/g)].map((q) => q[1]).find((d) => (d.match(/L/g) || []).length === 5); const ps = skala(bacaPath(cp)).flat(); const xs = ps.map((p) => p[0]), ys = ps.map((p) => p[1]);
  b.tambah('bentuk', { id: 'CATATAN', jenis: 'catatan', x: bulat(Math.min(...xs) - 12), y: bulat(Math.min(...ys)), w: bulat(Math.max(...xs) - Math.min(...xs) + 24), h: bulat(Math.max(...ys) - Math.min(...ys)), nama: l8.teks.filter((t) => !/«/.test(t.isi)).map((t) => t.isi).join('\n') });
  b.simpan(nama);
}
// Mencari link berdasarkan nama kedua ujung; bila lebih dari satu, dipilih nomor baris terdekat.
function cari(link, baris, id, a, c) { const calon = Object.entries(link).filter(([, l]) => (id[l.a] === a && id[l.b] === c) || (id[l.a] === c && id[l.b] === a)); if (!calon.length) throw new Error(`link ${a}-${c} tidak ada`); calon.sort((p, q) => Math.abs(p[0] - baris) - Math.abs(q[0] - baris)); return calon[0][1]; }

// ---------- Gambar 3.7 Class ----------
function buatKelas(nama, judul) {
  const src = baca(path.join(UML, nama + '.puml')).split('\n'); const { ent, link } = bacaGraf(nama); const b = new Berkas(); b.tambah('diagram', { jenis: 'ClassDiagram', nama: judul, berkas: nama });
  const kelas = {}; let kini = null; for (const l of src) { let m = l.match(/^class (\w+)(?: <<(\w+)>>)?( \{)?/); if (m) { kelas[m[1]] = { st: m[2], isi: [] }; kini = m[3] ? m[1] : null; continue; } if (/^\}/.test(l)) { kini = null; continue; } if (kini && l.trim()) kelas[kini].isi.push(l.trim()); }
  const id = {}, kotak = {}; for (const [k, e] of Object.entries(ent)) { id[k] = e.nama; kotak[e.nama] = e; if (e.catatan) { e.x -= 12; e.w += 24; } else if (kelas[e.nama] && !kelas[e.nama].isi.length) { const w = Math.max(e.w, e.nama.length * 7.2 + 16); e.x -= (w - e.w) / 2; e.w = w; } const p = { x: bulat(e.x), y: bulat(e.y), w: bulat(e.w), h: bulat(e.h) }; if (e.catatan || !kelas[e.nama]) { b.tambah('bentuk', { id: 'CATATAN', jenis: 'catatan', ...p, nama: e.teks.map((t) => t.isi).join('\n') }); continue; } b.tambah('bentuk', { id: e.nama, jenis: 'kelas', ...p, nama: e.nama, stereotip: kelas[e.nama].st, ringkas: kelas[e.nama].isi.length ? undefined : 1 }); for (const a of kelas[e.nama].isi) b.tambah('anggota', { kelas: e.nama, isi: a }); }
  // Beberapa relasi menghubungkan pasangan kelas yang sama, jadi dicocokkan lewat nama relasi atau urutan.
  const dipakai = new Set(); const ambil = (a, c, nm) => { const calon = Object.entries(link).filter(([k, l]) => !dipakai.has(k) && ((id[l.a] === a && id[l.b] === c) || (id[l.a] === c && id[l.b] === a)) && (!nm || l.teks.some((t) => t.isi === nm || t.isi === `«${nm}»`))); if (!calon.length) throw new Error(`${nama}: link ${a}-${c} ${nm || ''} tidak ada`); calon.sort((p, q) => p[0] - q[0]); dipakai.add(calon[0][0]); return calon[0][1]; };
  const relasi = []; let n = 0; for (const l of src) { const m = l.match(/^(\w+) (?:"([^"]+)" )?(\*--|-->|--|\.\.>|<\|--) (?:"([^"]+)" )?(\w+)(?: : (?:<<(\w+)>>|(.+?) >))?\s*$/); if (!m) continue; n++; const [, a, ma, jn, mb, c, st, nm] = m; const lk = ambil(a, c, st || nm); const k = jalurPenuh(lk, 120, false); let ps = k.titik; const rapat = jalurPenuh(lk, 12, false).titik; const jauh = (p, e) => Math.hypot(p[0] - tepi(p, e)[0], p[1] - tepi(p, e)[1]); if (jauh(ps[0], kotak[a]) > jauh(ps[ps.length - 1], kotak[a])) ps = ps.slice().reverse(); ps[0] = tepi(ps[0], kotak[a]); ps[ps.length - 1] = tepi(ps[ps.length - 1], kotak[c]);
    const t = lk.teks.find((q) => q.isi === nm || q.isi === `«${st}»`); const mt = lk.teks.filter((q) => q !== t); const dekat = (p) => mt.slice().sort((u, v) => Math.hypot(u.x + u.w / 2 - p[0], u.y - 4 - p[1]) - Math.hypot(v.x + v.w / 2 - p[0], v.y - 4 - p[1]))[0]; const kot = (q) => q && `${bulat(q.x + q.w / 2)},${bulat(q.y - 4)}`;
    relasi.push({ rapat, ps, kotakA: kotak[a], kotakB: kotak[c], awal: ps[0], akhir: ps[ps.length - 1], isi: { jenis: { '*--': 'komposisi', '--': 'asosiasi', '-->': 'asosiasiArah', '..>': 'dependensi', '<|--': 'generalisasi' }[jn], dari: a, ke: c, nama: nm, stereotip: st, mulA: ma, mulB: mb, titik: titikStr(ps), lengkung: k.lengkung, label: kot(t), labelA: ma && kot(dekat(ps[0])), labelB: mb && kot(dekat(ps[ps.length - 1])) } }); }
  renggangkan(relasi); hindari(relasi, Object.values(kotak)); relasi.forEach((r) => b.tambah('garis', r.isi));
  const cat = Object.values(link).length && Object.values(ent).find((e) => e.catatan); if (cat) { const h = kotak.HomeViewModel; b.tambah('garis', { jenis: 'jangkar', dari: 'HomeViewModel', ke: 'CATATAN', titik: titikStr([[h.x + h.w, cat.tip[1]], [cat.x, cat.tip[1]]]) }); }
  b.simpan(nama); return n;
}

// Beberapa garis pada acuan keluar dari titik yang sama. Ujungnya direnggangkan sedikit di tepi kotak supaya setiap
// multiplisitas jelas milik garis mana; geserannya memudar sampai nol 260 satuan dari kotak.
function renggangkan(relasi) {
  const sisi = {}; for (const r of relasi) for (const u of ['A', 'B']) { if (!r.isi['mul' + u]) continue; const k = r['kotak' + u], ps = u === 'A' ? r.ps : r.ps.slice().reverse(), p = ps[0];
    const tegak = Math.min(Math.abs(p[0] - k.x), Math.abs(p[0] - k.x - k.w)) < 1 ? 1 : 0, arah = tegak ? p[0] > k.x + k.w / 2 : p[1] > k.y + k.h / 2; const q = ps[1]; const condong = (q[tegak] - p[tegak]) / Math.max(1, Math.abs(q[1 - tegak] - p[1 - tegak]));
    (sisi[k.nama + tegak + arah] = sisi[k.nama + tegak + arah] || []).push({ r, p: p.slice(), tegak, k, condong, asal: p[tegak], u, kanan: arah }); }
  for (const g of Object.values(sisi)) { if (g.length < 2) continue; const CELAH = g.some((q) => q.r.isi.jenis === 'asosiasiArah' && q.u === 'B') ? 34 : 21; g.sort((a, b) => Math.abs(a.asal - b.asal) > 1 ? a.asal - b.asal : a.condong - b.condong); const v = g.map((q) => q.asal);
    for (let ulang = 0; ulang < 200; ulang++) for (let i = 1; i < v.length; i++) { const kurang = CELAH - (v[i] - v[i - 1]); if (kurang > 0.01) { v[i - 1] -= kurang / 2; v[i] += kurang / 2; } }
    g.forEach((q, i) => { const geser = v[i] - q.asal; if (Math.abs(geser) < 0.5) return; for (const t of new Set([...q.r.ps, ...q.r.rapat])) { const s = Math.hypot(t[0] - q.p[0], t[1] - q.p[1]); if (s < 260) t[q.tegak] += geser * (1 + Math.cos(Math.PI * s / 260)) / 2; } }); // Tiga garis atau lebih di sisi tegak: setiap multiplisitas ditulis tepat di atas garisnya sendiri.
    if (g.length >= 3 && g[0].tegak) g.forEach((q, i) => { const w = q.r.isi['mul' + q.u].length * 5 + 4, x = q.p[0] + (q.kanan ? 1 : -1) * (w / 2 + 4), garis = q.r.rapat.slice().sort((a, b) => Math.abs(a[0] - x) - Math.abs(b[0] - x))[0]; q.r.isi['label' + q.u] = `${bulat(x)},${bulat(Math.min(v[i], garis[1]) - 8)}`; q.r['tetap' + q.u] = { x: x - w / 2, y: Math.min(v[i], garis[1]) - 14, w, h: 12 }; }); }
  for (const r of relasi) r.isi.titik = titikStr(r.ps);
}

// Menggeser label nama dan multiplisitas sedekat mungkin dari letak acuan sampai tidak menindih garis, kotak, atau label lain.
function hindari(relasi, kotak) {
  const ruas = (r) => { const s = (ps) => ps.slice(1).map((p, i) => [ps[i], p]); return r.isi.lengkung && r.isi.lengkung !== '0' ? s(r.rapat) : [...s(r.rapat), [r.awal, r.akhir]]; }; const terpasang = [];
  const jarak = (r, [a, b]) => { let d = Infinity; const jauh = Math.hypot(Math.max(r.x - Math.max(a[0], b[0]), 0, Math.min(a[0], b[0]) - r.x - r.w), Math.max(r.y - Math.max(a[1], b[1]), 0, Math.min(a[1], b[1]) - r.y - r.h)); if (jauh > 60) return jauh; const n = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1]) / 4)); for (let i = 0; i <= n; i++) { const x = a[0] + (b[0] - a[0]) * i / n, y = a[1] + (b[1] - a[1]) * i / n; d = Math.min(d, Math.hypot(Math.max(r.x - x, 0, x - r.x - r.w), Math.max(r.y - y, 0, y - r.y - r.h))); } return d; };
  const simbol = []; for (const r of relasi) { const ujungB = /asosiasiArah|dependensi/.test(r.isi.jenis); const p = r.isi.jenis === 'asosiasi' ? null : ujungB ? r.akhir : r.awal; if (!p) continue; const ps = Math.hypot(r.rapat[0][0] - p[0], r.rapat[0][1] - p[1]) < Math.hypot(r.rapat[r.rapat.length - 1][0] - p[0], r.rapat[r.rapat.length - 1][1] - p[1]) ? r.rapat : r.rapat.slice().reverse(); const q = ps.find((t) => Math.hypot(t[0] - p[0], t[1] - p[1]) > 18) || ps[ps.length - 1]; const s = 26 / Math.hypot(q[0] - p[0], q[1] - p[1]); simbol.push([p, [p[0] + (q[0] - p[0]) * s, p[1] + (q[1] - p[1]) * s]]); }
  const cari = (r, w, h, asal, namaRelasi) => { const [ax, ay] = asal.split(',').map(Number); let baik = null; const lx = namaRelasi ? 90 : 50, ly = namaRelasi ? 90 : 50; for (const celah of [5, 3.5, 2.5, 1.5]) { if (baik) break; const lain = relasi.filter((q) => q !== r).flatMap(ruas), sendiri = ruas(r);
    for (let dx = -lx; dx <= lx; dx += 2) for (let dy = -ly; dy <= ly; dy += 2) { const k = { x: ax + dx - w / 2, y: ay + dy - h / 2, w, h }; let harga = Math.hypot(dx, dy); if (baik && harga >= baik.harga) continue;
      if (kotak.some((q) => k.x < q.x + q.w + 3 && k.x + w > q.x - 3 && k.y < q.y + q.h + 1 && k.y + h > q.y - 1)) continue; if (terpasang.some((q) => k.x < q.x + q.w + 1 && k.x + w > q.x - 1 && k.y < q.y + q.h && k.y + h > q.y)) continue;
      const dSendiri = Math.min(...sendiri.map((s) => jarak(k, s))), dLain = Math.min(...lain.map((s) => jarak(k, s))); if (dSendiri < celah || dLain < celah) continue; if (simbol.some((s) => jarak(k, s) < 8)) continue; if (dLain < dSendiri) harga += namaRelasi ? 25 : 45; harga += Math.max(0, dSendiri - (namaRelasi ? 14 : 7)) * 3;
      if (!baik || harga < baik.harga) baik = { harga, x: ax + dx, y: ay + dy, k }; } }
    if (!baik) { console.log('   label tidak dapat tempat: ' + (r.isi.nama || '') + ' ' + asal); terpasang.push({ x: ax - w / 2, y: ay - h / 2, w, h }); return asal; } terpasang.push(baik.k); return `${bulat(baik.x)},${bulat(baik.y)}`; };
  for (const r of relasi) for (const u of ['tetapA', 'tetapB']) if (r[u]) terpasang.push(r[u]);
  for (const r of relasi) if (r.isi.nama) r.isi.label = cari(r, r.isi.nama.length * 5.4 + 20, 14, r.isi.label, true);
  for (const r of relasi) for (const [m, l] of [['mulA', 'labelA'], ['mulB', 'labelB']]) if (r.isi[m] && !r[l.replace('label', 'tetap')]) r.isi[l] = cari(r, r.isi[m].length * 5 + 4, 12, r.isi[l], false);
}

// ---------- Sequence ----------
function buatSequence(nama, judul) {
  const src = baca(path.join(UML, nama + '.puml')).split('\n'); let svg = baca(path.join(SVG, nama + '.svg')); const b = new Berkas(); b.tambah('diagram', { jenis: 'InteractionDiagram', nama: judul, berkas: nama });
  const part = {}, uid = {}, garisHidup = {}; for (const m of svg.matchAll(/<g class="participant-lifeline" data-qualified-name="([^"]*)" data-entity-uid="([^"]*)"[\s\S]*?<line ([^>]*)>/g)) { const a = ' ' + m[3]; garisHidup[m[1]] = { x: num(a, 'x1'), y1: num(a, 'y1'), y2: num(a, 'y2') }; uid[m[2]] = m[1]; }
  for (const m of svg.matchAll(/<g class="participant participant-head" data-qualified-name="([^"]*)"[^>]*>([\s\S]*?)<\/g>/g)) { const r = m[2].match(/<rect ([^>]*)>/); if (r) { const a = ' ' + r[1]; part[m[1]] = { x: num(a, 'x'), y: num(a, 'y'), w: num(a, 'width'), h: num(a, 'height') }; } else { const e = ' ' + m[2].match(/<ellipse ([^>]*)>/)[1]; part[m[1]] = { aktor: true, y: num(e, 'cy') - num(e, 'ry') }; } }
  const label = {}; for (const l of src) { let m = l.match(/^(actor|participant) "([^"]+)" as (\w+)/); if (m) label[m[3]] = m[2]; else if ((m = l.match(/^actor (\w+)$/))) label[m[1]] = m[1]; }
  const catatan = [...svg.matchAll(/<path d="([^"]+)" ([^>]*)>/g)].filter((q) => (q[1].match(/L/g) || []).length === 5 && /stroke-width:0.75/.test(q[2])).map((q) => { const ps = skala(bacaPath(q[1])).flat(); const xs = ps.map((p) => p[0]), ys = ps.map((p) => p[1]); return { x: Math.min(...xs), y: Math.min(...ys), w: Math.max(...xs) - Math.min(...xs), h: Math.max(...ys) - Math.min(...ys) }; });
  // VP selalu menggambar garis hidup di lapisan teratas. Catatan penutup yang melintang di beberapa garis hidup jadi
  // tertimpa, maka garis hidup diakhiri tepat di atasnya.
  const penutup = catatan.filter((k) => Object.values(garisHidup).filter((g) => g.x > k.x && g.x < k.x + k.w).length > 2); penutup.forEach((k) => { k.w = Math.min(k.w, 700); }); // tidak sampai ke watermark VP
  const bawah = Math.min(Math.max(...Object.values(garisHidup).map((g) => g.y2)), ...penutup.map((k) => k.y - 7)); for (const [k, p] of Object.entries(part)) { const g = garisHidup[k]; if (p.aktor) b.tambah('bentuk', { id: k, jenis: 'aktorSeq', cx: bulat(g.x), y: bulat(p.y), h: bulat(bawah - p.y), nama: label[k] }); else b.tambah('bentuk', { id: k, jenis: 'lifeline', cx: bulat(g.x), x: bulat(p.x), y: bulat(p.y), w: bulat(p.w), hKepala: bulat(p.h), h: bulat(bawah - p.y), nama: label[k], kelas: label[k].replace(/^:/, '') }); }
  // Pesan
  const pesan = [...svg.matchAll(/<g class="message" data-entity-1="([^"]*)" data-entity-2="([^"]*)" id="[^"]*"[^>]*>([\s\S]*?)<\/g>/g)].map((m) => { const g = [...m[3].matchAll(/<line ([^>]*)>/g)].map((q) => ' ' + q[1]); const t = semuaTeks(m[3]); return { a: uid[m[1]], c: uid[m[2]], y: num(g[0], 'y1'), y2: g.length > 1 ? num(g[g.length - 1], 'y1') : undefined, sx: g.length > 1 ? num(g[0], 'x2') : undefined, tx: t[0].x, lebar: t[t.length - 1].x + t[t.length - 1].w - t[0].x, teksY: t[0].y }; });
  svg = svg.replace(/<g class="(message|participant participant-head)"[\s\S]*?<\/g>/g, '').replace(/<g class="participant-lifeline"[\s\S]*?<\/g><\/g>/g, '');
  const rect = [...svg.matchAll(/<rect ([^>]*)>/g)].map((q) => ' ' + q[1]).map((a) => ({ x: num(a, 'x'), y: num(a, 'y'), w: num(a, 'width'), h: num(a, 'height'), tebal: /stroke-width:2.25/.test(a), hitam: a }));
  const unik = (arr) => arr.filter((r, i) => arr.findIndex((q) => Math.abs(q.x - r.x) < 0.2 && Math.abs(q.y - r.y) < 0.2 && Math.abs(q.w - r.w) < 0.2) === i);
  const garisElse = [...svg.matchAll(/<line ([^>]*)>/g)].map((q) => ' ' + q[1]).filter((a) => /dasharray/.test(a) && num(a, 'y1') === num(a, 'y2')).map((a) => num(a, 'y1')).filter((v, i, arr) => arr.indexOf(v) === i).sort((p, q) => p - q);
  const pemisah = []; const tipis = unik(rect.filter((r) => Math.abs(r.h - 4.5 * S) < 0.2)); const kotakJudul = unik(rect.filter((r) => Math.abs(r.h - 32.698 * S) < 0.4)); tipis.forEach((r, i) => pemisah.push({ garis: r, kotak: kotakJudul[i] }));
  const bingkai = unik(rect.filter((r) => r.h > 35 * S && r.w < 4700 * S && !kotakJudul.includes(r))).sort((p, q) => p.y - q.y);
  // Struktur dari sumber: grup bersarang, pesan, catatan, dan pemisah dibaca berurutan.
  const tumpuk = []; let iPesan = 0, iGrup = 0, iCat = 0, iElse = 0, iPis = 0, isiCat = null; const grup = [], keluar = []; const elseGrup = [];
  for (const l of src) {
    const s = l.trim(); if (isiCat) { if (s === 'end note') { const k = catatan[iCat++]; keluar.push(['bentuk', { id: 'CAT' + iCat, jenis: 'catatan', x: bulat(k.x), y: bulat(k.y), w: bulat(k.w), h: bulat(k.h), nama: isiCat.join('\n') }]); isiCat = null; } else isiCat.push(s); continue; }
    let m; if (/^note /.test(s)) { isiCat = []; continue; }
    if ((m = s.match(/^(opt|alt|loop) (.+)$/))) { const r = bingkai[iGrup++]; const g = { id: 'GRUP' + iGrup, op: m[1], r, bagian: [{ guard: m[2], y: r.y, pesan: [] }] }; tumpuk.push(g); grup.push(g); continue; }
    if ((m = s.match(/^else (.+)$/))) { const g = tumpuk[tumpuk.length - 1]; g.bagian.push({ guard: m[1], y: null, pesan: [] }); elseGrup.push(g.bagian[g.bagian.length - 1]); continue; }
    if (s === 'end') { tumpuk.pop(); continue; }
    if ((m = s.match(/^== (.+) ==$/))) { const p = pemisah[iPis++]; const garis = Object.values(garisHidup).map((g) => g.x), kena = (x) => garis.some((g) => g > x - 5 && g < x + p.kotak.w + 5); let geser = 0; while (kena(p.kotak.x + geser)) geser = geser > 0 ? -geser : 1 - geser; p.kotak = { ...p.kotak, x: p.kotak.x + geser }; keluar.push(['bentuk', { id: 'PIS' + iPis, jenis: 'pemisah', x: bulat(p.garis.x), y: bulat(p.garis.y), w: bulat(p.garis.w), h: 4, kotak: [p.kotak.x, p.kotak.y, p.kotak.w, p.kotak.h].map(bulat).join(','), nama: m[1] }]); continue; }
    if ((m = s.match(/^(\w+) (-->|->) (\w+): (.+)$/))) { const p = pesan[iPesan++]; if (p.a !== m[1] || p.c !== m[3]) throw new Error(`${nama} pesan ${iPesan}: ${p.a}-${p.c} vs ${m[1]}-${m[3]}`); let isi = m[4], jenis = m[2] === '-->' ? 'balik' : 'sinkron'; if (m[1] === m[3]) jenis = 'diri'; if (/^<<create>> /.test(isi)) { jenis = 'buat'; isi = isi.replace('<<create>> ', ''); } const id = 'P' + iPesan; for (const g of tumpuk) g.bagian[g.bagian.length - 1].pesan.push(id);
      keluar.push(['garis', { id, no: iPesan, jenis: 'pesan', tipe: jenis, dari: m[1], ke: m[3], nama: isi, y: bulat(p.y), y2: p.y2 && bulat(p.y2), sx: p.sx && bulat(p.sx), grup: tumpuk.length ? tumpuk[tumpuk.length - 1].id + ':' + (tumpuk[tumpuk.length - 1].bagian.length - 1) : undefined }]); }
  }
  // Garis "else" di SVG terurut dari atas; bagian else di sumber juga dipasangkan menurut kerangka grupnya.
  const sisa = garisElse.slice(); for (const g of grup.slice().sort((p, q) => p.r.h - q.r.h)) for (const bg of g.bagian.slice(1)) { const i = sisa.findIndex((y) => y > g.r.y && y < g.r.y + g.r.h); bg.y = sisa.splice(i, 1)[0]; }
  // VP menggambar guard 38 satuan dari sisi kiri bingkai dan batang aktor selebar 8. Sisi kiri bingkai digeser
  // sedikit supaya tab ("opt", "alt", "loop") dan guard tidak tertutup garis hidup paling kiri.
  const hidup = Object.entries(garisHidup).map(([k, g]) => ({ cx: g.x, aktor: part[k].aktor })); const kiriGrup = (g) => Math.min(...hidup.filter((l) => l.cx > g.r.x && l.cx < g.r.x + g.r.w).map((l) => l.cx)); const didalam = (g, h) => h !== g && h.r.y > g.r.y && h.r.y + h.r.h < g.r.y + g.r.h && kiriGrup(h) === kiriGrup(g);
  for (const g of grup) { const L = kiriGrup(g), aktorKiri = hidup.find((l) => l.cx === L).aktor; g.xBaru = L - (aktorKiri ? 28 : g.op === 'loop' ? 34 : 28) - (grup.some((h) => didalam(g, h)) ? (aktorKiri ? 5 : 7) : 0); }
  for (const g of grup) { const kanan = g.r.x + g.r.w; g.r.x = g.xBaru; g.r.w = kanan - g.xBaru; }
  for (const g of grup) b.tambah('bentuk', { id: g.id, jenis: 'fragmen', op: g.op, x: bulat(g.r.x), y: bulat(g.r.y), w: bulat(g.r.w), h: bulat(g.r.h), bagian: g.bagian.map((q) => `${q.guard}|${bulat(q.y)}`).join(';') });
  for (const [j, i] of keluar) b.tambah(j, i); b.simpan(nama); console.log(`   ${iPesan} pesan, ${grup.length} fragmen, ${iCat} catatan, ${iPis} pemisah, kerangka ${bingkai.length}, else ${garisElse.length}`);
}

buatActivity('ad1-mencari-lapangan', 'Gambar 3.5 Activity Diagram Use Case Mencari Lapangan Terdekat', require('./koreksi.js').ad1);
buatActivity('ad2-bergabung-aktivitas', 'Gambar 3.6 Activity Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung', require('./koreksi.js').ad2);
buatActivity('ad3-reservasi', 'Activity Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi', require('./koreksi.js').ad3);
buatUseCase();
console.log('   relasi:', buatKelas('3.7a-class-model', 'Gambar 3.7 (a) Class Diagram Sport Space - Model'));
console.log('   relasi:', buatKelas('3.7b-class-mvvm', 'Gambar 3.7 (b) Class Diagram Sport Space - MVVM'));
buatSequence('sd1-mencari-lapangan', 'Gambar 3.8 Sequence Diagram Use Case Mencari Lapangan Terdekat');
buatSequence('sd2-bergabung-aktivitas', 'Gambar 3.9 Sequence Diagram Use Case Bergabung ke Aktivitas Bermain dan Menanggapi Permintaan Gabung');
buatSequence('sd3-reservasi', 'Sequence Diagram Use Case Mengajukan Reservasi dan Menanggapi Reservasi');
buatErd();
