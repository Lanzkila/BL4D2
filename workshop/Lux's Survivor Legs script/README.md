# Kirin patch — Lux / Shadowysn Survivor Legs

Patch ini mengubah **kedudukan model badan tiruan yang kelihatan dalam first-person**, bukan kamera sebenar pemain. Gameplay, FOV, sensitivity, aiming dan animasi asal tidak diubah.

## Kamera Coach tidak menembusi dada

Coach menggunakan offset Z lebih rendah daripada survivor lain, supaya kamera tidak berada di dalam torso ketika selepas intro/skip, animasi bertukar, mencangkung dan memandang ke bawah.

- `CoachCameraSafeZ = -36.0` — berdiri.
- `CoachCrouchSafeZ = -40.0` — mencangkung/peralihan crouch.
- `CoachLookDownSafeZ = -42.0` — memandang kuat ke bawah.
- `CoachLookDownPitch = 45.0` — ambang sudut pandangan.

Setiap kali posisi animasi berubah, skrip legs memeriksa offset yang sesuai tanpa menggerakkan kamera sebenar. Model yang dikemas kini selepas skip/peralihan view juga dikira semula. Bersama patch ini, bug nama medan `SLegsHack` yang tidak dibersihkan semasa kematian/tukar pasukan turut dibetulkan.

## Dada survivor perempuan lebih jelas

Untuk model survivor Rochelle dan Zoey (termasuk replacement skin pada slot watak berkenaan):

- `FemaleTorsoOffsetZ = -15.0` — model tiruan naik 5 unit berbanding `LegsOffsetZ = -20.0` supaya lebih banyak bahagian dada kelihatan.
- `FemaleCrouchSafeZ = -22.0` — ketika mencangkung, badan diturunkan untuk mengurangkan clipping.

Ini **tidak mengubah kamera sebenar** dan tidak menjamin setiap custom survivor model kelihatan sama; proporsi torso/rig setiap skin berbeza. Offset yang terlalu tinggi, contohnya `-10`, berisiko menyebabkan dada/tangan tembus pandang.

## Laras CFG di EMS

Edit fail luaran berikut selepas kali pertama addon dijalankan:

`left4dead2/ems/survivor_legs/settings.cfg`

Contoh tetapan:

```squirrel
{
  LegsOffsetZ = -20.0
  CoachCameraSafeZ = -36.0
  CoachCrouchSafeZ = -40.0
  CoachLookDownSafeZ = -42.0
  CoachLookDownPitch = 45.0
  FemaleTorsoOffsetZ = -15.0
  FemaleCrouchSafeZ = -22.0
}
```

**Jangan ganti seluruh CFG dengan contoh ini**: ia hanya menunjukkan pilihan baharu. Biarkan pilihan lama yang lain kekal. Skrip sedia ada akan menambah pilihan yang belum ada ke CFG apabila addon dilancarkan. Nilai Coach lama `-30.0` dinaik taraf automatik ke `-36.0`; nilai custom lain kekal. Restart game/map selepas edit.

## Cara uji

1. Bermain sebagai Coach, habiskan atau skip intro kemudian pandang bawah, sprint, jump, crouch dan berdiri balik.
2. Tukar survivor, revive, kemudian semak kamera tidak memasuki model atau kekal invisible.
3. Bermain sebagai Rochelle/Zoey dan lihat ke bawah; torso sepatutnya lebih kelihatan dengan offset baharu tanpa melihat bahagian dalam mesh.
4. Jika guna model perempuan pada slot Coach, offset Coach akan diutamakan untuk mengelakkan clipping. Skin khas bukan standard mungkin perlu nilai offset disesuaikan.
5. Uji dengan Local Server / Single Player kerana script ini server-side.

## Had

Kod telah disemak secara statik, **belum diuji dalam engine L4D2**. Perubahan ini ialah pembaikan kedudukan legs/body palsu, bukan sistem camera override third-person, dan tidak memerlukan SourceMod.

Kredit asal: Lux (plugin asal), Shadowysn (VScript port).
