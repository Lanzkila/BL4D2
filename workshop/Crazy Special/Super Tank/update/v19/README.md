# Kirin SuperTank v19 — Integration Toggle

Pakej v19 kekal berasingan daripada source Super Tank asal di folder induk. Branch ini mengandungi pakej ujian untuk pembaikan auto-spawn.

- **VPK ujian:** [Kirin_SuperTank_v19_Integration_Toggle.vpk](install/left4dead2/addons/Kirin_SuperTank_v19_Integration_Toggle.vpk)
- **Source dalam VPK:** [source/workshop/Super Tank](source/workshop/Super%20Tank)
- **Checksum dan CRC:** [SHA256SUMS.txt](SHA256SUMS.txt) dan [docs/VALIDATION.json](docs/VALIDATION.json)

## Auto-spawn berasingan

kirin_supertank_auto.nut ialah adapter pasif untuk selector automatik Tank biasa dan custom. Ia terus memanggil selector asal tanpa menambah gate RuntimeReady/Director atau menandakan Tank selesai terlalu awal. Retry readiness dan pemilihan ability kekal dimiliki RandomTankSkill(), RandomCustomTankSkill() dan SpecialTank() asal; ini mengelakkan callback retry asal tersekat. Panggilan manual Kirin Menu kekal pass-through.

Bridge v20 turut menyediakan KirinST3_ApplyHiddenType() untuk tiga jenis hidden manual. Ia menggunakan initializer asal SpecialTank() dengan jenis dipilih secara deterministik: Authority, Arcana atau Everice. Data custom dibundel melalui kirin_supertank_custom_defaults.nut dan hanya digunakan untuk menjana fail custom yang belum wujud.

## Pakej ujian

VPK dibina semula daripada arkib asal dengan 25 fail. CRC32 setiap entri disemak semula, termasuk bootstrap baharu dan fail auto-spawn. Nama dan metadata addon asal dikekalkan.

**Belum diuji dalam game.** Pasang VPK daripada branch ini untuk ujian L4D2. Jangan anggap pembaikan lulus sehingga auto variant dan spawn manual Kirin Menu diuji dalam game.

## Toggle setting location

The toggle state is a plain `.txt` file stored with Everice's original settings at `left4dead2/ems/evericemod/super_tanks/kirin_supertank_toggle.txt`. The VScript loader remains in `scripts/vscripts` inside the VPK. On first launch, an existing `left4dead2/ems/kirin_supertank_toggle.txt` value is migrated to the new location; the legacy file is preserved.
