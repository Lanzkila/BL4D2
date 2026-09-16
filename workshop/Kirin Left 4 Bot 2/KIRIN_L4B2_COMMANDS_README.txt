KIRIN L4B2 AI EXTENSION v3.0.1
Build: 2026-09-16

============================================================
1. ISI VPK DAN CARA PASANG
============================================================

VPK ini sudah mengandungi:
- Left 4 Bots 2 asal milik smilzo.
- Left 4 Lib asal milik smilzo.
- Sambungan modular Kirin AI, fitur 01 hingga 100.

Pasang:
1. Letak VPK ini di left4dead2/addons/.
2. Jangan hidupkan salinan Left 4 Bots 2 atau Left 4 Lib lain pada masa sama.
3. Restart game/server.
4. Uji di chat biasa dengan: bots kstatus

TINGKAH LAKU SOLO v3.0.1

- Pemain hidup: default command-driven. Bot menggunakan AI asal L4B2 dan Kirin
  hanya mengekalkan tugasan yang kau arahkan; scheduler Kirin tidak lagi spam
  high-priority move.
- Pemain down/incap/pinned: bot kekal pada AI asal L4B2 supaya rescue normal
  terus berjalan. Mode takeover belum bermula selagi manusia masih boleh diselamatkan.
- Semua manusia mati: Kirin melepaskan movement dan automation asal L4B2 mengambil
  alih secara automatik untuk meneruskan serta cuba menamatkan chapter/map.
- Semasa spectate: command menggunakan pandangan dan posisi bot yang sedang ditonton.
  Jika observer target tiada, bot hidup pertama menjadi anchor.
- Arahan pemain dilindungi: selagi bot mempunyai order pemain, scheduler autonomi
  Kirin tidak dibenarkan menindihnya.

Untuk takeover selepas mati, pastikan setting asal L4B2 `automation = 1`.
Semak state semasa dengan `bots kstatus`: human, human-down atau takeover.

============================================================
2. FORMAT COMMAND CHAT
============================================================

Command Kirin boleh ditulis terus dalam chat tanpa ! atau /:

  bot <command> [parameter]
    Sasaran satu bot yang sedang dipandang; jika tiada, L4B2 cuba memilih bot tersedia.

  bots <command> [parameter]
    Sasaran semua bot yang diurus Kirin, maksimum ikut kirin_max_managed_bots.

  <nama_bot> <command> [parameter]
    Sasaran satu bot berdasarkan nama L4B2. Nama satu perkataan paling selamat digunakan.

Contoh:
  bots regroup
  bot role medic
  coach holdpos 220
  bots kfollow me
  bots tankmode kite
  bots route mode patrol
  bots kpreset balanced

Jenis skop:
- PER-BOT: bot, bots dan nama bot menentukan bot yang menerima arahan.
- GLOBAL: sumber bot tetap perlu ditulis untuk format chat, tetapi perubahan berlaku global.
- ADMIN: hanya akaun pada tahap Admin Left 4 Users boleh menjalankannya.

============================================================
3. SEMUA COMMAND KIRIN (55)
============================================================

COMMAND SISTEM

  khelp [command]                                      GLOBAL
    Tunjuk kumpulan command atau bantuan ringkas bagi satu command.
  kstatus                                               GLOBAL
    Tunjuk versi, jumlah bot/manusia, pecahan role, task terakhir dan mode aktif.
  kdebug [on|off]                                       PER-BOT / ADMIN untuk ubah
    Tanpa parameter: tunjuk state bot terpilih. Admin boleh hidup/matikan log debug.
  kget <setting>                                        GLOBAL
    Baca nilai setting Kirin. Awalan kirin_ boleh dibuang.
  kfind <perkataan>                                     GLOBAL
    Cari semua nama setting Kirin yang mengandungi perkataan itu.
  kset <setting> <nilai>                                GLOBAL, ADMIN
    Ubah setting Kirin dan simpan ke settings.txt. Awalan kirin_ boleh dibuang.
  kreload                                               GLOBAL, ADMIN
    Muat semula settings.txt, profile map semasa dan scheduler Kirin.
  kreset <setting|all>                                  GLOBAL, ADMIN
    Pulihkan satu setting atau semua setting Kirin kepada nilai default.
  kpreset safe|balanced|strong|performance              GLOBAL, ADMIN
    Terap preset siap guna dan simpan setting yang berubah.

COMMAND SQUAD, RESCUE DAN FORMASI

  rescue                                                PER-BOT
    Jalankan rescue coordinator segera pada mangsa paling penting.
  role auto|medic|assault|support|scavenger             PER-BOT
    Tetapkan role manual atau pulangkan bot kepada pembahagian role automatik.
  formation auto|tight|normal|spread                    GLOBAL
    Pilih jarak formasi untuk arahan regroup.
  regroup                                               PER-BOT
    Susun bot terpilih di belakang pemain mengikut formation mode.
  cover                                                 PER-BOT
    Arah bot memberi cover segera dekat pemain.
  guard                                                 PER-BOT
    Jadikan pemain sebagai sasaran bodyguard yang berterusan.
  escort                                                PER-BOT
    Arah bot mengikuti dan mengiring pemain pemberi command.
  squad                                                 PER-BOT
    Kira semula role automatik dan papar status squad.
  focus                                                 PER-BOT
    Fokus entiti yang dipandang atau SI terdekat jika tiada sasaran pandangan.
  retreat                                               PER-BOT
    Cari tanah selamat dan berundur daripada ancaman yang dipandang/terdekat.
  support                                               PER-BOT
    Beri bantuan tembakan segera dekat pemain tanpa guard kekal.

