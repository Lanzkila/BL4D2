# Kirin Menu 2.0 — Safezone Special 1–52 + Core Effect C0–C35

Versi: `73.68.30.22.5.6.0.18-Special52-MarksBuiltIn-L4B2KirinMenu`

## Ringkasan versi ini

- Semua 52 Special Safezone berada dalam Kirin Menu.
- Core Effect v1.0 lengkap dari C0 hingga C35. C26 sengaja kekal `Reserved` kerana tidak dipilih.
- Saved Marks, Auto Load dan Random Safezone sudah digabung terus ke Kirin Menu.
- Runtime hanya memakai **satu plugin `.smx`**.
- Fail `.inc` dalam folder `scripting` cuma diperlukan kalau mahu compile source sendiri.
- Data mark lama terus memakai lokasi yang sama dan tidak dipadam.
- Senarai preset sudah diaudit: nama, profil dasar dan mekanik utama tidak diduplikasi.

## Keperluan

- Left 4 Dead 2 dedicated server.
- SourceMod 1.12.0.7239 atau versi serasi.
- SDKTools dan SDKHooks.
- Left 4 DHooks.
- DHooks extension yang diperlukan oleh Left 4 DHooks.

L4DToolZ tidak diperlukan oleh sistem Safezone ini. Ia hanya diperlukan jika server juga mahu membuka had slot pemain sebenar.

## Cara pasang

1. Matikan server atau tukar map sebelum mengganti plugin besar ini.
2. Padam atau pindahkan plugin Kirin Menu lama dari `addons/sourcemod/plugins` supaya dua versi tidak dimuat serentak.
3. **Padam plugin lama `Kirin_Safezone_Marks_Random.smx`** jika masih ada. Fungsinya sekarang sudah built-in.
4. Salin folder `addons` daripada pakej ini ke folder utama server L4D2.
5. Hidupkan server semula, kemudian semak dengan `sm plugins list`.
6. Buka Kirin Menu menggunakan `sm_menu`, lalu pilih `Safezone 2.0`.

Untuk reload ketika server sedang hidup:

```text
sm plugins unload Kirin_Menu_2.0_Special52
sm plugins load Kirin_Menu_2.0_Special52
```

Jangan jalankan versi lama dan versi ini bersama-sama kerana menu, timer dan command boleh didaftarkan dua kali.

## Command Safezone dan Marks

| Command | Akses | Fungsi |
|---|---:|---|
| `sm_menu` | Semua pemain | Membuka Kirin Menu utama. |
| `sm_spm` | Admin Slay | Membuka Kirin Menu melalui command admin. |
| `sm_kszmarks` | Admin Slay | Membuka menu Saved Marks / Auto / Random built-in. |
| `sm_kszmark` | Admin Slay | Menyimpan mark pada posisi sendiri. |
| `sm_kszmarkaim` | Admin Slay | Menyimpan mark pada lantai yang sedang dibidik. |
| `sm_kszrandom` | Admin Slay | Menjalankan Random Safezone memakai saved mark. |
| `sm_moriastatus` | Admin Slay | Menunjukkan status teknikal Moria, jumlah ancaman dan kiraan pembetulan boundary. |

Command `sm_...` boleh digunakan melalui console. Bentuk chat standard SourceMod ialah `!menu`, `!kszmarks`, `!kszmark`, `!kszmarkaim` dan `!kszrandom` jika chat trigger server tidak diubah.

## Saved Marks / Auto / Random built-in

- Maksimum 64 mark untuk setiap map.
- Data disimpan mengikut nama map di:
  `addons/sourcemod/data/kirin/safezone_marks/<nama_map>.cfg`
- Setiap mark menyimpan koordinat, Core, Special Preset, extra effects, radius, height, duration, integrity, visual, target flags dan arah wind.
- Posisi akan diperiksa semula sebelum digunakan. Jika mark pilihan tersangkut atau tiada lantai, sistem mencuba mark lain sebagai fallback.
- Simpanan memakai fail sementara dan backup supaya data lama tidak terus hilang jika proses tulis gagal.
- Auto Load mempunyai tiga keadaan: OFF, Mark #1 atau Random Saved Mark.
- Delay Auto Load boleh ditetapkan antara 1 hingga 30 saat.
- Random mempunyai tiga jenis:
  - `Random Core Only`
  - `Random Special Preset` — memilih preset 1–52
  - `Full Random`
