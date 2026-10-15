# Kirin Survivor Ladder + No Invisible Walls

Addon private L4D2 untuk **Co-op / Realism** dan Custom Mutation `kirin_nowalls`. Asas mutation diinspirasikan daripada [No invisible walls oleh Nescius](https://steamcommunity.com/sharedfiles/filedetails/?id=2756784133).

## Fungsi

- Survivor Team 2 boleh guna infected ladders Team 3 dalam Co-op, Realism dan `kirin_nowalls`.
- Lokasi tangga infected ditandakan menggunakan **laser cyan menegak** (`env_beam`, tidak menyebabkan damage), berdasarkan koordinat netprop sebenar, termasuk dalam custom map yang mempunyai `func_simpleladder`. Material dan `maps/*.lmp` asal dikekalkan.
- Dalam mod penerokaan, `env_player_blocker` / `env_physics_blocker` boleh dibuang, dikawal CFG.
- **HP dinding breakable asli:** semua `func_breakable` menerima health daripada CFG (default 1000) melalui input engine `SetHealth`.
- **Team damage:** `0` Both (survivor + infected), `2` Team 2 sahaja atau `3` Team 3 sahaja; mod team khusus menggunakan `filter_activator_team` + `SetDamageFilter`.
- Engine mengira pukulan/tembakan/letupan pada HP `func_breakable`; apabila HP habis, event `OnBreak` asal map kekal.
- Wall health digunakan dalam Co-op, Realism dan `kirin_nowalls` sahaja; mod lain tidak diubah.
- Khusus `kirin_nowalls`: pilihan membuang `trigger_hurt`/`trigger_push` dan pilihan imun fall damage. Co-op biasa tidak membuang trigger tersebut.

## EMS CFG (automatik)

Fail yang akan dicipta apabila permainan membuka addon (jika belum ada):

`left4dead2/ems/kirin_survivor_ladder.cfg`

Template dalam repo/VPK: `ems/kirin_survivor_ladder.cfg`.

**Set HP dan team:**

```cfg
ksl_wall_enabled 1
ksl_wall_health 1000
ksl_wall_damage_team 0
```

`ksl_wall_health` boleh ditulis `1k`, `5k`, `1m` (dihadkan pada 1 hingga 1,000,000).

| Key CFG | Default | Fungsi |
|---|---:|---|
| `ksl_wall_enabled` | 1 | Sistem HP dinding ON/OFF |
| `ksl_wall_health` | 1000 | HP pada setiap `func_breakable` (1–1,000,000) |
| `ksl_wall_damage_team` | 0 | 0 = Both, 2 = survivor, 3 = infected |
| `ksl_wall_coop` | 0 | Pasang HP dinding dalam Co-op |
| `ksl_wall_realism` | 0 | Pasang HP dalam Realism |
| `ksl_wall_mutation` | 1 | Pasang HP dalam `kirin_nowalls` |
| `ksl_wall_team_both` | 1 | Set `BreakableType 0` untuk dinding yang dikonfigurasi |
| `ksl_ladder_show` | 1 | Tunjukkan penanda cyan tangga |
| `ksl_remove_blockers` | 1 | Buang pengadang fizikal/player dalam mod penerokaan |
| `ksl_nowalls_remove_triggers` | 1 | Mutation sahaja: buang hurt/push triggers |
| `ksl_nowalls_block_fall_damage` | 1 | Mutation sahaja: cegah fall damage |
| `ksl_wall_debug` | 0 | Cetak log konfigurasi dinding |

**Perhatian tentang Both:** nilai `0` mengosongkan damage filter supaya Team 2 dan Team 3 boleh merosakkan dinding. Ia **tidak** menyekat sumber damage lain seperti letupan map. Nilai `2` atau `3` cuba menghadkan damage kepada penyerang dalam team berkenaan; projectile tanpa owner mungkin disekat.

Konfigurasi dibaca setiap kali round bermula. HP dinding tidak akan ditambah semula semata-mata kerana pemain respawn. Semua komen CFG menggunakan Bahasa Melayu.

## Pemasangan

1. Pack **kandungan folder `workshop/Kirin Survivor Ladder/`** menjadi satu VPK, bukannya pack seluruh BL4D2.
2. Letak VPK pada `left4dead2/addons/`.
3. Mulakan Co-op atau Realism untuk tangga + HP dinding, atau pilih mutation **Kirin - No Invisible Walls**.
4. Cuba mutation terus melalui konsol: `map c1m1_hotel kirin_nowalls`.
5. Edit fail `left4dead2/ems/kirin_survivor_ladder.cfg`, kemudian tukar map/mulakan round baharu untuk reload.
6. Jika CFG gagal terhasil (contohnya folder tiada atau permission), salin template `ems/kirin_survivor_ladder.cfg` ke lokasi EMS luaran di atas.

## Had penting

- **Belum diuji dalam engine L4D2 sebenar**. Static checks sahaja tidak boleh mengesahkan `SetDamageFilter`, `SetHealth`, damage zombie dan collision berfungsi pada semua brush.
- Secara default sistem ini mengubah **semua** `func_breakable` yang hidup di map, termasuk kaca/pintu, bukan hanya infected-only breakwall. Ini boleh mengubah progression. Set `ksl_wall_coop 0` atau nilai HP lebih rendah jika map terganggu.
- `func_breakable_surf` dan `prop_physics` bukan sebahagian daripada sistem HP ini.
- Entiti map yang **Only Break on Trigger** mungkin tetap tidak menerima damage daripada pemain; sistem tidak mengubah spawnflags asal supaya map tidak rosak.
- Mengubah `BreakableType` selepas map spawn tidak semestinya mengemas kini `MOB_ONLY` dalam navigation mesh. Sesetengah laluan bot perlu LMP/map patch khusus. Jangan padam semua dinding dengan `Kill` kerana itu memintas `OnBreak` asal.
- Paparan tangga asal ada had render BSP: laser cyan hanya menunjukkan lokasi, bukan menggantikan geometri tangga.
- Hati-hati dengan addon lain yang overwrite `director_base_addon.nut`, `climb_versus.vmt` atau map `.lmp` sama.

## Struktur berkaitan

```text
Kirin Survivor Ladder/
├── ems/
│   └── kirin_survivor_ladder.cfg       # template CFG
├── modes/
│   └── kirin_nowalls.txt
├── scripts/vscripts/
│   ├── director_base_addon.nut
│   ├── kirin_survivor_infected_ladders.nut
│   ├── kirin_nowalls.nut
│   └── ems/kirin_survivor_ladder/
│       └── wall_ems.nut              # parser CFG + native HP + team filter
├── materials/tools/climb_versus.vmt
├── maps/*.lmp
└── addoninfo.txt
```

## Ujian dalam game

1. Co-op: set `ksl_wall_health 1000`, tembak wall; satu pukulan biasa tidak patut terus pecah.
2. Pilih `ksl_wall_damage_team 0` dan sahkan kedua-dua team boleh rosakkan wall.
3. Pilih `2` lalu `3` pada round baharu; penyerang dari team lain tidak patut merosakkan wall.
4. Sahkan wall yang pecah masih melaksanakan `OnBreak` asal, laluan bot dan event map tidak terjejas.
5. Pastikan Co-op tiada trigger_hurt/push dipadam; test mutation secara berasingan.
6. Matikan CFG, tukar map/round dan pastikan kesan opsyen itu hilang.


## Hotfix v1.3
- Unlock ladder diutamakan sebelum membaca EMS, dan kegagalan marker/dinding tidak lagi menggagalkan semua tangga.
- HP untuk semua `func_breakable` dimatikan secara default pada Co-op/Realism, untuk mengelakkan pintu atau kaca map terhalang.
- Dalam `Both=0`, skrip tidak lagi memasang damage filter kosong.
- LMP map rasmi sedia ada ialah patch brush lump 18 (clip), bukan hanya visual.
- Setiap addon menggunakan `director_base_addon.nut` sendiri; jalankan permainan sebagai Local Server atau Single Player.
- CFG EMS lama yang masih sama dengan default v1.2 dinaik taraf automatik kepada Co-op/Realism OFF. Jika CFG lama sudah diubah suai, ia tidak ditimpa—periksa `ksl_wall_coop 0` dan `ksl_wall_realism 0` sendiri dalam `left4dead2/ems/kirin_survivor_ladder.cfg`.
- Untuk mendiagnosis, buka console dan cari `[Kirin Ladder] Script loaded` serta `Enabled ... ladders`.


## Laser tangga infected — v1.4
Laser dicipta pada setiap `func_simpleladder` yang ditemui dalam Co-op, Realism dan mutation `kirin_nowalls`; marker diambil daripada `m_vecSpecifiedSurroundingMaxs` kerana origin kebanyakan ladder di `(0,0,0)`. Jika min/max brush sah, laser dari bahagian bawah ke atas; jika tidak, fallback 160 unit sekitar lokasi tangga. Tiada laser palsu pada origin map.

Tetapan EMS (luaran: `left4dead2/ems/kirin_survivor_ladder.cfg`):

```cfg
ksl_ladder_show 1
ksl_laser_width 8
ksl_laser_height 160
ksl_laser_offset 8
ksl_laser_red 0
ksl_laser_green 255
ksl_laser_blue 255
```

`ksl_ladder_show 0` matikan laser; ubah warna RGB / lebar / tinggi fallback dan restart map. Laser **hanya penanda lokasi**, bukan tangga baharu; naik ke bumbung juga memerlukan collider dan laluan map membenarkan akses. Pada custom map tanpa `func_simpleladder`, tiada laser dipaparkan.

**Keserasian:** Kedua-dua addon Ladder dan Lux membawa `director_base_addon.nut` yang **sama**, jadi fail loader yang diutamakan L4D2 tetap cuba memuat dua skrip jika kedua-dua VPK dipasang. Jika salah satu tiada, yang satu lagi terus berfungsi.
