# Kirin Lux Legs — Female Chest View v1.2

Varian bebas berdasarkan Lux's Survivor Legs Script (Steam Workshop 2865107042). **Folder Workshop asal langsung tidak diubah.**

## Patch untuk lebih menampakkan dada

Versi v1.1 menggunakan `FemaleChestOffsetZ = -6.0`, tetapi semasa melompat model badan boleh terlalu dekat dan kelihatan tembus pandang. v1.2 **menurunkan semula model first-person pendua ke `-10.0`**, tanpa mengubah posisi kamera atau aim pemain. Offset X (`-4`) dan sudut model (`-85`) dikekalkan supaya hanya satu tetapan utama berubah.

Default untuk Rochelle/Zoey dan skin perempuan yang dapat dikesan:

```ini
FemaleChestMode = 1
FemaleChestOffsetZ = -10.00
FemaleChestOffsetX = -4.00
FemaleChestPitch = -85.00
```

Tetapan auto-dijana dalam:
`left4dead2/ems/survivor_legs/settings.cfg`.

- `FemaleChestMode = 0`: paparan badan Lux asal, tiada offset tambahan.
- `FemaleChestMode = 1`: khas survivor perempuan (default).
- `FemaleChestMode = 2`: guna pada semua survivor, termasuk mod perempuan menggantikan model lelaki.
- `FemaleChestOffsetZ`: default **`-10`** untuk mengurangkan clipping semasa lompat. Kalau masih tembus model, cuba `-12` atau `-14`; kalau terlalu rendah, cuba `-8`. Julat -24 hingga -2.
- `FemaleChestOffsetX`: default `-4`. Untuk custom model cuba `0` atau `-6`. Julat -12 hingga 12.
- `FemaleChestPitch`: default `-85` untuk kawalan clipping lengan (asal -89). Julat -95 hingga -80.

**Migrasi:** nilai lama `-12` (v1.0) dan `-6` (v1.1) dalam `settings.cfg` ditukar secara automatik ke `-10`. Tetapan custom selain nilai tersebut dikekalkan.

Paparan akan berubah selepas map dimuat semula/restart game. Jangan pasang varian ini bersama Lux Workshop asal atau VPK Lux lain kerana fail VScript mereka sama.

Perhatian: perubahan ini belum diuji secara visual dalam L4D2 sebenar dan mod/custom model berlainan mungkin memerlukan nilai berbeza. Animasi dan fail `entlegs_scr.nut` kekal seperti Workshop asal. Kredit Lux dan Shadowysn.
