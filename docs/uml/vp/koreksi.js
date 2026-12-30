// Koreksi letak kecil per Activity Diagram. Visual Paradigm menarik ujung garis ke sudut belah ketupat, jadi
// alur yang di gambar acuan masuk berdampingan diberi sudutnya masing-masing supaya tidak berhimpit.
// Tidak ada elemen, label, arah panah, atau guard yang diubah di sini.
const jalur = (ps) => () => ps;
module.exports = {
  ad1: { jalur: {
    'A5>M2': jalur([[695, 674], [695, 713], [804, 713]]),
    'A14>A15': jalur([[348, 1217], [622, 1217], [622, 1256]]),
    'A15>M3': jalur([[670, 1256], [670, 1083], [348, 1083]]),
    'D3>A9': jalur([[873, 838], [873, 864], [931, 864], [931, 893]]),
    'D3>A11': jalur([[861, 825], [816, 825], [816, 866], [476, 866], [476, 893]]),
  } },
  ad2: { jalur: {
    'B2>M1': jalur([[365, 209], [365, 214], [312, 214], [312, 229]]),
    'D2>B6': jalur([[378, 434], [394, 434], [394, 464], [660, 464], [660, 522]]),
    'D2>B18': jalur([[365, 446], [365, 535], [326, 535]]),
    'D3>B11': jalur([[873, 857], [873, 884], [543, 884], [543, 923]]),
    'D3>B15': jalur([[886, 844], [919, 844], [919, 1357], [817, 1357]]),
  }, label: {
    'D2>B6': () => [660, 487], // di garisnya sendiri
    'D2>B18': () => [428, 487], // di kanan garis supaya tidak menindih batas lajur
    'D3>B15': () => [919, 1297],
  } },
  ad3: { jalur: {
    'R2>M1': jalur([[254, 209], [254, 216], [185, 216], [185, 230]]),
    'D3>R15': jalur([[957, 1134], [957, 1161], [362, 1161], [362, 1189]]),
    'D3>R16': jalur([[970, 1121], [1035, 1121], [1035, 1170], [626, 1170], [626, 1189]]),
    'R15>nTanggap': jalur([[403, 1189], [403, 1177], [730, 1177], [730, 1191]]),
  } },
};
