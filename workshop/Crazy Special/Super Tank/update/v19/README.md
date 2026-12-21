# Kirin SuperTank v19 — Integration Toggle

Pakej v19 menyimpan binaan integration toggle secara berasingan daripada source Super Tank asal di folder induk.

- **VPK:** [Kirin_SuperTank_v19_Integration_Toggle.vpk](install/left4dead2/addons/Kirin_SuperTank_v19_Integration_Toggle.vpk)
- **Source dalam VPK:** [source/workshop/Super Tank](source/workshop/Super%20Tank)
- **Checksum dan CRC:** [SHA256SUMS.txt](SHA256SUMS.txt) dan [docs/VALIDATION.json](docs/VALIDATION.json)

## Auto-spawn berasingan

kirin_supertank_auto.nut ialah adapter pasif untuk selector automatik Tank biasa dan custom. Ia terus memanggil selector asal tanpa menambah gate RuntimeReady/Director atau menandakan Tank selesai terlalu awal. Retry readiness dan pemilihan ability kekal dimiliki RandomTankSkill(), RandomCustomTankSkill() dan SpecialTank() asal; ini mengelakkan callback retry asal tersekat. Panggilan manual Kirin Menu kekal pass-through.

Bridge v20 turut menyediakan KirinST3_ApplyHiddenType() untuk tiga jenis hidden manual. Ia menggunakan initializer asal SpecialTank() dengan jenis dipilih secara deterministik: Authority, Arcana atau Everice. Data custom dibundel melalui kirin_supertank_custom_defaults.nut dan hanya digunakan untuk menjana fail custom yang belum wujud.

## Pengesahan pakej

VPK dibina semula daripada source dengan 25 fail. CRC32 setiap entri disemak semula, termasuk bootstrap baharu dan fail auto-spawn. Nama dan metadata addon asal dikekalkan.

**Ujian dalam game: lulus (21 Disember 2026).**

## Lokasi toggle

Status toggle disimpan sebagai fail .txt biasa bersama tetapan asal Everice di `left4dead2/ems/evericemod/super_tanks/kirin_supertank_toggle.txt`. Loader VScript kekal di `scripts/vscripts` dalam VPK. Pada pelancaran pertama, nilai lama daripada `left4dead2/ems/kirin_supertank_toggle.txt` dipindahkan ke lokasi baharu; fail legacy dikekalkan.
