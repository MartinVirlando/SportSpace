// Menata ulang letak dan garis diagram supaya mengikuti desain diagram lama di naskah _7:
// garis siku-siku, bentuk seukuran. Di Use Case kedua aktor di kiri, Mitra di bawah Pengguna (pilihan Galih, 30 Des 2026). (Warna birunya diatur di src/BuatDiagram.java.)
//
// Hanya letak yang diubah. Nama, relasi, guard, multiplisitas, dan anggota kelas tetap berasal dari siapkan-data.js,
// lalu dicocokkan lagi dengan sumbernya oleh periksa.js.
// Dipanggil dari jalankan.sh, atau: node gaya-lama.js [folder data keluaran]
const fs = require('fs'), path = require('path');
const MASUK = path.join(__dirname, 'data'), KELUAR = process.argv[2] || MASUK;

const baca = (nama) => fs.readFileSync(path.join(MASUK, nama + '.tsv'), 'utf8').trimEnd().split('\n').map((l) => {
  const [macam, ...k] = l.split('\t'); const b = { macam, isi: {} };
  for (const s of k) { const i = s.indexOf('='); b.isi[s.slice(0, i)] = s.slice(i + 1); }
  return b;
});
const simpan = (nama, baris) => fs.writeFileSync(path.join(KELUAR, nama + '.tsv'),
  baris.map((b) => [b.macam, ...Object.entries(b.isi).map(([k, v]) => `${k}=${v}`)].join('\t')).join('\n') + '\n');
const titik = (ps) => ps.map((p) => p.map(Math.round).join(',')).join(';');
const taruh = (b, x, y, w, h) => Object.assign(b.isi, { x: Math.round(x), y: Math.round(y), w: Math.round(w), h: Math.round(h) });
const garis = (b, ps, label) => { b.isi.titik = titik(ps); b.isi.lengkung = 0; if (label) b.isi.label = label.map(Math.round).join(','); };

// ---------- Gambar 3.4 Use Case ----------
function useCase() {
  const baris = baca('3.4-use-case'); const bentuk = {}; for (const b of baris) if (b.macam === 'bentuk') bentuk[b.isi.id] = b;
  const W = 214, H = 46, KIRI = 400, KANAN = 825;                       // ukuran elips dan sumbu dua kolom use case
  const tengah = {                                                      // titik tengah tiap use case [x, y]
    UC01: [KIRI, 80], UC02: [KIRI, 142], UC03: [KIRI, 204], UC04: [KIRI, 318], UC06: [KIRI, 424], UC09: [KIRI, 540], UC10: [KIRI, 602], UC11: [KIRI, 664],
    UC12: [KIRI, 726], UC13: [KIRI, 788], UC14: [KIRI, 850], UC18: [KIRI, 912], UC15: [KIRI, 974], UC16: [KIRI, 1036], UC17: [KIRI, 1098],
    UC05: [KANAN, 261], UC07: [KANAN, 389], UC08: [KANAN, 459],
    UC19: [KIRI, 1190], UC20: [KIRI, 1252],                             // milik Mitra: kelompok sendiri di bawah semua use case Pengguna
  };
  const T_DETAIL = 104;                                                 // UC06 lebih tinggi karena memuat extension points
  for (const [id, [x, y]] of Object.entries(tengah)) { const h = id === 'UC06' ? T_DETAIL : H; taruh(bentuk[id], x - W / 2, y - h / 2, W, h); }
  taruh(bentuk.SISTEM, 250, 34, 730, 1296);
  const LENGAN = 80, AKTOR = { Pengguna: [30, 602 - LENGAN, 100, 200], Mitra: [30, 1190 - LENGAN, 100, 200] };   // tinggi lengan dari puncak kepala
  for (const [id, k] of Object.entries(AKTOR)) taruh(bentuk[id], ...k);
  taruh(bentuk.CATATAN, 520, 490, 245, 41);
  const tepiDetail = (dy) => KIRI + (W / 2) * Math.sqrt(1 - (dy / (T_DETAIL / 2)) ** 2);   // x tepi kanan elips UC06 pada ketinggian dy
  for (const b of baris) {
    if (b.macam !== 'garis') continue; const { jenis, dari, ke } = b.isi;
    if (jenis === 'generalisasi') { const p = AKTOR.Pengguna, m = AKTOR.Mitra; garis(b, [[p[0] + p[2] / 2, p[1] + p[3] + 20], [m[0] + m[2] / 2, m[1]]]); }   // lurus ke atas, berhenti di bawah tulisan "Pengguna"
    if (jenis === 'asosiasi') {                                         // garis tiap use case bertemu di satu garis tegak menuju aktornya
      const [x, y] = tengah[ke], a = AKTOR[dari], tepi = a[0] + a[2], ya = a[1] + LENGAN, tegak = 190;
      garis(b, y === ya ? [[tepi, ya], [x - W / 2, y]] : [[tepi, ya], [tegak, ya], [tegak, y], [x - W / 2, y]]);
    }
    if (jenis === 'include') { const [x, y] = tengah[dari], [x2, y2] = tengah[ke], bawah = y > y2; garis(b, [[x + W / 2, y], [x2, y], [x2, y2 + (bawah ? H / 2 : -H / 2)]], [(x + W / 2 + x2) / 2 - 20, y - 10]); }
    if (jenis === 'extend') { const [x, y] = tengah[ke]; garis(b, [[tepiDetail(y - tengah.UC06[1]), y], [x - W / 2, y]], [(KIRI + KANAN) / 2, y - 10]); }
  }
  simpan('3.4-use-case', baris);
}

