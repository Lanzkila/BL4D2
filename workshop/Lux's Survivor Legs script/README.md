# Lux Survivor Legs — Workshop Original Dipulihkan

**Sumber asal:** `2865107042(3).vpk` (Steam Workshop ID `2865107042`, fail yang pengguna muat naik).

Pada 15 Oktober 2026, **semua enam fail VPK asal** dikembalikan ke folder ini tanpa perubahan satu bait pun. Struktur fail asal:

```text
Lux's Survivor Legs script/
├── addonimage.jpg
├── addoninfo.txt
└── scripts/
    └── vscripts/
        ├── director_base_addon.nut
        ├── entlegs_scr.nut
        ├── legacy_lux_anims.txt
        └── vscript_survivor_legs.nut
```

`README.md` ini hanyalah dokumentasi dalam GitHub; ia **tidak dimasukkan ke VPK**.

## Status versi asal

- `LegsOffsetZ = -20.0` digunakan untuk semua survivor.
- Tiada offset atau pembetulan kamera tambahan untuk Coach/perempuan.
- Animasi, paparan badan dan HUD item kekal seperti keluaran Workshop asal.
- `director_base_addon.nut` asal hanya memuatkan `vscript_survivor_legs.nut`.
- Fail `addonimage.jpg` asal sudah dipulihkan, begitu juga `legacy_lux_anims.txt`.

Semua kandungan dijamin oleh SHA-256 dalam `tests/test_lux_survivor_legs.py`. Hanya jika pengguna meminta, patch baru akan dibuat **berasingan daripada baseline asal**.

## Penting: Workshop dan VPK manual

Jika sudah subscribe addon asal melalui Steam Workshop, **jangan pasang VPK manual kedua bagi addon sama**. Kedua-duanya mempunyai fail dan skrip dengan path yang sama; ini boleh menimbulkan konflik keutamaan fail atau menyebabkan mod seolah-olah tidak berfungsi.

Jalankan L4D2 melalui Single Player atau Local Server untuk skrip server-side ini. Jika tidak nampak badan, matikan addon lain yang mengubah camera/legs, dan semak `left4dead2/ems/survivor_legs/settings.cfg`: nilai `LegsOffsetZ` sepatutnya `-20.0`.

**Keserasian dengan Kirin Ladder:** loader asal Workshop tidak memuat skrip Ladder. Kita **belum** mencampurkan kedua-dua addon ke dalam baseline ini. Jika mahu kedua-duanya berfungsi serentak, hasilkan VPK gabungan/loader integrasi yang berasingan—jangan ubah fail asal Lux.

Kredit: Lux (plugin asal) dan Shadowysn (VScript port).
