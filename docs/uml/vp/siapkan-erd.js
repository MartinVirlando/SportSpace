// Menyiapkan data/3.20-erd.tsv: ERD bentuk tabel (notasi crow's foot) untuk plugin Visual Paradigm.
//
// Atribut dan relasi mengikuti Tabel 3.15 dan lib/models. Tipe data adalah tipe Firestore.
// Tanda di belakang nama: * = primary key, / = atribut turunan (derived).
// Warna dan gaya mengikuti diagram lama di naskah _7: isi biru RGB(122,207,245), garis hitam, judul tebal.
// Dipanggil dari jalankan.sh, atau: node docs/uml/vp/siapkan-erd.js [berkas keluaran]
const fs = require('fs');
const path = require('path');

const ENTITAS = {
  Users: 'userId*:string nama:string surel:string nomorTelepon:string fotoProfilBase64:string role:string tanggalDaftar:timestamp olahragaFavorit:array lokasiDefault:map',
  Lapangan: 'lapanganId*:string nama:string alamat:string latitude:number longitude:number jenisOlahraga:array harga:number hargaSlot:map jamBuka:string jamTutup:string fasilitas:array fotoURL:array nomorTelepon:string tautanMaps:string isMitra:boolean sumberData:string diskonPersen:number produkTambahan:array pemilikId:string ratingTotal:number jumlahRating:number ratingRata2/:number slotTersedia/:array',
  AktivitasBermain: 'aktivitasId*:string jenisOlahraga:string jumlahPemainDibutuhkan:number jumlahPemainSaatIni:number waktu:timestamp lapanganId:string namaLapangan:string pembuatId:string namaPembuat:string status:string peserta:array catatan:string dibuatPada:timestamp jenisAktivitas:string tingkatKemampuan:string biayaPerOrang:number visibilitas:string kodeAkses:string',
  PermintaanGabung: 'userId*:string status:string dibuatPada:timestamp namaUser:string',
  Rating: 'ratingId*:string userId:string namaUser:string lapanganId:string nilaiRating:number ulasanTeks:string tanggal:timestamp balasanMitra:string balasanPada:timestamp',
  Booking: 'bookingId*:string userId:string namaUser:string lapanganId:string namaLapangan:string pemilikId:string tanggal:string jamMulai:string jamSelesai:string status:string totalHarga:number produkTambahan:array dibuatPada:timestamp',
  SlotBooking: 'slotId*:string lapanganId:string bookingId:string tanggal:string jam:number diblokirOleh:string',
  Notifikasi: 'notifikasiId*:string untukUserId:string tipe:string judul:string pesan:string refId:string sudahDibaca:boolean dibuatPada:timestamp',
  ForumPost: 'postId*:string userId:string namaUser:string teks:string gambarBase64:string jumlahKomentar:number createdAt:timestamp dieditPada:timestamp',
  ForumKomentar: 'komentarId*:string userId:string namaUser:string teks:string createdAt:timestamp',
  Favorit: 'lapanganId*:string namaLapangan:string dibuatPada:timestamp',
};

