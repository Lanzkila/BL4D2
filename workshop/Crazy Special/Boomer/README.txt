CRAZYBOOMER - FULL VSLIB v3.2.0
================================
Addon VPK untuk Boomer sahaja. 75 jenis asal dikekalkan, 8 jenis baharu ditambah.
Kuasa: muntah/bile, aura, gerakan Boomer dan letupan/cloud selepas mati.
Semburan membawa ability jenis Boomer; muntah yang jatuh di lantai mempunyai
sentuhan yang aktif sepanjang tempoh lopak. Particle sedia ada dikekalkan.

PEMASANGAN
1. Matikan atau keluarkan VPK CrazyBoomer versi lama dari addons.
2. Letak CrazyBoomer_VSLib_FULL_v3.1.0.vpk dalam left4dead2/addons/.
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
- Vomit_Ability_Range: jarak kuasa semburan (default 300 unit).
- Vomit_Puddle_Enable: aktifkan sentuhan muntah di lantai (default true).
- Vomit_Puddle_Duration / Radius / Interval: default 6 saat / 64 unit / 0.75 saat.
  Asid/racun menyakitkan; api memberi DMG_BURN; elektrik memberi DMG_SHOCK
  dan tolak; gravity menarik; ais memperlahankan. Boost memberi buff kepada
  Boomer. Jenis asal dengan muntah 'none' tidak diberi damage unsur tambahan.
  Particle_Enable hanya mengawal visual; ability tetap aktif jika visual dimatikan.
- Claw_Ability_Enable: claw biasa Boomer turut mencetuskan kuasa muntah jenisnya.
- Claw_Ability_Cooldown: jarak antara proc claw (default 0.75 saat).
  Damage ability/DOT tidak boleh mencetuskan claw proc berulang.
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

PERUBAHAN 3.2.0 - ABILITIES GAYA SUPERTANK
- Jenis #76 Shield Belly: perisai menyerap damage dan boleh dipecahkan.
- Jenis #77 Reflector Gut: memantulkan sebahagian serangan penembak,
  maksimum 15 damage setiap proc, cooldown 0.55 saat.
- Jenis #78 Alchemist Bile: setiap semburan memilih satu unsur rawak:
  asid, api, kilat, racun, slow, atau graviti.
- Jenis #79 Wither Belly: muntah dan lopak memberi racun serta slow.
- Jenis #80 Bloodlust Belly: pulih HP, speed meningkat bila HP <=50%.
- Jenis #81 Meteor Caller: serangan kawasan api tertunda berhampiran
  survivor dalam jarak 650 unit dan line-of-sight.
- Jenis #82 Fortress Emperor: perisai lebih tebal dan reflect pendek.
- Jenis #83 Horde Caller: panggil horde menggunakan Director dengan cooldown.

- Semua #1-75 asal dikekalkan. Tiada spawn Tank lain, item drop,
  buang senjata survivor, atau aset luar.
- 83 jenis termasuk dalam tier asal; rarity/limit masih menggunakan
  Weight_<tier> dan Limit_<tier> sedia ada.
- 4 config baharu auto-ditambah dalam ems/crazy_boomer_config.txt:
  SuperTank_Abilities_Enable = true    # Hidupkan power baru
  SuperTank_Shield_Multiplier = 1.0     # Tebal perisai (0.1-3)
  SuperTank_Reflect_Multiplier = 0.20   # Nisbah reflect (0-1)
  SuperTank_Skyfall_Damage = 1.0       # Damage meteor (0-2.5)
  Human_Health_76 sehingga Human_Health_83 juga dicipta secara automatik.
- Script console:
  script CrazyBoomer.ListTypes()
  script CrazyBoomer.ForceNextType(76)
  script CrazyBoomerSuperTank.Status()
- Perisai/reflect tamat sendiri, meteor tertunda semak life/round/entity.
- Ujian dalam game L4D2 masih diperlukan; jangan anggap simulasi v3.1
  sudah mengesahkan 8 abiliti baharu.

PERUBAHAN 3.1.0
- Ability menggunakan entiti native point_hurt seperti aliran damage SuperTank.
  Sasaran/life disimpan bagi setiap hurt; tidak bergantung pada _hurtIntent global
  VSLib yang boleh bertindih antara input beberapa player. Tiada rename player.