COMMAND COMBAT DAN KESELAMATAN

  tankmode auto|kite|hold|focus                         GLOBAL
    Pilih strategi Tank: automatik, jaga jarak, tahan posisi atau fokus serangan.
  rockguard                                             PER-BOT
    Paksa satu pemeriksaan Tank rock: dodge lintasan dan tembak rock jika selamat.
  witchmode auto|avoid|crown                            GLOBAL
    Pilih cara menghadapi Witch.
  combatmode auto|safe|normal|aggressive                GLOBAL
    Pilih tahap agresif keseluruhan combat Kirin.
  aggression auto|safe|normal|strong                    GLOBAL
    Pilih jarak dan jumlah sasaran untuk target distribution.
  firesafe [on|off]                                     GLOBAL
    Hidup/matikan friendly-fire, explosive dan safe-Molotov bersama-sama.
  throwmode auto|hold|safe|normal|free                  GLOBAL
    Kawal penggunaan throwable oleh bot.

COMMAND ITEM, OBJEKTIF DAN NAVIGASI

  share                                                 PER-BOT
    Minta item sesuai daripada bot untuk mengisi slot pemain yang kosong.
  fetch                                                 PER-BOT
    Pandang item; bot mengambilnya lalu kembali menyerahkan kepada pemain.
  ammo [on|off]                                         GLOBAL
    Kawal reservation ammo pile apabila manusia berdekatan memerlukan ammo.
  weaponlock on|off|rare                                PER-BOT
    Kunci senjata aktif, buka kunci, atau kunci senjata T3 yang dibawa.
  t3mode conserve|normal|free                           GLOBAL
    Kawal penjimatan ammo M60/grenade launcher.
  defib                                                 PER-BOT
    Arah bot yang membawa defibrillator menuju sasaran revive yang sah.
  carriercover                                          PER-BOT
    Tugaskan cover kekal untuk pembawa item objektif.
  objective                                             PER-BOT
    Pandang button, pintu atau entiti map untuk dimasukkan ke interaction queue.
  doorguard [on|off]                                    PER-BOT
    Jaga pintu yang dipandang/terdekat dan buka semula jika rescue memerlukannya.
  interactmode queue|free                               GLOBAL
    Queue menghadkan interaksi objektif kepada satu bot; free guna cara asal.
  unstuck                                               PER-BOT
    Jalankan safe warp ke posisi tanah selamat terakhir atau posisi pemain.

  route record                                          PER-BOT
    Padam marker memori lama dan mula rakaman route.
  route mark                                            PER-BOT
    Tambah posisi pemain sekarang sebagai marker yang disahkan selamat.
  route undo                                            PER-BOT
    Buang marker terakhir.
  route status                                          PER-BOT
    Tunjuk jumlah marker, status rakaman dan route mode.
  route save                                            GLOBAL, ADMIN
    Simpan route map ke fail runtime.
  route load                                            GLOBAL
    Muat route map semasa dari fail runtime.
  route play                                            PER-BOT
    Beri semua marker sebagai queue goto kepada bot terpilih.
  route mode once|loop|patrol                           GLOBAL
    once berhenti di hujung; loop ulang arah sama; patrol ulang pergi-balik.
  route stop                                            GLOBAL
    Hentikan rakaman dan semua pengulangan route Kirin.
  route clear                                           GLOBAL, ADMIN
    Bersihkan marker memori dan bot route aktif.

COMMAND TAKTIK 51-75

  holdpos [radius|off]                                  PER-BOT
    Simpan posisi setiap bot sebagai kawasan tahan. Default radius ikut setting.
  guardpoint [off]                                      PER-BOT
    Pandang lokasi; bot bergerak ke sana dan mempertahankan kawasan itu.
  kfollow <me|nama_pemain|off>                          PER-BOT
    Ikut pemain manusia tertentu dengan pemantauan leash Kirin.
  fallback                                              PER-BOT
    Kembali melalui high-priority move ke tanah selamat terakhir.
  emergency                                             PER-BOT
    Batalkan semua task bot dan terus regroup di sekitar pemain.
  aipause                                               PER-BOT
    Pause AI L4B2 bagi bot terpilih dan tandakan pause manual Kirin.
  airesume                                              PER-BOT
    Sambung semula AI; tetap boleh digunakan jika setting pause sudah dimatikan.
  finalemode off|auto|hold|escape                       GLOBAL
    Pilih tindakan formasi ketika finale atau escape vehicle sudah tersedia.

