# Lux Survivor Legs — Original View Restored (v1.4)

Versi ini mengembalikan paparan **Survivor Legs asal** sebelum semua perubahan posisi kamera/dada Kirin. Badan/dada perempuan kembali mengikut logik Lux/Shadowysn lama, bukan lagi logik khas perempuan yang dibuat dalam patch v1.1–v1.3.

- `vscript_survivor_legs.nut` dipulihkan daripada versi sebelum modifikasi kamera. Hanya migrasi CFG lama ditambah agar nilai Coach -32/-36 daripada patch kemudian kembali ke **-30**.
- `entlegs_scr.nut` menggunakan loop asal tanpa kawalan offset setiap frame.
- `LegsOffsetZ = -20.0` dan `CoachCameraSafeZ = -30.0`, seperti kod lama. Tiada lagi `FemaleTorsoOffsetZ` khas.
- Item, animasi dan sistem auto-hide asal dikekalkan.
- `director_base_addon.nut` dikekalkan sebagai *shared bootstrap* yang sama dengan VPK Ladder, supaya kedua-dua addon boleh dipasang bersama.

## CFG lama

Lokasi: `left4dead2/ems/survivor_legs/settings.cfg`.

Jika CFG masih menyimpan `CoachCameraSafeZ=-32` atau `-36`, skrip akan ubah balik kepada `-30` secara automatik. Pilihan `FemaleTorsoOffsetZ` lama tidak lagi digunakan dan akan dikeluarkan apabila config disimpan semula. Tetapan lain dikekalkan.

**Cara pasang:** buang VPK Lux versi lama (v1.1, v1.2 atau v1.3) dan gunakan **Lux Survivor Legs v1.4 Original Restored** sahaja. Restart permainan selepas mengganti VPK.

Nota: Semakan sintaks Squirrel dan ujian VPK ialah ujian statik. Paparan badan perlu disahkan melalui Local Server/Single Player dalam L4D2.

Kredit asal: Lux (plugin), Shadowysn (VScript port).
