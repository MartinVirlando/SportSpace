// Membuat docs/uml/3.20-erd.dot: ERD satu gambar = 3.20a-erd-relasi.dot + atribut penting.
// Atribut yang digambar: key (garis bawah; partial key = garis bawah putus-putus), multivalued (elips ganda),
// derived (elips putus-putus). Atribut biasa tidak digambar; daftar lengkapnya ada di Tabel 3.15.
// Jalankan: node docs/uml/alat/buat-erd-gabungan.js
const fs = require('fs');
const path = require('path');

const atribut = {
  Users: ['*userId', '[]olahragaFavorit'],
  Lapangan: ['*lapanganId', '[]jenisOlahraga', '[]fasilitas', '[]fotoURL', '[]produkTambahan', '~ratingRata2', '~slotTersedia'],
  AktivitasBermain: ['*aktivitasId', '[]peserta'],
  PermintaanGabung: ['^userId'],
  Rating: ['*ratingId'],
  Booking: ['*bookingId', '[]produkTambahan'],
  SlotBooking: ['*slotId'],
  Notifikasi: ['*notifikasiId'],
  ForumPost: ['*postId'],
  ForumKomentar: ['^komentarId'],
  Favorit: ['^lapanganId'],
};

const sumber = fs.readFileSync(path.join(__dirname, '..', '3.20a-erd-relasi.dot'), 'utf8').replace(/\r\n/g, '\n');
const akhir = sumber.lastIndexOf('}');
const dasar = 'margin="0.04,0.02", width=0.3, height=0.3, fontsize=10, shape=ellipse';
const o = [];
o.push('', '  // ---- Atribut penting (dibuat otomatis oleh alat/buat-erd-gabungan.js) ----');
o.push('  edge [color="black", label=""];');
for (const [ent, daftar] of Object.entries(atribut)) {
  for (const a of daftar) {
    const jenis = a[0] === '*' || a[0] === '^' ? a[0] : a.startsWith('[]') ? '[]' : a[0] === '~' ? '~' : '';
    const nama = a.replace(/^(\*|\^|\[\]|~)/, '');
    const id = `A_${ent}_${nama}`;
    let at;
    if (jenis === '*') at = `peripheries=1, label=<<u>${nama}</u>>`;
    else if (jenis === '^') at = `peripheries=1, label=<<TABLE BORDER="0" CELLBORDER="0" CELLPADDING="0" CELLSPACING="0"><TR><TD BORDER="1" SIDES="B" STYLE="dashed">${nama}</TD></TR></TABLE>>`;
    else if (jenis === '[]') at = `peripheries=2, label="${nama}"`;
    else at = `peripheries=1, style=dashed, label="${nama}"`;
    o.push(`  ${id} [${dasar}, ${at}];`);
    o.push(`  ${ent} -- ${id};`);
  }
}
const hasil = sumber.slice(0, akhir).replace(/^\/\/ Bahan untuk 3\.20-erd\.dot.*\n/m, '').replace(/^\/\/ Gambar 3\.20 ERD Aplikasi, bagian \(a\).*\n/m, '// Gambar 3.20 ERD Aplikasi (satu gambar): entitas, relasi, dan atribut penting.\n// DIBUAT OTOMATIS dari 3.20a-erd-relasi.dot oleh alat/buat-erd-gabungan.js; ubah sumbernya, bukan berkas ini.\n')
  .replace(/graph ERD_A/, 'graph ERD') + o.join('\n') + '\n}\n';
fs.writeFileSync(path.join(__dirname, '..', '3.20-erd.dot'), hasil);
console.log('3.20-erd.dot ditulis');