COMMAND OPERASI 76-100

  ping [auto|enemy|item|location|clear]                 PER-BOT
    Tanda pandangan selama 12 saat. Auto mengenal pasti musuh, item atau lokasi.
  orders                                                PER-BOT
    Papar current order, priority dan sehingga lapan queued order setiap bot.
  priority [0-9|up|down]                                PER-BOT
    Ubah priority current order; tanpa parameter menaikkannya satu tahap.
  skiporder                                             PER-BOT
    Batalkan current order sahaja dan teruskan order queue seterusnya.
  leader [me|nama_pemain|off]                           GLOBAL
    Pilih manusia sebagai pusat cohesion/formasi; off kembali kepada auto.
  leash [jarak]                                         GLOBAL
    Baca atau ubah jarak maksimum bot daripada leader, 200 hingga 5000 unit.
  nogo add [radius]                                     GLOBAL
    Tambah kawasan larangan pada lokasi yang dipandang.
  nogo list                                             GLOBAL
    Senaraikan nombor, radius dan posisi no-go dalam sesi semasa.
  nogo remove <nombor>                                  GLOBAL
    Buang satu kawasan no-go.
  nogo clear                                            GLOBAL
    Buang semua kawasan no-go sesi semasa.
  singlefile [on|off]                                   GLOBAL
    Hidup/matikan susunan satu baris automatik ketika nav area sempit.

============================================================
4. COMMAND ASAL LEFT 4 BOTS 2
============================================================

Semua command bot asal di bawah masih tersedia dalam chat tanpa simbol dengan
format bot/bots/nama_bot. Command bertanda [KIRIN+] mendapat pemeriksaan tambahan
tetapi fungsi asalnya masih dikekalkan.

Ketika pemain mati, 20 command native berikut menggunakan bot yang sedang ditonton
sebagai anchor pandangan/posisi: cancel, carry, come, deploy, destroy, follow, goto,
heal, hurry, lead, lock, move, scavenge, tempheal, throw, use, usereset, wait, warp
dan witch. Give/swap kekal native kerana pemain mati tidak boleh menerima item.

ADMIN ASAL

  die                                                   ADMIN
    Bot terpilih mati serta-merta. Setting die_humans_alive asal masih dihormati.
  dump                                                  ADMIN
    Cetak semua state AI L4B2 bot terpilih ke console untuk diagnosis.
  pause                                                 ADMIN
    Paksa bot memasuki pause AI asal untuk tujuan diagnosis.

USER ASAL

  automation [current|all|stop]
    current menjalankan task automation semasa; all sambung task berikutnya;
    stop menghentikan automation. Gunakan sumber bots untuk hasil konsisten.
  cancel [current|<ordertype>|orders|defib|all]          [KIRIN+]
    current batal order semasa; nama order membatalkan jenis itu; orders batal
    semua order queue; defib batal task defib; all/kosong batal semua tindakan.
    Kirin juga membersihkan assignment guard/fetch/follow/route berkaitan.
  carry
    Pandang gnome, gascan, cola atau item boleh bawa; bot ambil dan pegang.
  come
    Alias kepada goto me; bot menuju posisi pemain ketika command diberi.
  deploy                                                [KIRIN+]
    Ambil dan pasang upgrade ammo pack yang dipandang, atau pasang pack inventori.
    Kirin menolak lokasi berbahaya jika safe deploy aktif.
  destroy
    Pandang gascan objektif; bot bergerak dan menembaknya untuk membuka barricade.
  follow [me|nama_survivor]
    Tambah order mengikuti pemain pemberi command atau survivor tertentu.
  give
    Bot pertama sesuai memberi satu item pills/throwable/medkit jika slot pemain kosong.
  goto [me|nama_survivor]
    Tanpa target menuju titik pandangan; target/me menuju posisi survivor tersebut.
  heal [me|nama_survivor|nama_bot]
    Bot menggunakan medkit pada diri sendiri atau survivor yang ditentukan.
  hurry
    Batalkan tindakan semasa dan biar vanilla AI bergerak segera selama hurry_time.
  lead
    Bot memimpin mengikut flow route map.
  lock [off]                                            [KIRIN+]
    Bot menembak sasaran yang sama dengan commander; parameter apa pun mematikan lock.
    Berguna untuk boss scripted/custom entity yang biasanya tidak dipilih AI.
  move
    Alias asal kepada cancel all.
  scavenge [start|stop]                                 [KIRIN+]
    Tanpa parameter: ambil/pour item scavenge yang dipandang. start/stop mengawal
    proses scavenge global. Kirin tambah pause/resume apabila ancaman terlalu dekat.
  swap
    Tukar item slot pills/throwable/medkit yang dipegang pemain dengan bot dipandang.
  tempheal
    Bot menggunakan pain pills atau adrenaline yang dibawanya.
  throw [item]                                          [KIRIN+]
    Bot melontar throwable ke titik pandangan, opsyen ditapis mengikut jenis item.
    Kirin menolak titik yang membahayakan survivor jika fire safety aktif.
  use                                                   [KIRIN+]
    Bot menggunakan item, button, pintu atau entity yang dipandang. Kirin memasukkan
    button/finale/door ke queue apabila interactmode=queue.
  usereset
    Buang senjata yang dipaksa melalui order use dan kembali kepada preference asal.
  wait [here|there]
    Kosong: tahan posisi bot; here: tahan posisi pemain; there: tahan titik pandangan.
  warp [here|there|move]                                [KIRIN+]
    here/kosong ke pemain; there ke titik pandangan; move ke MOVE target bot.
    Kirin mengesahkan nav area dan tanah sebelum teleport.
  witch
    Pandang Witch; bot cuba melaksanakan order membunuh Witch tersebut.

