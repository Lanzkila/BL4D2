# Lux Survivor Legs — Kirin hotfix v1.3

**Patch terkini memulihkan think loop dan body visibility Lux/Shadowysn asal**, kerana logik offset dinamik sebelum ini berisiko menyebabkan badan first-person hilang.

- Coach: `CoachCameraSafeZ = -32.0` (asal sebelum hotfix besar: -30.0). Nilai lebih rendah sedikit untuk mengurangkan clipping, tanpa mengubah kamera sebenar.
- Rochelle / Zoey / Ada: `FemaleTorsoOffsetZ = -20.0`, sama dengan `LegsOffsetZ = -20.0` daripada Lux asal. Ini memulihkan kedudukan badan/dada perempuan sebelum perubahan offset dibuat.
- Animasi, item di pinggang, mod hide/show dan `entlegs_scr.nut` kembali kepada versi asal; tiada recalculation pada setiap frame.
- Loader sama dalam kedua-dua VPK cuba memuat Lux Legs dan Kirin Ladder, supaya kedua-duanya boleh aktif serentak tanpa konflik prioriti fail.
- Nilai boleh diubah dalam `left4dead2/ems/survivor_legs/settings.cfg` selepas game menjana fail itu. CFG lama yang menggunakan nilai sebelumnya (`CoachCameraSafeZ=-36`, `FemaleTorsoOffsetZ=-15/-18`) kini ditukar automatik kepada `-32` dan `-20`; tetapan custom lain kekal.

**Nota:** Patch ini lulus compile Squirrel tetapi masih memerlukan ujian gameplay L4D2 sebenar. Jika badan tidak nampak, uji dengan hanya VPK ini aktif, kemudian semak console untuk `[Lux Legs] director_base_addon loaded` dan `Activating Survivor Legs script`.

Kredit: Lux dan Shadowysn.
