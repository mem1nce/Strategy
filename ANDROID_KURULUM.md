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

Projede iki ön ayar hazır (`export_presets.cfg`): telefonda denemek için **Android** (APK) ve mağaza için
**Google Play** (AAB). İkisinde de yatay ekran, tam ekran, yalnızca arm64 ve titreşim izni; Google Play ön ayarında
satın alımlar için internet izni de var. Paket
adı `com.yerkure.strateji`, simge `icons/` (klasik, uyarlanabilir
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

## 4. Google Play'e yükle

Oyun ücretsiz indirilir, içinde tek seferlik satın alımlar vardır. Metinler, görseller, gizlilik sayfası ve form
cevapları `docs/play-store/` klasöründedir.

### 4a. Yayın anahtarını oluştur (bir kez)

1. PowerShell'i aç ve şunu çalıştır (anahtar proje klasörünün **dışına** yazılır):

   ```
   & "C:\Program Files\Microsoft\jdk-21.0.11.10-hotspot\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\Documents\yerkure-yayin.keystore" -alias yerkure -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Bir parola belirle ve sorulara cevap ver. Parolayı kimseye verme.
3. `yerkure-yayin.keystore` dosyasını ve parolasını güvenli bir yerde yedekle. GitHub'a **asla** koyma.

### 4b. Android derleme şablonunu kur (bir kez)

1. Önce 1. bölümdeki dışa aktarma şablonları kurulu olmalı.
2. Godot'da **Proje → Android Derleme Şablonunu Yükle...** seç ve **Yükle**'ye bas.
   Projede `android/` klasörü oluşur; bu klasör depoya girmez.

### 4c. AAB'yi üret

1. **Proje → Dışa Aktar...** aç, solda **Google Play** ön ayarını seç.
2. **Seçenekler** sekmesinde **Anahtar Deposu (Keystore)** bölümünü bul, **Release** satırlarını doldur: dosya
   olarak `yerkure-yayin.keystore`, kullanıcı olarak `yerkure`, parola olarak kendi parolan.
3. **Projeyi Dışa Aktar...** düğmesine bas. **Hata Ayıklama ile Dışa Aktar** kutusunun işaretini **kaldır**.
4. `builds/yerkure.aab` olarak kaydet. İlk derleme internetten dosya indirir, birkaç dakika sürebilir.

Her yeni yüklemede **Sürüm → Kod** (version/code) bir artmalı: 1, 2, 3…

### 4d. Play Console

1. Yeni uygulama oluştur: ad, dil Türkçe, **Oyun**, **Ücretsiz**.
2. `gizlilik.html` içindeki `[GELİŞTİRİCİ ADI]` ve `[E-POSTA]` yerlerini doldur, sayfayı bir web sitesine koy ve
   adresini Play Console'a yaz.
3. Formları `form_cevaplari.md`'ye, mağaza girişini `magaza_metinleri.md`'ye göre doldur.
4. **Test → Dahili test**e AAB'yi yükle ve kendi telefonunda dene.
5. Hesabın kişisel ve 13 Kasım 2023'ten sonra açıldıysa: **Kapalı test**te en az 12 kişi kesintisiz 14 gün kalmalı.
   Sonra **Üretime erişim için başvur**.

## 5. Satın alımları aç

Oyunun kodu hazır: Google Play ödeme eklentisi `addons/GodotGooglePlayBilling` altında ve etkin. Kalanlar
Play Console'da senin yapacakların:

1. **Ödeme profili:** Play Console → **Ayarlar → Ödeme profili**. Ad, adres ve banka bilgilerini sen gir.
2. **AAB'yi yükle:** 4. bölümdeki gibi **Dahili test**e bir AAB yükle. Eklentili bir paket yüklenmeden ürün sayfası açılmaz.
3. **Ürünleri oluştur:** **Play ile para kazanma → Ürünler → Tek seferlik ürünler**. `docs/play-store/urunler.md`'deki 19 ürünü
   aynı kimliklerle ekle, fiyatlarını gir ve her birini **etkinleştir**. Kimlik sonradan değişmez.
4. **Lisans testi:** Play Console → **Ayarlar → Lisans testi**ne kendi Gmail adresini ekle. Böylece denerken para çekilmez.
5. **Telefonda dene** (oyunu dahili test bağlantısından yükle):
   - Mağazada fiyatlar görünmeli. Görünmüyorsa ürün etkin değildir ya da yeni eklenmiştir; birkaç saat bekle.
   - Bir paket al: hemen açılmalı. Oyunu silip yeniden yükle: paket kendiliğinden geri gelmeli.
   - "Test kartı, reddeder" ile dene: paket açılmamalı.
   - Play Console → **Sipariş yönetimi**nden iade et (erişimi kaldır): oyunu yeniden açınca paket kilitlenmeli.

Düzenleyicide ve hata ayıklama APK'sında gerçek ödeme yoktur: mağaza "Deneme modu"nda çalışır, para çekmez.

Kaynaklar: [test zorunluluğu](https://support.google.com/googleplay/android-developer/answer/14151465),
[hedef Android sürümü](https://support.google.com/googleplay/android-developer/answer/11926878),
[Godot satın alım belgesi](https://docs.godotengine.org/en/stable/tutorials/platform/android/android_in_app_purchases.html).

## Notlar

- Paket adı `com.yerkure.strateji`. İlk yüklemeden önce istersen iki ön ayarda da değiştirebilirsin; Play'e
  yükledikten sonra değişmez.
- Hata ayıklama APK'sı yalnızca deneme içindir. Mağaza için ayrıca bir yayın anahtarı
  (release keystore) oluşturulur; bu anahtar depoya **asla** konmaz.