COMMAND UTILITI ASAL DENGAN TRIGGER !l4b

  !l4b help [command]
    Tunjuk command asal/Kirin yang didaftarkan dan bantuan ringkasnya.
  !l4b botselect [nama_bot]
    Pilih bot untuk arahan vocalizer seterusnya; tanpa nama memilih bot dipandang.
  !l4b settings <nama> [nilai]                          ADMIN
    Baca/ubah setting asal L4B2. Ini antaramuka asal, berbeza daripada kset Kirin.
  !l4b findsettings <perkataan>                         ADMIN
    Cari nama setting asal L4B2.
  !l4b reloadweapons [all|nama_bot]                     ADMIN
    Muat semula fail weapon preference untuk semua atau satu bot.

Nota: semua command bot juga boleh dipanggil melalui format asal
!l4b <bot|bots|nama_bot> <command> [parameter]. Untuk parameter Kirin berbilang
perkataan, chat tanpa simbol yang diterangkan pada Bahagian 2 paling mudah.

============================================================
5. KATALOG FITUR KIRIN 01-100
============================================================

  01. Rescue coordinator — kirin_rescue_coordinator; command rescue.
  02. Priority pinned/hanging/B&W/incap — kirin_victim_priority.
  03. Role Medic/Assault/Support/Scavenger — kirin_role_system; command role.
  04. Formasi tight/normal/spread — kirin_formation_system; formation/regroup.
  05. Pembahagian sasaran SI — kirin_target_distribution; command focus.
  06. Tank safe-position kiting — kirin_tank_kiting; command tankmode.
  07. Share item kepada pemain kritikal — kirin_auto_share_critical; share.
  08. Perlindungan friendly fire bot — kirin_friendly_fire_safety; firesafe.
  09. Keselamatan explosive — kirin_explosive_safety; firesafe.
  10. Fetch dan delivery chain — kirin_fetch_delivery; fetch.
  11. Regroup/cover/rescue/focus/retreat squad commands — kirin_squad_coordinator.
  12. Pengurusan sehingga 16 bot secara default — kirin_max_managed_bots.
  13. Helper objektif custom map — kirin_objective_helper; objective.
  14. Adaptive aggression — kirin_adaptive_aggression; aggression.
  15. Status dan debug report — kirin_status_debug; kstatus/kdebug.
  16. Rescue mengikut class/role — kirin_class_rescue.
  17. Cover semasa revive/heal/objektif — kirin_auto_cover.
  18. Escort manusia yang terpisah — kirin_separation_escort.
  19. Tank-rock defender — kirin_rock_defender; rockguard.
  20. Hanya sasaran Tank retreat, bot lain support — kirin_tank_aggro.
  21. Cari jalan keluar sudut pelbagai arah — kirin_corner_escape.
  22. Witch stealth/flashlight avoidance — kirin_witch_stealth; witchmode.
  23. Tingkah laku mengikut jarak senjata — kirin_weapon_range.
  24. Tactical reload di luar combat — kirin_tactical_reload.
  25. Melee step-back — kirin_melee_stepback.
  26. Ramalan Hunter/Jockey — kirin_pounce_prediction.
  27. Charger split dodge — kirin_charger_split_dodge.
  28. Smoker rescue reposition — kirin_smoker_reposition.
  29. Bodyguard survivor kritikal — kirin_bodyguard; guard.
  30. Fire support dekat manusia — kirin_human_fire_support; support.
  31. Throwable coordinator — kirin_throwable_coordinator; throwmode.
  32. Penjimatan throwable selepas horde — bridge kepada pemeriksaan horde L4B2 asal.
  33. Safe Molotov target — kirin_safe_molotov; firesafe.
  34. Reservation ammo pile untuk manusia — kirin_ammo_reservation; ammo.
  35. Auto lock senjata rare/T3 — kirin_rare_weapon_lock.
  36. Personal weapon lock — kirin_personal_weapon_lock; weaponlock.
  37. Penjimatan ammo T3 — kirin_t3_conservation; t3mode.
  38. Defib movement dan cover chain — kirin_defib_chain; defib.
  39. Automatic item sharing — kirin_auto_item_share.
  40. Reservation item untuk manusia — kirin_human_item_reservation.
  41. Safe upgrade-pack deployment — kirin_safe_deploy; deploy.
  42. Cover pembawa objektif — kirin_carrier_cover; carriercover.
  43. Scavenge emergency pause/resume — kirin_scavenge_emergency.
  44. Door guard — kirin_door_guard; doorguard.
  45. Smart door reopen untuk rescue — kirin_smart_door_reopen.
  46. Interaction queue button/elevator/door — kirin_interaction_queue; interactmode.
  47. Cliff validation — kirin_cliff_safety.
  48. Unstuck tiga tahap — kirin_unstuck_stages; unstuck.
  49. Nav/ground validated warp — kirin_safe_warp; warp.
  50. Route recorder/playback per map — kirin_route_recorder; route.
  51. Hold kawasan dengan radius — kirin_hold_position; holdpos.
  52. Pertahankan titik pandangan — kirin_guard_point; guardpoint.
  53. Ikut manusia tertentu — kirin_follow_human; kfollow.
  54. Kembali ke posisi selamat terakhir — kirin_fallback_position; fallback.
  55. Batalkan task dan regroup kecemasan — kirin_emergency_regroup; emergency.
  56. Pause/resume AI per bot — kirin_ai_pause_control; aipause/airesume.
  57. Rescue beberapa mangsa serentak — kirin_multi_rescue.
  58. Ganti rescuer yang tidak maju — kirin_rescue_timeout.
  59. Cover sehingga revive/heal/use selesai — kirin_action_cover.
  60. Kekalkan minimum medkit/defib pasukan — kirin_min_team_utility.
  61. Preference senjata mengikut role — kirin_role_weapon_preference.
  62. Berjarak daripada Boomer dekat — kirin_boomer_spacing.
  63. Dodge acid dengan memori hazard pendek — kirin_acid_memory.
  64. Ramalan lane Charger — kirin_charger_lane_prediction.
  65. Dodge trajektori Tank rock — kirin_rock_trajectory_dodge.
  66. Semak survivor pada line of fire — kirin_line_of_fire_safety.
  67. Jarak selamat gascan/prop explosive — kirin_prop_hazard_safety.
  68. Ring jarak bot sekitar Tank — kirin_tank_spacing_ring.
  69. Formasi finale/escape — kirin_finale_mode; finalemode.
  70. Tunggu pasukan sebelum elevator — kirin_elevator_team_wait.
  71. Koordinasi masuk saferoom — kirin_saferoom_coordinator.
  72. Role carrier/guard/pourer semasa scavenge — kirin_scavenge_roles.
  73. Ganti bot jika interaksi gagal — kirin_interaction_fallback.
  74. Auto-load, loop dan patrol route — kirin_route_automation; route mode.
  75. Scheduler menyesuaikan beban bot — kirin_adaptive_scheduler.
  76. Ping musuh/item/lokasi — kirin_ping_system; ping.
  77. Lihat current dan queued orders — kirin_order_inspector; orders.
  78. Ubah priority order — kirin_order_priority; priority.
  79. Langkau current order — kirin_order_skip; skiporder.
  80. Anti-spam command per pemain — kirin_command_cooldown.
  81. Pilih manusia sebagai leader — kirin_human_leader; leader.
  82. Had jarak bot daripada leader — kirin_leash_system; leash.
  83. Tambah kawasan no-go — kirin_nogo_system; nogo add.
  84. List/remove/clear no-go — kirin_nogo_system; nogo list/remove/clear.
  85. Queue bot pada ladder — kirin_ladder_queue.
  86. Single-file dalam corridor sempit — kirin_singlefile; singlefile.
  87. Jarak bot ketika keluar elevator — kirin_elevator_exit_spacing.
  88. Auto-regroup selepas teleport/transisi — kirin_transition_regroup.
  89. Cegah squad pecah di route fork — kirin_route_fork_cohesion.
  90. Pulihkan cohesion selepas hilang line of sight — kirin_los_cohesion.
  91. Defensive perimeter dekat survivor down — kirin_downed_perimeter.
  92. Last-survivor emergency behavior — kirin_last_survivor_mode.
  93. Satu bot sahaja menuntut satu pickup — kirin_pickup_arbitration.
  94. Had duplicate utility item — kirin_duplicate_item_limit.
  95. Tukar senjata ikut SI dan jarak — kirin_enemy_weapon_switch.
  96. Tukar secondary ketika ammo primary rendah — kirin_low_ammo_secondary.
  97. SI callout di chat dengan cooldown — kirin_si_callouts.
  98. Profile setting berasingan bagi setiap map — kirin_map_profiles.
  99. Watchdog pause subsystem yang berulang kali error — kirin_watchdog.
 100. Preset safe/balanced/strong/performance — kirin_presets; kpreset.