// ---------- Activity Diagram ----------
// Label syarat diletakkan di samping atau di atas garisnya (seperti "Ya"/"Tidak" di Gambar 3.5 dan 3.6 lama), tidak menutupi garis.
// "asal>tujuan": [jalur garis, letak label, sisi]. Sisi kanan/kiri = label dimulai di sebelah titik itu; atas = label berpusat di atas titik itu.
const JALUR = {
  'ad1-mencari-lapangan': {
    'D4>A14': [[[272, 1141], [272, 1196]], [272, 1168], 'kiri'],
    'D4>A16': [[[259, 1128], [92, 1128], [92, 1196]], [180, 1128], 'atas'],
    'D5>A2': [[[453, 240], [453, 295]], [453, 266], 'kanan'],
    'D5>M4': [[[466, 228], [804, 228], [804, 507], [675, 507]], [530, 228], 'atas'],
    'D1>A4': [[[650, 427], [750, 427], [750, 539]], [702, 427], 'atas'],
    'D1>M4': [[[637, 439], [637, 466], [662, 466], [662, 494]], [637, 458], 'kiri'],
    'D2>A5': [[[662, 572], [662, 634]], [662, 602], 'kanan'],
    'D2>A6': [[[650, 559], [476, 559], [476, 634]], [566, 559], 'atas'],
    'D3>A9': [[[873, 838], [873, 866], [966, 866], [966, 893]], [924, 866], 'atas'],
    'D3>A10': [[[886, 825], [1171, 825], [1171, 893]], [945, 825], 'atas'],
    'D3>A11': [[[861, 825], [476, 825], [476, 893]], [800, 825], 'atas'],
  },
  'ad2-bergabung-aktivitas': {
    'D1>B3': [[[257, 300], [257, 355]], [257, 327], 'kiri'],
    'D1>B5': [[[245, 287], [89, 287], [89, 355]], [172, 287], 'atas'],
    'D2>B6': [[[378, 434], [394, 434], [394, 468], [693, 468], [693, 522]], [693, 494], 'kiri'],
    'D2>B18': [[[365, 446], [365, 535], [326, 535]], [365, 494], 'kanan'],
    'D4>B12': [[[516, 1019], [516, 1080]], [516, 1048], 'kiri'],
    'D4>B13': [[[529, 1006], [699, 1006], [699, 1074]], [600, 1006], 'atas'],
    'D5>B14': [[[651, 1158], [512, 1158], [512, 1226]], [580, 1158], 'atas'],
    'D5>M2': [[[663, 1171], [663, 1298], [524, 1298]], [663, 1235], 'kanan'],
    'D3>B11': [[[873, 857], [873, 886], [516, 886], [516, 923]], [873, 872], 'kanan'],
    'D3>B15': [[[886, 844], [960, 844], [960, 1357], [817, 1357]], [925, 844], 'atas'],
  },
  'ad3-reservasi': {
    'D1>R5': [[[403, 464], [403, 519]], [403, 491], 'kanan'],
    'D1>R6': [[[390, 451], [150, 451], [150, 519]], [325, 451], 'atas'],
    'D2>R10': [[[446, 791], [640, 791], [640, 865]], [551, 791], 'atas'],
    'D2>R11': [[[433, 803], [433, 859]], [433, 831], 'kiri'],
    'R11>nSlot': [[[463, 859], [463, 758]]],
    'D3>R15': [[[957, 1134], [957, 1150], [334, 1150], [334, 1189]], [862, 1150], 'atas'],
    'D3>R16': [[[970, 1121], [1035, 1121], [1035, 1166], [585, 1166], [585, 1189]], [1005, 1121], 'atas'],
  },
};
function activity(nama) {
  const baris = baca(nama), sisa = new Set(Object.keys(JALUR[nama]));
  for (const b of baris) {
    if (b.macam !== 'garis') continue; const kunci = b.isi.dari + '>' + b.isi.ke, j = JALUR[nama][kunci];
    if (!j) { if (b.isi.guard) throw new Error(`${nama}: garis ${kunci} belum diatur`); continue; }
    b.isi.titik = titik(j[0]); if (j[1]) { b.isi.label = j[1].join(','); b.isi.sisi = j[2]; } sisa.delete(kunci);
  }
  if (sisa.size) throw new Error(`${nama}: tidak ada garis ${[...sisa]}`);
  simpan(nama, baris);
}

