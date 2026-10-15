# Kirin Menu Auto Clean — v0.40.12.14

Auto Clean ialah versi automatik cleanup item lantai dalam menu. Ia mengira
semua item tambahan yang layak di seluruh map, termasuk item admin/plugin,
barang yang pemain jatuhkan dan loot Fallen daripada populasi VPK.
Contoh: **9 item tambahan + 1 loot Fallen = 10 item → tunggu 30 saat → padam**.
Jumlah ialah bilangan item, bukan bilangan Fallen atau kematian.

Tetapan dalam `cfg/sourcemod/KirinMenu.cfg`:

```cfg
kirin_fallen_loot_modes "*"
kirin_loose_cleanup_auto "1"
kirin_loose_cleanup_count "10"
kirin_loose_cleanup_delay "30.00"
```

- `kirin_loose_cleanup_count`: jumlah minimum item tambahan, 1–8192.
- `kirin_loose_cleanup_delay`: masa menunggu dalam saat, 0–3600; 0 terus padam.
- `kirin_loose_cleanup_auto`: 0 mematikan auto; cleanup manual tetap tersedia.
- `kirin_fallen_loot_modes`: nama CVar lama dikekalkan untuk keserasian;
  `*` merangkumi semua mode L4D2 termasuk mutation/custom, `off` mematikan auto.

Scan berjalan setiap satu saat. Bila jumlah mencapai 10 atau lebih, countdown
bermula. Jika jumlah turun bawah ambang, countdown batal; bila cukup semula,
countdown baharu bermula. Pertukaran map/mode/CVar membuang countdown lama.
Chatbox memaparkan countdown, pembatalan dan jumlah item drop yang dipadam.
Semua item drop menggunakan satu jumlah; tiada kiraan/label Fallen berasingan.
Cleanup manual hanya menunjukkan satu jumlah item drop kepada admin.

Auto dan manual berkongsi filter item: `weapon_*` yang bukan titik `_spawn`
atau projectile, ammo dan upgrade pickup. Pickup asal official/custom map
yang mempunyai Hammer ID map dilindungi, begitu juga titik spawn senjata,
barang dalam inventori pemain, item berparent kepada entiti lain dan projectile
aktif. Auto turut melindungi loot yang masih dibawa Fallen hidup; loot pada
Fallen mati atau yang sudah jatuh layak dibersihkan.

Identiti loot Fallen disimpan melalui entity reference supaya ia masih dikenali
selepas owner/parent hilang, termasuk loot yang menyalin Hammer ID. Slot yang
digunakan semula oleh pickup asal map tetap dilindungi. Item tambahan yang
bukan loot Fallen atau telah terpisah sebelum reload juga layak jika lulus
filter item lantai. Manual mengekalkan pilihan membersihkan loot melekat.

Auto Clean tidak mencipta, memindahkan atau membunuh Fallen. Fungsi spawn menu
kekal seperti pemulihan v0.40.12.11. Safe area Kirin Better dan populasi BL4D2
dikekalkan.

CFG lama berasaskan `kirin_loose_cleanup_minutes` dimigrasi sekali dengan
backup `KirinMenu.cfg.pre-item-count.bak`. Nilai count/delay sedia ada dikekalkan.
Pasang SMX baharu dan reload plugin atau restart server. Selepas mengedit CFG,
jalankan `exec sourcemod/KirinMenu.cfg` dalam console server.

Versi modular BL4D2: source `sourcemod/scripting/Kirin Menu 2.0 Modular.sp`.
Pasang satu sahaja antara `Kirin Menu 2.0 Modular.smx` dan alias
`Kirin_Menu_2.0_Modular.smx`; kedua-duanya ialah build yang sama.

Build modular SourceMod 1.12 turut mengemas deklarasi prototaip lama dan
meletakkan ekspresi return pada baris yang sama. Ekspresi dan tujuan fungsi
dikekalkan; tiada perubahan safe area atau populasi VPK.
