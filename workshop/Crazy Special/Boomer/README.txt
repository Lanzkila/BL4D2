CRAZYBOOMER - FULL VSLIB v3.0.0
================================
Addon VPK untuk Boomer sahaja. 75 jenis asal dikekalkan.
Kuasa: muntah/bile, aura, gerakan Boomer dan letupan/cloud selepas mati.

PEMASANGAN
1. Matikan atau keluarkan VPK CrazyBoomer versi lama dari addons.
2. Letak CrazyBoomer_VSLib_FULL_v3.0.0.vpk dalam left4dead2/addons/.
3. Mulakan chapter/map baharu supaya VM VScript dimuat semula.
4. Jika bermain pada dedicated server, pasang VPK pada server yang menjalankan
   permainan; skrip ability berjalan pada host/server.

CONFIG
Dicipta/ditambah secara automatik: left4dead2/ems/crazy_boomer_config.txt
Nilai config lama dikekalkan; tetapan baharu ditambah jika belum ada.

- Human_Health_<id>: HP asas setiap jenis untuk human Boomer.
- Human_Health_Multiply: faktor HP human.
- Bot_Health_Multiply: faktor HP bot (default 1.20). Bot menggunakan HP asas
  dalam VPK; bot tidak mengambil Human_Health_<id>.
- Tier_Health_<tier>: faktor pilihan selepas HP human/bot. Default semuanya 1.0.
- Tier_Power_<tier>: faktor pilihan bagi ability. Default semuanya 1.0.
- Ability_Damage_Multiply: faktor semua damage ability.
- Human_Damage_Taken_Multiply / Bot_Damage_Taken_Multiply: damage masuk.
- Elite_Phases_Enable: fasa mengamuk untuk SSR/SSS/Overload/Hidden.
- Elite_Rage_Health: threshold 50% HP (default 0.50).
- Elite_Final_Health: threshold 20% HP (default 0.20).
- Elite_Shield_Enable: phase 2 menerima 85%, phase 3 menerima 72% damage
  selepas faktor damage masuk. HP tidak diisi semula apabila bertukar phase.
- Elite_Cooldown_Multiply: faktor cooldown aura dalam phase mengamuk.
- Ability_LineOfSight: kuasa kawasan/force tidak menembusi dinding solid.
- Glow_Enable / Particle_Enable: visual menggunakan efek stock L4D2.
- Weight_<tier> / Limit_<tier>: rarity dan had tier untuk auto-random.

Tier: Common 1-15, Rare 16-30, SR 31-40, SSR 41-50, SSS 51-55,
      Variant 56-65, Overload 66-70, Hidden 71-75.

SEMAKAN CONSOLE HOST/SERVER
  script CrazyBoomer.Status()
  script CrazySI.Status()
  script CrazyBoomer.ListTypes()
  script CrazyBoomer.ConfigStatus()
  script CrazyBoomer.DebugVisuals()
  script CrazyBoomer.ReloadConfig()

Ujian manual (sv_cheats diperlukan untuk command spawn):
  sv_cheats 1
  script CrazyBoomer.ForceNextType(61)
  z_spawn_old boomer

ForceNextType hanya memilih jenis Boomer yang lahir seterusnya.
Auto spawn Director dan spawn manual masuk melalui logik yang sama.
Ghost Boomer menunggu sehingga materialize sebelum mendapat ability.

PERUBAHAN 3.0.0
- Betulkan nama pembolehubah `base` dalam config lama: ia kata simpanan
  Squirrel dan menyebabkan file gagal compile, lalu bootstrap berhenti.
- Bundel 9 modul VSLib rasmi lengkap; kod SuperTank yang terselit dalam
  library lama tidak digunakan. Semua folder/laluan vslib kekal huruf kecil.
- Daftar raw engine game events secara terus dan sekali sahaja; scan entiti
  Boomer menjadi fallback apabila event spawn terlepas.
- Bootstrap menunggu scope engine sebenar. Watchdog membaiki timer global
  atau entiti timer yang hilang; timer utama menggunakan KEEPALIVE.
- State menyimpan entiti dan token setiap life. Mati, respawn, bertukar class,
  disconnect dan round end membersihkan ability/glow/slow lama.
- Pertukaran human/bot mengekalkan jenis serta nisbah HP dan mengira semula
  HP menggunakan config pihak yang mengambil alih.
- Definisi jenis disalin untuk setiap Boomer. Chaos/Mirror tidak mengubah
  kuasa Boomer lain atau database asal.
- Bile daripada letupan masih membawa kuasa Boomer walaupun player_death
  sudah berlaku. Callback tertunda tidak mengenai life/round baharu.
- Cloud acid/fire/toxic selepas mati kekal dalam ruang untuk tempohnya dan
  menilai pemain yang masuk kemudian.
- Meteor melepaskan impak apabila Boomer mendarat; Kamikaze benar-benar
  meletup melalui logik kematian Boomer selepas countdown.
- Tier tinggi mempunyai fasa mengamuk; kuasa tambahannya mengikut elemen
  jenis Boomer. HP asas asal tidak diganti dengan HP Tank.
- Precache sebenar 20 particle stock; burst kematian tidak disekat cooldown
  spawn. Tiada asset ring/beam tambahan.

INTEGRATION API (VERSION 30)
KirinCB_RuntimeReady(), KirinCB_Status(), KirinCB_ForceNextType(id),
KirinCB_ApplyType(entity_or_index,id), KirinCB_ClearForcedType(),
KirinCB_Rescan(), KirinCB_ReloadConfig().
API ini pilihan; VPK memuat dirinya melalui entry addon.

VALIDATION
Semua skrip diperiksa dengan compiler Squirrel 3.1; pack/CRC disahkan.
36 semakan simulasi menggunakan skrip CrazyBoomer dan FULL VSLib sebenar,
dengan API enjin Source dimock: startup, timer hilang, 75 jenis ability,
ghost, spawn, death/respawn, cloud, class swap dan control transfer.
Belum diuji di dalam L4D2 sebenar. Renderer, navmesh/AI dan susunan addon pada
server sebenar masih perlu disahkan dalam game.

FULL VSLIB
https://github.com/L4D2Scripters/vslib
VSLib 5.0 by LuKeM / Neil-119 and Rayman1103, MIT license.
Notis lesen asal dikekalkan dalam setiap modul rasmi.