// ---------- Gambar 3.7 Class Diagram ----------
// Kotak kelas disusun dalam kolom dan garisnya siku-siku, seperti Gambar 3.7 lama.
// posisi: kelas -> [x, y, lebar, tinggi]; garis: "asal>tujuan>nama" -> [jalur, letak nama, letak multiplisitas asal, letak multiplisitas tujuan].
function kelas(nama, posisi, jalur, tambahan) {
  const baris = baca(nama), sisa = new Set(Object.keys(jalur));
  for (const b of baris) {
    if (b.macam === 'bentuk') { if (!posisi[b.isi.id]) throw new Error(`${nama}: ${b.isi.id} belum punya posisi`); taruh(b, ...posisi[b.isi.id]); if (b.isi.jenis === 'kelas') Object.assign(b.isi, tambahan); }
    if (b.macam !== 'garis') continue; const kunci = [b.isi.dari, b.isi.ke, b.isi.nama || b.isi.stereotip || ''].join('>').replace(/>$/, ''), j = jalur[kunci];
    if (!j) throw new Error(`${nama}: garis ${kunci} belum diatur`);
    garis(b, j[0], j[1]); if (j[2]) { b.isi.labelA = j[2].join(','); b.isi.labelB = j[3].join(','); } sisa.delete(kunci);
  }
  if (sisa.size) throw new Error(`${nama}: tidak ada garis ${[...sisa]}`);
  simpan(nama, baris);
}
const tinggi = (n) => 32 + 15 * n + 12;                                    // n = jumlah baris anggota kelas

