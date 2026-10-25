# Sumber dan skop v1.9.0

Asas: Lanzkila/BL4D2, commit `32a2c207f2efb1c47c0ae7e849a87392a3427a56`,
`workshop/CnC Super Weapon/scripts/vscripts/cncweapons.nut` dan `cncultilities.nut`.
Sumber kerja sebelum perubahan ialah bundle CnC v1.8.0 yang diterima sebelum ini.

Urutan lima fungsi asal Everice dikekalkan: Cryogeddon, ScudStormStrike,
VacuumImploderStrike, CreateIonCannon, CreateLightningStorm. Pembalut spawn kini
menghasilkan entiti sebenar bagi semua kelas, termasuk point_hurt. Pembalut input
terus menggunakan Hammer I/O enjin, tanpa memintas Hurt/TurnOn ke senarai pemasa.

Penyesuaian asal yang masih diperlukan: tag sumber damage bagi nisbah 90/10,
penjejakan handle untuk round cleanup, Cryoshot hanya memperlahankan/mewarnakan
Team 3, semakan entity invalid dan dua pembetulan handle asap. Utility gerakan
asal masih menggunakan SetOrigin dan sela Think asal; ia bukan scheduler job baharu.

Fail `cncweapons_extra.nut` memuatkan sepuluh fungsi bebas dalam corak yang sama.
`kirin_cnc_native.nut` menyimpan tetapan, pembalut entiti, callback ratio, cleanup
round dan dispatch pilihan senjata. Ia tidak mencipta entity pengawal gameplay,
memanggil AddThinkToEnt atau menjalankan Tick/Jobs untuk serangan.

Modul lama `kirin_cnc_expansion.nut`, `kirin_cnc_advanced.nut`,
`kirin_cnc_assault.nut` dan `kirin_cnc_balance.nut` tidak dimuatkan atau dibungkus.

Laluan startup dan API bridge lama dikekalkan. Versi runtime ialah 190 dan bridge 7.
Tiada fail menu, SMX, SourcePawn atau alias diubah. Tiada commit, push atau GitHub
Actions dijalankan.

Rujukan API utama:

- Valve Developer Community, L4D2 Script Functions (AllowTakeDamage, TakeDamageEx):
  https://developer.valvesoftware.com/wiki/Left_4_Dead_2/Scripting/Script_Functions
- Valve, penambahan Inflictor pada callback damage:
  https://www.l4d.com/blog/post.php?id=78401
- Valve Source SDK 2013, point_hurt native (I/O dan HurtThink):
  https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/pointhurt.cpp

Ujian menggunakan mock, bukan pengganti bukti ujian server sebenar. Pergerakan,
visual, bunyi, kadar FPS dan gabungan addon perlu disahkan dalam game.