============================================================
6. SEMUA SETTING KIRIN (162)
============================================================

Semua setting di bawah dimuat dan disimpan melalui:
  ems/left4bots2/cfg/settings.txt

Untuk setting 0/1: 1=hidup, 0=mati. kset juga menerima on/off, true/false,
atau yes/no untuk setting integer. Unit jarak ialah Source units; masa ialah saat.
Mode yang tidak dikenali ditolak, manakala nilai tuning kritikal dihadkan ke julat
selamat apabila diubah melalui kset.

SETTING TERAS

  kirin_enable = 1 — master switch Kirin tanpa mematikan L4B2 asal.
  kirin_think_interval = 0.25 — sela scheduler; kset mengehadkan 0.10-2.0 saat.
  kirin_chat_feedback = 1 — paparkan keputusan/warning command dalam chat.
  kirin_debug = 0 — tulis log diagnosis Kirin.
  kirin_max_managed_bots = 16 — had bot Kirin; kset mengehadkan 1-32.
  kirin_command_driven = 1 — default stabil: Kirin bergerak hanya bagi command/state eksplisit.
  kirin_solo_takeover = 1 — serah semua movement kepada automation asal apabila manusia mati.
  kirin_spectator_commands = 1 — guna bot yang ditonton sebagai anchor command selepas mati.

