// Membuat docs/uml/3.20b-erd-atribut.dot dari daftar atribut Tabel 3.15 (+ K5).
// Jalankan: node docs/uml/alat/buat-erd-atribut.js
// Penanda: * = key attribute (garis bawah; pada weak entity menjadi partial key bergaris bawah putus-putus),
// [] = multivalued (elips ganda), ~ = derived (elips putus-putus).
const fs = require('fs');
const path = require('path');

const entitas = {
  Users: ['*userId', 'nama', 'surel', 'nomorTelepon', 'fotoProfilBase64', 'role', 'tanggalDaftar',
    '[]olahragaFavorit', 'lokasiDefault'],
  Lapangan: ['*lapanganId', 'nama', 'alamat', 'latitude', 'longitude', '[]jenisOlahraga', 'harga', 'hargaSlot',
    'jamBuka', 'jamTutup', '[]fasilitas', '[]fotoURL', 'nomorTelepon', 'tautanMaps', 'isMitra', 'sumberData',
    'diskonPersen', '[]produkTambahan', 'pemilikId', 'ratingTotal', 'jumlahRating', '~ratingRata2', '~slotTersedia'],
  AktivitasBermain: ['*aktivitasId', 'jenisOlahraga', 'jumlahPemainDibutuhkan', 'jumlahPemainSaatIni', 'waktu',
    'lapanganId', 'namaLapangan', 'pembuatId', 'namaPembuat', 'status', '[]peserta', 'catatan', 'dibuatPada',
    'jenisAktivitas', 'tingkatKemampuan', 'biayaPerOrang', 'visibilitas', 'kodeAkses'],
  PermintaanGabung: ['*userId', 'status', 'dibuatPada', 'namaUser'],
  Rating: ['*ratingId', 'userId', 'namaUser', 'lapanganId', 'nilaiRating', 'ulasanTeks', 'tanggal',
    'balasanMitra', 'balasanPada'],
  Booking: ['*bookingId', 'userId', 'namaUser', 'lapanganId', 'namaLapangan', 'pemilikId', 'tanggal', 'jamMulai',
    'jamSelesai', 'status', 'totalHarga', '[]produkTambahan', 'dibuatPada'],
  SlotBooking: ['*slotId', 'lapanganId', 'bookingId', 'tanggal', 'jam', 'diblokirOleh'],
  Notifikasi: ['*notifikasiId', 'untukUserId', 'tipe', 'judul', 'pesan', 'refId', 'sudahDibaca', 'dibuatPada'],
  ForumPost: ['*postId', 'userId', 'namaUser', 'teks', 'gambarBase64', 'jumlahKomentar', 'createdAt', 'dieditPada'],
  ForumKomentar: ['*komentarId', 'userId', 'namaUser', 'teks', 'createdAt'],
  Favorit: ['*lapanganId', 'namaLapangan', 'dibuatPada'],
};
const lemah = new Set(['PermintaanGabung', 'ForumKomentar', 'Favorit']);
const baris = [
  ['Lapangan'],
  ['Users', 'AktivitasBermain'],
  ['Booking', 'Rating', 'ForumPost'],
  ['Notifikasi', 'SlotBooking', 'PermintaanGabung', 'ForumKomentar', 'Favorit'],
];

const o = [];
o.push('// Gambar 3.20 ERD Aplikasi, bagian (b): atribut setiap entitas.');
o.push('// DIBUAT OTOMATIS oleh docs/uml/alat/buat-erd-atribut.js; ubah daftar di skrip itu, bukan berkas ini.');
o.push('// Acuan menggambar ulang di Visual Paradigm. Gambar 3.20 (b) Atribut Entitas; pasangannya 3.20a-erd-relasi.dot (gambar terpisah).');
o.push('// Notasi Tabel 2.5: elips = attribute; nama bergaris bawah = key attribute; elips ganda = multivalued;');
o.push('// elips putus-putus = derived; persegi ganda = weak entity. Nama ditulis tanpa "[]" karena elips ganda');
o.push('// sudah menandakan multivalued. lokasiDefault ({nama, latitude, longitude}) digambar sebagai atribut biasa');
o.push('// karena Tabel 2.5 tidak memuat notasi atribut komposit. Key weak entity (userId, komentarId, lapanganId)');
o.push('// adalah partial key: nama bergaris bawah putus-putus (diputuskan 21 Des; Tabel 2.5 perlu baris Partial Key).');
o.push('digraph ERD_B {');
o.push('  graph [rankdir=TB, newrank=true, nodesep=0.12, ranksep=0.45, bgcolor=white, fontname="Arial"];');
o.push('  node  [fontname="Arial", fontsize=10, shape=ellipse, margin="0.04,0.02", height=0.3];');
o.push('  edge  [dir=none];');
for (const [nama, attr] of Object.entries(entitas)) {
  const atas = attr.slice(0, Math.ceil(attr.length / 2));
  const bawah = attr.slice(Math.ceil(attr.length / 2));
  o.push('');
  o.push(`  ${nama} [shape=box, fontsize=13, height=0.45, margin="0.2,0.08"${lemah.has(nama) ? ', peripheries=2' : ''}];`);
  const simpul = (a) => {
    let n = a, gaya = '';
    if (a.startsWith('*') && lemah.has(nama)) {
      n = a.slice(1);
      return [n, `label=<<TABLE BORDER="0" CELLBORDER="0" CELLPADDING="0" CELLSPACING="0"><TR><TD BORDER="1" SIDES="B" STYLE="dashed">${n}</TD></TR></TABLE>>`];
    }
    if (a.startsWith('*')) { n = a.slice(1); return [n, `label=<<u>${n}</u>>`]; }
    if (a.startsWith('[]')) { n = a.slice(2); gaya = ', peripheries=2'; }
    if (a.startsWith('~')) { n = a.slice(1); gaya = ', style=dashed'; }
    return [n, `label="${n}"${gaya}`];
  };
  for (const a of atas) {
    const [n, lbl] = simpul(a);
    o.push(`  ${nama}__${n} [${lbl}]; ${nama}__${n} -> ${nama};`);
  }
  for (const a of bawah) {
    const [n, lbl] = simpul(a);
    o.push(`  ${nama}__${n} [${lbl}]; ${nama} -> ${nama}__${n};`);
  }
}
o.push('');
o.push('  // Susunan baris (tidak tergambar)');
baris.forEach((b, i) => {
  o.push(`  {rank=same; ${b.join('; ')}}`);
  if (i > 0) o.push(`  ${baris[i - 1][0]} -> ${b[0]} [style=invis, minlen=4];`);
  for (let j = 1; j < b.length; j++) o.push(`  ${b[j - 1]} -> ${b[j]} [style=invis];`);
});
o.push('}');
fs.writeFileSync(path.join(__dirname, '..', '3.20b-erd-atribut.dot'), o.join('\n') + '\n');
console.log('3.20b-erd-atribut.dot ditulis');
