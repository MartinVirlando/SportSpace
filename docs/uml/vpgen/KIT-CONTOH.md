# Set contoh VP (dikerjakan Galih sekali saja)

Tujuannya agar Claude bisa mempelajari format XML asli Visual Paradigm untuk semua jenis elemen. Dengan begitu, semua diagram skripsi bisa dibuat Claude dan cukup diimpor, tanpa coba-coba.

- Kerjakan di proyek `docs/uml/uji-xml.vpp`.
- Isi, ukuran, dan kerapian tidak penting. Nama cukup satu huruf.
- Diagram baru dibuat lewat **Diagram → New**.
- Kalau ada perintah yang tidak ditemukan, lewati saja dan catat bagian mana.

## 1. Use Case (di *Use Case Diagram1* yang sudah ada)
- Tambah **System** bernama `S`, lalu seret Use Case `B` ke dalamnya.

## 2. Class Diagram (baru)
- Class `K1`:
  - stereotype `View` (klik kanan → Stereotypes);
  - atribut `- x : String`;
  - operasi `+ f(p : int) : String`.
- Class `K2`.
- **Association** dari K1 ke K2:
  - nama `memiliki`;
  - multiplicity `1` di ujung K1 dan `0..*` di ujung K2 (klik kanan ujung garis → Multiplicity).
- **Composition** dari K1 ke K2.
- **Dependency** dari K1 ke K2, dengan stereotype `use`.
- **Generalization** dari K2 ke K1.
- Satu **Note**, disambungkan ke K1 dengan **Anchor**.

## 3. Sequence Diagram (baru)
- **Actor** `P` dan dua **Lifeline**, yaitu `:X` dan `:Y`.
- Pesan-pesan:
  - **Message** P→X `a()`;
  - **Message** X→Y `b(n)`;
  - pesan balasan (garis putus-putus) Y→X `hasil`;
  - **Self Message** X→X `c()`;
  - **Create Message** dari X ke Lifeline baru `:Z`.
- *Combined fragment*:
  - pilih satu pesan, lalu klik kanan → **Create Combined Fragment → alt**, dengan dua bagian ber-guard `[p]` dan `[q]`;
  - buat juga satu **opt** dan satu **loop**.
- Satu **Note**.
- Klik kanan latar diagram → **Sequence Number → Single Level**.

## 4. Activity Diagram (baru)
- Dua **Vertical Swimlane**, yaitu `L1` dan `L2`.
- **Initial Node**, lalu **Action** `a1` di L1.
- **Decision Node** dengan dua panah keluar. Klik dua kali tiap panah, lalu ketik `[x]` dan `[y]`.
- **Action** `a2` di L2, lalu **Merge Node** dan **Activity Final Node**. Semuanya dihubungkan dengan **Control Flow**.
- Satu **Note**.

## 5. Flowchart (baru, kalau ada di Diagram → New)
- Terminator `Mulai`, Process `p`, Decision `q?`, Input/Output `io`, dan Terminator `Selesai`.
- Dua panah dari Decision, berlabel `Ya` dan `Tidak`.

## Ekspor
1. Simpan proyek (**Ctrl+S**).
2. Buka **Project → Export → XML…** dan pilih **Simple**.
3. Centang **semua diagram**.
4. Isi output path `C:\Users\galih\SportSpace\docs\uml\uji-xml\kit`.
5. Kabari Claude.

ERD belum termasuk, karena notasinya menunggu keputusan langkah 1e (Chen atau *crow's foot*).