- Profil Full Random: Balanced, Support atau Chaos.
- Hasil Random mencetak nombor mark dan koordinat X/Y/Z ke chat.
- Reroll boleh mengganti lokasi sahaja, Core sahaja, effects sahaja atau semuanya.

## Semua Special Safezone 1–52

### Preset 1–16

| No. | Nama | Fungsi utama | Kawalan khas |
|---:|---|---|---|
| 1 | Viy Holy Circle | Bulatan suci kecil gaya VIY; menolak ancaman, melindungi projectile, cleanse dan anti-pin. | Automatik. |
| 2 | Moria Invisible Sanctuary | Boundary silinder halimunan radius 250 dan tinggi 719 selama 37 saat; ancaman dikekalkan di luar seperti bulatan Moria LOTR. | `sm_moriastatus` untuk diagnostik. |
| 3 | Kirin Hybrid Sanctuary | Safezone besar serba guna dengan barrier, electric, cleanse, recovery, scanner, adaptive, dual ring dan fall rescue. | Automatik. |
| 4 | Emergency Dome | Dome kecemasan 45 saat dengan damage shield, projectile shield, recovery dan rescue support. | Automatik. |
| 5 | Mobile Escort Ring | Zone sentiasa mengikuti pemilik; jika pemilik hilang, ia memilih Survivor hidup seterusnya. | Pindahkan/rebuild pada carrier baharu. |
| 6 | Last Stand Circle | Benteng api kuat selama 60 saat dengan supply, charge, scanner dan perlindungan boss/common. | Automatik. |
| 7 | Guardian Totem | Sebuah totem mempunyai 500 HP dan menjadi pusat zone; zone mati jika totem rosak. | Rebuild Guardian Here. |
| 8 | Shrinking Sanctuary | Radius bermula 700 lalu mengecil secara berterusan hingga 150 dalam 60 saat. | Restart At Full Radius Here. |
| 9 | Pulse Fortress | Protection berulang: 6 saat ON dan 4 saat OFF. | Switch Pulse Phase Now. |
| 10 | Twin Safezone | Menyimpan Point A dan Point B, tetapi hanya satu point aktif pada satu masa. | Set A, Set B, Switch A/B. |
| 11 | Medic Camp | Support menyeluruh: shield, anti-pin, cleanse, recovery, quick reload, fast revive, FF guard dan healing link. | Automatik. |
| 12 | Kill-Charge Sanctuary | Kill di luar zone mengisi charge; 100% mengaktifkan powered defense selama 15 saat. | Reset Kill Charge. |
| 13 | Anti-Boss Bunker | Common dan SI biasa diabaikan; Tank, Witch dan projectile boss sahaja yang ditahan. | Automatik. |
| 14 | Silent Shelter | Shelter halimunan tanpa visual, bunyi atau chat; memberi shield dan one-way boundary. | Automatik. |
| 15 | Rescue Relay | Zone meninggalkan home sementara untuk membantu Survivor yang jatuh di luar, kemudian pulang. | Set Relay Home, Return Home. |
| 16 | Overload Dome | Pertahanan maksimum 15 saat, cooldown 45 saat, kemudian mengulang kitaran. | Restart 15s Overload. |

### Preset 17–52