TOGGLE FITUR 01-15

  kirin_rescue_coordinator = 1 — pilih dan arah rescuer.
  kirin_victim_priority = 1 — susun mangsa ikut tahap kecemasan.
  kirin_role_system = 1 — role automatik/manual.
  kirin_formation_system = 1 — regroup mengikut formasi.
  kirin_target_distribution = 1 — agihkan SI antara bot.
  kirin_tank_kiting = 1 — gerakan taktikal Tank.
  kirin_auto_share_critical = 1 — share automatik kepada manusia kritikal.
  kirin_friendly_fire_safety = 1 — batalkan damage bot kepada survivor.
  kirin_explosive_safety = 1 — semak lokasi throw/deploy.
  kirin_fetch_delivery = 1 — lengkapkan ambil-dan-hantar item.
  kirin_squad_coordinator = 1 — master koordinasi role/rescue/share.
  kirin_objective_helper = 1 — objective command map umum.
  kirin_adaptive_aggression = 1 — pilih aggression ikut keadaan squad.
  kirin_status_debug = 1 — benarkan status/debug report.

TOGGLE FITUR 16-33

  kirin_class_rescue = 1 — assault lawan attacker; medic untuk revive.
  kirin_auto_cover = 1 — cari bot support bagi cover.
  kirin_separation_escort = 1 — escort manusia yang jauh.
  kirin_rock_defender = 1 — pilih bot menembak Tank rock.
  kirin_tank_aggro = 1 — kenal pasti sasaran Tank.
  kirin_corner_escape = 1 — cuba arah sisi ketika berundur.
  kirin_witch_stealth = 1 — flashlight off/undur dekat Witch.
  kirin_weapon_range = 1 — elak senjata jarak jauh terlalu dekat musuh.
  kirin_tactical_reload = 1 — reload clip rendah di luar combat.
  kirin_melee_stepback = 1 — beri ruang pendek semasa melee.
  kirin_pounce_prediction = 1 — ramal gerakan Hunter/Jockey.
  kirin_charger_split_dodge = 1 — bahagi dodge kiri/kanan.
  kirin_smoker_reposition = 1 — bergerak jika rescue LOS terhalang.
  kirin_bodyguard = 1 — cover manusia kritikal.
  kirin_human_fire_support = 1 — serang SI dekat manusia.
  kirin_throwable_coordinator = 1 — kawal throwable global.
  kirin_safe_molotov = 1 — cegah Molotov dekat survivor.

TOGGLE FITUR 34-50

  kirin_ammo_reservation = 1 — reserve ammo untuk manusia.
  kirin_rare_weapon_lock = 1 — kekalkan T3 yang dibawa.
  kirin_personal_weapon_lock = 1 — benarkan weaponlock.
  kirin_t3_conservation = 1 — sekat T3 tanpa ancaman serius.
  kirin_defib_chain = 1 — command/chain defib.
  kirin_auto_item_share = 1 — pemeriksaan share berkala.
  kirin_human_item_reservation = 1 — reserve meds/throwable.
  kirin_safe_deploy = 1 — semak ancaman sebelum deploy.
  kirin_carrier_cover = 1 — cover pembawa objektif.
  kirin_scavenge_emergency = 1 — pause scavenge dekat SI.
  kirin_door_guard = 1 — state penjaga pintu.
  kirin_smart_door_reopen = 1 — buka pintu jika rescue perlu.
  kirin_interaction_queue = 1 — objective use satu demi satu.
  kirin_cliff_safety = 1 — cegah move ke drop tidak selamat.
  kirin_unstuck_stages = 1 — jump/re-path/safe-warp.
  kirin_safe_warp = 1 — nav/ground validation bagi warp.
  kirin_route_recorder = 1 — rekod marker route.

