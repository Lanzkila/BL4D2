# Kirin Survivor Ladder + No Invisible Walls

Addon private L4D2 untuk **Co-op** dan **Custom Mutation**, berasaskan kod Kirin Survivor Ladder sedia ada. Idea mutation asal: [No invisible walls oleh Nescius](https://steamcommunity.com/sharedfiles/filedetails/?id=2756784133).

## Co-op / Realism biasa
- Survivor (Team 2) dan infected (Team 3) boleh menggunakan `func_simpleladder`.
- `env_player_blocker` dan `env_physics_blocker` dibuang pada permulaan round.
- Patch peta rasmi `maps/*.lmp` dikekalkan untuk clip brush yang tidak boleh dibuang dengan VScript.
- Material tangga `materials/tools/climb_versus.vmt` dikekalkan; **marker kecil cyan** dipaparkan pada lokasi tangga dalam Co-op/Realism kerana sesetengah peta asal tidak melukis tekstur tangga infected di mod Co-op.
- `trigger_hurt` / `trigger_push` **tidak dibuang** dalam Co-op biasa untuk elakkan trigger map/finále rosak. Fall damage kekal seperti asal.

## Mutation baharu: Kirin - No Invisible Walls
- ID mod: `kirin_nowalls`
- `modes/kirin_nowalls.txt` dan `scripts/vscripts/kirin_nowalls.nut`
- Berasaskan Co-op, sehingga 4 pemain survivor.
- Semua ciri Co-op di atas serta membuang `trigger_hurt` / `trigger_push` dan cubaan menyekat `DMG_FALL` menggunakan `AllowTakeDamage`.
- `func_breakable` dengan `BreakableType` 1 atau 2 cuba ditetapkan kepada 0 (semua team boleh pecahkan). Hasil sebenar perlu disahkan dalam engine kerana ada entity/brush map yang tidak menerima perubahan runtime.

## Pemasangan
1. Pack kandungan **folder Kirin Survivor Ladder** menjadi satu fail VPK, *bukan* pack seluruh repo BL4D2.
2. Letak VPK di `left4dead2/addons` (untuk permainan tempatan).
3. Jalankan Co-op biasa untuk tangga Team 2 + marker visual.
4. Untuk mutation, pilih **Kirin - No Invisible Walls** dalam menu Mutation atau jalankan `map c1m1_hotel kirin_nowalls` dalam konsol bagi ujian tempatan.
5. Untuk bermain dengan orang lain, guna host Local Server yang mempunyai addon sama dan pastikan klien menggunakan patch peta yang serasi.

## Had dan amaran
- Ini **belum diuji dalam engine L4D2**. Semak dahulu dalam `c1m1_hotel` / peta rasmi sebelum digunakan di semua map.
- Tangga boleh dipanjat tidak semestinya memiliki tekstur asal yang kelihatan dalam Co-op: rendering geometri lama dibakar semasa kompilasi BSP. Marker cyan ialah fallback visual, bukan penggantian permukaan tangga sebenar.
- Patch `.lmp` sedia ada hanya menyasarkan map rasmi; custom map mungkin mempunyai clip, skybox, blocker dan ladder yang lain.
- Pembukaan invisible wall boleh menyebabkan pemain tersangkut di luar kawasan, jatuh ke void atau memintas event. Mutation sengaja lebih agresif daripada Co-op.
- Elakkan addon lain yang juga mengubah `director_base_addon.nut`, `climb_versus.vmt` atau `.lmp` yang sama; merge kandungan jika perlu.
- Pada server awam yang tidak memasang patch sama, fail peta berlainan boleh menyebabkan pergerakan tidak stabil (jitter).

## Fail utama
- `scripts/vscripts/director_base_addon.nut`: entrypoint untuk Campaign/Co-op.
- `scripts/vscripts/kirin_survivor_infected_ladders.nut`: akses tangga, cleanup blocker, marker.
- `scripts/vscripts/kirin_nowalls.nut`: ciri tambahan mutation.
- `modes/kirin_nowalls.txt`: pendaftaran mutation.
- `materials/tools/climb_versus.vmt`: material untuk tangga infected.
- `maps/*.lmp`: patch map rasmi sedia ada.

## Ujian manual yang dicadangkan
- Co-op: survivor boleh panjat infected ladder dan marker cyan muncul hanya sekali setiap ladder.
- Co-op: trap/trigger map masih berfungsi.
- Mutation: berlaku penghapusan blocker dan trigger hurt/push, dan fall damage tidak mengurangkan HP.
- VS/Scavenge: tiada marker Co-op serta blocker mode kompetitif tidak dipadam oleh skrip.
- Mula semula map / respawn: tiada marker berganda.
