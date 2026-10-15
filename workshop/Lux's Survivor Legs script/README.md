# Lux Survivor Legs — Kirin hotfix v1.2

**Patch terkini memulihkan think loop dan body visibility Lux/Shadowysn asal**, kerana logik offset dinamik sebelum ini berisiko menyebabkan badan first-person hilang.

- Coach: `CoachCameraSafeZ = -32.0` (asal sebelum hotfix besar: -30.0). Nilai lebih rendah sedikit untuk mengurangkan clipping, tanpa mengubah kamera sebenar.
- Rochelle / Zoey / Ada: `FemaleTorsoOffsetZ = -18.0` (asas `LegsOffsetZ = -20.0`) supaya bahagian dada lebih nampak secara sederhana.
- Animasi, item di pinggang, mod hide/show dan `entlegs_scr.nut` kembali kepada versi asal; tiada recalculation pada setiap frame.
- Loader berdiri sendiri: `director_base_addon.nut` memuat `vscript_survivor_legs.nut` tanpa bergantung pada VPK ladder.
- Nilai boleh diubah dalam `left4dead2/ems/survivor_legs/settings.cfg` selepas game menjana fail itu. CFG lama yang menggunakan default versi bermasalah (`CoachCameraSafeZ=-36`, `FemaleTorsoOffsetZ=-15`) kini ditukar automatik kepada `-32` dan `-18`; tetapan custom lain kekal.

**Nota:** Patch ini lulus compile Squirrel tetapi masih memerlukan ujian gameplay L4D2 sebenar. Jika badan tidak nampak, uji dengan hanya VPK ini aktif, kemudian semak console untuk `[Lux Legs] director_base_addon loaded` dan `Activating Survivor Legs script`.

Kredit: Lux dan Shadowysn.
