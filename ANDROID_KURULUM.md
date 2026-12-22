# Android'e kurulum (Windows 11)

Bu bilgisayarda kontrol edildi (2026-10-07):

| Gerekli | Durum |
|---|---|
| JDK | ✅ Microsoft OpenJDK 21 (`C:\Program Files\Microsoft\jdk-21.0.11.10-hotspot`) |
| Android SDK | ✅ `%LOCALAPPDATA%\Android\Sdk` (build-tools 36.1.0, platform android-36, adb) |
| Godot'da SDK ve JDK yolları | ✅ Düzenleyici Ayarları → Dışa Aktar → Android'de ayarlı |
| Hata ayıklama anahtarı (debug keystore) | ✅ `%APPDATA%\Godot\keystores\debug.keystore` |
| **Godot 4.7.2 dışa aktarma şablonları** | ❌ **Yok** (`%APPDATA%\Godot\export_templates` boş) |

Eksik olan tek şey dışa aktarma şablonları. Godot bu yüzden şu hatayla APK üretmiyor:
`Beklenen yolda herhangi bir dışa aktarma şablonu bulunamadı: .../4.7.2.stable/android_debug.apk`.

Projedeki Android ön ayarı hazır (`export_presets.cfg`): izin yok, internet yok, yatay ekran,
tam ekran, yalnızca arm64, geçici paket adı `com.ornek.yerkure`, simge `icons/` (klasik, uyarlanabilir
ve Android 13+ temalı simgeler için tek renkli).

Hedef Android sürümü boş bırakıldı: Godot 4.7.2 kendi varsayılanını (API 36) kullanır. Google Play yeni
uygulamalardan 31 Ağustos 2026'dan beri bunu istiyor; ayrıca bir şey yapman gerekmez.

## 1. Dışa aktarma şablonlarını kur (bir kez)

1. Godot 4.7.2'yi aç ve **Yerküre** projesini aç.
2. Üst menüden **Editör → Dışa Aktarma Şablonlarını Yönet...** seç.
3. Açılan pencerede **İndir ve Yükle** düğmesine bas (yaklaşık 1 GB; birkaç dakika sürer).
4. Bitince pencerede "4.7.2.stable" için şablonların kurulu olduğu yazar. Pencereyi kapat.

İndirme çalışmazsa: tarayıcıda godotengine.org → Download → Windows → **Export templates**
(`Godot_v4.7.2-stable_export_templates.tpz`) dosyasını indir; aynı pencerede **Dosyadan Yükle**
ile bu dosyayı seç.

## 2. Hata ayıklama APK'sını üret

1. Godot'da **Proje → Dışa Aktar...** seç.
2. Solda **Android** ön ayarı seçili olmalı (hazır geliyor). Üstte kırmızı bir uyarı
   kalmamalı.
3. Alttaki **Projeyi Dışa Aktar...** düğmesine bas.
4. Dosya adı olarak `builds/yerkure-debug.apk` gelir. **Hata Ayıklama ile Dışa Aktar**
   kutusu işaretli kalsın, **Kaydet**'e bas.
5. APK, proje klasöründe `builds\yerkure-debug.apk` olarak oluşur. Bu klasör `.gitignore`'da;
   APK depoya girmez.

