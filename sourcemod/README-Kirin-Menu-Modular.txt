Kirin Menu 2.0 Modular v73.68.30.22.5.6.0.18
Special52 + Core Effect v1.0 + Marks Built-In + Builder Link Verified

RINGKASAN
- Ini ialah versi modular bagi Kirin Menu full v73.68.30.22.5.6.0.18.
- Safezone hari ini sudah dipindahkan sepenuhnya ke source modular.
- Runtime tetap hanya satu plugin: Kirin_Menu_2.0_Modular_Special52.smx.
- Saved Marks / Auto Load / Random tidak memerlukan plugin kedua.
- Integration Stability kekal sebagai modul terlindung dan tidak diganti.
- World Items/WCI masih dibuang seperti pakej modular sebelumnya.

MODUL SOURCE
- kirin_menu_state.inc
- kirin_menu_types.inc
- kirin_menu_integrations.inc
- kirin_menu_safezone_marks.inc       (baharu)
- kirin_menu_safezone_special52.inc   (baharu)
- kirin_menu_menus.inc
- kirin_menu_logic.inc
- kirin_menu_helpers.inc
- kirin_menu_all.inc                  (loader)

SAFEZONE YANG DIBAWA DARI VERSI FULL
- Semua Special Safezone 1-52.
- Semua Core Effect C0-C35; C26 kekal Reserved.
- Semua 30 Extra Effects.
- Saved Marks, Auto Load, Random Core, Random Special dan Full Random.
- Mark data lama kekal di addons/sourcemod/data/kirin/safezone_marks/.
- Preset route/network boleh memakai maksimum 8 node daripada 64 saved mark.
- Safe Corridor menolak ancaman berdasarkan sisi corridor, bukan pusat bulatan.
- Priority Triage membersihkan progress target lama ketika target berubah.

Dokumentasi terperinci setiap Special, Core dan Extra Effect berada dalam:
README-SAFEZONE-SPECIAL52-CORE-C0-C35.md

SAMBUNGAN KIRINBUILDER
- Kirin Menu full dan modular sama-sama mempunyai item Builder Menu.
- Parent membuka Builder dengan command sm_kirinbuilder.
- KirinBuilder kembali ke parent dengan command sm_menu.
- Kedua-dua parent mendaftarkan sm_menu.
- Pemeriksaan dibuat terhadap KirinBuilder v202.1.6.4.3.10.
- Source KirinBuilder tidak diubah.

PENTING
- Pasang salah satu parent sahaja: full ATAU modular. Jangan load kedua-duanya.
- KirinBuilder kekal plugin berasingan dan perlu berada dalam folder plugins.
- Padam Kirin_Safezone_Marks_Random.smx lama kerana fungsinya sudah built-in.

CARA PASANG
1. Hentikan server atau tukar map.
2. Keluarkan Kirin Menu parent lama daripada addons/sourcemod/plugins.
3. Pastikan Kirin_Safezone_Marks_Random.smx lama tidak lagi dimuat.
4. Salin folder addons daripada pakej ini ke folder utama server.
5. Pastikan plugin KirinBuilder sedia ada masih berada dalam plugins.
6. Start server dan jalankan sm plugins list.
7. Cuba sm_menu > Builder Menu dan tombol Back dari KirinBuilder.

BUILD
- SourcePawn 1.12.0.7239
- Kirin Menu modular: 0 error, 0 warning
- KirinBuilder rujukan: 0 error, 0 warning; source tidak diubah

INTEGRATION POLICY
- SP -> VPK: runtime signature, bounded recovery dan per-map positive latch.
- SP -> SP: live command/native/CVar checks tanpa stale latch.
- Menu rework tidak memindahkan atau memadam kirin_menu_integrations.inc.

UPDATE v0.18:
- Left4Bots Manager mempunyai submenu Kirin Commands (01-100).
- 55 command Kirin disusun ikut fungsi.
- Logic menu berada dalam kirin_menu_menus.inc; state command buffer berada dalam kirin_menu_state.inc.


v0.19: Added Rare Uncommon Population v2.1 VPK integration under Infected > Population.