function kelasModel() {                                                    // susunannya sama dengan ERD Gambar 3.20
  const X1 = 20, W1 = 400, X2 = 620, W2 = 388, X3 = 1238, W3 = 412, R1 = X1 + W1, R2 = X2 + W2, uB = 240 + tinggi(12), T1 = X1 + 90, T3 = X3 + 90;
  const p = {
    ForumPostModel: [X1, 20, W1, tinggi(10)], ForumKomentarModel: [X1, 276, W1, tinggi(7)], FavoritModel: [X1, 487, W1, tinggi(5)], LapanganModel: [X1, 690, W1, tinggi(26)], ProdukTambahanModel: [X1, 1186, W1, tinggi(4)],
    UserModel: [X2, 240, W2, tinggi(12)], RatingModel: [X2, 768, W2, tinggi(11)], ProdukPesananModel: [X2, 1062, W2, tinggi(5)],
    PermintaanGabungModel: [X3, 40, W3, tinggi(6)], AktivitasBermainModel: [X3, 236, W3, tinggi(20)], NotifikasiModel: [X3, 642, W3, tinggi(10)], BookingModel: [X3, 898, W3, tinggi(15)],
  };
  const atas = (k) => p[k][1], bawah = (k) => p[k][1] + p[k][3];
  const V = { kelola: X3 - 86, lakukan: X3 - 60, terima: X3 - 34 }, NAMA = R2 + 78;
  const m = (x, y) => [x, y - 9];                                          // teks tepat di atas garis mendatar
  const keKanan = (y, x, y2) => [[R2, y], [x, y], [x, y2], [X3, y2]];
  const tegak = (x, a, b) => [[x, a], [x, b]];
  kelas('3.7a-class-model', p, {
    'UserModel>ForumPostModel>membuat': [[[X2, 262], [520, 262], [520, 110], [R1, 110]], m(566, 262), m(X2 - 12, 262), m(R1 + 18, 110)],
    'UserModel>ForumKomentarModel>menulis': [[[X2, 345], [R1, 345]], m(520, 345), m(X2 - 12, 345), m(R1 + 18, 345)],
    'UserModel>FavoritModel>menyimpan': [[[X2, 420], [520, 420], [520, 540], [R1, 540]], m(560, 420), [X2 - 12, 407], m(R1 + 18, 540)],
    'UserModel>LapanganModel>memiliki (mitra)': [[[X2 + 30, uB], [X2 + 30, 742], [R1, 742]], m(520, 742), [X2 + 14, uB + 12], m(R1 + 18, 742)],
    'UserModel>RatingModel>memberikan': [tegak(X2 + 130, uB, atas('RatingModel')), [X2 + 178, 650], [X2 + 122, uB + 12], [X2 + 114, 756]],
    'UserModel>RatingModel>membalas (mitra)': [tegak(X2 + 275, uB, atas('RatingModel')), [X2 + 337, 650], [X2 + 259, uB + 12], [X2 + 259, 756]],
    'UserModel>PermintaanGabungModel>mengajukan': [keKanan(262, V.kelola, 105), m(NAMA, 262), m(R2 + 10, 262), m(X3 - 16, 105)],
    'UserModel>AktivitasBermainModel>membuat': [[[R2, 298], [X3, 298]], m(NAMA, 298), m(R2 + 10, 298), m(X3 - 16, 298)],
    'UserModel>AktivitasBermainModel>mengikuti (peserta)': [[[R2, 334], [X3, 334]], m(NAMA + 15, 334), m(R2 + 16, 334), m(X3 - 16, 334)],
    'UserModel>NotifikasiModel>menerima': [keKanan(370, V.terima, 742), m(NAMA, 370), m(R2 + 10, 370), m(X3 - 16, 742)],
    'UserModel>BookingModel>melakukan': [keKanan(406, V.lakukan, 930), m(NAMA, 406), m(R2 + 10, 406), m(X3 - 16, 930)],
    'UserModel>BookingModel>mengelola (mitra)': [keKanan(442, V.kelola, 966), m(NAMA + 6, 442), m(R2 + 10, 442), m(X3 - 16, 966)],
    'FavoritModel>LapanganModel>merujuk': [tegak(T1, bawah('FavoritModel'), atas('LapanganModel')), [T1 + 44, 648], [T1 - 16, bawah('FavoritModel') + 11], [T1 - 9, 679]],
    'LapanganModel>AktivitasBermainModel>menjadi lokasi': [[[R1, 712], [468, 712], [468, 562], [X3, 562]], m(822, 562), m(R1 + 10, 712), m(X3 - 16, 562)],
    'LapanganModel>RatingModel>menerima': [[[R1, 870], [X2, 870]], m(520, 870), m(R1 + 10, 870), m(X2 - 16, 870)],
    'LapanganModel>BookingModel>dipesan': [[[R1, 1020], [X3, 1020]], m(520, 1020), m(R1 + 10, 1020), m(X3 - 16, 1020)],
    'LapanganModel>ProdukTambahanModel>menyediakan': [tegak(T1, bawah('LapanganModel'), 1186), [T1 + 58, 1155], [T1 - 14, bawah('LapanganModel') + 11], [T1 - 16, 1175]],
    'AktivitasBermainModel>PermintaanGabungModel>memiliki': [tegak(T3, 236, bawah('PermintaanGabungModel')), [T3 + 46, 205], [T3 - 14, 225], [T3 - 16, bawah('PermintaanGabungModel') + 11]],
    'NotifikasiModel>AktivitasBermainModel>merujuk (refId)': [tegak(T3, 642, bawah('AktivitasBermainModel')), [T3 + 62, 611], [T3 - 16, 631], [T3 - 16, bawah('AktivitasBermainModel') + 11]],
    'NotifikasiModel>BookingModel>merujuk (refId)': [tegak(T3, bawah('NotifikasiModel'), 898), [T3 + 62, 867], [T3 - 16, bawah('NotifikasiModel') + 11], [T3 - 16, 887]],
    'BookingModel>ProdukPesananModel>memuat': [[[X3, 1115], [R2, 1115]], m(1125, 1115), [X3 - 12, 1102], m(R2 + 18, 1115)],
    'ForumPostModel>ForumKomentarModel>memiliki': [tegak(T1, bawah('ForumPostModel'), 276), [T1 + 46, 245], [T1 - 14, bawah('ForumPostModel') + 11], [T1 - 16, 265]],
  });
}