| No. | Nama | Fungsi utama dan perbezaan | Kawalan / keperluan mark |
|---:|---|---|---|
| 17 | Siege Fortress | Kitaran 20 saat Siege dan 10 saat Repair. Repair menutup protection sambil memulihkan integrity. Ini bukan Last Stand 60 saat. | Switch Siege / Repair. |
| 18 | Evacuation Countdown | Semua Survivor hidup mesti berada di dalam selama 20 saat. Keluar zone membuat progress menurun; selesai memulihkan integrity. | Reset Countdown. |
| 19 | Caravan Handoff | Mengikuti carrier yang berdiri. Jika carrier jatuh/hilang, beacon diserah kepada Survivor berdiri yang paling dekat. | Claim Caravan Carrier. |
| 20 | Quarantine Lockdown | Ancaman dikurung di dalam oleh Containment Core. Selepas 8 saat, SI/common di dalam dibersihkan; ghost infected tidak boleh menyerang dalam zone. | Run Purge Now. |
| 21 | Sanctuary Network | Memuat sehingga 8 node daripada Saved Marks dan berpindah ke node berikutnya setiap 25 saat. | Next Node, Reload Nodes. Minimum 2 node untuk berpindah. |
| 22 | Capture Beacon | Survivor di dalam menaikkan capture, ancaman di dalam mengganggu/menurunkannya. 100% memulihkan zone dan kumpulan. | Reset Capture. |
| 23 | Rescue Anchor | Tiga charge untuk memanggil balik dan membantu Survivor yang jatuh di luar zone. | Recharge Anchor. |
| 24 | Supply Forge Camp | Kill mengisi forge; 100% membuka arahan untuk memberi ammo kepada kumpulan di dalam dan satu item bantuan kepada target paling memerlukan. | Forge Now apabila 100%. |
| 25 | Layered Shield Generator | Bertukar setiap 10 saat antara lapisan luar besar untuk projectile/damage dan lapisan dalam kecil untuk cleanse/recovery. | Switch Layer. |
| 26 | Purification Ritual | Ritual tiga fasa setiap 8 saat: cleanse, group recovery, kemudian bantuan revive + integrity. | Run Current Phase. |
| 27 | Casualty Scaling Protocol | Radius dan lapisan perlindungan bertambah mengikut jumlah anggota team yang tidak lagi hidup. Berbeza daripada Last Stand kerana ia dinamik. | Recalculate Scale. |
| 28 | Shared Recovery Pool | Pool maksimum 300 memilih seorang Survivor dengan nisbah HP terendah dan membayar heal daripada pool itu. Tidak heal semua orang serentak. | Refill Pool. |
| 29 | Boundary Mine Network | Lapan mine charge; charge dipakai hanya ketika ancaman melintasi boundary. Satu charge pulih setiap 30 saat. | Recharge Mine Network. |
| 30 | Boss Containment Arena | Containment dikhaskan untuk Tank/Witch. Common dan SI biasa tidak dijadikan target zone. | Automatik. |
| 31 | Silent Passage Route | Semua Survivor perlu diam tanpa tembakan dan berada di zone selama 8 saat untuk bergerak ke saved node seterusnya. | Advance Node / Reset Silence. Memerlukan 2+ node. |
| 32 | Storm Eye | Memberi amaran 5 saat sebelum berpindah secara rawak antara saved node setiap 25 saat. | Relocate Randomly. Memerlukan 2+ node. |
| 33 | Checkpoint Chain | Semua Survivor perlu berkumpul 10 saat untuk membuka checkpoint saved node seterusnya secara berurutan. | Advance Checkpoint. Memerlukan 2+ node. |
| 34 | Power Transfer Grid | Setiap 8 saat mengira Survivor berdekatan semua node lalu memindahkan kuasa ke node paling ramai. | Transfer Now. Memerlukan 2+ node. |
| 35 | Fortress Upgrade Tree | Kill memberi upgrade charge. Tiga level boleh digabung dengan branch Recovery, Barrier atau Offensive. | Pilih branch; naik level automatik setiap 100%. |
| 36 | Priority Triage Camp | Setiap saat hanya target dengan nisbah HP terendah dibantu. Target yang jatuh menerima progress bantuan 4 saat. | Automatik. |
| 37 | Class Counter Dome | Mengesan kelas SI dominan berdekatan lalu memilih counter: anti-pin, cleanse, projectile defense atau boss defense. | Rescan Classes. |
| 38 | Reserve Power Bank | Integrity tinggi menyimpan reserve; ketika integrity rendah atau runtuh, reserve dipindah secara bertahap. Kill turut menambah sedikit reserve. | Fill Reserve Bank. |
| 39 | Split Formation | Point A dan Point B aktif serentak sebagai dua bulatan support. Ini bukan Twin Safezone yang hanya mengaktifkan satu point. | Set Point B Here; mark kedua boleh dimuat automatik. |
| 40 | Beacon Escort Device | Zone mengikuti carrier, tetapi beacon jatuh dan berhenti jika carrier jatuh/hilang. Ia tidak handoff automatik seperti Caravan. | Claim Beacon / Drop Beacon. |
| 41 | Emergency Fallback | Apabila zone runtuh, sekali sahaja ia berpindah ke fallback dan hidup semula dengan 50% integrity. | Set Fallback, Re-arm. Mark kedua boleh jadi fallback awal. |
| 42 | Finale Stage Fortress | Profil berubah melalui stage Prepare, Finale, Escape dan Vehicle Ready berdasarkan event finale map. | Test/Advance Stage. |
| 43 | Moria Outer Patrol Ring | Ancaman di bawah 72% radius ditolak keluar; ancaman antara 100%–145% ditarik masuk. Hasilnya ialah gelang patrol luar, bukan Moria inner wall. | Automatik dan halimunan. |
| 44 | VIY Sacred Procession | Semua Survivor berkumpul 8 saat untuk mencetus cleanse/recovery suci lalu bergerak ke node berikutnya. | Advance Procession. Memerlukan 2+ node untuk bergerak. |
| 45 | Safe Corridor | Membina satu kawasan berbentuk laluan dari titik mula ke titik akhir, bukan bulatan tunggal. | Set Corridor End; mark kedua boleh menjadi endpoint. |
| 46 | Horde Break Shelter | Menunggu horde memuncak sekurang-kurangnya 15 ancaman dan turun hingga 4, kemudian membuka rest shield + supply selama 15 saat. | Activate Rest Shield. |
| 47 | Wave Gate | Gate bertukar setiap 12 saat. CLOSED menahan/melambatkan ancaman; OPEN membuang one-way wall dan memberi bantuan keluar. | Toggle Gate. |
| 48 | Dynamic Population Zone | Radius dan integrity berkembang mengikut jumlah Survivor hidup; sesuai untuk server 4 hingga 16+ Survivor. | Recalculate Population. |
| 49 | Anti-Separation Beacon | Survivor melebihi 140% radius menerima arah koordinat regroup dan bantuan sprint tanpa dipaksa teleport. | Automatik. |
| 50 | Sanctuary Recall | Menyimpan satu recall point dan memanggil pusat safezone kembali ke point itu bila diperlukan. | Save Recall Point / Recall Sanctuary. |
| 51 | Expedition Route | Semua Survivor berkumpul 8 saat, lalu zone memilih saved node yang belum dilawati secara rawak. Selepas semua selesai, pusingan baharu bermula. | Next Unvisited Node. Memerlukan 2+ node. |
| 52 | Map-Aware Sanctuary | Mengesan map official, custom atau finale lalu memilih radius, height, integrity dan effects yang sesuai. | Rescan Map Profile. |