TOGGLE/MODE FITUR 51-75

  kirin_hold_position = 1 — holdpos dan radius.
  kirin_guard_point = 1 — guardpoint.
  kirin_follow_human = 1 — kfollow dan follow monitor.
  kirin_fallback_position = 1 — fallback ke tanah selamat.
  kirin_emergency_regroup = 1 — emergency cancel/regroup.
  kirin_ai_pause_control = 1 — benarkan aipause; airesume tetap tersedia.
  kirin_multi_rescue = 1 — beberapa rescue serentak.
  kirin_rescue_timeout = 1 — ganti rescuer tanpa kemajuan.
  kirin_action_cover = 1 — cover revive/heal/use.
  kirin_min_team_utility = 1 — selaras minimum medkit/defib L4B2.
  kirin_role_weapon_preference = 1 — calon pickup ikut role.
  kirin_boomer_spacing = 1 — gerak keluar radius Boomer.
  kirin_acid_memory = 1 — ingat kawasan acid.
  kirin_charger_lane_prediction = 1 — semak lane Charger.
  kirin_rock_trajectory_dodge = 1 — dodge trajektori Tank rock.
  kirin_line_of_fire_safety = 1 — jangan fokus melalui survivor.
  kirin_prop_hazard_safety = 1 — jauh daripada prop explosive.
  kirin_tank_spacing_ring = 1 — julat minimum/maksimum Tank.
  kirin_finale_mode = "auto" — off|auto|hold|escape.
  kirin_elevator_team_wait = 1 — tunggu squad dekat elevator.
  kirin_saferoom_coordinator = 1 — masuk checkpoint bersama.
  kirin_scavenge_roles = 1 — carrier/guard/pourer behavior.
  kirin_interaction_fallback = 1 — cuba bot lain selepas timeout.
  kirin_route_automation = 1 — auto-load/loop/patrol route.
  kirin_adaptive_scheduler = 1 — ubah sela ikut jumlah bot.

TOGGLE FITUR 76-100

  kirin_ping_system = 1 — ping enemy/item/location.
  kirin_order_inspector = 1 — orders report.
  kirin_order_priority = 1 — ubah priority order.
  kirin_order_skip = 1 — skiporder.
  kirin_command_cooldown = 1 — tapis spam command.
  kirin_human_leader = 1 — manusia sebagai pusat squad.
  kirin_leash_system = 1 — tarik bot melepasi leash.
  kirin_nogo_system = 1 — urus/elak no-go zone.
  kirin_ladder_queue = 1 — tahan bot dekat ladder sibuk.
  kirin_singlefile = 1 — satu baris pada nav sempit.
  kirin_elevator_exit_spacing = 1 — pecah kelompok keluar elevator.
  kirin_transition_regroup = 1 — semak teleport/transisi.
  kirin_route_fork_cohesion = 1 — kembali jika salah fork.
  kirin_los_cohesion = 1 — pulih LOS selepas timeout.
  kirin_downed_perimeter = 1 — cover perimeter mangsa down.
  kirin_last_survivor_mode = 1 — behavior survivor terakhir.
  kirin_pickup_arbitration = 1 — satu claim per pickup.
  kirin_duplicate_item_limit = 1 — had utility duplicate.
  kirin_enemy_weapon_switch = 1 — tukar senjata ikut SI/jarak.
  kirin_low_ammo_secondary = 1 — secondary apabila ammo rendah.
  kirin_si_callouts = 1 — SI termasuk Tank callout dengan cooldown.
  kirin_map_profiles = 1 — override setting per map.
  kirin_watchdog = 1 — backoff subsystem error.
  kirin_presets = 1 — benarkan kpreset.

TUNING DAN MODE ASAS

  kirin_rescue_range = 1600 — jarak maksimum rescuer.
  kirin_rescue_use_range = 105 — jarak mula USE revive.
  kirin_cover_range = 700 — radius carian SI untuk cover.
  kirin_separation_range = 900 — jarak manusia dianggap terpisah.
  kirin_bodyguard_range = 360 — jarak follow bodyguard.
  kirin_tank_safe_range = 650 — jarak sasaran Tank mula kite.
  kirin_tank_danger_range = 330 — jarak Tank sangat dekat.
  kirin_throw_safe_radius = 320 — radius larangan throwable.
  kirin_cliff_probe_depth = 180 — kedalaman probe tanah/drop.
  kirin_unstuck_stage_time = 2.5 — sela tahap unstuck.
  kirin_share_health = 35 — ambang health+buffer auto share.
  kirin_formation_mode = "normal" — auto|tight|normal|spread.
  kirin_aggression_mode = "auto" — auto|safe|normal|strong.
  kirin_tank_mode = "auto" — auto|kite|hold|focus.
  kirin_witch_mode = "auto" — auto|avoid|crown.
  kirin_combat_mode = "auto" — auto|safe|normal|aggressive.
  kirin_throw_mode = "auto" — auto|hold|safe|normal|free.
  kirin_t3_mode = "conserve" — conserve|normal|free.
  kirin_interact_mode = "queue" — queue|free.

