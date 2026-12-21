# Kirin SuperTank v19 — Integration Toggle

Pakej v19 kekal berasingan daripada source Super Tank asal di folder induk. Branch ini mengandungi pakej ujian untuk pembaikan auto-spawn.

- **VPK ujian:** [Kirin_SuperTank_v19_Integration_Toggle.vpk](install/left4dead2/addons/Kirin_SuperTank_v19_Integration_Toggle.vpk)
- **Source dalam VPK:** [source/workshop/Super Tank](source/workshop/Super%20Tank)
- **Checksum dan CRC:** [SHA256SUMS.txt](SHA256SUMS.txt) dan [docs/VALIDATION.json](docs/VALIDATION.json)

## Auto-spawn berasingan

kirin_supertank_auto.nut memegang laluan automatic untuk selector Tank biasa dan custom. Ia menunggu runtime/config dan Director.IsTankInPlay() stabil sebelum memanggil selector asal. Laluan custom turut mengekalkan retry Overlord asal dengan had 12 cubaan. Data custom dibundel melalui kirin_supertank_custom_defaults.nut dan hanya digunakan untuk menjana fail custom yang belum wujud.

Laluan manual Kirin Menu kekal menggunakan kirin_supertank_bridge.nut. Apabila KirinManualSuperTankApply aktif, wrapper auto terus menyerahkan panggilan kepada fungsi asal. Fail bridge, spgameevents.nut dan include menu SourceMod tidak diubah dalam pembaikan ini.

## Pakej ujian

VPK dibina semula daripada arkib asal dengan 25 fail. CRC32 setiap entri disemak semula, termasuk bootstrap baharu dan fail auto-spawn. Nama dan metadata addon asal dikekalkan.

**Belum diuji dalam game.** Pasang VPK daripada branch ini untuk ujian L4D2. Jangan anggap pembaikan lulus sehingga auto variant dan spawn manual Kirin Menu diuji dalam game.

## Toggle setting location

The toggle state is a plain `.txt` file stored with Everice's original settings at `left4dead2/ems/evericemod/super_tanks/kirin_supertank_toggle.txt`. The VScript loader remains in `scripts/vscripts` inside the VPK. On first launch, an existing `left4dead2/ems/kirin_supertank_toggle.txt` value is migrated to the new location; the legacy file is preserved.