- ability_use memulakan sentuhan semburan hadapan: event player_now_it menjadi
  sokongan, dan tidak wajib untuk ability. Event bile dan sentuhan dari cast
  yang sama tidak menyebabkan proc damage dua kali.
- Semburan meletakkan lopak pada lantai yang boleh dicapai. Player yang masuk
  kemudian mendapat kuasa elemen melalui sentuhan, bukan snapshot player semasa
  muntah dilepaskan. Tiada hurt bagi player di tingkat atas atau sedang melompat.
- Lokasi/jenis/tempoh visual lopak datang daripada snapshot ability yang sama.
  Lopak kekal selepas Boomer mati hingga tamat tempoh; round end membuangnya.
- Semakan dinding menghalang semburan/lopak menembusi geometri. Had 6 lopak
  bagi satu cast, 32 lopak keseluruhan dan cooldown sentuhan mengawal beban.
  Lopak bertindih daripada Boomer/elemen yang sama tidak menggandakan damage.
- Status membezakan damage queued/confirmed/blocked/failed serta counter
  sentuhan/cast/lopak. Confirmed ialah callback native yang menerima damage,
  bukan sekadar fungsi ability dipanggil. Veto mode/addon masih dihormati.

PERUBAHAN 3.0.1
- Sambung raw player_hurt dan FULL VSLib OnDamage.player; callback SuperTank
  asal dikekalkan. Faktor damage/shield tidak dilangkau atau dikenakan dua kali.
- Watchdog membaiki hook damage yang ditukar oleh addon/mode lain; callback
  mode dan veto damage masih dihormati. Bindings VSLib disegar semula.
- Claw asli mencetuskan ability mengikut jenis Boomer; cooldown dan penjagaan
  damage dalaman mencegah loop. Cast muntah dan terkena damage memancarkan efek.
- Particle kilat/elektrik mempunyai info_particle_target/cpoint1, parenting
  dan Start selepas target sedia. Spawn menggunakan FULL VSLib Utils.SpawnEntity.
- Cooldown FX berasingan mengikut event dan mangsa; spawn tidak menyekat
  muntah serentak terhadap beberapa survivor.
- Visual cloud kekal sepanjang tempoh medan damage; pembersihan life/round
  membuang particle serta control point.
- CrazyBoomer.Status() memaparkan counter hurt/claw/bile/cast, damage dan FX.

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

INTEGRATION API (VERSION 32)
KirinCB_RuntimeReady(), KirinCB_Status(), KirinCB_ForceNextType(id),
KirinCB_ApplyType(entity_or_index,id), KirinCB_ClearForcedType(),
KirinCB_Rescan(), KirinCB_ReloadConfig().
API ini pilihan; VPK memuat dirinya melalui entry addon.

VALIDATION
Semua skrip diperiksa dengan compiler Squirrel 3.1; pack/CRC disahkan.
80 semakan simulasi menggunakan skrip CrazyBoomer dan FULL VSLib sebenar,
dengan API enjin Source dimock: startup, timer hilang, 75 jenis ability,
ghost, spawn, death/respawn, cloud, class swap dan control transfer.
Turut diuji: kod sebenar SuperTank OnDamage.player, native player_hurt, proc
claw/DOT tanpa recursion, mode veto/decorator, control point/parenting particle
dan cloud visual yang kekal sepanjang tempoh damage.
Ujian 3.1.0 turut melaksanakan input point_hurt melalui callback damage dan
player_hurt: cast tanpa event bile, dedupe hit, entrant lopak, 75 profil,
multiplier, intent VSLib lapuk, wall/airborne/tingkat atas, veto dan cleanup.
Belum diuji di dalam L4D2 sebenar. Renderer, navmesh/AI dan susunan addon pada
server sebenar masih perlu disahkan dalam game.

FULL VSLIB
https://github.com/L4D2Scripters/vslib
VSLib 5.0 by LuKeM / Neil-119 and Rayman1103, MIT license.
Notis lesen asal dikekalkan dalam setiap modul rasmi.

RUJUKAN TINGKAH LAKU ABILITY
Super Tanks - Complete Guide:
https://steamcommunity.com/sharedfiles/filedetails/?id=3426565363
Panduan menerangkan kuasa gameplay (asid/api/kilat/ais dan sebagainya).
Implementasi VScript dirujuk daripada SuperTank VPK yang dibekalkan, dan
mekanik serangan diterapkan melalui muntah Boomer.