TUNING FITUR 51-100

  kirin_hold_radius = 180 — radius default holdpos.
  kirin_guard_radius = 260 — radius guardpoint.
  kirin_rescue_max_bots = 3 — maksimum rescue serentak.
  kirin_rescue_timeout_seconds = 7.0 — masa tanpa kemajuan rescuer.
  kirin_team_min_medkits = 1 — minimum medkit pasukan.
  kirin_team_min_defibs = 1 — minimum defib pasukan.
  kirin_boomer_safe_radius = 275 — radius elak Boomer.
  kirin_acid_memory_seconds = 2.5 — tempoh memori acid.
  kirin_acid_safe_radius = 220 — radius dodge acid.
  kirin_charger_lane_width = 190 — separuh lebar lane Charger.
  kirin_rock_dodge_radius = 230 — radius dodge rock diramal.
  kirin_line_of_fire_width = 58 — lebar koridor tembakan.
  kirin_prop_hazard_radius = 320 — radius prop explosive.
  kirin_tank_ring_min = 430 — jarak minimum Tank.
  kirin_tank_ring_max = 820 — jarak maksimum mode focus.
  kirin_elevator_wait_radius = 600 — radius squad sebelum elevator.
  kirin_saferoom_wait_radius = 850 — radius tarik bot checkpoint.
  kirin_route_mode = "once" — once|loop|patrol.
  kirin_command_cooldown_seconds = 0.25 — sela command per pemain.
  kirin_leash_distance = 900 — jarak maksimum daripada leader.
  kirin_nogo_radius = 240 — radius default no-go.
  kirin_nogo_max_zones = 32 — jumlah maksimum no-go.
  kirin_ladder_spacing = 180 — radius queue ladder.
  kirin_singlefile_spacing = 115 — jarak bot dalam baris.
  kirin_elevator_exit_spacing_units = 135 — offset keluar elevator.
  kirin_transition_regroup_distance = 1350 — jarak regroup selepas transisi.
  kirin_route_fork_distance = 850 — jarak dianggap salah fork.
  kirin_los_timeout_seconds = 5.0 — timeout hilang pandangan.
  kirin_downed_perimeter_radius = 310 — radius cover mangsa down.
  kirin_last_survivor_health = 45 — ambang retreat survivor terakhir.
  kirin_pickup_claim_seconds = 6.0 — tempoh claim pickup.
  kirin_duplicate_item_max = 2 — had utility jenis sama.
  kirin_low_ammo_percent = 12.0 — ambang ammo primary.
  kirin_si_callout_cooldown = 4.0 — sela callout entity sama.
  kirin_scheduler_busy_bots = 8 — ambang bot bagi beban tinggi.
  kirin_scheduler_busy_multiplier = 1.5 — pengganda sela ketika sibuk.
  kirin_watchdog_fail_limit = 3 — error sebelum subsystem dipause.
  kirin_watchdog_backoff_seconds = 15.0 — masa rehat watchdog.

Contoh setting:
  bots kget rescue_range
  bots kset rescue_range 1800
  bots kset command_cooldown_seconds 0.40
  bots kset friendly_fire_safety off
  bots kset route_mode patrol
  bots kreset think_interval

============================================================
7. PROFILE MAP, ROUTE DAN PRESET
============================================================

Route runtime:
  ems/left4bots2/cfg/kirin_route_<mapname>.txt

Profile map runtime:
  ems/left4bots2/cfg/kirin_profile_<mapname>.txt

Contoh isi profile map:
  kirin_formation_mode = "tight"
  kirin_leash_distance = 650
  kirin_singlefile = 1
  kirin_route_mode = "patrol"

Hanya key yang wujud dalam KirinL4B2Defaults diterima daripada profile map.
Gunakan bots kreload selepas mengedit profile ketika map sedang berjalan.

Preset:
- safe: keselamatan, jarak dan conservation paling ketat.
- balanced: pulihkan semua 162 setting Kirin kepada default dokumen ini.
- strong: combat lebih agresif, focus Tank dan T3 bebas.
- performance: scheduler lebih ringan dan beberapa scan tambahan dimatikan.

============================================================
8. PRESTASI DAN PEMULIHAN
============================================================

- Semua fitur Kirin menggunakan satu timer utama bernama KirinL4B2_Main.
- Coordination, combat, navigation, tactics dan operations mempunyai throttle sendiri.
- Scheduler adaptive melambatkan scan tambahan apabila jumlah bot mencapai ambang.
- Pickup menggunakan claim dan interaction menggunakan queue/fallback; bukan timer per bot.
- Watchdog pause hanya subsystem yang berulang error, kemudian mencuba semula.
- Scheduler dan state pause Kirin dimulakan semula dengan selamat selepas retry round.
- Default maksimum ialah 16 bot. Naikkan hanya jika server mampu menanggungnya.
- Jika bot kelihatan beku selepas setting pause diubah, gunakan: bots airesume
- Jika bot perlu habiskan map selepas kau mati, kekalkan setting asal `automation = 1`.
- Untuk AI Kirin autonomi lama, `bots kset command_driven off`; order pemain masih
  menghentikan scheduler Kirin sementara order itu aktif.
- Untuk konfigurasi default: bots kpreset balanced
- Untuk server lemah: bots kpreset performance

============================================================
9. RELEASE NOTES v3.0.1
============================================================

- Pulihkan rasa AI asal L4B2 ketika pemain solo masih hidup.
- Tambah state human, human-down dan takeover tanpa mengganggu rescue pemain down.
- Apabila semua manusia mati, task automation asal L4B2 mengambil alih map.
- Cegah scheduler Kirin menindih current/queued order milik pemain.
- Sokong command spectator melalui bot yang sedang ditonton.
- Betulkan escort, regroup, cover, focus, retreat, warp dan command berasaskan
  pandangan supaya tidak lagi menggunakan posisi mayat pemain.
- Kekalkan semua fitur Kirin 01-100, command asal L4B2 dan 162 setting.

END OF README
