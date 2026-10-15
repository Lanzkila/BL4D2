# Crazy Jockey — Toggle ON/OFF

Toggle ini mengawal **ability dan variasi Crazy Jockey sahaja**. Ia tidak mematikan Jockey biasa, tidak mengubah CVar asal, dan tidak menukar logik ability yang sedia ada.

## Arahan konsol dalam L4D2

| Tujuan | Arahan |
|---|---|
| Hidupkan Crazy Jockey | `script CrazyJockeyToggle.On()` |
| Matikan Crazy Jockey | `script CrazyJockeyToggle.Off()` |
| Tukar ON/OFF | `script CrazyJockeyToggle.Toggle()` |
| Semak status | `script CrazyJockeyToggle.Status()` |

## Konfigurasi kekal (auto-create)

Fail: `left4dead2/ems/crazy_jockey_toggle.txt`

```ini
# Crazy Jockey - 1 = ON, 0 = OFF
Enabled = 1
```

- `Enabled = 1` = ON (default)
- `Enabled = 0` = OFF
- Tetapan disimpan apabila arahan console On/Off/Toggle dipanggil.
- Jika edit fail manual, muat semula map untuk bacaan semula.
- OFF membuang kesan khas yang masih aktif setakat yang dapat dibersihkan: glow, stealth, muntah yang dijejak, timer disarm, rocket, dan tracking variant.
- ON memulakan thinker Crazy Jockey; Jockey yang telah spawn tanpa variant mungkin perlu respawn untuk mendapat variant.
- Berfungsi untuk kedua-dua `crazyjockeys.nut` dan `crazyjockeys_v.nut`; nilai ON/OFF dikongsi.

**Nota ujian:** semakan struktur kod bukan bukti ujian gameplay sebenar. Uji dalam local server untuk memastikan OFF/ON dan kesan active timer tidak tertinggal.