function kelasMvvm() {                                                     // satu kolom satu lapisan: View, ViewModel, Repository, Model
  const X1 = 20, W1 = 245, X2 = 415, W2 = 430, X3 = 1005, W3 = 468, X4 = 1658, W4 = 200, R1 = X1 + W1, R2 = X2 + W2, R3 = X3 + W3, T1 = X1 + 120, T4 = X4 + W4 / 2;
  const INDUK = 345, DB = R3 + 38, MITRA = 930;                            // garis tegak: pewarisan ChangeNotifier, akses Firestore, dan DashboardMitra ke LapanganRepository
  const hL = 59, layar = (y) => [X1, y - hL / 2, W1, hL];
  const p = {
    ChangeNotifier: [X1, 20, W1, hL], HomeScreen: layar(170), CariRekanScreen: layar(342), DetailAktivitasScreen: layar(570), NotifikasiScreen: layar(785), DashboardMitraScreen: layar(960), AjukanReservasiScreen: layar(1200),
    HomeViewModel: [X2, 20, W2, tinggi(11)], AktivitasViewModel: [X2, 275, W2, tinggi(6)], DetailAktivitasViewModel: [X2, 445, W2, tinggi(14)], NotifikasiViewModel: [X2, 738, W2, tinggi(4)], DashboardMitraViewModel: [X2, 888, W2, tinggi(7)], BookingViewModel: [X2, 1083, W2, tinggi(12) + 5],
    CATATAN: [X3, 20, 251, 57], LocationService: [X3, 124, W3, tinggi(2)], LapanganRepository: [X3, 246, W3, tinggi(6)], AktivitasRepository: [X3, 422, W3, tinggi(16)], NotifikasiRepository: [X3, 742, W3, tinggi(3)], FirebaseFirestore: [X3, 884, W3, tinggi(3)], BookingRepository: [X3, 1030, W3, tinggi(13)],
    HasilLokasi: [X4, 120, W4, 84], LapanganModel: [X4, 255, W4, 41], AktivitasBermainModel: [X4, 460, W4, 41], PermintaanGabungModel: [X4, 540, W4, 41], NotifikasiModel: [X4, 765, W4, 41], BookingModel: [X4, 1180, W4, 41],
  };
  const atas = (k) => p[k][1], bawah = (k) => p[k][1] + p[k][3], m = (x, y) => [x, y - 9], datar = (a, b, y) => [[a, y], [b, y]];
  const j = { 'HomeViewModel>CATATAN': [datar(R2, X3, 48)] };
  const jalur = Object.assign(j, {
    'HomeViewModel>LocationService': [datar(R2, X3, 160), null, m(R2 + 10, 160), m(X3 - 24, 160)],
    'HomeViewModel>LapanganRepository': [[[R2, 200], [895, 200], [895, 275], [X3, 275]], null, m(R2 + 10, 200), m(X3 - 24, 275)],
    'AktivitasViewModel>AktivitasRepository': [[[R2, 385], [895, 385], [895, 465], [X3, 465]], null, m(R2 + 18, 385), m(X3 - 24, 465)],
    'DetailAktivitasViewModel>AktivitasRepository': [datar(R2, X3, 570), null, m(R2 + 18, 570), m(X3 - 24, 570)],
    'NotifikasiViewModel>NotifikasiRepository': [datar(R2, X3, 785), null, m(R2 + 18, 785), m(X3 - 24, 785)],
    'DashboardMitraViewModel>LapanganRepository': [[[R2, 915], [MITRA, 915], [MITRA, 345], [X3, 345]], null, m(R2 + 18, 915), m(X3 - 24, 345)],
    'DashboardMitraViewModel>BookingRepository': [[[R2, 1000], [MITRA, 1000], [MITRA, 1062], [X3, 1062]], null, m(R2 + 18, 1000), m(X3 - 24, 1062)],
    'BookingViewModel>BookingRepository': [datar(R2, X3, 1200), null, m(R2 + 18, 1200), m(X3 - 24, 1200)],
    'LapanganRepository>FirebaseFirestore': [[[R3, 345], [DB, 345], [DB, 930], [R3, 930]], null, m(R3 + 18, 345), m(R3 + 24, 930)],
    'AktivitasRepository>FirebaseFirestore': [[[R3, 610], [DB, 610], [DB, 930], [R3, 930]], null, m(R3 + 18, 610), m(R3 + 24, 930)],
    'NotifikasiRepository>FirebaseFirestore': [[[X3 + 90, bawah('NotifikasiRepository')], [X3 + 90, 884]], null, [X3 + 74, bawah('NotifikasiRepository') + 11], [X3 + 75, 866]],
    'BookingRepository>FirebaseFirestore': [[[X3 + 90, 1030], [X3 + 90, bawah('FirebaseFirestore')]], null, [X3 + 74, 1019], [X3 + 75, bawah('FirebaseFirestore') + 17]],
    'CariRekanScreen>DetailAktivitasScreen>navigate': [[[T1, bawah('CariRekanScreen')], [T1, atas('DetailAktivitasScreen')]], [T1 + 50, 456]],
    'NotifikasiScreen>DetailAktivitasScreen>navigate': [[[T1, atas('NotifikasiScreen')], [T1, bawah('DetailAktivitasScreen')]], [T1 + 50, 678]],
    'NotifikasiScreen>DashboardMitraScreen>navigate': [[[T1, bawah('NotifikasiScreen')], [T1, atas('DashboardMitraScreen')]], [T1 + 50, 873]],
    'AktivitasRepository>NotifikasiModel>create': [[[R3, 660], [T4, 660], [T4, 765]], m(1580, 660)],
    'BookingRepository>NotifikasiModel>create': [[[R3, 1075], [T4, 1075], [T4, 806]], m(1580, 1075)],
  });
  const pakai = { HomeScreen: ['HomeViewModel', 170], CariRekanScreen: ['AktivitasViewModel', 342], DetailAktivitasScreen: ['DetailAktivitasViewModel', 570], NotifikasiScreen: ['NotifikasiViewModel', 785], DashboardMitraScreen: ['DashboardMitraViewModel', 960], AjukanReservasiScreen: ['BookingViewModel', 1200] };
  for (const [v, [vm, y]] of Object.entries(pakai)) {
    jalur[`${v}>${vm}>use`] = [datar(R1, X2, y), m(R1 + 37, y)];
    const yVm = atas(vm) + 28; jalur[`ChangeNotifier>${vm}`] = [vm === 'HomeViewModel' ? datar(R1, X2, 48) : [[R1, 48], [INDUK, 48], [INDUK, yVm], [X2, yVm]]];
  }
  for (const [r, mo, y] of [['LocationService', 'HasilLokasi', 160], ['LapanganRepository', 'LapanganModel', 275], ['AktivitasRepository', 'AktivitasBermainModel', 480], ['AktivitasRepository', 'PermintaanGabungModel', 560], ['NotifikasiRepository', 'NotifikasiModel', 785], ['BookingRepository', 'BookingModel', 1200]]) jalur[`${r}>${mo}>create`] = [datar(R3, X4, y), m(1580, y)];
  kelas('3.7b-class-mvvm', p, jalur, { bungkus: 1 });
}