// ---------- Tata letak ----------
// Tiga kolom dengan Users di tengah, supaya garisnya pendek. Lebar kotak sama dalam satu kolom; tinggi = 18 px per baris.
const LEBAR = [212, 190, 222];
const KOLOM = { ForumPost: 0, ForumKomentar: 0, Favorit: 0, Lapangan: 0, Users: 1, Rating: 1, SlotBooking: 1, PermintaanGabung: 2, AktivitasBermain: 2, Notifikasi: 2, Booking: 2 };
const UKURAN = Object.fromEntries(Object.entries(ENTITAS).map(([e, isi]) => [e, [LEBAR[KOLOM[e]], 18 * isi.split(' ').length + 18]]));
const X1 = 20, X2 = 420, X3 = 830;
// SlotBooking sengaja paling bawah, supaya watermark Community Edition (pojok kanan bawah) tidak menutupi Booking.
const POSISI = {
  ForumPost: [X1, 20], ForumKomentar: [X1, 237], Favorit: [X1, 400], Lapangan: [X1, 600],
  Users: [X2, 200], Rating: [X2, 640], SlotBooking: [X2, 937],
  PermintaanGabung: [X3, 20], AktivitasBermain: [X3, 165], Notifikasi: [X3, 562], Booking: [X3, 779],
};
const kanan = (e) => POSISI[e][0] + UKURAN[e][0], bawah = (e) => POSISI[e][1] + UKURAN[e][1], atas = (e) => POSISI[e][1];
const R1 = X1 + LEBAR[0], R2 = X2 + LEBAR[1], uB = bawah('Users');
const TEGAK = X3 + 80, M1 = 325;                                                            // garis tegak kolom 1 dan 3; belokan di celah kiri
const JALUR = { blokir: R2 + 28, kelola: X3 - 84, lakukan: X3 - 60, terima: X3 - 36 };      // garis tegak di celah kanan
// [induk, anak, nama, kardinalitas induk, kolom FK, identifying (subkoleksi), titik garis, titik tengah label]
const RELASI = [
  ['Users', 'ForumPost', 'membuat', '1', 'userId', 0, [[X2, 222], [M1, 222], [M1, 100], [R1, 100]], [M1 + 48, 212]],
  ['Users', 'ForumKomentar', 'menulis', '1', 'userId', 0, [[X2, 291], [R1, 291]], [M1, 281]],
  ['Users', 'Favorit', 'menyimpan', '1', '', 1, [[X2, 350], [M1, 350], [M1, 436], [R1, 436]], [M1 + 48, 340]],
  ['Users', 'Lapangan', 'memiliki', '0..1', 'pemilikId', 0, [[X2 + 15, uB], [X2 + 15, 622], [R1, 622]], [M1, 612]],
  ['Users', 'Rating', 'memberikan', '1', 'userId', 0, [[X2 + 45, uB], [X2 + 45, atas('Rating')]], [X2 + 94, 560]],
  ['Users', 'Rating', 'membalas', '0..1', '', 0, [[X2 + 138, uB], [X2 + 138, atas('Rating')]], [X2 + 182, 560]],
  ['Users', 'PermintaanGabung', 'mengajukan', '1', 'userId', 0, [[R2, 212], [JALUR.kelola, 212], [JALUR.kelola, 65], [X3, 65]], [R2 + 68, 202]],
  ['Users', 'AktivitasBermain', 'membuat', '1', 'pembuatId', 0, [[R2, 237], [X3, 237]], [R2 + 68, 227]],
  ['Users', 'AktivitasBermain', 'mengikuti', '1..*', '', 0, [[R2, 262], [X3, 262]], [R2 + 68, 252]],
  ['Users', 'Notifikasi', 'menerima', '1', 'untukUserId', 0, [[R2, 287], [JALUR.terima, 287], [JALUR.terima, 643], [X3, 643]], [R2 + 68, 277]],
  ['Users', 'Booking', 'melakukan', '1', 'userId', 0, [[R2, 312], [JALUR.lakukan, 312], [JALUR.lakukan, 812], [X3, 812]], [R2 + 68, 302]],
  ['Users', 'Booking', 'mengelola', '1', 'pemilikId', 0, [[R2, 337], [JALUR.kelola, 337], [JALUR.kelola, 845], [X3, 845]], [R2 + 68, 327]],
  ['Users', 'SlotBooking', 'memblokir', '0..1', 'diblokirOleh', 0, [[R2, 362], [JALUR.blokir, 362], [JALUR.blokir, 965], [R2, 965]], [JALUR.blokir + 49, 430]],
  ['Lapangan', 'Favorit', 'merujuk', '1', 'lapanganId', 0, [[X1 + 80, atas('Lapangan')], [X1 + 80, bawah('Favorit')]], [X1 + 122, 545]],
  ['Lapangan', 'AktivitasBermain', 'menjadi lokasi', '1', 'lapanganId', 0, [[R1 - 20, atas('Lapangan')], [R1 - 20, 490], [X3, 490]], [M1, 480]],
  ['Lapangan', 'Rating', 'menerima', '1', 'lapanganId', 0, [[R1, 730], [X2, 730]], [M1, 720]],
  ['Lapangan', 'Booking', 'dipesan', '1', 'lapanganId', 0, [[R1, 880], [X3, 880]], [M1, 870]],
  ['Lapangan', 'SlotBooking', 'memiliki slot', '1', 'lapanganId', 0, [[R1, 990], [X2, 990]], [M1, 980]],
  ['AktivitasBermain', 'PermintaanGabung', 'memiliki', '1', '', 1, [[TEGAK, atas('AktivitasBermain')], [TEGAK, bawah('PermintaanGabung')]], [TEGAK + 43, 138]],
  ['AktivitasBermain', 'Notifikasi', 'merujuk', '0..1', 'refId', 0, [[TEGAK, bawah('AktivitasBermain')], [TEGAK, atas('Notifikasi')]], [TEGAK + 42, 535]],
  ['Booking', 'Notifikasi', 'merujuk', '0..1', 'refId', 0, [[TEGAK, atas('Booking')], [TEGAK, bawah('Notifikasi')]], [TEGAK + 42, 752]],
  ['Booking', 'SlotBooking', 'mengunci', '0..1', 'bookingId', 0, [[X3, 1005], [R2, 1005]], [(R2 + X3) / 2, 995]],
  ['ForumPost', 'ForumKomentar', 'memiliki', '1', '', 1, [[X1 + 80, bawah('ForumPost')], [X1 + 80, atas('ForumKomentar')]], [X1 + 123, 210]],
];

const baris = ['diagram\tjenis=ERDiagram\tnama=Gambar 3.20 ERD Aplikasi\tberkas=3.20-erd'];
for (const [nama, isi] of Object.entries(ENTITAS)) {
  const p = POSISI[nama];
  baris.push(`bentuk\tid=${nama}\tjenis=tabel\tx=${p[0]}\ty=${p[1]}\tw=${UKURAN[nama][0]}\th=${UKURAN[nama][1]}\tnama=${nama}`);
  for (const k of isi.split(' ')) {
    const [, kolom, tanda, tipe] = k.match(/^(\w+)([*/]?):(\w+)$/);
    baris.push(`kolom\ttabel=${nama}\tnama=${kolom}\ttipe=${tipe}` + (tanda === '*' ? '\tpk=1' : tanda === '/' ? '\tturunan=1' : ''));
  }
}
for (const [dari, ke, nama, mulA, fk, milik, titik, label] of RELASI) {
  // mulA = kardinalitas di ujung induk; ujung anak selalu 0..* karena induk boleh belum punya anak
  baris.push(`garis\tdari=${dari}\tke=${ke}\tnama=${nama}\tmulA=${mulA}\tmulB=0..*` + (fk ? `\tfk=${fk}` : '') + (milik ? '\tmilik=1' : '')
    + `\ttitik=${titik.map((t) => t.map(Math.round).join(',')).join(';')}\tlabel=${label.map(Math.round).join(',')}`);
}
const keluar = process.argv[2] || path.join(__dirname, 'data', '3.20-erd.tsv');
fs.writeFileSync(keluar, baris.join('\n') + '\n');
console.log(`${keluar}  ${Object.keys(ENTITAS).length} entitas, ${baris.filter((b) => b.startsWith('kolom')).length} atribut, ${RELASI.length} relasi`);