## Audit anti-duplicate

Preset yang nampak hampir sama dibezakan seperti berikut:

| Kumpulan | Perbezaan sebenar |
|---|---|
| 5 / 19 / 40 | Mobile Escort memilih carrier hidup biasa; Caravan handoff kepada target berdiri paling dekat; Beacon Escort jatuh dan menunggu claim manual. |
| 10 / 34 / 39 | Twin memilih A atau B; Grid memilih satu node paling ramai; Split mengaktifkan dua point serentak. |
| 11 / 28 / 36 | Medic Camp memberi support umum; Shared Pool memakai sumber terhad; Priority Triage hanya memilih target paling memerlukan. |
| 2 / 43 | Moria asal menahan ancaman di luar inner wall; Outer Patrol mengawal satu gelang pada 72%–145% radius. |
| 6 / 17 | Last Stand ialah benteng 60 saat; Siege Fortress ialah kitaran Siege/Repair tanpa menyalin timer itu. |
| 14 / 31 | Silent Shelter hanya menyembunyikan presentation; Silent Passage ialah objektif no-fire beberapa node. |
| 15 / 23 | Rescue Relay menggerakkan seluruh zone sementara; Rescue Anchor memakai tiga charge dan membawa target ke pusat tetap. |
| 21 / 32 / 33 / 34 / 44 / 51 | Semuanya boleh membaca mark, tetapi trigger perpindahannya berbeza: timer berurutan, timer rawak, checkpoint team, jumlah populasi, ritual VIY, atau random unvisited. |

## Semua Core Effect v1.0

Hanya satu Core aktif pada satu masa. Extra Effects boleh dilapis di atas Core selama kombinasi itu sah.

