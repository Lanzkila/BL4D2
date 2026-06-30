# L4D2 Advanced Population Controller

Projek ini merupakan sistem pengurusan populasi Common Infected yang direka untuk Left 4 Dead 2. Ia bertujuan untuk memulihkan "feel" asli kempen L4D1 dan memaksimumkan variasi model zombie untuk kempen L4D2 melalui sistem map-specific overrides.

## 📖 Gambaran Keseluruhan
Sistem ini membolehkan pelayan (server) anda menggunakan fail konfigurasi populasi yang berbeza bergantung pada peta (map) yang sedang dimainkan. Dengan memisahkan L4D1 dan L4D2 population pool, anda dapat mengelakkan isu model zombie yang tidak sesuai muncul di peta yang salah.

## ⚙️ Keperluan Sistem
* SourceMod: Pastikan anda sudah memasang SourceMod terkini.
* Plugin Populasi: Memerlukan plugin Population Manager atau Population Spawner (seperti l4d2_population_manager.smx).
* Game: Left 4 Dead 2 (PC).

## 📂 Struktur Direktori
Sila pastikan fail anda disusun mengikut hierarki berikut untuk mengelakkan ralat:

/left4dead2
 ├── addons/
 │    └── sourcemod/
 │         └── data/
 │              └── populations.txt
 └── scripts/
      ├── population_L4D1.txt
      └── population_L4D2.txt

## 🛠 Konfigurasi Lanjutan
Anda boleh menetapkan populasi mengikut Game Mode untuk kawalan yang lebih terperinci:

"populations"
{
    "all"
    {
        "file" "scripts/population_L4D2.txt"
    }

    "c8m1_apartment"
    {
        "file"      "scripts/population_L4D1.txt"
        "coop"      "scripts/population_L4D1.txt"
        "versus"    "scripts/population_L4D1.txt"
    }
}

## 🚀 Langkah Pemasangan
1. Clone/Download: Muat turun fail ini ke dalam direktori game anda.
2. Setup Fail: Edit populations.txt mengikut keperluan server anda.
3. Penyelarasan: Pastikan semua nama fail dalam populations.txt sepadan dengan nama fail di dalam folder /scripts/.
4. Reload: Di dalam konsol server, taip sm plugins reload [nama_plugin_populasi] atau tukar peta (changelevel) untuk memuatkan tetapan baru.

## 💡 Tips Troubleshooting
* Zombies not spawning? Semak server_log.txt untuk melihat ralat Syntax Error dalam fail .txt.
* Default models appearing? Pastikan nama map (e.g., c5m1_waterfront) dieja dengan betul tanpa typo.
* Plugin conflict: Jika anda menggunakan mod Rotoblin atau Left4DHooks, pastikan tiada cvar yang bertindih dengan plugin populasi ini.

## 🤝 Sumbangan
Projek ini bersifat open-source. Jika anda mempunyai pool populasi untuk mod kempen (Custom Campaigns), sila buat Pull Request dan saya akan masukkan ke dalam repositori ini.

---
*Dihasilkan oleh LanzMagick.*
