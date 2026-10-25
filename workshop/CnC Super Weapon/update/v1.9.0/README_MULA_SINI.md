# CnC Superweapons v1.9.0 — Logik Asal Everice

Fail pemasangan yang diperlukan hanya `CnC_Superweapons_v1.9.0.vpk`.
Kirin Menu, SMX, SourcePawn dan fail alias tidak diubah atau disertakan.

## Pasang

1. Tutup L4D2.
2. Alihkan VPK CNC lama keluar dari folder `left4dead2/addons` supaya hanya satu versi aktif.
3. Masukkan VPK v1.9.0 ke `left4dead2/addons`.
4. Mulakan game dan map baharu. Config EMS sedia ada dikekalkan.

## Perubahan utama

- Lima serangan asal menggunakan semula urutan Everice dan `point_hurt` sebenar.
- Sepuluh tambahan memakai corak yang sama: fungsi senjata, template entiti,
  launcher sendiri, `LScope.Phase...`, dan `AddThinkToEnt`.
- Tiada lagi scheduler serangan berpusat, senarai Jobs, pemasa damage buatan,
  atau had dua/empat serangan tambahan aktif. Setiap pelancaran mempunyai entitinya sendiri.
- Semua 15 senjata menggunakan `Weapon_Cooldown` asal bersama (minimum asal 20 saat).
  Setelah cooldown tamat, senjata yang sama boleh dilancar lagi.
- Nilai lama `Expansion_max_active`, `Expansion_light_effects` dan cooldown khas
  setiap senjata diabaikan. Entri lama dalam config tidak dipadam.
- Damage asas kekal 90% untuk infected/Team 3/Witch dan baki 10% untuk survivor
  Team 2. `Expansion_infected_damage_percent` mengawal pecahan ini.
- Semua kuasa ialah serangan. Tiada heal, shield, warp atau perlindungan damage.

## Cara serangan tambahan

| Weapon | Urutan |
| --- | --- |
| Nuclear Missile | Countdown, misil melalui helper gerakan asal, hentaman dan radiasi native. |
| Particle Uplink Cannon | Beam dan `point_hurt` mengikuti sasaran bergerak dengan helper asal. |
| Sonic Resonator | Tiga gelombang bergerak, native `point_hurt`, sekali setiap sasaran bagi satu gelombang. |
| Iron Storm | Barisan `point_hurt` native berkala; bahagian bertindih hanya memberi satu damage bagi satu denyutan. |
| Tesla Overload | Think sendiri memilih sasaran setempat dan melompat dengan damage yang berkurang. |
| Chrono Rift | Tiga denyutan `point_hurt`; denyutan terakhir lebih kuat. |
| Orbital Drop | Serpihan dilancar berurutan melalui helper gerakan asal, kemudian native hurt pada hentaman. |
| Nanite Swarm | Damage pada perumah melalui Think sendiri; berpindah ketika perumah mati dengan jumlah hayat yang sama. |
| EMP Overload | Countdown, medan elektrik native selama tempoh config. |
| Plasma Incinerator | Countdown, medan api/plasma native selama tempoh config. |

Damage kawasan dibuat enjin melalui `point_hurt`. Tesla dan Nanite menggunakan
`TakeDamageEx` untuk sasaran yang sudah dipilih, tanpa loop mencari semua entiti
untuk penghantaran setiap damage kawasan.

Satu callback damage mengenali sumber CNC sendiri dan menggunakan pecahan 90/10.
Damage lain tidak diskalakan; callback mod sedia ada dirantaikan. Nilai damage
pecahan kecil tidak dibulatkan kepada sifar sebelum callback. Damage final masih
melalui peraturan enjin, kesukaran dan addon yang dipasang.

Laluan `KirinCnCLaunch(player, weaponId)`, ID semua 15 senjata, bootstrap dan config
lama dikekalkan. Tekan Shift kira-kira tiga saat untuk pelancar rawak seperti biasa.

## Pengesahan

- 8 skrip Squirrel berjaya dikompil.
- 44 ujian tingkah laku lulus pada Squirrel 3.2 dengan API enjin tiruan.
- Termasuk timeline lima asal dan sepuluh tambahan, ratio kedua-dua team,
  chain callback, native I/O, slow frame simulasi, cooldown, spawn berulang dan cleanup.
- Struktur VPK, bytes dan CRC setiap fail diperiksa terhadap sumber.
- Tiada ujian rendering, FPS atau sesi L4D2 sebenar dijalankan.

Jalankan ujian sumber dengan `python3 tests/run_cnc_checks.py /path/to/squirrel`.
Kredit asas: Everice / Everember. Tambahan: Kirin.
