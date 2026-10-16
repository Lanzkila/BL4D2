# Kirin Lux Legs — Female Chest View v1.1

Varian bebas berdasarkan Lux's Survivor Legs Script (Steam Workshop 2865107042). **Folder Workshop asal langsung tidak diubah.**

## Patch untuk lebih menampakkan dada

Versi v1.0 menggunakan `FemaleChestOffsetZ = -12.0`, tetapi dada masih kurang nampak. v1.1 menaikkan kedudukan model badan kepada `-6.0` dan membaiki sudut/dorongan X untuk membantu paparan badan atas ketika melihat ke bawah. Ini menggerakkan **model first-person pendua**, bukan kamera atau titik bidik sebenar. Jika terdapat clipping pada model tertentu, laraskan tetapan seperti di bawah.

Default untuk Rochelle/Zoey dan skin perempuan yang dapat dikesan:

```ini
FemaleChestMode = 1
FemaleChestOffsetZ = -6.00
FemaleChestOffsetX = -4.00
FemaleChestPitch = -85.00
```

Tetapan auto-dijana dalam:
`left4dead2/ems/survivor_legs/settings.cfg`.

- `FemaleChestMode = 0`: paparan badan Lux asal, tiada offset tambahan.
- `FemaleChestMode = 1`: khas survivor perempuan (default).
- `FemaleChestMode = 2`: guna pada semua survivor, termasuk mod perempuan menggantikan model lelaki.
- `FemaleChestOffsetZ`: default `-6`. Untuk nampak lebih banyak bahagian dada, cuba `-4`; jika model masuk kamera, cuba `-10` atau `-12`. Julat keselamatan -24 hingga -2.
- `FemaleChestOffsetX`: default `-4`. Untuk custom model cuba `0` atau `-6`. Julat -12 hingga 12.
- `FemaleChestPitch`: default `-85` untuk kawalan clipping lengan (asal -89). Julat -95 hingga -80.

**Migrasi:** nilai default v1.0 `-12` daripada settings.cfg akan ditukar automatik kepada `-6` ketika load. Tetapan custom lain kekal.

Paparan akan berubah selepas map dimuat semula/restart game. Jangan pasang varian ini bersama Lux Workshop asal atau VPK Lux lain kerana fail VScript mereka sama.

Perhatian: perubahan ini belum diuji secara visual dalam L4D2 sebenar dan mod/custom model berlainan mungkin memerlukan nilai berbeza. Animasi dan fail `entlegs_scr.nut` kekal seperti Workshop asal. Kredit Lux dan Shadowysn.