// ---------- Gambar 3.8, 3.9, dan Reservasi: Sequence Diagram ----------
// Kepala objek seukuran, batang aktivasi pada garis objek, dan label di tengah panah, seperti Gambar 3.8 dan 3.9 lama.
// Aktor tetap figur orang dan nomor pesan tetap datar (masukan dosen A5-3), jadi dua hal itu tidak mengikuti gambar lama.
const AFM = ' 278!278"355#556$556%889&667\'191(333)333*389+584,278-333.278/278:278;278<584=584>584?556A667B667C722D722E667F611G778H722I278J500K667L556M833N722O778P667Q778R722S667T611U722V667W944X667Y667Z611[278]278_556a556b556c500d556e556f278g556h556i222j222k500l222m833n556o556p556q556r333s500t278u556v500w722x500y500z500{334}334';
const LEBAR = {}; for (const [, h, l] of AFM.matchAll(/(\D)(\d+)/g)) LEBAR[h] = +l;
const lebarTeks = (t) => [...t].reduce((a, h) => a + (LEBAR[h] || 556), 0) * 11 / 1000;   // lebar huruf Arial 11
const JARAK = 200, KEPALA = 182, SETENGAH = 4;                             // jarak objek paling sempit, lebar kepala objek, setengah lebar batang aktivasi
function sequence(nama) {
  const baris = baca(nama); if (baris.some((b) => b.isi.jenis === 'aktivasi')) throw new Error(`${nama}: sudah ditata, jalankan siapkan-data.js dulu`); const objek = baris.filter((b) => b.isi.cx).sort((a, b) => a.isi.cx - b.isi.cx), geser = [];
  objek.forEach((b, i) => { if (i && b.isi.jenis === 'lifeline' && objek[i - 1].isi.jenis === 'lifeline') { const kurang = JARAK - (b.isi.cx - objek[i - 1].isi.cx); if (kurang > 0) geser.push([(+b.isi.cx + +objek[i - 1].isi.cx) / 2, kurang]); } });
  const X = (x) => Math.round(+x + geser.reduce((a, [batas, g]) => a + (x > batas ? g : 0), 0));
  for (const b of baris) {
    const i = b.isi;
    if (i.cx) i.cx = X(i.cx);
    if (i.jenis === 'lifeline') { i.w = KEPALA; i.x = i.cx - KEPALA / 2; }
    if (i.jenis === 'fragmen' || i.jenis === 'pemisah') { const kanan = X(+i.x + +i.w); i.x = X(i.x) - ({ opt: 3, loop: 140 }[i.op] || 0); i.w = kanan - i.x; }   // tab dan syaratnya tidak bertumpuk dengan batang
    if (i.jenis === 'pemisah') { const [x, y, w, h] = i.kotak.split(',').map(Number); i.kotak = [X(x), y, w, h].join(','); }
    if (i.jenis === 'catatan') i.x = X(i.x) + (objek.some((o) => X(i.x) - o.isi.cx > 0 && X(i.x) - o.isi.cx < 10) ? 5 : 0);   // tidak menempel ke batang aktivasi
    if (i.sx) i.sx = X(i.sx);
  }
  const bentuk = Object.fromEntries(objek.map((b) => [b.isi.id, b.isi])), pesan = baris.filter((b) => b.macam === 'garis').map((b) => b.isi), fragmen = baris.filter((b) => b.isi.jenis === 'fragmen').map((b) => b.isi);
  // Batang aktivasi: mulai saat objek dipanggil, selesai pada pesan terakhirnya sebelum panggilan berikutnya.
  const batang = [];
  for (const o of objek.map((b) => b.isi).filter((o) => o.jenis === 'lifeline')) {
    let buka = null; const tutup = () => { if (buka) batang.push(buka); buka = null; };
    const mulai = (y) => { const f = fragmen.filter((g) => y > +g.y && y < +g.y + +g.h).sort((a, b) => b.h - a.h)[0]; buka = { lifeline: o.id, y1: y, y2: y, batas: f ? +f.y + +f.h : Infinity }; };
    for (const p of pesan) {
      if (p.dari !== o.id && p.ke !== o.id) continue; const y = +p.y, dipanggil = p.ke === o.id && p.tipe !== 'balik' && p.tipe !== 'diri';
      if (dipanggil) { tutup(); mulai(p.tipe === 'buat' ? +o.y + +o.hKepala + 6 : y); }
      else if (!buka || y > buka.batas) { tutup(); mulai(y - 14); }
      buka.y2 = Math.max(buka.y2, +(p.y2 || p.y));
    }
    tutup();
  }
  batang.forEach((b, i) => { b.id = 'B' + (i + 1); b.y2 = Math.max(b.y2 + 6, b.y1 + 14); });
  const pada = (id, y) => batang.find((b) => b.lifeline === id && y >= b.y1 && y <= b.y2);
  for (const p of pesan) {
    const y = +p.y, a = bentuk[p.dari], c = bentuk[p.ke], teks = p.no + ': ' + p.nama, lebar = lebarTeks(teks) + 12, xa = a.cx, xc = c.cx;
    for (const [k, id] of [['batangA', p.dari], ['batangB', p.ke]]) { const b = pada(id, y); delete p[k]; if (b && !(k === 'batangB' && p.tipe === 'buat')) p[k] = b.id; else if (bentuk[id].jenis === 'lifeline' && p.tipe !== 'buat') throw new Error(`${nama}: pesan ${p.no} tanpa batang di ${id}`); }
    if (p.tipe === 'diri') { p.sx = xa + 46; p.label = [xa + 12 + lebar / 2, y - 8].map(Math.round).join(','); continue; }
    if (p.tipe === 'buat') continue;
    // Label di tengah panah; bila menimpa batang objek lain, pindah ke sela terdekat yang muat.
    const [l, r] = [Math.min(xa, xc), Math.max(xa, xc)], antara = objek.map((b) => b.isi).filter((o) => o.cx > l && o.cx < r);
    const awal = l + (xc < xa ? 20 : SETENGAH), ujung = r - (xc > xa ? 20 : SETENGAH), lurus = (l + r) / 2;   // 20 = panjang kepala panah, supaya tidak tertutup label
    const tengah = lebar > ujung - awal ? (awal + ujung) / 2 : Math.min(Math.max(lurus, awal + lebar / 2), ujung - lebar / 2);
    const bebas = (x) => x - lebar / 2 >= awal - 1 && x + lebar / 2 <= ujung + 1 && !antara.some((o) => Math.abs(o.cx - x) < lebar / 2 + 6 && (o.jenis !== 'lifeline' || batang.some((b) => b.lifeline === o.id && y - 16 <= b.y2 && y >= b.y1)));
    const tepi = [l, ...antara.map((o) => o.cx), r], sela = tepi.slice(1).map((x, i) => (x + tepi[i]) / 2).sort((p1, p2) => Math.abs(p1 - tengah) - Math.abs(p2 - tengah));
    let x = [tengah, ...sela].find(bebas); if (x === undefined) { x = tengah; console.log(`  ${nama}: label pesan ${p.no} tetap di tengah`); }
    p.label = [x, y - 8].map(Math.round).join(',');
  }
  // Garis objek di kiri dibuat sedikit lebih panjang, supaya watermark Community Edition (kanan bawah) tidak menimpa garis objek paling kanan.
  const kananX = Math.max(...objek.map((b) => b.isi.cx)); if (!baris.some((b) => b.isi.jenis === 'catatan' && +b.isi.y > +objek[0].isi.y + +objek[0].isi.h)) for (const b of objek) if (b.isi.cx < kananX - 420) b.isi.h = +b.isi.h + 26;
  const akhir = baris.findIndex((b) => b.macam === 'garis');
  baris.splice(akhir, 0, ...batang.map((b) => ({ macam: 'bentuk', isi: { id: b.id, jenis: 'aktivasi', lifeline: b.lifeline, x: bentuk[b.lifeline].cx - SETENGAH, y: b.y1, w: 2 * SETENGAH, h: b.y2 - b.y1 } })));
  simpan(nama, baris); console.log(`  ${nama}: ${batang.length} batang aktivasi`);
}

const semua = { '3.4-use-case': useCase, '3.7a-class-model': kelasModel, '3.7b-class-mvvm': kelasMvvm }; for (const nama of Object.keys(JALUR)) semua[nama] = () => activity(nama); for (const nama of ['sd1-mencari-lapangan', 'sd2-bergabung-aktivitas', 'sd3-reservasi']) semua[nama] = () => sequence(nama);
for (const [nama, f] of Object.entries(semua)) { f(); console.log('letak ' + nama); }