| ID | Nama | Fungsi |
|---:|---|---|
| C0 | None | Tiada mekanik Core; hanya Extra Effects yang dipilih berjalan. |
| C1 | Fire | Ancaman di dalam menerima fire field berkala. |
| C2 | Push | Menolak ancaman menjauhi pusat zone. |
| C3 | Eliminate | Membersihkan infected target yang berjaya berada dalam zone. Reverse Effect disekat untuk kombinasi ini. |
| C4 | Holy | Menolak ancaman dan membatalkan damage yang diterima Survivor di dalam dengan kos integrity. |
| C5 | Regen | Memberi tambahan pemulihan HP berkala kepada Survivor di dalam. |
| C6 | Unlimited Ammo | Mengekalkan clip senjata aktif sehingga 100 ketika berada di dalam. |
| C7 | Barrier | Menjadi barrier utama dan menolak target boundary yang disokong. |
| C8 | Freeze | Menghentikan ancaman dalam zone buat sementara. |
| C9 | Stagger | Memberi tolakan/stagger berkala kepada ancaman. |
| C10 | Vomit | Menggunakan integrasi command vomit kepada SI pemain dengan cooldown. |
| C11 | Damage Field | Memberi damage field berkala; kadar boss lebih terkawal. |
| C12 | Acid Field | Memberi acid damage berkala di dalam zone. |
| C13 | Electric Shock | Memberi shock berkala dan sedikit tolakan kepada target bukan boss. |
| C14 | Explosive Pulse | Pulse kawasan setiap 3.5 saat kepada maksimum target yang sah di dalam. |
| C15 | Gravity Well | Menarik ancaman ke arah pusat zone. |
| C16 | Banish | Memindahkan ancaman melepasi boundary menggunakan pemeriksaan posisi selamat. |
| C17 | Infection Spawn Lock | Ghost infected tidak boleh spawn/menyerang di dalam dan dipindah keluar boundary. |
| C18 | Ability Jammer | Menyekat input ability SI kelas biasa di dalam dan melepaskan pin yang aktif. |
| C19 | Common Purge | Membersihkan common infected di dalam tanpa memakai logik yang sama kepada boss. |
| C20 | Boss Breaker | Melambatkan boss dan memberi damage berkala berasaskan max HP dengan had selamat. |
| C21 | Vulnerability Field | Ancaman di dalam menerima 1.5x damage. |
| C22 | Lifesteal Field | Damage Survivor dari dalam kepada ancaman memulihkan sebahagian HP penyerang dengan had setiap hit. |
| C23 | Armor Core | Memberi pool armor 100 kepada Survivor dan memulihkannya secara berkala di dalam. |
| C24 | Cleanse Core | Memadam fire/vomit state dan melepaskan pin Survivor di dalam. |
| C25 | Revival Core | Survivor yang jatuh di dalam mendapat progress revive automatik selama 4 saat. |
| C26 | Reserved | Sengaja tidak digunakan/dipaparkan kerana pilihan C26 tidak diminta. ID disimpan agar nombor C27–C35 kekal stabil. |
| C27 | Stealth Core | Memberi `FL_NOTARGET` kepada Survivor di dalam dan memulihkan flag asal ketika keluar. |
| C28 | Containment Core | Target yang masuk direkod dan ditahan daripada meninggalkan kawasan containment. |
| C29 | Time Warp | Memberi movement boost terkawal kepada Survivor di dalam dan memulihkan kelajuan asal ketika keluar. |
| C30 | Boundary Mine | Mencetus mine ketika target baru melintasi boundary, dengan cooldown per entity. |
| C31 | Mark of Death | Target yang kekal di dalam ditanda dan menerima serangan selepas 3 saat. |
| C32 | Supply Magnet | Menarik loose weapon, upgrade dan ammo berdekatan menuju pusat; scan di-throttle untuk server ramai pemain. |
| C33 | Directional Wind | Menolak ancaman mengikut yaw yang disimpan ketika Core dipilih. |
| C34 | Integrity Siphon | Damage Survivor kepada ancaman di dalam memulihkan 10% damage sebagai integrity zone. |
| C35 | Chain Lightning | Menyambung serangan elektrik antara maksimum lapan target setiap 1.5 saat. |

## Extra Effects yang boleh dilapis