Komut satırından da üretilebilir (proje klasöründe, PowerShell'de):

```
& "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe" --headless --path . --export-debug Android builds/yerkure-debug.apk
```

## 3. Telefona yükle

### Yol A: USB kablosuyla (önerilen)

1. Telefonda **Ayarlar → Telefon hakkında** bölümüne gir, **Yapı numarası**na 7 kez dokun
   ("Artık geliştiricisiniz" yazar).
2. **Ayarlar → Sistem → Geliştirici seçenekleri**nde **USB hata ayıklama**yı aç.
3. Telefonu USB ile bilgisayara bağla; telefonda "USB hata ayıklamaya izin verilsin mi?"
   sorusuna **İzin ver** de.
4. PowerShell'de proje klasöründe:

   ```
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r builds\yerkure-debug.apk
   ```

   İlk komut telefonu listelemeli; ikincisi "Success" yazmalı. Uygulama, telefonda
   **Yerküre** adıyla görünür.

Godot'un sağ üstündeki Android simgesine (Bir tıkla dağıt) basmak da aynı işi yapar.

### Yol B: Dosyayı kopyalayarak

1. `builds\yerkure-debug.apk` dosyasını telefona kopyala (USB, bulut ya da e-posta).
2. Telefonda dosyaya dokun. "Bilinmeyen uygulamaları yükle" izni istenirse, dosyayı açtığın
   uygulamaya (ör. Dosyalar) izin ver ve **Yükle**'ye bas.

## 4. Google Play'de satın alımla yayımlama

Oyun tarafı hazır (mağaza, kilitler, deneme ödemesi; TASARIM.md 10e-2). Gerçek ödeme için
aşağıdakiler gerekir. Ücret ve oranlar değişebilir; başlamadan Google'ın sayfasından doğrula.

**Sen:**

1. Kalıcı paket adına karar ver (ör. `com.<adın>.yerkure`). Yayımlandıktan sonra değişmez.
2. Google Play Console'da geliştirici hesabı aç (tek seferlik kayıt ücreti var, yaklaşık 25 dolar)
   ve kimlik doğrulamasını tamamla. Satış için ayrıca **ödeme profili** aç.
3. Yeni kişisel hesaplarda yayından önce **kapalı test** zorunlu: en az 12 kişi, kesintisiz en az
   14 gün testte kalmalı. Kişileri önceden bul.
4. Play Console → Ürünler → Uygulama içi ürünler: `tam_surum`, `tema_paketi`, `destek` id'leriyle
   (data/store.json ile aynı) üç **tek seferlik** ürün oluştur ve fiyatlarını yaz.
5. Yayın anahtarını (release keystore) oluştur ve yedekle. Depoya **asla** koyma.
6. Gizlilik politikası sayfası, içerik derecelendirmesi ve veri güvenliği formunu doldur.

**Kod tarafında (hesap açılınca):**

1. [GodotGooglePlayBilling](https://github.com/godot-sdk-integrations/godot-google-play-billing)
   eklentisi `addons/` altına kurulur; dışa aktarmada Gradle derlemesi açılır, çıktı AAB olur.
2. `Odeme` sınıfından bir Google Play sağlayıcısı yazılır ve `Magaza.baslat()`'ta seçilir: fiyatı
   Play'den okur, satın alımı **onaylar** (onaylanmayan satın alımı Google iade eder), bekleyen
   ödemede ürünü vermez, açılışta ve "geri yükle"de sahipliği Play'den tazeler (iadeler dahil).
3. Play'in lisans testi hesabıyla, para çekilmeden gerçek akış denenir.

Yayın derlemesinde gerçek sağlayıcı yokken mağaza "şu an kullanılamıyor" yazar; yanlışlıkla
bedava ürün verilmez.

Kaynaklar: [test zorunluluğu](https://support.google.com/googleplay/android-developer/answer/14151465),
[hizmet bedelleri](https://support.google.com/googleplay/android-developer/answer/112622),
[hedef Android sürümü](https://support.google.com/googleplay/android-developer/answer/11926878),
[Godot satın alım belgesi](https://docs.godotengine.org/en/stable/tutorials/platform/android/android_in_app_purchases.html).

## Notlar

- Paket adı (`com.ornek.yerkure`) geçicidir. Mağazaya çıkmadan önce kalıcı bir ada karar
  verilmeli; yayımlandıktan sonra değiştirilemez.
- Hata ayıklama APK'sı yalnızca deneme içindir. Mağaza için ayrıca bir yayın anahtarı
  (release keystore) oluşturulur; bu anahtar depoya **asla** konmaz.
