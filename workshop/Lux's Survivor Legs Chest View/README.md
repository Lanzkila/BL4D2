# Kirin Lux Legs — Female Chest View (varian, bukan Workshop asal)

Varian baharu berdasarkan **Lux's Survivor Legs script** (Workshop 2865107042).
Folder `workshop/Lux's Survivor Legs script` disimpan 100% asal.

## Kegunaan

Paparan first-person untuk **Rochelle dan Zoey** diangkat ke kedudukan
dada (torso) yang lebih dekat dengan kamera. Menampilkan lebih banyak
bahagian atas badan ketika pandang ke bawah. Kamera/aim pemain yang sebenar
**tidak disentuh**; pergerakan model pendua lebih selamat untuk gameplay.

Watak lelaki kekal pada offset Lux asal, dan animasi/alat di pinggang tidak diubah.
Custom skin yang modelnya menunjukkan nama female/rochelle/zoey/ada turut dikesan.
Jika custom skin female menggunakan slot Nick/Ellis dan nama model tiada petunjuk,
ubah `FemaleChestMode=2` secara manual (kedudukan untuk semua survivor).

## Tetapan EMS

Lokasi: `left4dead2/ems/survivor_legs/settings.cfg`.
Skrip asal Lux akan menjana/menambah setting bila peta dimulakan.

```squirrel
{
    LegsOffsetZ = -20.00
    FemaleChestMode = 1
    FemaleChestOffsetZ = -12.00
}
```

- `FemaleChestMode = 0`: matikan, kembali ke ketinggian Lux asal
- `FemaleChestMode = 1`: Rochelle/Zoey dan female model sahaja (default)
- `FemaleChestMode = 2`: semua survivor, untuk ujian custom model
- `FemaleChestOffsetZ = -12.00`: asal -20, makin hampir 0 badan makin dekat ke kamera
- Julat keselamatan `-30.00` hingga `-8.00`. Jika badan terlalu dekat/terpotong, cuba `-16.00` atau `-18.00`.

**Jangan pasang serentak** dengan VPK Lux Workshop asal atau versi Lux lain.
Pilih hanya satu versi Lux dalam `left4dead2/addons`. Skrip akan berfungsi
di Local Server/Single Player seperti addon asal.

Sumber asal tidak diubah. Kredit: Lux, Shadowysn. Patch varian: Kirin.
Masih memerlukan ujian visual dalam permainan L4D2.