| Effect | Fungsi ringkas |
|---|---|
| Electric | Damage shock berkala. |
| Slow | Mengurangkan gerakan ancaman dan memulihkan kelajuan asal selepas keluar. |
| Gravity Repulse | Tolakan boundary lebih kuat. |
| Weakness | Ancaman menerima damage tambahan. |
| Damage Shield | Mengurangkan damage Survivor di dalam sebanyak 50%. |
| Anti-Pin | Melepaskan pin Smoker, Hunter, Jockey dan Charger. |
| Projectile Shield | Menyekat Tank rock dan Spitter acid projectile di dalam. |
| Reflect Shield | Memantulkan sebahagian damage kepada penyerang yang sah. |
| Cleanse | Membersihkan fire dan vomit state. |
| Recovery | Heal berkala. |
| Supply | Memberi ammo berkala. |
| Threat Scanner | Melapor jumlah common, SI dan boss berdekatan. |
| Boss Refuge | Menolak boss. |
| Common Refuge | Menolak common infected. |
| One-Way Boundary | Menolak ancaman dekat tepi sambil membenarkan Survivor keluar. |
| Peace Zone | Menghentikan pertarungan antara target yang sama-sama berada di dalam. |
| Adaptive | Bertukar Slow, Electric atau Push mengikut tahap ancaman. |
| Dual Ring | Inner ring menolak; outer ring melambatkan. |
| Charge | Survivor menyimpan charge pertahanan yang mengurangkan damage berikutnya. |
| Rotating | Menggilir Electric, Slow, Repulse dan Weakness setiap 8 saat. |
| Reverse | Menjadikan bahagian dalam zon khas untuk infected dan menolak Survivor. |
| Rescue Beacon | Membantu Survivor yang jatuh berdekatan. |
| Fall Rescue | Menyimpan posisi lantai selamat terakhir dan menarik balik Survivor yang jatuh di bawah map. |
| Quick Reload | Memendekkan baki masa reload. |
| Fast Revive | Memendekkan masa revive dan penggunaan first-aid yang disokong. |
| Entry Armor | Memberi pengurangan damage sementara ketika baru masuk. |
| Exit Sprint | Memberi sprint sementara ketika keluar. |
| Friendly Fire Guard | Membatalkan friendly fire jika kedua-dua Survivor berada di dalam. |
| Boundary Alarm | Memberi arah dan jarak ancaman yang menghampiri. |
| Healing Link | Sebahagian heal/revive dibahagi kepada teammate lain di dalam. |

## Cara menyediakan preset yang memakai Saved Marks

1. Aktifkan preset atau konfigurasi Core/effect yang mahu disimpan.
2. Berdiri di lokasi pertama lalu gunakan `sm_kszmark`.
3. Pergi ke lokasi lain dan ulangi sehingga semua node siap.
4. Buka `Safezone 2.0 > Special Safezone Modes` dan pilih preset route/network.
5. Buka `Selected Preset Controls > Reload Nodes From Saved Marks` jika mark dibuat selepas preset diaktifkan.

Sistem runtime memakai maksimum 8 node untuk preset route walaupun penyimpanan menyokong 64 mark. Had 8 ini mengawal kos scan dan visual pada server 16+ Survivor.

## Catatan compatibility dan guard

- API Kirin Safezone lama masih dieksport untuk plugin pihak ketiga.
- Menu Marks internal memanggil Core secara langsung, jadi tiada keadaan optional native `MISSING`, load-order atau menu putih akibat bridge belum siap.
- Preset dan Core ID lama kekal pada nombor yang sama agar fail mark versi sebelumnya terus boleh dibaca.
- Validator menghadkan preset kepada 0–52, Core kepada C0–C25 dan C27–C35, effects kepada 30 bit, radius 150–2000, height 64–2000, duration 0–3600 dan integrity 1–5000.
- State sementara seperti slow, freeze, armor, movement boost, no-target, mine crossing dan route progress dibersihkan ketika map/preset berubah.
- SourceMod menu page memory Kirin masih digunakan pada menu Safezone utama dan senarai 52 preset.

## Hasil build

- Compiler: SourcePawn Compiler 1.12.0.7239.
- Status: 0 error, 0 warning.
- Runtime: satu fail `Kirin_Menu_2.0_Special52.smx`.
