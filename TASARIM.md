# TASARIM — Yerküre (çalışma adı)

Bu belge oyunun tek tasarım kaynağıdır. Bir kural değişecekse önce burası güncellenir.

## 1. Oyun

Gerçek dünya haritasında geçen, sadeleştirilmiş bir strateji oyunu. Tek oyunculu,
Android, yatay ekran. Godot 4.7, GDScript, 2D, Mobile renderer.

Oyuncu haritadan bir ülke seçer ve onu yönetir. Zaman 1 Ocak 2026'da başlar,
durdurulabilir ve üç hızda akar; bitiş tarihi yoktur.

Dünya haritası, bölgeler, birlikler, savaş, ekonomi, ticaret, diplomasi, yapay zekâ, kayıt/yükleme,
zafer/kaybetme koşulları, senaryolar, mücadeleler ve Android ön ayarı vardır; gerçek telefonda deneme
ve Google Play'de satın alma denemesi beklemektedir (bkz. 14. Yol haritası).

"Yerküre" geçici bir çalışma adıdır; kalıcı ad sonra seçilecek.

## 2. Harita verisi

Harita iki katmandır: **kurallar** kaba haritadan (1:110 milyon), **görünüş** ayrıntılı haritadan
(1:50 milyon) gelir. Bölgeler, adları, kimlikleri, komşulukları ve nüfusları kaba haritada hesaplanır
(aşağıda); ekranda aynı bölgeler gerçeğe yakın kıyılarla çizilir ("Ayrıntılı geometri" bölümü).

- **Kaynaklar** (Natural Earth, kamu malı), `tools/kaynak/` altında:
  - `ne_110m_admin_0_countries.geojson`: ülkeler (1:110 milyon ölçek, 177 kayıt)
  - `ne_10m_populated_places.geojson`: şehirler ve kasabalar (7342 kayıt)
  - `ne_50m_admin_0_countries.geojson`, `ne_50m_lakes.geojson`: ayrıntılı kıyılar ve göller
  - `ne_10m_rivers_lake_centerlines.geojson`: nehirler (git'e girmez; indirme adresi betiktedir)
- **Ayarlar:** `tools/bolge_ayarlari.json` bölge sayısı formülünün katsayılarını ve tohum
  seçiminin sayılarını tutar; değiştirip dönüştürücüyü yeniden çalıştırmak yeterlidir.
- **Dönüştürücü:** `tools/dunya_donustur.py` kaynakları `data/world.json` ve
  `data/regions.json` dosyalarına çevirir. Çalıştırmak için proje klasöründe:

  ```
  python -m pip install -r tools/requirements.txt     (yalnızca ilk seferde; shapely kurar)
  python tools/dunya_donustur.py
  python tools/ayrinti_uret.py      (data/geometry.json; dünya değişince yeniden çalıştırılır)
  ```

- **Oyun yalnızca `data/` altındaki dosyaları okur.** Kaynak dosyalar daha ayrıntılılarıyla
  değiştirilip dönüştürücü yeniden çalıştırılabilir; oyun kodu değişmez.

### Ülkeler

- Koordinatlar **Miller silindirik projeksiyonla** düzleme çevrilir. Harita 4096 birim
  genişliğinde, 2066 birim yüksekliğindedir (84,5° kuzey ile 58° güney arası).
- **Antarktika çıkarılır.** Geriye 176 ülke kalır.
- Polygon ve MultiPolygon desteklenir: adalar ayrı çokgendir, aynı ülkeye aittir.
- Kaynaktaki iç delikler yok sayılır. Başka bir ülkeyi tümüyle içine alan ülkeden o ülke
  oyulur (Güney Afrika'dan Lesotho).
- Art arda tekrar eden noktalar, çok küçük çokgenler ve alanı olmayan sivri uçlar atılır.
- **Ülke komşuluğu:** iki ülke ortak bir sınır noktası paylaşıyorsa komşudur.
- **Renk:** `MAPCOLOR9` alanı kullanılır; komşu iki ülke aynı rengi alırsa biri değiştirilir.

### Bölgeler

Her bölge bir şehrin çevresidir ve o şehrin adını taşır.

- **Bölge sayısı:** hedef = sabit + a × karekök(yüzölçümü km² / 1000) + b × karekök(nüfus /
  1 milyon), yuvarlanır, en az 1, en çok 60. Yüzölçümü projeksiyondan bağımsız gerçek alandır
  (eşit alanlı izdüşümle hesaplanır; Miller'ın kutuplara doğru büyütmesi sayıyı şişirmez).
  Şu anki katsayılar: sabit −0,5, a = 0,4, b = 0,5. Sonuç: Rusya, ABD, Çin, Kanada, Brezilya,
  Hindistan, Avustralya 35-56; Türkiye, Fransa, Almanya, İran, Meksika, Mısır 12-22;
  Yunanistan, Hollanda, Portekiz, Suriye 4-6; çok küçük ülkeler 1-2.
- **Tohum şehirler:** Her ülkede başkent her zaman seçilir. Sonra, seçilmişlere en uzak
  ve en kalabalık şehir eklenerek devam edilir (puan = en yakın tohuma uzaklık × nüfus^0,35);
  böylece bölgeler ülkenin her yanına yayılır. İki tohum arasındaki en az uzaklık ülkenin
  büyüklüğüne göredir: 0,5 × karekök(ülkenin harita alanı / hedef bölge sayısı). Yeterince
  uzak şehir kalmazsa bu aralık adım adım (en çok %30'una kadar) gevşetilir.
- **Büyük bölge sınırı:** en az 8 bölgeli ülkelerde hiçbir bölge ülke alanının %20'sini
  geçmemelidir. Geçen bölgedeki, tohumlara en uzak kasaba (nüfusu ne olursa olsun) da tohum
  yapılır; Sibirya, Sahra, Kuzey Kanada ve Avustralya'nın içi böyle bölünür. Bölgede hiç
  yerleşim yoksa (Libya'nın, Nijer'in, Mali'nin çölü, Grönland'ın kuzeyi) uyarı verilir.
- Verisinde şehri olmayan ülke tek bölgedir ve ülkenin adını taşır.
- Şehir, kaba kıyı çizgisi yüzünden ülke çokgeninin dışına düşse bile çokgene en çok
  4 birim uzaktaysa ülke koduna göre o ülkenin şehri sayılır.
- **Bölme:** Her ülke çokgeni, içindeki tohumlara göre "en yakın tohum" kuralıyla (Voronoi)
  bölünür. Tohumu olmayan çokgen (ada) bütünüyle en yakın tohumun bölgesine girer. Bir bölge
  birden çok çokgenden oluşabilir.
- **Küçük bölgeler:** alanı, ülkesindeki ortalama bölge alanının %20'sinden küçük kalan
  (başkent olmayan) bölge, en uzun sınırı paylaştığı aynı ülkeden bölgeye katılır.
- Bütün köşeler 0,01 birimlik ızgaraya oturtulur; komşu bölgeler sınırlarındaki noktaları
  birebir paylaşır. Bölgenin ana gövdesinden kopuk, 4 birim kareden küçük kırpıntılar
  sınırdaş olduğu bölgeye katılır.
- **Başkent:** Birden çok başkenti olan ülkelerde yönetim merkezi seçilir (Pretoria, La Paz).
  Kaynakta başkenti olmayan ülkede en büyük şehrin bölgesi başkent bölgesi sayılır.
- **Nüfus:** Ülke nüfusunun yarısı bölgelerin alanına, yarısı bölgelere düşen şehirlerin
  nüfusuna göre dağıtılır. Bölge nüfuslarının toplamı ülke nüfusuna eşittir.
- **Kara komşusu:** ortak bir sınır parçası paylaşan iki bölge (farklı ülkelerden olsalar da).
  Yalnızca tek köşede değenler komşu değildir. Tek istisna: iki ÜLKE kaynak veride yalnızca
  tek noktada değiyorsa (Türkiye ile Azerbaycan'ın Nahçıvan sınırı) o noktadaki bölgeleri
  komşu sayılır; çünkü gerçekte sınırdaştırlar, kaba ölçek sınırı noktaya indirmiştir.
- **Kıyı bölgesi:** en az bir kıyı (deniz) sınırı olan bölge kıyı bölgesi sayılır (`kiyi` alanı).
- **Deniz yolu:** kara komşusu olmayan iki kıyı bölgesi arasında, aralarındaki en kısa çizgi
  220 harita biriminden kısaysa ve başka bir karadan geçmiyorsa deniz yolu vardır. Her kıyı
  bölgesi için en yakın 3 deniz yolu tutulur (bir bölge, başka bir bölgenin en yakın 3'üne
  girdiği için bundan fazla deniz yoluna sahip olabilir).
- **Dünya bağlantısı:** kara komşuluğu ve deniz yollarıyla dünyadaki her bölgeye başka her
  bölgeden ulaşılabilir. 220 birim içinde deniz yolu bulamayan bir ada kalırsa (ör. uzak
  Pasifik adaları), o adanın en yakın kıyı bölgesi, erişilebilir ana kümenin en yakın kıyı
  bölgesine ek bir deniz yoluyla bağlanır.
- Kaba çokgenler `tools/ara/kaba_geometri.json`'da kalır (öteki betikler kullanır; oyuna girmez).

Şu anki sonuç: **1671 bölge**, 16 tek bölgeli ülke, 4111 kara komşuluğu, 727 kıyı bölgesi,
1255 deniz yolu.

### Doğrulama

Dönüştürücü her çalıştığında şunları denetler; hata varsa dosya yazmaz:

1. Kara komşuluğu ve deniz yolu iki yönlüdür; bir bölge çifti aynı anda ikisi de olamaz.
2. Komşu olan her ülke çiftinde en az bir bölge çifti komşudur (ve tersi).
3. Bir ülkenin bölgelerinin toplam alanı ülke alanından en fazla %1 sapar.
4. Aynı kara parçasındaki bölgeler komşuluk zinciriyle birbirine ulaşır.
5. Her ülkenin tam bir başkent bölgesi, her bölgenin çokgeni ve çokgeninin içinde etiket
   noktası vardır.
6. Kara komşuluğu ve deniz yollarının birleşimiyle dünyadaki her bölgeye her bölgeden
   ulaşılabilir (bağlantı tamamlama adımı bunu zaten garanti eder; bu denetim onu doğrular).

En az 8 bölgesi olduğu hâlde bir bölgesi ülke alanının %20'sini geçen ülkeler **uyarı**
olarak listelenir (hiç yerleşimi olmayan çöller).

### `data/world.json`

```json
{
	"genislik": 4096,
	"yukseklik": 2066,
	"ulkeler": [
		{
			"id": "TUR",
			"ad": "Türkiye",
			"kita": "Asya",
			"nufus": 83429615,
			"gsyh_milyon_dolar": 761425,
			"renk": 8,
			"etiket": [2440.63, 847.61],
			"anakara_kutusu": [2345.77, 811.23, 211.89, 82.72],
			"komsular": ["ARM", "AZE", "BGR", "GEO", "GRC", "IRN", "IRQ", "SYR"],
			"baskent_bolgesi": "TUR_1",
			"bolgeler": ["TUR_1", "TUR_2", "TUR_3", "TUR_4", "TUR_5", "TUR_6"]
		}
	]
}
```

`id` ← `ADM0_A3`, `ad` ← `NAME_TR` (yoksa `NAME`), `kita` ← `CONTINENT`, `nufus` ← `POP_EST`,
`gsyh_milyon_dolar` ← `GDP_MD`, `renk` ← `MAPCOLOR9`, `etiket` ← `LABEL_X`/`LABEL_Y`.
`anakara_kutusu`, ülkenin en büyük kara parçasını saran dikdörtgendir (kamera için).
Ülke çokgenleri bu dosyada durmaz; bölgelerin çokgenleri `regions.json` içindedir.

### `data/regions.json`

```json
{
	"bolgeler": [
		{
			"id": "TUR_1",
			"ad": "Ankara",
			"sahip": "TUR",
			"baskent": true,
			"nufus": 12950188,
			"kiyi": false,
			"etiket": [2422.26, 834.39],
			"kara_komsulari": ["TUR_2", "TUR_4", "TUR_5", "TUR_6"],
			"deniz_gecisleri": []
		}
	]
}
```

- Bölge `id`'si ülke kodu ve sıra numarasından oluşur; başkent bölgesi 1 numaradır.
- Şehir adı kaynaktaki `NAME_TR` alanından gelir (yoksa `NAME`); ülke kodu `ADM0_A3`,
  nüfus `POP_MAX`, başkentlik `FEATURECLA` alanından okunur.
- `sahip`: oyun başındaki sahip ülke. Oyun içinde değişebilir.
- `kiyi`: en az bir kıyı sınırı olan bölgede `true`.
- Uzaklık hesaplarında (deniz yolu, menzil) buradaki `etiket` kullanılır; ekranda ad, ayrıntılı
  geometrideki etikete yazılır.

### Ayrıntılı geometri (`data/geometry.json`)

`tools/ayrinti_uret.py` aynı bölgeleri 1:50 milyonluk kaynaktan yeniden keser; oyunun kuralları
buna bağlı değildir.

- Ülkelerin kıyısı ve sınırı kaynaktaki gibidir. Ülke içindeki bölge sınırları aynı şehirlerin
  çevresine göre kesilir, sonra hafifçe kıvrılır ki cetvelle çizilmiş gibi durmasın. Komşu bölgeler
  sınırlarını birebir paylaşır.
- Oyunda olmayan çok küçük ülkelerin karadaki parçaları (Andorra, Lihtenştayn…) kaba haritada hangi
  ülkeye düşüyorsa ona katılır.
- Büyük **göller** ve **nehirler** karaya kırpılır.
- Her şey üçgenlere ve çizgi ağlarına çevrilmiş, iki ayrıntı düzeyinde (yakın, uzak) saklanır; oyun
  açılırken hiçbir şey üçgenlenmez. Diziler ikilidir: deflate + base64 (`sim/geometri.gd` okur).
- Betik sonucu denetler: bütün bölgeler var, çokgenler geçerli, örtüşme yok; hata varsa yazmaz.

Formüllerde kullanılan sabitler `data/balance.json` dosyasındadır.

### Veriyle ilgili bilinmesi gerekenler

- Bu ölçekte çok küçük ülkeler **yoktur** (ör. Singapur, Malta, Bahreyn, Vatikan).
- Sınırlar Natural Earth'ün "fiilî durum" çizimidir; oyunun bir görüşünü yansıtmaz.
  Kaynakta ayrı kayıt olan tartışmalı ya da bağımlı yerler ayrı ülke gibi çizilir:
  Batı Sahra, Kuzey Kıbrıs, Somaliland, Kosova, Tayvan, Filistin, Falkland Adaları,
  Grönland, Porto Riko, Yeni Kaledonya, Fransız Güney Toprakları.
- Adlar kaynaktaki `NAME_TR` alanından gelir (ör. "Çin Halk Cumhuriyeti", "Beyaz Rusya").
- Şehir verisi 1:10 milyon ölçektedir (ör. Türkiye için 83 yerleşim). Şehir nüfusları
  kaynaktaki `POP_MAX` alanıdır. Tohum seçimi ülkeye yayılmayı nüfustan önde tuttuğu için
  bazen büyük bir şehir yerine diğer tohumlardan daha uzaktaki komşusu seçilir (Türkiye'de
  Adana yerine Tarsus, Bursa ve Konya hiç seçilmez).

## 3. Harita görünümü

- Harita **"çokgen → bölge → sahip ülke"** mantığıyla çalışır: her çokgen, bölgesinin o anki
  sahibinin rengini alır. Sınır çizgisinin türü de iki yanındaki bölgelerin sahibine göre
  belirlenir. Bir bölge el değiştirince harita ve ülke sınırları kendiliğinden güncellenir.
- Görünüşün ayrıntısı (renkler, yazı tipleri, simgeler) [STIL.md](STIL.md)'dedir; özetle:
- **Deniz** koyu laciverttir; kıyıya yaklaştıkça açılır ve hafif dalgalanır (oyun akarken).
- **Kara:** ülkeler renk indeksine göre dokuz renkten birini alır (komşular farklı renktedir);
  üstüne Natural Earth gölgeli kabartması ve hafif bir kâğıt dokusu biner.
- **Harita modları** (sol kenardaki düğmeler; yalnızca görünüm, kural değil): **Siyasi**
  (ülke renkleri), **Diplomasi** (sen / müttefik / pakt / savaştığın / tarafsız), **Ekonomi**
  (bölgelerin günlük sanayisi, logaritmik renk merdiveni), **Ticaret** (bkz. 9d).
- Çokgenler büyükten küçüğe çizilir; iç içe ülkelerde küçük olan üstte kalır (Lesotho).
- **Sınırlar:** kıyı ince ve açık mavi, ülke sınırı koyu ve net (iki yanında o yandaki ülke
  renginin koyusuyla), bölge sınırı ince ve soluktur. Hepsi yakınlıktan bağımsız olarak ekranda
  aynı kalınlıkta görünür. Göller deniz rengindedir; nehirler yakınlaşınca ince mavi çizgidir.
- **Uzaktan** harita sadedir: yalnızca ülkeler, ülke sınırları ve büyük ülkelerin adları.
- **Yakınlaşınca** (yakınlık 2,4 ile 3,4 arasında yavaşça; bölgeler sıklaştığı için eskiden
  1,7-2,6 idi) bölge sınırları, bölge adları ve başkent bölgelerindeki yıldızlar belirir; ülke
  adları solar ve daha da yakında kaybolur. Tümen kutuları bu belirme en az yarıya varınca
  (yakınlık ~2,9) çizilir.
- **Adlar:** ülke adı, ülkenin en büyük kara parçasının uzun ekseni boyunca döner ve parçaya
  sığacak boyda yazılır (uzun adlar iki satır); ekranda okunacak boya gelmeyen ad yazılmaz.
  Bölge adı, bölge ekranda adına yetecek kadar büyükse yazılır. Adlar üst üste binmez;
  çakışmada büyük ülkenin, bölgelerde başkentin ve kalabalık bölgenin adı kalır.
- Seçili bölgenin dolgusu parlar ve kenarı beyazdır, ülkesi hafif beyaz bir çerçeve taşır;
  oyuncunun ülkesi her zaman ince altın çerçeveyle işaretlenir.
- **Savaştaki ülkeler** (yalnızca oyuncuyla savaşta olanlar) kırmızı bir dış çerçeveyle
  işaretlenir (`HaritaGorunumu.savaslari_yenile()`, savaş ilan edilince/barış yapılınca
  çağrılır).
- **Yeni işgal edilen bölgeler** (son `isgal_cezasi_gun` (60) gün içinde el değiştirmiş,
  hâlâ ev sahibine dönmemiş — bkz. 9. Ekonomi'deki üretim cezası) turuncu bir çerçeveyle
  işaretlenir (`HaritaGorunumu.isgalleri_yenile()`, her oyun günü başında çağrılır).
  Çerçeveler öncelik sırasıyla üst üste çizilir: savaş/işgal en altta, oyuncu çerçevesi
  üstte — aynı kenar birden fazla çerçeveye girerse üsttekinin rengi görünür.

**Çizim tekniği** (`gorsel/harita_zemini.gd`): Bölgeler tek tek düğüm değildir. Dolgular, sınırlar,
kıyılar, göller ve nehirler `data/geometry.json`'daki hazır ağlardır ve oyun boyunca hiç değişmez.
Değişen her şey küçük bir **durum dokusundadır**: bölge başına bir piksel sütunu; dolgu rengi, sahibi,
savaş sisi ve vurgusu. Bir bölge el değiştirince ağ yeniden kurulmaz, yalnızca o pikseller yazılır;
sınırın ülke sınırı mı bölge sınırı mı olduğunu da ekran kartı iki yandaki bölgenin sahibine bakarak
bulur (`kara`, `sinir`, `cerceve`, `nehir` gölgelendiricileri).

- Yakında ayrıntılı, uzakta sade ağ çizilir. Yakın ağ karelere bölünmüştür; ekranda olmayan kare
  çizilmez.
- Çizgi kalınlığını gölgelendirici verir; yakınlık değişince hiçbir şey yeniden kurulmaz.
- Adlardan yalnızca ekrandakiler çizilir; bölge adlarının hangi yakınlıkta görüneceği açılışta bir
  kez hesaplanır.

## 4. Kamera ve dokunma

Fare ya da klavye varsayılmaz. Bilgisayarda sınama için "Emulate Touch From Mouse"
açıktır: fareyle sürükleme tek parmak gibi çalışır, fare tekerleği yakınlaştırır.

| Hareket | Sonuç |
|---|---|
| Tek dokunuş | O noktadaki bölgeyi seçer |
| Tek parmakla sürükleme | Haritayı kaydırır |
| İki parmakla kıstırma | Yakınlaştırır / uzaklaştırır |

- Parmak **12 pikselden** az oynadıysa dokunuş, fazla oynadıysa kaydırma sayılır.
  Kaydırma ya da kıstırma bittiğinde seçim yapılmaz.
- Dokunulan noktada bölge yoksa **30 piksel** içindeki en yakın bölge seçilir (küçük
  bölgeler ve adalar için). O da yoksa seçim kalkar.
- İç içe ülkelerde en küçük olan seçilir.
- **En uzak görünüm:** dünyanın tamamı ekrana sığar. **En yakın görünüm:** 16 kat;
  Lüksemburg bu yakınlıkta yaklaşık 100 × 160 piksel yer kaplar.
- Kamera haritadan uzaklaşamaz. Yatayda harita kenarı ekranın içine giremez. Dikeyde
  harita, üst çubuğun ve alt panelin altından çıkarılabilsin diye biraz daha
  kaydırılabilir; açılan yer deniz rengindedir.
- Arayüze (panel, düğme) dokunuş haritaya geçmez.

## 5. Ana menü ve ülke seçimi

Temel çözünürlük 1920 × 1080, yatay. Ölçekleme `canvas_items`, en-boy `expand`.

**Ana menü** (`AnaMenu`): oyun açılır açılmaz haritanın üstünde görünen, dokunuşu yutan menü.
Arkasında harita yavaşça kayar (animasyonlar kapalıysa durur).

- **Kayıt kartı** (herhangi bir kayıt varsa): üç kayıt sekmesi, seçili kaydın ülkesi, bayrağı ve
  tarihi, **"Devam et"**. Basılınca açılışta okunan kayıt `Oyun.kayittan_yukle()` ve
  `Zaman.durumu_uygula()` ile uygulanır (bkz. 11. Kayıt).
- **Yeni oyun**, **Mücadeleler**, **Nasıl oynanır**, **Ayarlar**; sağ altta **günün mücadelesi**
  (5c-1), **Başarımlar** ve **Mağaza**.
- Bunların her biri **tam ekran sayfadır** (`MenuSayfasi`). Sayfalar üst üste açılır (ör. Yeni oyun →
  Özel kurallar → Mağaza); geri düğmesi ve telefonun geri tuşu bir öncekine döner. Sayfa ilk
  açıldığında kurulur ki oyun hızlı açılsın.

**Yeni oyun** (`YeniOyunPaneli`): solda **Harita** (5e), **Senaryo** (5a), **Zorluk** (5b), **Savaş
sisi** (10c) ve **Özel kurallar** (5d); sağda seçilenlerin açıklaması ve **"Başla"**. Kilitli bir
seçenek seçilebilir: hangi ürünle açılacağı yazar, "Başla" yerine "Mağazada gör" çıkar. Seçili kayıt
doluysa silineceği sorulur (`KayitYoneticisi.sil()`). `Oyun`/`Dunya` zaten hiç kayıt uygulanmadan
taze kurulmuş olduğundan başka bir şey gerekmez; oyuncu "Ülkeni seç" akışına düşer.

**Nasıl oynanır** (`ElKitabiPaneli`): solda konular, sağda kısa maddeler. Metinler
data/handbook.json'dadır; bir kuralın sayısı değişince oradaki sayı da güncellenir.

**Ayarlar** (`AyarlarPaneli`), dört bölüm:

- **Görüntü:** harita teması (10e-2), Grafik: Düşük / Yüksek (10d), **kare hızı** (30 / 60 / en yüksek;
  düşük hız pili korur), 3B modeller (10d-1), animasyonlar, yazı boyutu (10h).
- **Ses:** ses düzeyi, ses paketi (10e-3), müzik, sessiz, titreşim.
- **Oyun:** dil (10g), rehber (10e-1), kaydı sil (onaylı; seçili kayıt).
- **Hakkında:** sürüm, gizlilik metni, dış kaynakların ve Godot'nun lisans metinleri (`lisanslar/`); motorun
  kütüphanelerinin lisansları düğmeyle açılır.

Menü kapanınca (Yeni oyun ya da Devam et) aşağıdaki ülke seçimi akışı başlar:

1. Oyun, üstte **"Ülkeni seç"** yazısıyla açılır. Zaman durmuştur, zaman düğmeleri kilitlidir.
2. Bir bölgeye dokununca **alt panel** açılır ve **"Bu ülkeyle oyna"** düğmesi görünür;
   düğme, dokunulan bölgenin ülkesini seçer.
3. Düğmeye basınca: ülke kalın beyaz çerçeveyle işaretlenir, adı üst çubuğa yazılır,
   kamera o ülkeye kayar, "Ülkeni seç" yazısı kalkar, zaman düğmeleri açılır.
   Zaman durmuş kalır; oyuncu "Devam"a basarak başlatır.
4. Sonrasında başka bölgelere dokununca bilgi paneli yine açılır ama "Bu ülkeyle oyna"
   düğmesi görünmez. Ülke bir kez seçilir, değiştirilemez.

**Alt sayfa** (`AltPanel`): seçilen bölge, ordu, filo ya da geçit.

- Başlıkta bayrak, ad ve rozetler ("Başkent", "Senin", "Savaşta"…), sağda ×.
- Solda karolar: nüfus, ülkenin GSYH'si, birlikler, arazi, komşu ülkeler (kara ve deniz komşusu
  **ülke** sayıları; `Dunya.komsu_ulkeler()`), bölgede özgün bina varsa kartı (8p), altta ülkenin
  bonusu. Sağda eylem düğmeleri.
- **Komşu ülkeler karosuna** dokununca seçili bölgenin ülkesine kara komşusu olan ülkeler bütün
  topraklarıyla yeşil-turkuaz, yalnızca deniz yoluyla komşu olanlar turuncu boyanır; tekrar basınca
  kapanır. Açıkken başka bölge seçilirse vurgu yeni bölgeye geçer.
- Kendi tümenlerinin olduğu bölgede sayfa **"Ordu"** sekmesiyle açılır (tümenler seçilidir, haritada
  hedefe dokunmak yürütür); **"Bölge"** sekmesi bölgenin bilgisini ve inşa düğmelerini gösterir.
- Ülke seçilmeden önce sayfa ülkenin kendisini gösterir: nüfus, sanayi ve ordu çubukları, özgün birimi
  ve özgün binası (8p).

**Kenarlar**

- **Üstte solda** ülke kartı: bayrak, bölge ve tümen sayısı, hazine ve günlük net, petrol, maden,
  istikrar, asker; dokununca Bütçe açılır. Altında **inşa göstergesi** ("Fabrika · 30 gün", kuyrukta
  iş varsa "+1 sırada"; bkz. `Oyun.onde_ki_is()`).
- **Üstte sağda** tarih, durdur/devam ve üç hız düğmesi.
- **Sol kenar:** harita modları ve haberler. **Sağ kenar:** Görevler, Sıralama, Teknoloji, Ticaret ve
  "Ordu YZ". İkisi de ülke seçilince çıkar.

- Dokunulabilir her öğe en az **96 × 96 px**; daha ince görünen düğmenin dokunma alanı da 96'dır
  (`GenisDugme`).
- Arayüz yazıları en az 21 px (`YAZI_MINIK`); "Yazı boyutu: Büyük" hepsini %12 büyütür.
- Arayüz, çentik ve yuvarlak köşelerin dışında, güvenli alanın (safe area) içinde kalır.
- Geri alınamayan işlerden (savaş ilanı, terhis, kaydı silme, politika değişikliği) önce onay
  penceresi çıkar (`OnayPenceresi`).

## 5a. Senaryolar

`sim/senaryo.gd` (Senaryo; durumsuz, işlevler `oyun` alır); tanımlar data/scenarios.json.
Senaryolar kurallarla tanımlanır: gerçek bir çatışmayı ya da başka bir oyunun senaryosunu
canlandırmaz.

- Ana menü → Yeni oyun panelinde **"Senaryo: …"** düğmesi senaryolar arasında döner; altında
  seçili senaryonun açıklaması yazar. Senaryo yeni oyun kurulurken (oyuncu ülkesini seçmeden
  önce) uygulanır; oyuncu savaşta başlayan bir ülkeyi de seçebilir.
- Tanımdaki alanlar (hepsi isteğe bağlı):
  - `hazine_carpani`: bütün başlangıç hazineleri bu katsayıyla çarpılır.
  - `ordu_carpani`: her ülkeye, başlangıç tümen sayısının (katsayı − 1) katı kadar ek tümen
    (başkentinde, en yaygın türünden).
  - `istikrar`: bütün ülkelerin başlangıç istikrarı.
  - `olay`: başta başlatılan ekonomik olay (data/events.json id'si).
  - `rastgele_savas`: oyunun tohumlu üreteciyle seçilen bu kadar doğrudan komşu ülke çifti
    savaşta başlar (her ülke en çok bir savaşta).
  - `otomatik_ittifak`: her ülke, ittifak sınırı elverdikçe en güçlü kara komşusuyla ittifak
    kurar (ülkeler güçten zayıfa sırayla).
  - `buyuk_gucler`: {`sayi`, `ordu_carpani`, `hazine_carpani`}; başlangıçta güç sıralamasının ilk
    `sayi` ülkesine (sıralama paneliyle aynı güç) yalnızca onlara uygulanan ordu ve hazine çarpanı.
  - `kucuk_gucler`: aynısı, sıralamanın son `sayi` ülkesine.
- Senaryolar: **Serbest oyun** (herkes barışta), **Büyük kriz** (hazineler ×0,5, istikrar 50,
  petrol krizi), **Silahlanma yarışı** (ordular ×1,5, hazineler ×2), **Ateş çemberi** (12 komşu
  çifti savaşta), **İttifaklar dünyası** (otomatik ittifaklar).
- **Senaryo paketi 2** (`senaryo_paketi_2`; Premium'da da var): **Altın çağ** (hazineler ×3,
  istikrar 90, ticaret patlaması; barışçıl bir ekonomi yarışı), **Kırılgan barış** (6 komşu çifti
  savaşta, istikrar 40, küresel durgunluk), **Devler çağı** (en güçlü 8 ülkenin ordusu ve hazinesi ×2).
- **Senaryo paketi 3** (`senaryo_paketi_3`; Premium'da da var): **Bloklar çağı** (otomatik ittifaklar,
  ordular ×1,5, hazineler ×1,5), **Küçüklerin çağı** (en zayıf 120 ülkenin ordusu ×2, hazinesi ×3),
  **Büyük fırtına** (20 komşu çifti savaşta, petrol krizi, hazineler ×1,5).
- Kayıtta senaryonun id'si saklanır (yalnızca bilgi; etkileri zaten oyun durumundadır).

## 5b. Zorluk seviyesi

`sim/zorluk.gd` (Zorluk); tanımlar data/difficulty.json. Yeni oyun panelindeki **"Zorluk: …"**
düğmesi seviyeler arasında döner; altında açıklaması yazar. Oyun içinde değiştirilemez, kayıtta
saklanır (`Oyun.zorluk`).

Çarpanlar **yalnızca oyuncunun ülkesine** uygulanır; yapay zekâ ülkelerinin birbirleriyle dengesi
hiçbir seviyede değişmez (uzun koşu ölçümleri geçerli kalır). Normal bütün çarpanları 1 yapar.

| | Kolay | Normal | Zor |
|---|---|---|---|
| Sanayi geliri (`gelir`) | ×1,25 | ×1 | ×0,85 |
| Başlangıç hazinesi (`hazine`, ülke seçilince bir kez) | ×1,5 | ×1 | ×0,7 |
| Tümenlerin verdiği hasar (`hasar`) | ×1,15 | ×1 | ×0,9 |
| YZ'nin oyuncuya savaş ilanı güç eşiği (`yz_savas_esigi`) | ×1,5 | ×1 | ×0,65 |
| YZ'nin oyuncuya dokunmadığı gün (`dokunulmazlik_gun`) | 180 | 90 | 30 |

## 5c. Mücadeleler

`sim/mucadele.gd` (Mucadele); tanımlar data/challenges.json. Mücadele, belli bir ülkeyle belli
bir sürede belli bir hedefe ulaşılan bölümdür. Kurallarla tanımlanır; gerçek bir çatışmayı
canlandırmaz.

- **Tanım:** ad, açıklama, simge, `ulke` (oyuncunun ülkesi), `senaryo` (5a'daki id), `zorluk`,
  `sure_gun`, `olcu`, `yildizlar` (üç eşik) ve isteğe bağlı `savas` (oyuncuya savaş açacak
  ülkelerin id'leri), `savas_gun` ve `barissiz_gun`. Savaş sisi kapalıdır.
- **Hazırlık:** `savas` listesindeki ülkeler mücadelenin `savas_gun`. gününde (0: hemen) oyuncuya
  savaş açar; hazırlıkta kurulan pakt bu savaşı önlemez, kurulan ittifak ise olağan kurala göre
  müttefiki savaşa sokar. Hazırlık sürerken göstergede "Savaşa 45 gün" yazar. (Hazırlıksız
  başlayan savunmada küçük ordulu ülke ilk haftalarda, ne yapılırsa yapılsın, toprağının çoğunu
  kaybediyordu.)
- **Barışsız günler:** o ülkelerle savaş başladıktan sonraki ilk `barissiz_gun` gün barış yapılamaz
  (iki yönde de; yoksa oyuncu tazminatla barış satın alıp hedefi savaşmadan tutturabilirdi). Barış
  panelinde "Reddeder" ve nedeni yazar. Süre dolunca barış olağan kurallarla yapılır.
- **Ölçüler:**
  - `bolge`: oyuncunun bölge sayısı; çok olan iyidir.
  - `kayip`: oyuncunun başlangıç bölgelerinden artık kendisinde olmayanların sayısı; az olan iyidir.
  - `gelir`: oyuncunun son günkü toplam geliri (bir ondalığa yuvarlanır, üst çubuktaki gibi); çok
    olan iyidir.
  - `guc_sirasi`: güç sıralamasındaki yeri (1 en güçlü; bkz. sıralama paneli); az olan iyidir.
  - `alinan`: `savas` ülkelerinin oyun başındaki bölgelerinden şu an oyuncunun elinde olanların
    sayısı; çok olan iyidir.
- **Yıldız:** "çok iyi" ölçüde aşılan, "az iyi" ölçüde altında kalınan eşik sayısı (0-3).
  - Süre dolunca mücadele biter ve yıldız o anki ölçüden hesaplanır.
  - "Çok iyi" ölçüde üçüncü eşiğe süre dolmadan ulaşılırsa mücadele hemen 3 yıldızla biter.
  - Oyuncunun ülkesi teslim olursa mücadele 0 yıldızla biter.
  - Mücadele bir kez biter (`Oyun.mucadele_bitti(yildiz)`); oyun kilitlenmez, oyuncu serbestçe
    sürdürebilir. Mücadelede kıta zaferi (12) denetlenmez.
- **En iyi yıldızlar** oyunlar arasında kalıcıdır: `user://mucadeleler.json` (başarımlar gibi
  kayıttan ayrı; sınamalar ayrı dosya kullanır). Yalnızca daha iyisi yazılır.
- **Kilit:** bir mağaza ürününün `acar.mucadele` listesinde geçen mücadele kilitlidir (10e-2).
  P1'deki iki mücadele ücretsizdir. Paketteki her mücadele Premium'da da vardır.
- **Başlangıç:** senaryo ve zorluk uygulanır, oyuncunun ülkesi seçilir (ülke seçme adımı yok),
  başlangıç bölgeleri ve saati saklanır; `savas_gun` 0 ise savaşlar hemen başlar.
- **Arayüz:**
  - Ana menüde **"Mücadeleler"** düğmesi; her mücadele bir kart: ad, ülke, süre, hedef, açıklama,
    en iyi yıldızlar ve "Başla" (kilitliyse "Mağazada gör"). Kartlar pakete göre gruplanır
    ("Ücretsiz", "Mücadele paketi 1"…); grup başlığında kilitliyse "Kilitli" rozeti ve gruptaki
    toplam yıldız ("4 / 18") yazar. Grubun paketi, mücadeleyi açan ürünlerin en dar olanıdır
    (`Magaza.paketi`; Premium değil, paketin kendisi). Kayıtlı oyun varken başlamak, yeni
    oyundaki gibi eski kaydın silineceğini sorar.
  - Oyunda üst çubuğun altında hedef göstergesi: yıldızlar, ölçü ve kalan gün; dokunulmaz. Ölçü
    "7 / 9 bölge", "Gelir: 12,4 / 15,0", "Güç sırası: 31 (hedef ilk 25)", "Alınan: 2 / 4 bölge"
    (sıradaki yıldızın eşiği) ya da "Kayıp: 1 bölge (en çok 3)" (şu anki yıldızları korumak için
    sınır).
  - Bitince sonuç ekranı: yıldızlar, başlık ("Mücadele tamamlandı" / "Mücadele başarısız"), oyun
    özeti; "Kapat"tan sonra oynamaya devam edilebilir.
- **Kayıt:** mücadele id'si, başlangıç saati, başlangıç bölgeleri, savaşların başlayıp başlamadığı
  ve bitti mi, kaç yıldız oyun kaydındadır.
- **Mücadeleler (ücretsiz):**
  - **Küçük ülke, büyük hayal:** Macaristan (5 bölge) ile 3 yılda büyü (`bolge`; 9 / 12 / 16 bölge).
  - **Dayan:** Finlandiya; Norveç 90 gün sonra savaş açacak, bir yıl barışa yanaşmayacak; hazırlan
    ve savaş başladıktan sonra 2 yıl topraklarını koru (`kayip`; en çok 6 / 3 / 1 bölge kaybı).
- **Mücadele paketi 1** (`mucadele_paketi_1`; Premium'da da var), kolaydan zora:
  - **Kalkınma hamlesi:** Vietnam, 2 yıl; günlük gelir 13 / 16 / 20 (başta ~9,4). Yapay zekâ
    sonda 10-12,5'te kalıyor.
  - **Kriz yılı:** İspanya, Büyük kriz senaryosu, 1 yıl; günlük gelir 90 / 100 / 110. Yapay zekâ 82-86.
  - **Karşılık:** Kenya; Etiyopya 30 gün sonra savaş açar; savaş başladıktan sonra 1 yılda onun
    18 bölgesinden 12 / 15 / 18'ini al (`alinan`; teslim ettirmek kalanını da verir). Yapay zekâ
    sonda 5-10 (yıl içinde en çok 12-14). (Hazırlıksız başlayınca hiçbir şey yapmayan oyuncu 5 günde
    teslim oluyordu; Tanzanya'ya karşı yapay zekâ bile 12-16 alıyordu, fazla kolay.)
  - **Zirveye tırman:** Kazakistan (güç sırası ~62), 3 yıl; sonda güç sıralamasında ilk 25 / 15 / 8.
    Yapay zekâ sonda 28-35 (bir koşuda teslim oldu); sıra yıl içinde çok oynar.
  - **Silahların gölgesinde:** Polonya, Silahlanma yarışı senaryosu, 3 yıl; 16 / 22 / 30 bölge.
    Saldırgan yapay zekâ sonda 4, 13, 34.
  - **İki cephe:** Arjantin; Şili ve Bolivya 180 gün sonra birlikte savaş açar, bir yıl barış yok;
    savaş başladıktan sonra 2 yıl (`kayip`; en çok 10 / 5 / 2). Yapay zekâ 11-17 kaybediyor.
    (90 gün hazırlıkla yapay zekâ 20-24 kaybedip teslim oluyordu; Kenya'ya Etiyopya ve Somali
    birlikte saldırınca 3 koşunun 2'sinde teslim; Mısır ve Tayland'da iki komşu fazla zayıf.)
- **Mücadele paketi 2** (`mucadele_paketi_2`; Premium'da da var), kolaydan zora:
  - **Petrol fırtınası:** Suudi Arabistan, Büyük kriz senaryosu, 2 yıl; günlük gelir 120 / 135 / 150
    (başta ~13). Yapay zekâ 107-113.
  - **Batı Afrika'nın yükselişi:** Nijerya (19 bölge), 3 yıl; 28 / 38 / 48 bölge. Yapay zekâ hiç
    savaşmadan 19'da kalıyor; saldırgan yapay zekâ 37-46'ya çıkıp bir koşuda 6'ya düştü.
  - **İttifak ağı:** Romanya (güç sırası ~56), İttifaklar dünyası senaryosu, 3 yıl; sonda ilk
    60 / 45 / 30. Yapay zekâ sonda 85-111.
  - **Çemberin ortasında:** Türkiye, Ateş çemberi senaryosu, 2 yıl; 24 / 28 / 34 bölge. Yapay zekâ
    15-23; saldırgan yapay zekâ iki koşuda da teslim oldu.
  - **Karşı hamle:** Fas; Cezayir 30 gün sonra savaş açar; 1 yılda onun 21 bölgesinden
    12 / 16 / 20'sini al. Yapay zekâ bir koşuda 11 aldı, ötekinde teslim oldu. (Peru'ya Ekvador ya da
    Kolombiya saldırınca yapay zekâ bile üç ayda hepsini alıyordu; Ekvador'a Peru saldırınca
    yapay zekâ iki ayda teslim oluyordu.)
  - **Üç cephe:** Zimbabve; Mozambik, Botsvana ve Zambiya 180 gün sonra birlikte savaş açar, bir yıl
    barış yok; savaş başladıktan sonra 2 yıl (`kayip`; en çok 6 / 3 / 1). Yapay zekâ 4 koşunun
    ikisinde teslim oldu, ikisinde savaşı kazandı. (İki saldırganla 2 koşuda hiç kayıp yoktu.)
- **Mücadele paketi 3** (`mucadele_paketi_3`; Premium'da da var):
  - **Ada ekonomisi:** Endonezya, 2 yıl; günlük gelir 125 / 145 / 165 (başta 15). Yapay zekâ 108-121.
  - **Dağların ülkesi:** Peru (16 bölge), 3 yıl; 26 / 34 / 42 bölge. Saldırgan yapay zekâ bir koşuda 43'e
    çıkıp 26'da bitirdi, ötekinde 28'den 2'ye düştü.
  - **Bloklar arasında:** Kolombiya (17 bölge), Bloklar çağı senaryosu, 3 yıl; 30 / 36 / 44 bölge. Saldırgan
    yapay zekâ 26-31.
  - **Küçüğün yükselişi:** Uruguay (güç sırası 126), Küçüklerin çağı senaryosu, 3 yıl; sonda ilk
    100 / 80 / 60. Yapay zekâ sonda 129-131 (en iyi anı 82); saldırgan yapay zekâ iki koşuda da teslim oldu.
  - **Fırtınanın gözü:** Tayland (13 bölge), Büyük fırtına senaryosu, 2 yıl; 20 / 26 / 32 bölge. Saldırgan
    yapay zekâ 21-31'e çıkıp elinde tutamadı.
  - **İki komşu:** Tanzanya; Mozambik ve Zambiya 180 gün sonra birlikte savaş açar, bir yıl barış yok; savaş
    başladıktan sonra 2 yıl (`kayip`; en çok 6 / 3 / 1). Yapay zekâ bir koşuda kazandı, birinde hemen teslim oldu.
    (Avusturya'ya iki komşu saldırınca hep teslim oluyordu; Romanya'da hiç kayıp yoktu.)
  Ülkeler ve eşikler ölçüm koşularıyla seçilir (`tests/mucadele_olc.gd`): oyuncu ülkesini yapay
  zekâ yönetir; `--saldirgan` ayrıca barıştayken en zayıf komşuya savaş açar, `--pasif` hiçbir
  şey yapmaz. Bir yıldız, yapay zekânın ulaştığından biraz iyisi; üç yıldız, iyi bir oyunu ister.

## 5c-1. Günün mücadelesi

Her gün herkese aynı, tarihten türeyen bir mücadele; sunucu yoktur.

- **Tanım:** id `gunluk_YYYY-AA-GG` (cihazın yerel tarihi). Tanım, tarih metninden türeyen tohumla
  (FNV-1a, bütün cihazlarda aynı) data/challenges.json → "gunluk" havuzundan seçilir: `ulkeler`
  (orta büyüklükte, komşulu ülkeler), `zorluklar` ve `secenekler` (süre ve yıldız eşikleri).
  Senaryo her zaman serbest; savaş sisi kapalı (öteki mücadeleler gibi).
- **Ölçü `kazanilan`:** oyuncunun bölge sayısı eksi başlangıçtaki bölge sayısı (net kazanç); çok olan
  iyidir. Eşikler ülkeden bağımsızdır (ör. 3 yılda 3 / 6 / 10 bölge).
- Yükleme: kayıttaki id'den tanım aynı tarihle yeniden türetilir (gece yarısı geçse de aynı mücadele
  sürer). En iyi yıldız, her gün için ayrı, öteki mücadelelerle aynı dosyada saklanır.
- **Arayüz:** Mücadeleler ekranının en üstünde "Günün mücadelesi · 16 Aralık 2026" grubu ve kartı;
  ücretsizdir. Hedef: "Yıldızlar: 3 / 6 / 10 bölge kazan"; göstergede "Kazanılan: 2 / 3 bölge".

## 5d. Özel kurallar

`sim/ozel_kurallar.gd` (OzelKurallar); tanımlar data/custom_rules.json. Yeni oyun panelindeki
**"Özel kurallar"** satırı kurallar sayfasını açar; her kural bir satırdır (ad, seçili seçeneğin
açıklaması ve yan yana seçenekler). Altta "Varsayılana dön".
Kurallar oyun başında bir kez seçilir, oyunda değişmez; kayıtta saklanır (`Oyun.kurallar`, kural id'si
→ seçenek id'si; yalnızca varsayılandan farklı olanlar). Mücadeleler her zaman varsayılan kurallarla
oynanır.

| Kural | Seçenekler (varsayılan kalın) | Etki |
|---|---|---|
| Ekonomi hızı (`ekonomi_hizi`) | Yavaş ×0,5 · **Normal** · Hızlı ×2 | Herkesin sanayi geliri çarpılır |
| Savaş sıklığı (`savas_sikligi`) | Az ×0,4 · **Normal** · Çok ×2,5 | Yapay zekânın savaş ilanı olasılığı çarpılır |
| Eşit başlangıç (`esit_baslangic`) | **Kapalı** · Etkin | Her ülke 3 piyade tümeniyle (başkentinde) ve dünyanın ortanca hazinesiyle başlar; başlangıçta özgün tümen olmaz (8p); senaryodan sonra uygulanır |
| Barış (`baris`) | **Olağan** · Yok | Kimse barış yapamaz; savaşlar yalnızca teslimle biter (barış panelinde "Reddeder" ve nedeni) |

- **Başarımlar:** varsayılandan farklı en az bir kural varsa o oyunda başarım açılmaz. Kurallar
  panelinde "Özel kurallarla başarım açılmaz." yazar.
- **Kilit:** "Ekonomi hızı" ücretsizdir; öteki üç kural `ozel_kurallar` ürünüyle (ya da Premium'la)
  açılır (`acar.kural`). Kilitli kuralda seçenekler yerine "Mağazada gör" çıkar; mağaza kapanınca
  kurallar sayfasına dönülür.
- Yeni oyun sayfasındaki satır "Hepsi olağan" ya da "2 kural değişik" yazar.

## 5e. Kıta seferleri

`sim/sefer.gd` (Sefer); tanımlar data/campaigns.json. Kıta seferi, yalnızca bir kıtada geçen daha
kısa bir oyundur. Yeni oyun sayfasındaki **"Harita"** bölümünde "Bütün dünya", beş kıta (Avrupa,
Asya, Afrika, Kuzey Amerika, Güney Amerika) ve üç bölgesel sefer yan yana durur; sağda seçilenin
açıklaması ve ülke sayısı yazar. Okyanusya tek başına seçenek değildir (7 ülkeyle
tek bir ülke ağır basar); Güneydoğu Asya'yla birlikte bölgesel seferdir.

- **Seferin ülkeleri:** tanımda `kita` varsa o kıtanın ülkeleri; `ulkeler` (ülke id listesi) varsa
  yalnızca onlar (birden çok kıtaya yayılan bölgesel sefer). Aşağıda "kıta" denen her yerde bölgesel
  seferde bu ülkeler anlaşılır. Kendi ülken (5f) seferin içindedir.
- **Bölgesel seferler** (`kita_seferleri_2` ürünü; Premium'da da var):
  - **Akdeniz** (19 ülke): İspanya'dan Türkiye'ye ve Mısır'dan Fas'a kıyıdaş ülkeler.
  - **İpek Yolu** (12 ülke): Türkiye, Kafkasya, İran, Orta Asya, Afganistan ve Moğolistan.
  - **Güneydoğu Asya ve Okyanusya** (17 ülke): Myanmar'dan Yeni Zelanda'ya; adalar arası deniz savaşı.

- **Sefer dışı ülkeler** (kıtası seferin kıtası olmayanlar) donar: yapay zekâları düşünmez (tümen,
  fabrika, araştırma yok), kimse onlara savaş ilan edemez, onlar da kimseye; pakt ve ittifak kurulamaz.
  Ticaret anlaşmaları ve dünya piyasası sürer (dünya ekonomisi arka planda yaşar). Senaryonun rastgele
  savaşları ve otomatik ittifakları da yalnızca seferin ülkeleri arasında kurulur.
- **Harita:** sefer dışı bölgeler soluk gri çizilir; oyun başında kamera kıtaya odaklanır. Sefer
  dışı bir bölgeye dokununca bölge paneli açılır ama "Bu ülkeyle oyna", savaş ve diplomasi düğmeleri
  çıkmaz; ülke satırının yanında "Sefer dışı" rozeti olur.
- **Ülke seçimi:** yalnızca seferin kıtasındaki ülkeler seçilebilir (`Oyun.oyuncuyu_sec` öteki
  ülkeleri reddeder).
- **Zafer:** seferdeki bölgelerin (ev sahibi seferin ülkesi olanlar) %50'si (sefer tanımındaki
  `zafer_orani`; olağan oyunda kıtadaki bölgelerin %60'ı). Zafer yazısı seferde "Seferdeki bölgelerin…" der.
- **Sıralama:** güç sıralaması yalnızca seferin ülkelerini sayar.
- **Kayıt:** `Oyun.sefer` (sefer id'si, boşsa bütün dünya) kayıtta saklanır.
- **Kilit:** Güney Amerika ücretsizdir; öteki dört kıta `kita_seferleri` ürünüyle, bölgesel seferler
  `kita_seferleri_2` ürünüyle (ya da Premium'la) açılır (`acar.sefer`). Kilitli seferde "Başla" düğmesi "Mağazada gör" olur.
- Mücadeleler bütün dünyada geçer; sefer seçimi onları etkilemez.

## 5f. Serbest mod ve kendi ülken

`sim/harita_duzeni.gd` (HaritaDuzeni, `Oyun.duzen`); ayarlar data/custom_country.json. Yeni oyunda,
ülke seçilmeden önce üst çubuktaki "Ülkeni seç" yazısının yanında **"Haritayı düzenle"** düğmesi
vardır (mücadelede yoktur). Basınca arayüz gizlenir, altta düzenleme çubuğu çıkar: seçili **fırça**
(bayrak ve ad), "Kendi ülken", "Fırça seç", geri al (simge) ve "Bitir". Haritada bir bölgeye dokunmak o
bölgeyi fırçanın ülkesine verir.

- **Kendi ülken:** ad (en çok 24 harf), harita rengi (8 renkten biri) ve basit bayrak (önizlemeli).
  "Tamam" deyince fırça kendi ülken olur.
- **Bayrak:** bir desen ve desenin 2-3 rengi. Desenler küçük bayrak olarak yan yana durur; renkte önce
  şerit, sonra paletten renk seçilir. Solda bayrağın ve adın haritadaki renkle önizlemesi vardır.
  Desenler data/custom_country.json'da (`desenler`: id, ad, renk sayısı):
  - Ücretsiz: **Yatay şeritler** ve **Dikey şeritler** (üç eşit şerit), 8 renk.
  - **Bayrak atölyesi** ürünüyle (`acar.desen`, `acar.renk: ["ek_renkler"]`; Premium'da da var):
    **Haç** (zemin, haç, haçın içindeki ince haç; haç direğe yakın), **Çapraz** (zemin, köşeden
    köşeye iki şerit), **Üçgen** (üst ve alt yarı, direkten çıkan üçgen), **Yıldız** (zemin, ortada beş
    köşeli yıldız), **Daire** (zemin, ortada daire) ve 8 ek bayrak rengi (`ek_renkler`; harita rengi
    yine 8 renkten seçilir).
  - Kilitli desenlerin üstünde kilit durur; atölye alınmamışsa altta "Daha çok desen ve renk: Ana
    menü → Mağaza → Bayrak atölyesi" yazar. Alındıktan sonra kurulan bayrak, satın alma geri
    alınsa da olduğu gibi kalır.
  - Kayıtta bayrak `{"desen", "renkler"}`; eski kayıtlardaki `{"yon"}` aynı adlı desen sayılır.
  Kendi ülkenin kodu `OZL`dir; bölgesi kalmazsa düzenleme bitince silinir. Kıtası, bölgelerinin çoğunun
  kıtasıdır; başkenti en kalabalık bölgesidir.
- **Fırça seç** (yalnızca serbest modda): sonraki dokunuşta o bölgenin sahibi fırça olur; böylece
  herhangi bir ülkenin sınırları değiştirilebilir.
- **Kurallar:** bir ülkenin son bölgesi alınamaz. Kıta seferinde yalnızca seferin ülkelerinin bölgeleri
  düzenlenir. Ücretsiz sürümde kendi ülken en çok 8 bölge alır ve "Fırça seç" kilitlidir; ikisi de
  `serbest_mod` ürünüyle (ya da Premium'la) açılır (`acar.ozellik: ["serbest_mod"]`).
- **Etkisi:** verilen bölgenin hem sahibi hem "ev sahibi" yeni ülke olur (yeni başlangıç haritası;
  isyan ve zafer buna göre). Bölgenin sanayisi değişmez: taban sanayi, bölgenin özgün ülkesinin
  (`Bolge.koken`, id öneki) verisinden hesaplanır. Ülkelerin nüfus ve GSYH'si ev sahipliğine göre
  yeniden toplanır; başkentini kaybeden ülkenin başkenti en kalabalık bölgesine geçer. Bölgedeki
  tümenler yeni sahibe geçer. Kendi ülkenin hazinesi, gelirinin başlangıç günü kadarıdır. Düzenleme
  bitince özgün birim ve binalar yeniden dağıtılır; kendi ülkenin de ikisi vardır (8p).
- **Kayıt:** kendi ülkenin tanımı, düzenlenmiş bölgeler (bölge → ev sahibi) ve özgün başkentinde
  olmayan ülkelerin başkenti kayıtta saklanır; yüklemede her şey bundan yeniden hesaplanır.
- **Başarımlar:** düzenlenmiş haritada başarım açılmaz (özel kurallardaki gibi).

## 6. Zaman

- **1 tick = 1 oyun saati.** Simülasyon tick ile ilerler; kare hızına bağlı değildir.
- Başlangıç: **1 Ocak 2026, 00:00.** Bitiş tarihi yoktur.
- Takvim gerçektir (ay uzunlukları ve artık yıllar dahil).
- Hızlar: saniyede **2, 6 ve 24** tick (bir oyun günü 12, 4 ve 1 saniye).
- Bir karede en çok 5 tick işlenir (yavaş cihazda takılmayı önlemek için).
- Oyuncu ülkesini seçene kadar zaman kilitlidir.
- Başlangıç tarihi ve hızlar `data/balance.json` içindeki `zaman` bölümünden okunur.

Zaman, `Zaman` adlı autoload ile yönetilir ve şu sinyalleri yayar:

| Sinyal | Ne zaman |
|---|---|
| `saat_gecti(toplam_saat)` | Her oyun saatinde |
| `gun_basladi(toplam_gun)` | Saat 00:00 olduğunda, `saat_gecti`'den sonra |
| `durum_degisti` | Durdurma, hız ya da kilit değiştiğinde |

Birlikler, savaş ve ekonomi ileride bu sinyallere bağlanacaktır.

## 7. Birlikler

Birlik: **tümen**. Gücü 0-100 arasındadır (bkz. data/balance.json → "ordu"). Üç tümen türü
vardır (`sim/birlik_turleri.gd`, sayılar data/balance.json → "birlik_turleri"):

| Tür | Fiyat | Süre | Bakım/gün | Saldırı | Savunma | Hız | Üstün olduğu |
|---|---|---|---|---|---|---|---|
| Piyade | 40 | 4 gün | 0,4 | ×1,0 | ×1,0 | ×1,0 | topçu |
| Zırhlı | 90 | 7 gün | 1,0 | ×1,2 | ×0,9 | ×0,6 süre (hızlı) | piyade |
| Topçu | 60 | 5 gün | 0,6 | ×1,1 | ×1,1 | ×1,1 süre (yavaş) | zırhlı |

- **Üstünlük üçgeni:** zırhlı > piyade > topçu > zırhlı. Üstün tür, yendiği türe
  `ustunluk_bonusu` (+%50) fazla hasar verir. Karışık bir yığında bonus, karşı tarafın
  gücünün o türdeki payıyla orantılıdır (yarısı piyade olan yığına zırhlı +%25).
- Karışık yığın tek muharebede çözülür; yığın en yavaş türünün hızıyla yürür.
- Türü bilinmeyen tümenler piyade sayılır.

- **Başlangıç ordusu:** ülke başına tümen sayısı nüfus ve GSYH'den basit bir puanla çıkar:
  `puan = (sqrt(nufus / nufus_bolen) + sqrt(gsyh_milyon_dolar / gsyh_bolen)) / 2`, yuvarlanıp
  `asgari_tumen`-`azami_tumen` (1-24) arasına sınırlanır. Sabitler data/balance.json →
  "ordu" içindedir; dengesi ileride uzun koşu sınamasıyla ayarlanacaktır (bkz. 9. Yol
  haritası, H).
- **Başlangıçta tür dağılımı:** kişi başı GSYH `ordu.kisi_basi_gsyh_alt` (2 000 $) ile
  `kisi_basi_gsyh_ust` (50 000 $) arasında `agir_pay_asgari` (%10) ile `agir_pay_azami`
  (%50) arasında bir "ağır tümen" (zırhlı + topçu) payı verir; zengin ülkenin zırhlı ve
  topçusu daha çoktur. Ağır tümenler zırhlı ve topçu arasında dönüşümlü dağıtılır. Başkentteki
  tümenlerden biri ülkenin özgün birimidir (8p).
- **Yerleşim:** tümenler başkent bölgesine ve kara sınırı olan (başka ülkeye komşu) bölgelere
  sırayla dağıtılır; sınır bölgesi yoksa (ör. ada ülkesi) hepsi başkente yerleşir.
- **Gösterim:** aynı bölgedeki bütün tümenler haritada tek bir kutu olarak görünür; kutu
  bölgenin sahibinin renginde, solunda toplam güç, sağında her tür için sade bir işaret ve
  tümen sayısı yazar (piyade çarpı, zırhlı yatay oval, topçu dolu daire; ör. "520 ✕3 ⬭2 ●1").
  Kutu, bölge adları gibi yakınlıktan bağımsız, sabit ekran boyutundadır. Kutular üst üste
  binmez: güçlü bölgeden zayıfa, her kutu için etiketin üstü, solu ve sağı, gerekirse 4 kata
  kadar daha üstü denenir; yerinden kayan kutu bölgesine ince bir çizgiyle bağlanır. Birlik kartında
  tümen sayısı türlere göre yazar ("Tümen: 6 (Piyade 3 · Zırhlı 2 · Topçu 1)").
- **Seçme ve emir:** oyuncunun kendi tümenlerinin olduğu bölgeye dokununca birlik kartı
  açılır. Kart açıkken başka bir bölgeye dokunmak hareket emridir: tümenler
  `YolBulucu`nun bulduğu sürede hedefe yürür. Kara komşuluğu, iki bölgenin etiket noktaları
  arasındaki mesafe × `hareket.kara_saat_birim_basi` (0,33) saat sürer, en az 8 en çok 48
  saat (eski haritadaki ortalama komşu uzaklığı 74 birim ≈ 24 saat); böylece sık bölgeli
  ülkelerde yürümek anlamsızca yavaşlamaz. Deniz yolu daha yavaştır; yürürken
  kaynak-hedef arası sarı bir çizgi görünür.
- **Nereden geçilir:** tümen yalnızca kendi ve müttefik toprağından geçer (`Oyun._asker_yolu`);
  tarafsız ülkeden ve düşman toprağından geçemez. Hedef düşman bölgesiyse yolun son adımı sınırdan ya da
  denizden olur, yani cephe atlanamaz. Kural yapay zekâ için de aynıdır. Emir kabul edilmezse
  nedeni bildirim olarak çıkar. Tek istisna eve dönüştür (bkz. 8).
- **Çıkarma menzili:** düşman kıyısına denizden en çok `hareket.cikarma_menzili` (100 harita birimi, yaklaşık
  900 km) uzaktan çıkılır. Daha uzağı için kalkış ya da varış kıyısında kendi filon durmalıdır.
- **Deniz nakliyesi:** ülkenin kopuk iki parçası (Alaska, Kaliningrad, Sardinya) arasında, ikisi de kıyıysa ve
  ablukada değilse asker denizden taşınır (48 saat + uzaklık × 1,5).
- **Yarısını ayır:** birlik kartındaki düğme, gösterilen tümenleri yarıya ayırır (tek
  tümende gücü ikiye böler, birden çok tümende sayıca yarısını ayırır); ayrılan yarı bir
  sonraki hedef seçiminde yürütülür, kalan yarı yerinde durur.
- Henüz yok: savaş, bakım, hareketin görsel animasyonu (şu an yalnızca varış anında bölge
  değişir) (bkz. 14. Yol haritası, C).

Kod mimarisinde: `sim/birlik.gd` (tümen verisi), `sim/ordu_kurucu.gd` (başlangıç ordusu
üretimi), `Oyun.birlikler` (oyunun o anki tümen listesi).

## 8. Savaş

Herkes barışta başlar. Savaş çiftler hâlinde tutulur (`Oyun._savaslar`); iki ülke arasında
savaş varsa her iki yönde de `savasta_mi()` doğru döner.

- **İlan:** bölge panelinde, dokunulan bölgenin sahibi (a) oyuncunun ülkesi değilse,
  (b) o ülkeyle savaşta değilse ve (c) o ülke oyuncunun ülkesine kara ya da deniz yoluyla
  **doğrudan** komşuysa "Savaş ilan et" düğmesi görünür (`Dunya.ulkeler_komsu_mu()`; üçüncü
  bir ülkenin toprağından geçerek ulaşmak sayılmaz). Düğme bir onay penceresi açar.
- **Hareket:** `Oyun.birlikleri_yurut()`, hedef kendi toprağın değilse yalnızca hedefin
  sahibiyle savaştaysan kabul eder (bkz. 7. Birlikler).
- **Boş bölge işgali:** savaşta olunan ve içinde savunan (bölgenin o anki sahibine ait)
  tümen kalmamış bir bölgeye varan tümen, bölgeyi hemen ele geçirir (`Oyun.saat_ilerledi()`
  içinde); sahip, renk ve sınır çizgileri `HaritaGorunumu.yenile()` ile güncellenir.
- **Muharebe:** bir bölgede birden fazla ülkenin tümeni varsa (saldırgan dolu bir düşman
  bölgesine girdiyse) her saat çarpışırlar (`Oyun._muharebeyi_coz()`, sabitler
  data/balance.json → "savas"):
  - Her taraf, karşı tarafın **etkin** toplam gücüyle orantılı saatlik kayıp alır
    (`saatlik_kayip_orani`).
  - Bir tarafın verdiği hasar, tümenlerinin türüne göre (`saldiri` ya da savunurken
    `savunma` çarpanı, karşı tarafın tür dağılımına göre üstünlük bonusu) ve Silah
    teknolojisine göre artar; alınan hasar tümenlere güçleriyle orantılı dağıtılır ve
    Savunma teknolojisine bölünür (bkz. 10a. Teknoloji).
  - **Savunan** `savunan_avantaji` (×1,25) kadar avantajlıdır: verdiği hasar bu oranda artar;
    bölgenin tahkimatı da seviye başına +%15 ekler (bkz. 10b. Tahkimat).
  - Son adımı deniz yoluyla gelen **saldırgan** tümenler `deniz_cezasi` (×0,70) alır: güçleri
    hasap edilirken bu oranda azalır. Lojistik teknolojisi cezayı seviye başına 0,1 hafifletir.
  - Gücü `ASGARI_GUC`'un altına düşen tümen yok sayılır (silinir).
  - Bir taraf tükenirse ya da karşı tarafın gücünün `cekilme_esigi`'nin (×0,25) altına
    düşerse **geri çekilir**: en yakın dost komşu bölgeye (önce kara, yoksa deniz) taşınır; öyle
    bir komşu yoksa yok olur. Savunan tükenir ya da çekilirse bölgede artık savunan
    kalmadığından bölge hemen saldırganın olur.
  - Yalnızca bölgenin sahibiyle **savaşta** olan ülkelerin tümenleri saldırgan sayılır; barış
    yapılınca muharebe hemen durur.
  - Haritada, birden çok ülkenin tümeni bulunan bölgenin kutusunun yanında kırmızı bir
    daire (muharebe işareti) görünür; kutudaki sayı iki tarafın toplam gücüdür.
- **Eve dönüş:** her gün başında, savaşta olmadığı bir ülkenin toprağında duran tümen (barış,
  teslim, isyan ya da devir sonrası orada kalmış) kendi en yakın bölgesine yürür; yol yoksa
  doğrudan oraya taşınır. Savaştığı ülkenin savunmasız bölgesinde duran tümen orayı ele
  geçirir. Kural oyuncu için de geçerlidir; bildirim gelir.
- **Teslim:** bir bölgenin sahibi değiştiğinde (işgal ya da muharebe sonucu), eski sahibi
  için denetlenir: başkenti düşmüş VE oyun başındaki bölge sayısının yarısından fazlasını
  kaybetmişse teslim olur. Kalan bölgeleri başkentini alan ülkeye geçer, bütün tümenleri
  silinir (`Oyun.ulke_teslim_oldu` sinyali yayılır).
- **Barış teklifi:** bölge panelinde, savaşta olunan bir ülkenin bölgesi gösterildiğinde
  "Savaş ilan et" yerine "Barış teklif et" düğmesi görünür; barış panelini açar (bkz. 8d).
  Kabul edilirse savaş biter (`Oyun.baris_yapildi` sinyali).

## 8a. Diplomasi

`sim/diplomasi.gd`; sayılar data/balance.json → "diplomasi". İki anlaşma türü vardır; ikisi de
iki ülke arasındadır ve savaştaki ülkeler arasında yapılamaz.

- **Saldırmazlık paktı:** `pakt_suresi_gun` (365 gün) sürer. Süresince taraflar
  birbirine savaş ilan edemez (ne oyuncu ne yapay zekâ). Bozulamaz; süresi dolunca kendiliğinden
  biter.
- **İttifak (savunma ittifakı):** süresizdir; taraflardan biri "İttifaktan çık" diyene kadar
  sürer. Bir ülkeye savaş ilan edilince onun bütün müttefikleri de saldırgana karşı
  kendiliğinden savaşa girer (komşu olmasalar da). Müttefik, saldırganla saldırmazlık paktı
  varsa girmez. Müttefikler birbirine savaş ilan edemez. Bir ülkenin en çok `azami_muttefik`
  (2) müttefiki olur. Müttefik tümenleri birbirinin toprağına giremez (askerî geçiş yok).
- **Yakınlık** (−100…+100, her istekte hesaplanır, saklanmaz): ticaret anlaşması +25, pakt
  +20, ittifak +40, ortak düşman (ikisinin de savaştığı bir ülke) başına +30, ambargo (iki
  yönden biri) −40, son `savas_hafizasi_gun` (365) gün içinde aralarında savaş bitmişse −40,
  komşu ve karşı taraf iki kattan güçlüyse (tehdit) −15. Diplomasi panelinde gerekçeleriyle
  yazar; yapay zekâ kararlarında kullanılır.
- **Kabul (yapay zekâ):** pakt teklifini yakınlık ≥ `pakt_esigi` (15) ise; ittifak teklifini
  yakınlık ≥ `ittifak_esigi` (50) ise ve müttefik sınırı dolmamışsa ve teklif eden kendi
  ittifaklarıyla savaştığı birinin müttefiki değilse kabul eder.
- **Yapay zekâ teklif eder:** her düşünmede `yz_teklif_olasiligi` (%1,5) zarla: yakınlığı en
  yüksek (eşiği geçen) ülkeye ittifak, yoksa kendisinden güçlü bir komşusuna pakt. Oyuncuya
  teklif bildirim kartıyla (Kabul / Reddet) gelir; ticaret tekliflerindeki gibi aynı anda en
  çok 2 teklif bekler, reddedilen ülke 90 gün yeniden teklif etmez.
- **Savaş kararına etkisi:** yapay zekâ paktı ya da ittifakı olan ülkeye savaş açamaz;
  hedefin gücüne, hedefin (savaşa girecek) müttefiklerinin gücünün yarısı eklenir.
- **Uzak savaşta barış:** birbirine kara ya da deniz yoluyla komşu olmayan (ör. ittifakla girilen)
  iki yapay zekâ ülkesi arasındaki savaş `yapay_zeka.uzak_savas_baris_gun` (60) gün sonra barışla
  biter. Oyuncunun savaşlarına dokunulmaz.
- **Barışta ordu tavanı:** barıştaki yapay zekâ, gücü (müttefiklerinin gücünün yarısı eklenerek)
  müttefik olmayan en güçlü kara komşusununkine (`yapay_zeka.baris_ordu_carpani`, ×1) ulaştıysa
  tümen kurmaz; ittifak böylece ordu yükünü de hafifletir. Kara komşusu olmayan ada ülkesi
  yalnızca bütçeye bakar.
- **Diplomasi paneli:** yabancı bir bölgenin panelindeki "Diplomasi" düğmesiyle açılır: ülkenin
  bayrağı ve adı, durum rozetleri (Müttefik / Pakt · N gün / Ticaret / Ambargo / Savaşta),
  yakınlık çubuğu ve gerekçeleri, düğmeler: İttifak teklif et / İttifaktan çık, Saldırmazlık
  paktı teklif et, Ticaret teklif et / Anlaşmayı bitir, Ambargo uygula / kaldır. (Ticaret ve
  ambargo düğmeleri bölge panelinden buraya taşınır.)
- **Harita:** Diplomasi modunda müttefikler mavi, pakt yapılanlar açık mavi.

## 8b. Deniz kuvvetleri

`sim/filo.gd` (filo verisi), `Oyun.filolar`; sayılar data/balance.json → "donanma".

- **Filo:** tümen gibi bir birliktir ama karada değil, bir kıyı bölgesinin açığında durur
  (`Filo.bolge_id` bir kıyı bölgesidir). Gücü 0-100. Fiyat 120, süre 10 gün, bakım 1,2/gün
  (bütçede ordu bakımına eklenir), inşa sırasında maden tüketir (`piyasa.insaat_basina_maden.filo`).
- **Kurma:** limanı (seviye ≥ 1) olan kendi kıyı bölgende, inşa kuyruğunda. "Tümen kur" düğmesinin
  açtığı tür seçiminde bölgenin limanı varsa dördüncü seçenek "Filo" çıkar.
- **Hareket:** ticaret rotalarının deniz ağında (havzalar ve geçitler, bkz. 9c), kıyı bölgeden
  kıyı bölgeye. Süre: rota uzunluğu × `deniz_saat_birim_basi`. Savaşta olduğu ülkenin tuttuğu
  geçitten geçemez (olayla kapanan geçitten de). Filolar her denizde dolaşabilir (barıştaki ülke
  kıyısında da).
- **Deniz muharebesi:** aynı kıyı bölgesinin açığında birbiriyle savaşta olan iki ülkenin
  filosu varsa her saat çarpışırlar: her taraf karşının toplam gücünün `saatlik_kayip_orani`
  kadarını kayıp alır; zayıf taraf karşının `cekilme_esigi`'nin (×0,25) altına düşünce en yakın
  kendi limanına çekilir (yoksa batar). Savunan avantajı ve tahkimat yoktur.
- **Deniz hakimiyeti:** bir kıyı bölgesinin açığında, X ile savaştaki bir ülkenin filoları
  X'inkilerden güçlüyse o bölge X için **ablukadadır**:
  - X'in tümenleri o bölgeden ya da o bölgeye deniz yoluyla geçemez (çıkarma ve deniz aşırı
    yürüyüş engellenir; yol dolanır ya da bulunamaz).
  - X'in ticaret rotaları o bölgenin denizinden geçemez ve oradaki liman X için çalışmaz
    (rota başka limandan kurulur ya da kesilir). Abluka değişince rotalar gün başında yeniden
    hesaplanır.
- **Harita:** filolar bölge adının altında, tümen kartına benzer kartla (bayrak, gemi simgesi,
  filo sayısı, güç çubuğu) çizilir; yürürken yol çizgisi deniz yolunu izler; deniz muharebesinde
  kırmızı işaret. Ablukadaki oyuncu kıyısı kesik kırmızı çerçeveyle işaretlenir.
- **Seçme ve emir:** kendi filo kartına dokununca filo paneli açılır (sayı, güç, "Yarısını
  ayır", "Terhis et"); açıkken bir kıyı bölgesine dokunmak oraya gitme emridir.
- **Yapay zekâ:** kıyısı ve limanı olan ülke, savaştığı ülkelerden birinin filosu ya da kıyısı
  varsa her düşünmede `yz_savas_filo_olasiligi` (%15) zarla filo kurar (en çok `yz_azami_filo`
  3; bütçe kuralları geçerli). Barışta filo kurmaz (`yz_baris_filo_olasiligi` 0) ve birden
  fazla filosu varsa fazlasını terhis eder. Savaşta filolarını, oradaki düşman filolarından
  `yz_saldiri_esigi` (×1,2) kat güçlüyse düşmanın en iyi limanına (abluka), değilse kendi en iyi
  limanına hep birlikte gönderir.

## 8c. Arazi ve ikmal

Arazi verisi data/terrain.json (← `tools/arazi_uret.py`, Natural Earth "geography regions" ve
"rivers"); `Dunya` yükler. Sayılar data/balance.json → "arazi" ve "ikmal".

- **Arazi türü:** bölge alanının en az %30'u dağ sırasıysa **dağ**, en az %50'si çölse **çöl**,
  değilse **düz** (orman verisi Natural Earth'te yok). 417 dağ, 176 çöl bölge.
  - Dağ: savunan ×1,3 güçlü; bölgeye girip çıkmak ×1,5 sürer.
  - Çöl: yürüyüş ×1,2 sürer; ikmalsiz tümen çölde iki kat güç kaybeder.
- **Nehir:** iki bölge arasındaki sınırın en az %30'u boyunca büyük bir nehir akıyorsa sınır
  nehirlidir (432 sınır). Son adımda nehirli sınırı geçerek saldıran tümen ×0,8 güçle savaşır
  (deniz cezası gibi; ikisi birlikte de olabilir). Büyük nehirler haritada ince mavi çizgiyle
  çizilir (yakınlaşınca).
- **İkmal:** her gün başında, duran her tümen için: bölgesi kendisinin ya da müttefikinin ise,
  ya da kendisinin/müttefikinin bir bölgesine kara komşusuysa, ya da o kıyıda kendi filosu
  duruyorsa ikmallidir. Değilse günde %3 güç kaybeder (çölde %6). Oyuncunun ikmalsiz tümeni
  olunca bir kez bildirim gelir; birlik kartında uyarı yazar.
- **Yapay zekâ:** saldıracağı bölgenin düşman gücünü arazi ve nehirle ölçekler (dağdaki düşmanı
  ×1,3, nehir ardındakini ×1,25 güçlü sayar).
- **Arayüz:** bölge panelinde kısa bir "Arazi" satırı ("Dağ +%30", "Çöl", "Düz").

## 8d. Barış şartları

`sim/baris.gd` (Baris; oyun durumunu tutmaz, işlevler `oyun` alır). Sayılar data/balance.json →
"baris".

- **Savaş puanı** (a'nın b'ye karşı, −100…+100; b'ninki bunun eksisi):
  `bolge_puani` (12) × (b'nin a'ya kaybettiği bölge − a'nın b'ye kaybettiği) +
  `guc_puani` (40) × (a'nın gücü − b'nin gücü) / ikisinden büyüğü. Güç: tümen güçleri toplamı.
  Savaş `uzun_savas_gun` (180) günü geçince **savaş yorgunluğu**: teklif edenin puanına
  `uzun_savas_indirimi` (30) eklenir.
- **Şart:** iki sayı. **Tazminat** −30…+30 (10'ar): artı = karşıdan istenen, eksi = teklif
  edenin ödeyeceği, günlük gelirin yüzdesi, `tazminat_gun` (180) gün. **Bölge** −3…+3: artı =
  karşının, teklif edenin toprağına kara komşusu (başkent olmayan) bölgelerinden en çok sanayili
  olanlar istenir; eksi = teklif edenin karşıya komşu bölgelerinden en çok sanayili olanlar
  verilir. Komşu bölge yetmezse sayı o kadar küçülür.
- **Bedel** = `tazminat_bedeli` (2) × tazminat yüzdesi + `bolge_bedeli` (20) × bölge sayısı
  (eksi şartlar bedeli düşürür). Karşı taraf (YZ), teklif edenin puanı bedele eşit ya da
  büyükse **kabul eder**. Beyaz barış (0, 0) bedelsizdir: teklif eden önde ise ya da savaş
  yorgunluğu varsa ve çok geride değilse kabul edilir.
- **Uygulama:** savaş biter, bölgeler devredilir (savaş kaybı sayılmaz), tazminat başlar ve iki
  taraf arasında `diplomasi.ateskes_gun` (365) günlük ateşkes başlar: birbirlerine savaş ilan
  edemezler (pakt değildir; müttefiklerin savunmaya girmesini engellemez). Diplomasi panelinde
  "Ateşkes · N gün" rozeti.
  Eski kural (barışta daha çok bölge kaybeden kendiliğinden %15 öder) kalktı.
- **Barış paneli** (oyuncu): başlıkta karşı ülke; savaş puanı çubuğu ve gerekçeleri (bölge
  farkı, güç, yorgunluk); "Tazminat" ve "Bölge" sekme sıraları (Öde/Ver … Yok … İste); istenen ya
  da verilecek bölgelerin adları; altta önizleme ("Kabul eder" yeşil / "Reddeder · puanın
  +12, bu şart 30 istiyor" kırmızı) ve "Teklif et" düğmesi. Böylece pazarlık önceden görülür.
- **Yapay zekâ:** iki YZ ülkesi arasındaki savaşta, savaş en az `yz_asgari_gun` (45) gün
  sürmüşse ve YZ'nin puanı −`yz_teklif_esigi` (40) ya da daha kötüyse, seyrek kararlarında
  karşısının kabul edeceği en hafif şartı (önce az tazminat, sonra bölge) teklif eder.
  **Kazanan da doyar:** aynı süreden sonra karşısının başlangıçtaki bölgelerinin en az
  `yz_doyma_orani`'nı (%30, en az 1) bu savaşta almış ve puanı artıda olan YZ, karşısının kabul
  edeceği en ağır şartı (önce çok bölge, sonra çok tazminat; hiçbiri olmazsa beyaz barış) teklif
  eder; aldığı bölgeler zaten onundur. Böylece savaşların çoğu teslimle değil barışla biter. Oyuncuya
  YZ barış teklif etmez; oyuncuyla savaş oyuncunun panelinden biter. Birbirine ulaşamayan iki
  YZ'nin savaşı 60 gün sonra beyaz barışla biter (8a).

## 8e. İstikrar ve isyan

`sim/istikrar.gd` (Istikrar; değerleri tutar, işlevler `oyun` alır). Sayılar data/balance.json →
"istikrar".

- **Ülke istikrarı** 0-100, `baslangic` (70) ile başlar. Her gün hedefine `gunluk_degisim` (1)
  yaklaşır. Hedef = `taban` (70) − `savas_cezasi` (10, savaştaysa) − `borc_cezasi` (20,
  hazine eksideyse) − `kayip_cezasi` (40) × (başlangıç bölgelerinden başkasının elindekilerin
  payı) − `yabanci_cezasi` (30) × (elindeki bölgelerden ev sahibi başka olanların payı) +
  `baris_bonusu` (10, barışta ve borçsuzsa); 0-100 arası.
- **Gelire etkisi:** sanayi geliri × (1 + `gelir_etkisi` (0,15) × (istikrar − 70) / 100):
  istikrar 100 → ×1,045, 70 → ×1, 30 → ×0,94.
- **İsyan:** yalnızca yabancı (ev sahibi başka ülke olan) bölgelerde. Her gün, içinde sahibinin
  tümeni olmayan ve isyanda olmayan her yabancı bölgede `isyan_olasiligi` (0,0005) × (1 −
  istikrar/100) × 2 olasılıkla isyan çıkar (oyunun tohumlu rastgele üreteci). İsyan ilerlemesi
  (`Bolge.isyan`, 1-100): sahibinin duran tümeni bölgedeyse günde `bastirma` (10) azalır,
  yoksa `isyan_artisi` (3) artar; 0'a inince söner. 100'e varınca bölgenin ev sahibi ülkesi
  hâlâ varsa (en az bir bölgesi) bölge ona geçer ve isyan biter; yoksa 100'de kalır.
  İsyandaki bölge sanayi üretmez.
- **Yapay zekâ:** seyrek kararlarında, isyandaki her bölgesine, komşu kendi bölgesinde duran
  bir tümeni (varsa) gönderir.
- **Arayüz:** ülke kartında istikrar (simge + sayı); bölge panelinde isyandaysa "İsyan %40"
  satırı; haritada isyandaki bölgenin adının yanında kırmızı simge; oyuncunun bölgesinde
  isyan çıkınca, bastırılınca ya da bölge kopunca bildirim.
- **Kayıt:** ülke istikrarları ve bölgelerin isyan değerleri saklanır.

## 8f. İnsan gücü

`sim/insan_gucu.gd` (InsanGucu; havuzları tutar, işlevler `oyun` alır). Sayılar
data/balance.json → "insan_gucu". Bir tümen tam güçte (100) `tumen_insan` (10 000) askerdir.

- **Sınır:** ülkenin elindeki bölgelerin nüfusunun `asker_orani` (%1) kadarı; ev sahibi başka
  olan (ele geçirilmiş) bölgeler `yabanci_orani` (0,25) kadar katkı verir. En az
  `asgari_tumen` (3) tümenlik. Örnek: Türkiye ~85 tümen, Norveç ~5, Kıbrıs 3 tümen.
- **Havuz** (kullanılabilir asker): başta sınır − ordunun kullandığı (tümen güçleri / 100 ×
  10 000, kuyruktaki tümenler dahil). Her gün sınırın 1/`dolma_gun` (365) kadarı eklenir;
  havuz hiçbir zaman "sınır − kullanılan"ı geçmez (toprak kaybedince havuz da küçülür).
- **Tümen kurmak** para ile birlikte 10 000 asker ister; havuz yetmezse sıralanmaz. Asker
  sıralarken düşülür (para gibi).
- **Takviye:** her gün, kendi toprağında duran, ikmalli ve gücü 100'ün altında olan tümen havuzdan
  `takviye_gucu` (5) kadar güç alır (güç başına 100 asker); havuz yetmezse daha az.
- **Terhis:** terhis edilen tümenin askerleri (gücü kadar) havuza döner.
- **Teslim:** teslim olan ülkenin havuzu silinir.
- **Yapay zekâ:** aynı kurallara uyar (havuz yetmezse tümen kurmaz).
- **Arayüz:** ülke kartında havuz (nüfus simgesi, ör. "124 B"); tümen seçim panelinde "İnsan
  gücü: 124 B · tümen başına 10 B"; havuz yetmezse "İnsan gücü yetmiyor" bildirimi.
- **Kayıt:** havuzlar saklanır (eski kayıtta yoksa sınırdan hesaplanır).

## 8f-1. Hava kuvvetleri

`sim/hava_kuvvetleri.gd` (HavaKuvvetleri; kanatları tutar, işlevler `oyun` alır) ve
`sim/kanat.gd` (Kanat). Sayılar data/balance.json → "hava".

- **Hava kanadı:** ülkenin kendi bölgesinde inşa kuyruğuyla kurulur (`maliyet` 150, `sure_saat`
  192 = 8 gün; bakım `bakim` 1,5/gün, barışta kendi toprağındaki tümen gibi %60). Gücü 0-100.
  Haritada ayrı bir birim olarak dolaşmaz: ya **boşta** (ülkenin üslerinde) ya da bir **görev
  bölgesindedir**.
- **Menzil:** görev bölgesi, ülkenin kendi bölgelerinden birine (etiket noktaları arası)
  `menzil` (150 harita birimi, ~1 600 km) uzaklıkta olmalıdır.
- **Görev:** oyuncu, bölge panelindeki **"Hava görevi"** düğmesiyle boştaki bir kanadı o bölgeye
  gönderir; düğme müttefik bölgesinde ya da savaştığı ülkenin bölgesinde görünür (menzil
  dışındaysa kapalı, "Menzil dışında"). Kendi bölgelerini boştaki kanatlar zaten destekler
  (aşağıda). O bölgede kanadı varsa **"Kanatları geri çağır"** düğmesi görünür. Bölge panelinde
  orada görevli kanat varsa "Hava" satırı (ör. "Senin 1 · başka 2").
- **Destek:** bir bölgedeki kara muharebesinde bir tarafın verdiği hasar
  `1 + destek_orani (0,1) × min(azami_destek (2), destek eden kanatların gücü / 100)` ile
  çarpılır. Destek edenler: o bölgeye görevli kanatları; bölge kendisinin ise boştaki bütün
  kanatları da (kendi toprağını savunma). **Hava üstünlüğü:** bölgede savaştığı bir ülkenin
  görevli kanadı varsa destek olmaz.
- **Bombardıman:** savaştığı ülkenin bölgesinde görevli kanadı olan, ama bölge sahibinin (ya da
  müttefikinin) görevli kanadı olmayan bölge `bombardiman` (×0,85) üretir.
- **Hava muharebesi:** bir bölgede birbiriyle savaşan ülkelerin görevli kanatları varsa her saat
  çarpışırlar: her taraf karşı tarafın gücünün `saatlik_kayip_orani` (0,05) kadarını kaybeder;
  gücü karşı tarafınkinin `cekilme_esigi` (0,25) altına düşen taraf boşa (üsse) döner, gücü
  `asgari_guc` (5) altına düşen kanat düşer. Oyuncu ilgiliyse bir kez bildirim gelir.
- **Gün başında:** boştaki kanat `takviye` (5) güç toplar (en çok 100). Barış yapılan ülkedeki
  ya da menzil dışında kalan görev biter (kanat boşa döner).
- **Yapay zekâ:** savaştayken, kanadı `yz_azami_kanat`tan (2) azsa seyrek kararlarında
  `yz_kanat_olasiligi` (%15) zarla kanat kurar (bütçe kuralları geçerli). Boştaki kanatlarını:
  önce kendi tümenlerinin muharebe ettiği bir bölgeye (destek), yoksa menzildeki en çok sanayili
  düşman bölgesine (bombardıman) gönderir. Barışta görevlerini bitirir, kanat kurmaz.
- **Harita:** görev bölgesinin adının yanında küçük uçak işareti (oyuncununki altın, başkasınınki
  kırmızı; savaş sisine uyar).
- **Teslim:** teslim olan ülkenin kanatları silinir. **Kayıt:** kanatlar saklanır.

## 8g. Görevler

`sim/gorevler.gd` (Gorevler); görev şablonları data/missions.json. Yalnızca oyuncu içindir.

- Oyuncunun aynı anda `ayni_anda` (3) görevi olur; her biri farklı şablondan. Görev verilirken
  hedef, ölçülen değerin o anki hâline göre kurulur: sayılarda şu anki değer + `artis`
  (ör. 10 bölgen varsa "12 bölgeye ulaş"), hazinede şu anki + `artis_gun` günlük gelir,
  istikrarda en çok 100 olmak üzere şu anki + `artis`.
- Ölçülenler: bölge sayısı, fabrika sayısı (bölgelerdeki fabrika sanayisi / fabrika başına
  sanayi), tümen sayısı, ticaret anlaşması sayısı, araştırılan seviye toplamı, müttefik + pakt
  sayısı, hazine, istikrar.
- Her gün başında denetlenir; hedefe ulaşan görev tamamlanır: ödül (`hazine_gun` günlük gelir,
  `insan_gucu` tümenlik asker ya da `istikrar` puanı) verilir, bildirim gelir ve yerine oyunun
  tohumlu üreteciyle başka bir şablondan (az önce biten şablon hariç) yeni görev konur. Tamamlanan
  görevler sayılır.
- **Arayüz:** sağ kenarda "Görevler" düğmesi (sıralama ve teknolojiyle aynı yerde açılan
  panel): her görev bir kart (ad, açıklama, ilerleme çubuğu "7 / 12", ödül).
- **Kayıt:** görevler ve tamamlanan sayısı oyun kaydında.

## 8h. Başarımlar

`sim/basarimlar.gd` (Basarimlar); tanımlar data/achievements.json. Oyunlar arasında kalıcıdır:
açılanlar ayar dosyası gibi ayrı bir dosyada (`user://basarimlar.json`) durur, kayıt silinse de
kalır (sınamalar ayrı dosya kullanır).

- Koşullar oyuncunun o oyundaki sayaçlarına ve durumuna bakar: ele geçirilen bölge, teslim
  alınan ülke, şartlı barış (tazminat ya da bölge alarak), bastırılan isyan, fabrika, ticaret
  anlaşması, müttefik, araştırma toplamı, tamamlanan görev, zafer. Sayaçlar (`Oyun.sayaclar`)
  oyun kaydında durur; yalnızca oyuncu için tutulur.
- Her gün başında ve zaferde denetlenir; yeni açılan başarım için bildirim gelir.
- **Arayüz:** ana menüde "Başarımlar" düğmesi: bütün başarımlar listesi, açılanlar renkli
  simge ve tarihle, açılmayanlar soluk.


## 8i. Ülke olayları ve kararlar

`sim/kararlar.gd` (Kararlar); olaylar data/decisions.json'da (hepsi bu oyun için yazılmış özgün
metinler). Yalnızca oyuncuya çıkar; yapay zekâ ülkeleri karar vermez.

- **Ne zaman:** son olaydan en az `asgari_aralik_gun` (45) gün sonra, her gün `gunluk_olasilik`
  (1/40) olasılıkla, koşulu tutan olaylardan rastgele biri (son 4 olay tekrar çıkmaz). Yaklaşık
  iki ayda bir olay.
- **Koşullar:** `savasta` / `barista`, `borclu`, `kiyi` (kıyı bölgesi var), `isyan` (bölgelerinden
  birinde isyan), `asgari_bolge`.
- **Seçenekler:** her olayın iki seçeneği vardır; etkileri düğmede önceden yazar. Etki türleri:
  `hazine_gun` (± günlük gelirin katı), `istikrar` (±), `insan_gucu` (± tümen kadar asker),
  `tumen_gucu` (bütün tümenlere ± güç, 5-100 arası), `gelir` + `sure_gun` (süreli gelir çarpanı,
  ör. +%10, 180 gün; bütçede sanayi gelirine işler), `isyan` (isyandaki bölgelerinin isyanını azaltır).
- **Arayüz:** olay gelince oyun durur, ortada bir kart çıkar: simge, başlık, iki üç satır metin,
  iki büyük seçenek düğmesi (adı ve etkileri). Seçmeden kapanmaz (geri tuşu da kapatmaz).
  Seçince kısa bir bildirim yazar; olay ve seçim dünya haberlerine geçmez.
- **Kayıt:** bekleyen olay, son olayın günü, son olaylar ve süren gelir etkileri kayıtta durur;
  kayıttan devam edilince bekleyen olay yeniden gösterilir.

## 8j. Birlik tecrübesi

Her tümenin 0-100 arası **tecrübesi** vardır (`Birlik.tecrube`); sayılar data/balance.json →
"tecrube". Yeni kurulan ve oyun başındaki tümenler 0 ile başlar.

- **Kazanç:** muharebedeki (saldıran ya da savunan) her tümen saatte `saatlik` (0,25) tecrübe
  kazanır. Bir bölgeyi muharebeyle ele geçiren saldırgan tümenler ayrıca `zafer` (5) kazanır.
- **Seviyeler** (`esikler` 25 / 60 / 90): **Acemi**, **Deneyimli**, **Usta**, **Seçkin**.
- **Etki:** tümenin verdiği hasar seviyesine göre ×1,00 / ×1,05 / ×1,12 / ×1,20 (`carpanlar`).
- **Takviye sulandırır:** takviyeyle gücü artan tümenin tecrübesi, eski gücün yeni güce oranıyla
  çarpılır (yeni askerler acemidir).
- **Arayüz:** tümen panelinde güç satırının altında "Tecrübe: Usta" (bölgedeki tümenlerin ortalaması;
  yıldız simgeleri seviyeyi gösterir). Oyuncunun bir tümeni Usta ya da Seçkin olunca bildirim gelir.
- **Kayıt:** tümenle birlikte saklanır (eski kayıtlarda 0).

## 8k. Komutanlar

`sim/komutanlar.gd` (Komutanlar, `Oyun.komutanlar`); ayarlar data/commanders.json. Komutanlar kurgusaldır:
adları bir sıfat ve bir hayvan adından oluşur ("Demir Kartal", "Sessiz Kurt"); gerçek kişileri
canlandırmaz.

- **Komutan:** id, ülke, ad, **yetenek**, **seviye** (1-3), zafer sayısı ve atandığı tümen (yoksa boşta).
- **Yetenekler** (seviye başına etki):
  - **Saldırgan:** saldırırken tarafının hasarı +%5.
  - **Savunmacı:** savunurken tarafının hasarı +%5.
  - **Arazi ustası:** dağ ya da çölde (saldırı ve savunma) tarafının hasarı +%7.
  - **Lojistikçi:** bulunduğu bölgedeki kendi tümenlerinin ikmalsiz güç kaybı %25 azalır.
- **Etki:** bir bölgedeki muharebede her taraf, o bölgedeki kendi tümenlerine atanmış komutanlardan
  hasarı en çok artıranın etkisini alır (komutanlar toplanmaz).
- **Yükselme:** komutanın tarafı bir muharebeyi kazanınca (bölgeyi alınca ya da saldırgan geri çekilince
  ya da tükenince) zafer sayısı 1 artar; 3 zaferde seviye 2, 8 zaferde seviye 3. Oyuncunun komutanı
  yükselince bildirim gelir.
- **Başlangıç:** her ülkenin tümen sayısının dörtte biri kadar (en az 1, en çok 4) komutanı vardır;
  yetenek ve ad oyunun tohumlu üreteciyle seçilir.
- **Komutan tutmak:** ülkenin komutan sınırı tümen sayısının dörtte biridir (en az 1, en çok 6). Sınırın
  altındaysa `tutma_bedeli` (120) hazineyle yeni komutan tutulur.
- **Atama:** tümen panelinde "Komutan" satırı: atanmış komutan varsa adı, yeteneği ve seviyesi yazar.
  Yoksa "Komutan ata" (boştaki komutanların en yüksek seviyelisini bölgedeki ilk tümene atar) ya da
  boşta komutan yoksa "Komutan tut (120)". Komutan tümeniyle birlikte yürür. Tümen yok olursa ya da
  terhis edilirse komutan boşta kalır; ülke teslim olursa komutanları silinir.
- **Yapay zekâ:** her gün boştaki komutanlarını en çok tümeni olan bölgelerindeki tümenlere atar;
  hazinesi elverirse sınırına kadar komutan tutar.
- **Kayıt:** komutanlar ve atamaları (tümen sırasıyla) kayıtta saklanır.

## 8l. Kukla devlet

Kukla ilişkisi `Diplomasi.kuklalar`'da durur (kukla id → {efendi, bağımsızlık}); sayılar
data/balance.json → "kukla".

- **Barış şartı:** barış panelinde "Tazminat" sırasının son seçeneği "Kukla". Seçilirse karşı
  taraf teklif edenin kuklası olur; tazminat istenmez (yerine sürekli gelir payı gelir), bölge
  şartı yine seçilebilir. Bedeli `kukla_bedeli` (50) savaş puanıdır (bölge bedeli eklenir).
  Kukla devlet ya da başkasının kuklası olan ülke kukla edinemez; zaten kukla olan ülke yeniden
  kukla yapılamaz.
- **Bağlılık:** kukla ile efendisi müttefik sayılır (ittifak sınırına girmez; kuklanın başka
  ittifakları düşer). Kukla kendi başına savaş ilan edemez; efendisi birine savaş ilan edince ya
  da efendisine savaş ilan edilince kukla da efendisinin yanında savaşa girer (karşı tarafla paktı
  yoksa). Efendisi barış yapınca kukla da o ülkeyle beyaz barış yapar.
- **Gelir payı:** kukla her gün gelirinin `gelir_payi`'nı (%20) efendisine öder. Bütçede kuklada
  "Efendiye ödenen pay", efendide "Kukla devlet payı" kalemi olur.
- **Bağımsızlık isteği** (0-100): her gün `gunluk_artis` (0,15) × (kuklanın gücü / efendinin gücü × 2,
  en az 0,5, en çok 3) artar. 100 olunca kukla bağımsızlığını ilan eder: ilişki ve ittifak biter,
  haber çıkar (efendi oyuncuysa bildirim). Efendi teslim olursa kuklaları serbest kalır; kukla
  teslim olursa ilişki düşer.
- **Diplomasi paneli:** kuklada "Kukla · bağımsızlık %N" rozeti, efendide "Efendi" rozeti.
  Oyuncunun kuklasında "İttifaktan çık" yerine "Bağımsızlık ver" düğmesi (ilişkiyi barışla bitirir).
- **Yapay zekâ:** kazanan YZ barış isterken (8d "kazanan da doyar") puanı kukla bedeline yetiyorsa
  `yz_olasilik` (%40) zarla bölge yerine karşısını kukla yapar. Oyuncu hiçbir zaman kukla olmaz
  (YZ oyuncuya barış teklif etmez).
- **Kayıt:** kuklalar diplomasi kaydında saklanır.

## 8m. Ülke politikaları

`sim/politikalar.gd` (Politikalar, `Oyun.politikalar`); seçenekler ve sayılar data/policies.json.
Her ülkenin iki politikası vardır; başlangıçta ikisi de ortadaki (olağan) seçenektir.

- **Askerlik:**
  - Gönüllü ordu: asker sınırı ×0,7, istikrar hedefi +5.
  - Zorunlu askerlik (olağan): etkisiz.
  - Seferberlik: asker sınırı ×1,5, gelir −%10, istikrar hedefi −10.
- **Ekonomi:**
  - Sivil ekonomi: gelir +%10, tümen maliyeti +%15.
  - Karma ekonomi (olağan): etkisiz.
  - Savaş ekonomisi: tümen maliyeti −%15, tümen kurma süresi −%20, gelir −%10.
- **Değiştirmek:** `degistirme_bedeli` (100) hazineye mal olur ve aynı politika `bekleme_gun` (30)
  gün değiştirilemez. Borçta (hazine eksi) değiştirilemez.
- **Etkiler:** gelir çarpanı `Oyun._gelir_carpani`'na; asker sınırı `InsanGucu.sinirlar`'a; tümen
  maliyeti ve süresi `Oyun.tumen_maliyeti` / `tumen_sirala`'ya; istikrar hedefi `Istikrar`'ın
  gerekçelerine ("Politikalar") eklenir.
- **Arayüz:** bütçe panelinin başlığında "Politikalar" düğmesi; politika panelinde iki başlıklı bölüm,
  her birinde üç seçenek (sekme) ve seçilinin açıklaması; seçim değişince bedel ve bekleme yazar.
  Seçilemeyen (bekleyen ya da para yetmeyen) seçenekte nedeni yazar.
- **Yapay zekâ:** savaştaki YZ (hazinesi bedelin iki katından çoksa) Seferberliğe geçer (ekonomi
  politikasına dokunmaz: ikisi birlikte savaşları dengeyi bozacak kadar hızlandırıyordu); barıştaysa ve son değişiklikten bu yana `baris_donus_gun` (60) gün geçtiyse olağan seçeneklere
  döner.
- **Kayıt:** politikalar ve son değiştirme saatleri kayıtta saklanır.

## 8n. Altyapı (yollar)

`Bolge.altyapi` (0-2); sayılar data/balance.json → "altyapi".

- **Kurmak:** kendi bölgende inşa kuyruğunda, tahkimat gibi seviye seviye: seviye 1 `taban_maliyet`
  (150), seviye 2 bunun iki katı; süre `sure_saat` (240). İnşaat maden tüketir (fabrika gibi).
- **Hız:** bir tümen bir sınırı geçerken o adımın süresi, iki bölgenin altyapısından küçüğü kadar
  seviye başına `hiz_payi` (%15) kısalır (iki ucu da yollu olmalı). Yol seçimi değişmez; varış saati
  kısalır.
- **İkmal menzili:** bir tümen, kara komşusunun kara komşusu altyapısı en az 1 olan kendi (ya da
  müttefik) bölgesiyse de ikmallidir (yol, ikmali bir bölge öteye taşır).
- **El değiştirme:** bölge başkasına geçince altyapı kalır (yol yıkılmaz).
- **Arayüz:** bölge ve tümen panelinde "Yol 0/2" (altında bedel; en üst seviyede "Tam") inşa düğmesi;
  düğme bölgenin o anki seviyesini de gösterir. Panellere sığsın diye ikincil inşa düğmeleri (liman,
  fabrika, tahkimat, yol) simgesi üstte, iki satır yazılı dar düğmelerdir.
- **Yapay zekâ:** barıştaki YZ, hazinesi bedelin üç katından çoksa düşünmelerinde `yz_olasilik`
  (%1; %3'te yapay zekâ çok hızlı yayılıp teslim sayısı hedefi aştı) zarla bir sınır bölgesine yol yapar.
- **Kayıt:** bölgenin altyapısı kayıtta (değişmiş bölgelerle) saklanır.

## 8o. İstihbarat (casus ağı)

`sim/istihbarat.gd` (`Oyun.istihbarat`); sayılar data/balance.json → "istihbarat".

- **Kurmak:** yabancı bir ülkenin Diplomasi panelinde "Casus ağı kur" (`kurma_bedeli` 100 hazine).
  Aynı anda en çok `azami_ag` (3) ağ. Ağ her gün `1 / kurulum_gun` (20 gün) dolar.
- **Etki:** dolan ağ, savaş sisi açıkken hedef ülkenin bütün bölgelerini görünür yapar (tümenleri,
  muharebeleri ve tahkimatı haritada görünür; bkz. 10c). Ağ dolunca bildirim gelir.
- **Dağıtmak:** aynı düğme "Casus ağını dağıt" olur; bedel geri verilmez.
- **Arayüz:** Diplomasi panelinde rozet "Casus ağı %N" (kurulurken) ya da "Casus ağı · görüyorsun".
- **Sınırlar:** yalnızca oyuncu kurar (yapay zekâ 10c'deki kuralla görür, casus ağı kurmaz). Hedef ya
  da sahibi teslim olunca ağ silinir. Sis kapalıyken de kurulabilir ama etkisi görünmez.
- **Kayıt:** ağlar ve dolulukları kayıtta saklanır.

## 8p. Özgün birimler ve binalar

`sim/ozgun.gd` (Ozgun, `Oyun.ozgun`). Her ülkenin (176 ülke ve oyuncunun kurduğu ülke, 5f) kendine özgü
bir **birimi** ve bir **binası** vardır: adı, görünüşü ve üstünlüğü yalnızca onundur. Kimin nesi olduğu
data/national.json'da, bütün sayılar data/balance.json → "ozgun"dadır. İçerik coğrafyadan, tarihten ve
gündelik kültürden gelir. Tek tek kişiler, siyasi semboller ve başka oyunların içeriği kullanılmaz; tarihî
tapınak, cami ve kiliseler yalnızca ülkenin bilinen yapıları olarak yer alır.

**Özgün birim** bir tümendir (`Birlik.ozgun`). Türü piyade, zırhlı ya da topçudur; bakımı, hızı ve
üstünlük üçgeni türününkidir. Ayrıca:

- Bütün özgün tümenler `guc_payi` (+%10) fazla hasar verir ve ülkenin **özelliğini** taşır:

| Özellik | Etkisi |
|---|---|
| dag, col | dağda / çölde hasar +%30 |
| kiyi | denizden ve nehirden saldırıda ceza almaz |
| hizli | %40 daha hızlı yürür (karışık yığın yine en yavaşının hızıyla gider) |
| vurucu, savunan | saldırırken / savunurken hasar +%20 |
| dayanikli | muharebede %20 az kayıp |
| tutumlu | bakımı %50 ucuz |
| kidemli | 60 tecrübeyle (Usta) kurulur |
| cabuk | takviyeyi iki kat hızlı alır |
| kendine_yeter | ikmalsizken güç kaybetmez |
| duzen | isyanı üç kat hızlı bastırır |
| yurt | ev sahibi olduğu bölgeyi savunurken hasar +%25 |
| kusatma | saldırırken bölgenin tahkimat seviyesi başına hasar +%15 |
| avci | üstün olduğu türe karşı üstünlük payı +%30 |

- **Başlangıç:** her ülke başkentinde bir özgün tümenle başlar; ordunun büyüklüğü ve tür dağılımı
  değişmez (o türden bir tümen onun yerine geçer).
- **Kurmak:** "Tümen kur" penceresinde ilk kart; fiyatı türününkinin `maliyet_carpani` (×1,5), süresi
  `sure_carpani` (×1,25) katıdır. Aynı anda en çok `taban_sinir` + bölge sayısı / `bolge_basina`
  (2 + bölge / 8), `azami_sinir`i (8) geçmeyecek kadar olabilir; kuyruktakiler de sayılır. Toprak
  kaybedip sınırın altına düşen ülkenin tümenleri kalır, yenisi kurulamaz.
- **Bölmek:** tek özgün tümen bölününce yeni yarısı, sınır dolmadıysa özgün olur.

**Özgün bina** bir bölgede durur (`Bolge.ozgun_bina`: binanın ülkesi, `Bolge.ozgun_seviye`: 1-3).
Seviyesi × değer kadar katkıyı **bölgenin o anki sahibi** alır: şehri alan binanın katkısını da alır.

| Etki | Seviye başına | Etki | Seviye başına |
|---|---|---|---|
| gelir | sanayi geliri +%3 | bakim | ordu bakımı −%3 |
| ticaret | anlaşma geliri +%5 | fabrika | fabrika maliyeti −%5 |
| istikrar | istikrar hedefi +3 | hiz | yürüyüş +%5 |
| arastirma | araştırma süresi −%4 | petrol, maden | üretim +%10 |
| insan_gucu | asker sınırı +%5 | filo | filo maliyeti −%7 |
| savunma | kendi toprağında savunma +%4 | takviye | günlük takviye +1 |
| tumen_maliyeti | tümen maliyeti −%3 | insaat | yapıların süresi −%8 |
| tumen_suresi | tümen süresi −%7 | tecrube | yeni tümenler +9 tecrübeyle |

- Aynı etkiden birden çok bina toplanır; toplam, en yüksek seviyeli `azami_kat` (2) binanınkini geçmez.
- **Geliştirmek:** inşa kuyruğunda bir iştir (`InsaIsi.Tur.OZGUN_BINA`; maden tüketir). n. seviyenin
  bedeli (`taban_maliyet` 60 + `gelir_gun` 8 × günlük gelir) × (n − 1), süresi `sure_saat` (480) ×
  (n − 1). Bedel gelirle büyüdüğü için küçük ülke de geliştirebilir.
- **El değiştirme:** bina bir seviye düşer (1'in altına inmez, yıkılmaz). Oyuncu böyle bir şehri alınca
  bildirim gelir.
- **Yapay zekâ:** kuracağı tümen özgün biriminin türündense `birim.yz_olasilik` ile onu kurar (sınır
  dolduysa sıradanını); barıştayken `bina.yz_olasilik` zarıyla, hazinesi bedelin `yz_hazine_kati` katıysa
  elindeki en düşük seviyeli binayı geliştirir. Tümen terhis ederken özgünleri sona bırakır. Saldırmadan
  önce savunan özgün tümenleri gerçek güçleriyle sayar.
- **Kendi ülken (5f):** birimi "Kurucu Muhafızlar", binası "Kuruluş Anıtı"dır. Anıt başkentine dikilir;
  orada zaten bir ülkenin binası varsa o kalır, anıt binası olmayan en kalabalık bölgesine gider.
- **Arayüz:** ülke seçiminde iki kart (3B resim, ad, etkisi); bölge sayfasında bina kartı, seninse
  "Geliştir" düğmesi; ordu sayfasında özgün tümenin karosu ve açıklaması; tümen kartında altın yıldız;
  üretim göstergesinde adı. Ortak bileşen `OzgunKarti` (STIL.md).
- **Harita:** ikisinin de kendi 3B modeli vardır (10d-1). Modeller görünmüyorken (harita uzaktayken ya da
  3B modeller kapalıyken) adı yazılan bölgenin yanında, yer varsa, altın anıt simgesi çıkar.
- **Kayıt:** tümenin ve kuyruktaki işin özgün olduğu, binanın 1'den büyük seviyesi. Bu bölümden önceki
  kayıtlar açılır: tümenleri sıradandır, binalar 1. seviyededir.

**Yeni içerik eklemek:** data/national.json'daki kaydın `birim` (`ad`, `tur`, `ozellik`, `gorunum`) ve
`bina` (`ad`, `etki`, `bolge`; yoksa başkent, `gorunum`) alanları değiştirilir; adın İngilizcesi
data/translation_en.json'a yazılır. `gorunum`un seçenekleri `gorsel/ozgun_birim_modeli.gd` başında,
binaların kalıpları `gorsel/ozgun_anit_modelleri.gd`, `ozgun_yapi_modelleri.gd` ve
`ozgun_tesis_modelleri.gd`'deki işlev adlarıdır. `tests/sim/ozgun_testi.gd` ad ve görünüşlerin
birbirinden farklı ve geçerli olduğunu denetler.

## 9. Ekonomi

Tek para birimi **hazine**dir (`Oyun.hazineler`). Günlük bütçe `sim/ekonomi.gd`'dedir; sayılar
data/balance.json → "butce".

- **Sanayi:** her bölgenin bir sanayi değeri vardır; bölgenin "ev sahibi" ülkesinin (bölge
  id'sinin öneki, ör. "TUR_1" → "TUR") GSYH'sinden türer ve o ülke içindeki nüfus payıyla
  bölgelere dağıtılır: `ulke_sanayisi = sqrt(gsyh_milyon_dolar / sanayi_gsyh_bolen)`,
  `bolge_sanayisi = ulke_sanayisi * (bolge.nufus / ev_ulkesinin_nufusu)`. `sqrt` GSYH'yi
  yumuşatır, küçük ülkeler çaresiz kalmaz (bkz. TASARIM.md 7. Birlikler'deki tümen
  formülüyle aynı mantık). Sabit data/balance.json → "ekonomi".
- **Gelir:** bir ülkenin günlük geliri, o an sahip olduğu bölgelerin sanayilerinin
  toplamıdır (`Oyun.ulkenin_geliri`); el değiştiren bölgenin geliri de otomatik olarak yeni
  sahibine gider.
- **İşgal cezası:** bir bölge ele geçirildikten sonraki `isgal_cezasi_gun` (60) gün boyunca,
  ev sahibi ülkesinde değilse `isgal_cezasi_orani` (×0,5) kadar üretir. `Bolge.isgal_saati`
  (`Oyun._bolgeyi_devret()` içinde kaydedilir) bunun için kullanılır.
  Ev sahibi kendi bölgesini geri alınca ceza hemen kalkar.
  Bu alan, tümen hareketindeki `son_adim_deniz_mi` gibi, Bölge'nin coğrafyası dışındaki
  tek dinamik ekonomi alanıdır.
- **Hazine:** oyun her ülke için yaklaşık **60 günlük gelirle** başlar. Her oyun günü başında
  (`Oyun.gun_basladi()` → `Ekonomi.gunu_isle()`) günlük bütçenin neti işlenir.
- **Günlük bütçe kalemleri:** gelir — sanayi, ticaret (9b), kaynak ihracatı (9a), geçiş
  ücretleri (9c) (tazminat sonra eklenir); gider — ordu bakımı, kaynak ithalatı, borç faizi. Son günün kalemleri `Ekonomi.kalemler`'de, oyuncunun son 90 günlük hazinesi
  `Ekonomi.gecmis`'te durur.
- **Borç:** hazine eksiye inebilir (yalnızca bakım, faiz gibi günlük giderlerle; inşaat ve
  araştırma peşin ödenir, eksi hazineyle başlatılamaz). Eksi bakiye borçtur ve aylık
  `aylik_faiz` (%2) faiz işler (günde 1/30'u). **Borç limiti** 90 günlük gelirdir.
- **İflas:** borç limiti aşınca ülke iflas eder: inşaat kuyruğu durur, yeni iş sıralanamaz ve
  bütün tümenleri her gün `iflas_gunluk_guc_kaybi` (%4) güç kaybeder. Borç limitin %80'inin
  altına inince iflas biter. Oyuncuya iki durumda da bildirim gelir.
- **Bütçe paneli:** üst çubuktaki ülke kartına dokununca açılır: gelir ve gider kalemleri,
  günlük net, borç / limit çubuğu, iflas rozeti ve son 90 günün hazine grafiği.
- **Harcama:** `Oyun.tumen_sirala(ulke, bolge, tur)`, `fabrika_sirala()` ve `tahkimat_sirala()`,
  bir ülkenin (kendi) bir bölgesinde iş sıralar; maliyet hemen hazineden düşülür (yetmezse sıralanamaz). Her
  ülkenin **tek** bir inşa kuyruğu vardır (`Oyun.insa_kuyruklari`), en fazla
  `AZAMI_KUYRUK_UZUNLUGU` (5) iş bekleyebilir; yalnızca kuyruğun ÖNÜNDEKİ iş ilerler,
  arkadakiler sırasını bekler. Süresi dolan tümen işi, belirtilen bölgede
  `baslangic_gucu` ile yeni bir tümen doğurur; fabrika işi bölgenin `fabrika_sanayisi`'ni
  kalıcı olarak `fabrika_sanayi_artisi` kadar artırır (bkz. yukarıdaki "Sanayi"). Tümenin
  fiyatı ve süresi türüne göredir (bkz. 7. Birlikler); fabrika sabitleri data/balance.json →
  "ekonomi".
- **Ordu bakımı:** türe göre (piyade 0,4, topçu 0,6, zırhlı 1,0 / gün; bkz. 7. Birlikler).
  Barıştaki ülkenin kendi toprağındaki tümeni bunun %60'ını, yabancı topraktaki tümeni
  %130'unu öder; savaştaki ülkenin kendi toprağındaki tümeni tamını öder.
- **Terhis:** birlik kartındaki "Terhis et" (onaylı) gösterilen tümenleri dağıtır; bakımları
  biter, para geri gelmez (`Oyun.terhis_et`).
- **Yapay zekâ ve bütçe:** yeni tümenin bakımı düşüldükten sonra neti gelirinin %40'ından
  azsa tümen kurmaz. Borcu limitin %50'sini geçince, iflastayken ya da 60 gün içinde limite
  gidecekse günde en çok 3 birlik terhis eder: önce hava kanatları ve filolar, sonra tümenler
  (önce bakımı yüksek olanlar; cephedekiler ancak iflastayken). Başkentte bir tümen kalır; geliri onun bakımına bile yetmiyorsa o da gider.
- **Gelir çarpanı:** Sanayi teknolojisi geliri seviye başına %10 artırır.
- Arayüz: oyuncunun kendi bölgesine dokununca açılan bölge ya da birlik panelinde
  **"Tümen kur"**, **"Fabrika kur (500)"** ve **"Tahkimat 1/3 · Kur (160)"** düğmeleri vardır
  (maliyetler data/balance.json'dan gelir); iş o bölgeye sıralanır. "Tümen kur" ortada üç
  büyük seçenek açar (her birinde fiyat, süre ve neye karşı güçlü olduğu) ve "Vazgeç". Sıralanamazsa (hazine yetmiyor ya
  da kuyruk dolu) nedeni bildirim kartında yazar; sıralanınca da kısa bir bildirim çıkar.

## 9a. Kaynaklar ve dünya piyasası

İki stratejik kaynak: **Petrol** ve **Maden** (`sim/piyasa.gd`; sayılar data/balance.json →
"piyasa"; bölge üretimleri data/resources.json, `tools/kaynak_uret.py`).

- **Üretim:** yaklaşık gerçek dünya paylarıyla en büyük 30 üretici (oyun için yuvarlanmış
  tahmin; dosyada not edilir), diğerleri sıfır. Ülke içinde bilinen havzalara en yakın
  bölgelere (Basra, Kerkük, Ahvaz, Tümen, Teksas, Alberta, Pilbara, Minas Gerais…), havzası
  bilinmeyen kısım alanla orantılı dağıtılır. Bölge el değiştirince üretimi yeni sahibinin.
  Muharebe süren bölge ×0,2, yeni işgal edilmiş bölge (60 gün) ×0,4 üretir.
- **Tüketim:** petrol = ham sanayi × 0,09 + zırhlı sayısı × 0,05; maden = süren inşaat başına
  günde 1 (tümen), 3 (fabrika), 2 (tahkimat, liman).
- **Başlangıç:** dünya petrol üretimi başlangıç talebinin %105'ine ölçeklenir; maden talebi
  oyun başında olmadığı için her ülkenin %80 olasılıkla bir tümen kurduğu varsayılır.
- **Fiyat:** her gün, talep/arz oranının referans orana göre sapmasının 4. kuvveti kadar hedefe
  %6 yaklaşır; taban fiyatın 0,5-3 katında kalır. Referans oran gerçek orana günde %0,5
  yaklaşır (uzun vadede arz talebe uyar; savaş gibi şoklar fiyatı yine oynatır).
- **Alım-satım:** fazla dünya fiyatından kendiliğinden satılır ("Kaynak ihracatı" geliri), açık
  kendiliğinden alınır ("Kaynak ithalatı" gideri). Piyasaya erişimi olmayan ya da iflastaki
  ülkenin açığı kalır: petrol açığı sanayi gelirini (açık oranı × 0,5) ve zırhlıların muharebe
  gücünü (× 0,5), maden açığı inşaat hızını (açık oranı kadar, en az %25) düşürür.
- **Borçluyken ithalat:** hazinesi eksideki ülke ithalata gelirinin en çok `borclu_ithalat_payi`
  (%50) kadarını harcar (önce petrol); gerisi açık kalır. Böylece küçük bir ülke yalnızca
  ithalat yüzünden iflas etmez.
- **Piyasaya erişim:** kıyısı olan ya da barışta olduğu bir kara komşusunun kıyısı olan ülke.
- **Arayüz:** üst karttaki ülke kartında petrol ve maden dengesi (artı yeşil, eksi kırmızı);
  Bütçe panelinde üretim, tüketim, dünya fiyatı (eğilim okuyla) ve durum (ihraç / ithal / açık).
- **Yapay zekâ:** alım-satım bütçesine işler (bütçe kuralları geçerli); petrol açığını
  kapatamıyorsa zırhlıyı daha az kurar.

## 9b. Limanlar ve ticaret anlaşmaları

`sim/ticaret.gd`; sayılar data/balance.json → "ticaret"; limanlar, havzalar ve geçitler
data/trade.json (← `tools/ticaret_uret.py`, Natural Earth `ne_10m_ports`).

- **Liman:** kıyı bölgelerinde 0-3 seviye (`Bolge.liman`). Natural Earth'teki büyük limanlar
  2-3, öbür kıyı başkentleri 1 ile başlar. Oyuncu kendi kıyı bölgesinde "Liman kur /
  geliştir" ile seviye artırır (maliyet 150 × yeni seviye, 20 gün, inşa kuyruğunda, maden
  tüketir).
- **Kapasite:** 2 + (liman seviyeleri toplamı) / 2, en çok 8 anlaşma.
- **Anlaşma:** iki ülke arasında rota açar; ikisi de her gün aynı değeri kazanır:
  `0,13 × harmonik_ort(ham sanayiler) × (1 + 0,1 × (iki uç limanın seviyesi)) / (1 + rota
  uzunluğu / 2500)`. Rotanın geçtiği geçitlerin ücreti (9c) iki taraftan yarı yarıya düşülür.
- **Ortak indirimi:** kaynak ithalatının, ticaret ortaklarının o kaynaktaki toplam fazlası
  kadarlık kısmı %20 ucuzdur.
- **Kabul:** yapay zekâ boş kapasitesi varsa ya da teklif en zayıf anlaşmasından değerliyse
  (o zaman en zayıfı bırakır) kabul eder; savaştığı ya da ambargolu olduğu ülkeyle asla.
- **Başlangıç:** her ülke kapasitesinin yarısı (en az 1) kadar anlaşmayla başlar; büyük
  ekonomiler önce seçer, kara komşuları ve değerli ortaklar öncelikli.
- **Ambargo:** bir ülkeye ambargo, onunla anlaşmaları bitirir ve kendi geçitlerini ona kapatır.
  Savaş kendiliğinden ambargo sayılır. Yapay zekâ kendisine ambargo uygulayana karşılık verir,
  o kaldırınca kaldırır.
- **Teklif:** oyuncunun teklifine yapay zekâ hemen yanıt verir. Yapay zekâ oyuncuya teklif
  edince bildirim kartı (Kabul / Reddet) gelir; 30 gün yanıtsız kalan teklif düşer. Oyuncuya
  aynı anda en çok 2 teklif bekler; reddedilen (ya da yanıtsız kalan) ülke 90 gün yeniden
  teklif etmez.
- **Yapay zekâ:** her düşünmede %5 olasılıkla en değerli (ve kabul etmesi olası) adaya teklif
  eder; kapasitesi doluysa yalnızca en zayıfından %20 değerliyse. Doluysa ara sıra limanını
  geliştirir.
- **Arayüz:** sağ kenarda "Ticaret" düğmesi Ticaret panelini açar: başlıkta kapasite (ör.
  2/5), dört sekme — Anlaşmalar (ortağın bayrağı, günlük değer, rota uzunluğu ≈ km, geçtiği
  geçitler, "Bitir"), Adaylar (kabul etmesi olası en iyi 6 ülke, tahmini değer, "Teklif et"),
  Teklifler (Kabul / Reddet, kalan gün) ve Ambargolar (kaldırılabilir). Yabancı ülkenin
  panelinde "Ticaret teklif et" / "Anlaşmayı bitir" ve "Ambargo uygula / kaldır"; kendi kıyı
  bölgende "Liman kur / geliştir". Gelen teklif sağda, ülkenin bayrağı ve günlük değeriyle bir
  kart olur; çarpı reddeder, onay işareti kabul eder.

## 9c. Ticaret yolları ve geçitler

- **Rota:** iki ülkenin en iyi limanları (yoksa başkentleri) arasında A* (`sim/rota_agi.gd`);
  düğümler kara bölgeleri, her (kıyı bölgesi, havza) için deniz düğümü ve geçit düğümleridir.
  Kara kenarı uzunluğun 3 katı, kutup denizi 8 katı sayılır (deniz tercih edilir). Rota,
  taraflardan biriyle savaşta ya da ambargoda olan ülkenin toprağından geçmez.
- **Havzalar:** Atlantik, Karayip, Pasifik, Hint, Andaman, Güney Çin, Akdeniz, Karadeniz,
  Kızıldeniz, Basra, Baltık, Hazar. Havzalar arası her deniz kenarı ya serbesttir (açık okyanus)
  ya da bir geçitten geçer; hiçbir deniz kenarı bir geçidi atlayamaz (betik denetler).
- **Geçitler:** İstanbul Boğazı, Süveyş, Panama, Cebelitarık, Hürmüz, Babülmendep, Malakka,
  Danimarka boğazları. Her biri kontrol bölgeleri ve bağladığı iki havzayla tanımlıdır;
  Süveyş ve Panama deniz bağlantısı olarak eklenir.
- **Geçiş ücreti:** rota değerinin %5'i geçidi kontrol eden ülkeye gider; iki kıyı ayrı
  ülkelerdeyse paylaşılır. Kontrol eden taraflardan biriyle savaşta ya da ambargodaysa geçit o
  rotaya kapalıdır: rota dolanır ya da kesilir (değeri 0).
- **Askerî deniz hareketi** de aynı kurala uyar: savaştığı ülkenin geçidinden geçemez.
- **Yeniden hesap:** rotalar yalnızca savaş, barış, anlaşma, ambargo ya da geçit/liman
  sahipliği değişince yeniden hesaplanır.

## 9d. Haritada ticaret

`gorsel/ticaret_katmani.gd` (harita görünümünün alt düğümü; oyun durumunu yalnızca okur).

- **Ticaret modu** (sol kenardaki dördüncü düğme): ülke renkleri soluklaşır; bütün rotalar
  çizilir (kalınlık değerin kareköküyle 2-9 piksel; oyuncunun rotaları altın ve koyu alt
  çizgili, ötekiler soluk beyaz). Limanlar çapa simgesi ve seviye rakamıyla (3. seviye hep, 2.
  orta, 1. yakın görünümde), geçitler halkalı simge ve kontrol edenin bayrağıyla (oyuncuya
  kapalıysa halka kırmızı), petrol ve maden üreten bölgeler simgeleriyle (büyük üreticiler hep,
  ötekiler yakınlaşınca).
- **Geçit paneli:** Ticaret modunda geçide dokununca alt panelde kontrol eden(ler), bağladığı
  denizler, geçen rota sayısı ve günlük geçiş ücreti (olayla kapalıysa kalan gün).
- **Araçlar:** rotalarda küçük gemi (deniz parçası) ve kamyon (kara parçası) simgeleri gidip
  gelir; oyun zamanıyla ilerler, oyun durunca durur. Önce oyuncunun rotaları, sonra değerliler;
  rota başına 1-3, en çok 120 araç; üç toplu çizim (MultiMesh: zemin, gemi, kamyon).
  "Grafik: Düşük" ayarında kapalı.
- **Siyasi mod:** yalnızca oyuncunun rotaları, ince ve soluk altın.

## 9e. Ekonomik olaylar ve tazminat

- **Olaylar** (`sim/ekonomik_olaylar.gd`, hepsi data/events.json'da): her gün yılda ortalama
  1 olay olasılığıyla, oyunun tohumlu rastgele sayı üretecinden; aynı anda tek olay. Oyuncuya
  bildirim kartıyla duyurulur.
  - Petrol krizi: dünya petrol üretimi ×0,75, 90 gün (fiyat yükselir).
  - Küresel durgunluk: ticaret değerleri ×0,7, 120 gün.
  - Ticaret patlaması: ticaret değerleri ×1,3, 90 gün.
  - Maden bolluğu: dünya maden üretimi ×1,5, 90 gün.
  - Geçit kazası: rastgele bir (açık) geçit 30 gün kapanır; rotalar dolanır.
- **Tazminat:** barış şartında anlaşılan taraf 180 gün boyunca günlük gelirinin (tazminat
  hariç) anlaşılan yüzdesini öbür tarafa öder (bütçede "Savaş tazminatı" / "Ödenen tazminat";
  bkz. 8d). Savaşta kaybedilen bölgeler `Oyun.savas_kayiplari`'nda sayılır (savaş puanı için),
  savaş başlayınca sıfırlanır.
- **Teslim:** teslim olan ülkenin artı hazinesi başkentini alana geçer (borcu silinir). Son
  bölgesini (ör. tek bölgeli ülkenin başkenti) kaybeden ülke de teslim olur.
- **Sıralama paneli:** "Güç" ve "Ekonomi" sekmeleri; Ekonomi, günlük gelire göre ilk 10 ülkeyi
  günlük ticaret geliriyle birlikte gösterir.
- **Görevler:** bkz. 8g.

## 10. Yapay zekâ

Oyuncunun ülkesi dışındaki her ülke, kendi kendine karar verir.

- **Düşünme zamanlaması:** her ülkenin sabit bir "düşünme saati" vardır
  (`absi(ulke_id.hash()) % 24`, 0-23) ve günde tam bir kez, o saat gelince düşünür
  (`Oyun._yapay_zekayi_isle()`, her saat çağrılır). Ülkeler böylece 24 saate yayılır;
  hepsi aynı karede düşünüp yığılma yapmaz. Oyuncunun ülkesi ve hiç bölgesi kalmamış
  (teslim olmuş) ülkeler düşünmez.
- **Barışta:** kuyruğunda yer ve hazinesi yeterliyse bir iş sıralar — küçük bir olasılıkla
  (`yapay_zeka.fabrika_olasiligi`, ×0,2) fabrika, yoksa tümen; başkente ya da rastgele bir
  sınır bölgesine (`OrduKurucu.yerlesim_bolgeleri`, başlangıç ordusuyla aynı yerleşim
  mantığı) kurar.
- **Tümen türü:** taban ağırlıklarla (`yapay_zeka.tur_agirliklari`: piyade 0,45, zırhlı 0,3,
  topçu 0,25) rastgele seçilir; komşu ülkelerin toplamda en çok kullandığı türe üstün gelen
  türün ağırlığı `karsi_tur_bonusu` (+%60) artar. Seçilen türün parası yetmiyorsa ucuz bir
  türe geçmez, para birikene kadar bekler (yoksa piyade hep önce alınıyordu). Seçilen tür özgün
  biriminin türüyse bazen onu kurar; özgün binasını da geliştirir (8p).
- **Araştırma:** araştırması yoksa günde `arastirma_olasiligi` (×0,3) olasılıkla en geride
  kalan dalda bir sonraki seviyeye başlar.
- **Tahkimat:** günde `tahkimat_olasiligi` (×0,08) olasılıkla başkentini ya da savaştığı bir
  ülkeye komşu bölgelerinden en az tahkim edilmiş olanı bir seviye tahkim eder.
- **Savaşta** (`Oyun._savastaki_ulke_dusun`; yalnızca kendi, yürümeyen tümenlerini, içinde
  düşman tümeni olmayan kendi bölgelerinden yürütür; başkentteki tümenler hiç saldırmaz):
  - **Hedef sırası:** savaştığı ülkelerin kendi bölgelerine komşu bölgeleri şu sırayla ele
    alınır: düşman başkenti, savunmasız bölgeler, sonra sanayisi yüksek olanlar.
  - **Savunma gücü:** hedefteki yabancı tümenlerin gücü (özgünler kendi çarpanlarıyla; 8p) × arazi (dağ)
    × tahkimat çarpanı.
  - **Birleşik saldırı:** hedefe komşu kendi bölgelerindeki yığınlar, güçlüden zayıfa, toplamı
    savunmanın `yapay_zeka.saldiri_esigi` (×2,0) katına ulaşana kadar eklenir (nehir ardından
    gelen yığın ×0,8 sayılır); ulaşırsa hepsi birlikte yürür, ulaşamazsa hiçbiri yürümez. Her
    yığın günde tek hedefe gider.
  - **Savunmasız bölge:** en kalabalık komşu yığından tek bir tümen gönderilir (yığının geri
    kalanı yerinde kalır).
  - **Toplanma:** cephede olmayan (savaştığı bir ülkeye komşu olmayan) kendi bölgelerindeki
    yığınlar cepheye yürür (oraya yol yoksa sıradaki iki cephe daha denenir). Hedef, ihtiyacı en büyük cephe bölgesidir: ihtiyaç = komşu düşman
    gücü − oradaki kendi gücü (en az 0) + 1, uzaklıkla (`yapay_zeka.toplanma_mesafe_olcegi`, 200
    harita birimi) bölünür. Başkentteki, başka bir ülkenin asıl toprağındaki (işgal edilmiş,
    isyanı önlemek için) ve isyandaki bölgelerdeki tümenler yerinde kalır.
- **Savaş ilanı:** yaklaşık ayda bir (`yapay_zeka.savas_ilani_gun_araligi`, 30 gün)
  değerlendirilir. Zaten `yapay_zeka.azami_eszamanli_savas` (2) savaştaysa ya da zar
  (`yapay_zeka.savas_ilani_olasiligi`, ×0,018 — "küçük bir olasılık") tutmazsa hiçbir şey
  yapmaz. Tutarsa, kara komşusu ya da çıkarma menzilinde (bkz. 7) olup kendisinden `yapay_zeka.savas_ilani_esigi` (×2) kat
  güçsüz, henüz savaşılmayan ilk ülkeye ilan eder. Oyuncu, oyunun ilk
  `dokunulmazlik_gun` (Normal'de 90; bkz. 5b) günü boyunca aday sayılmaz
  (`Oyun._savas_ilanini_degerlendir`). Ekonomi: günlük neti eksiyse ya da hazinesinde
  `yapay_zeka.savas_sandigi_gun` (45) günlük gelir yoksa savaş açmaz; ticaret ortağına savaş
  için güç eşiği `yapay_zeka.ticaret_ortagi_savas_carpani` (×2) kat artar.
- **"Ordumu yapay zekâ yönetsin":** sağ kenardaki "Ordu YZ" düğmesi (`Oyun.yz_oyuncuyu_yonetsin`)
  açılınca, oyuncunun ülkesi de `_yapay_zekayi_isle()`'nin atladığı istisnadan çıkar ve aynı
  barış/savaş davranışıyla yönetilir. Tercih kayıtta saklanır.

## 10a. Teknoloji

Dört dal, her biri 3 seviye (`sim/teknoloji.gd`, sayılar data/balance.json → "teknoloji"):

| Dal | Seviye başına |
|---|---|
| Sanayi | Gelir +%10 |
| Silah | Verilen hasar +%10 |
| Savunma | Alınan hasar ÷ (1 + 0,1 × seviye) |
| Lojistik | Hız +%15 (yürüyüş süresi bu orana bölünür), denizden saldırı cezası 0,1 hafifler |

- Her ülke aynı anda **tek** araştırma yürütür. Seviye n'nin maliyeti `taban_maliyet` × n
  (150, 300, 450), süresi `taban_sure_gun` × n gün (30, 60, 90); maliyet hazineden peşin ödenir.
- Bitince seviye artar; oyuncuya "Araştırma tamamlandı: Silah 2 (Saldırı +%20)." bildirimi gelir.
- **Arayüz:** sağ kenardaki "Teknoloji" düğmesi paneli açar: 4 satır × 3 kutu, her kutuda
  seviyenin ne verdiği, fiyatı ve süresi. Biten seviyeler sarı, sıradaki seviye dokunulabilir,
  sonrakiler kapalı; başlığın yanında süren araştırmanın kalan günü ve ilerleme çubuğu.
  Panel açılınca bölge seçimi kalkar, bir bölge seçilince panel kapanır (aynı yeri kaplarlar).

## 10b. Tahkimat

- Oyuncu kendi bölgesinde "Tahkimat" düğmesiyle bir seviye tahkimat sıralar (inşa kuyruğuna
  girer). En çok `tahkimat.azami_seviye` (3) seviye; kuyrukta bekleyenler de sayılır.
  Seviye n'nin maliyeti `taban_maliyet` × n (40, 80, 120), süresi `sure_saat` (240 saat).
  Bölgeler ~2 kat sıklaşınca bölge başına gelir yarıya indiği için maliyet de yarıya indi.
- Savunanın verdiği hasar seviye başına `seviye_avantaji` (+%15) artar.
- Bölge el değiştirince tahkimatı 1 seviye düşer.
- **Arayüz:** haritada tahkimatlı bölgenin adının solunda gri bir kule ve içinde seviyesi;
  kendi bölgende düğmede "Tahkimat 2/3", başkasının bölgesinde bölge panelinde "Tahkimat: 2/3".

## 10c. Savaş sisi

- Yeni oyun sayfasındaki "Savaş sisi" anahtarıyla seçilir (`Oyun.savas_sisi`, kayıtta saklanır).
- **Görünen bölgeler** (`sim/gorunurluk.gd`): ülkenin kendi bölgeleri, kendi tümenlerinin
  bulunduğu bölgeler ve bunlara kara ya da deniz yoluyla komşu bölgeler. İttifak yok.
- Oyuncunun görmediği bölgelerde yabancı tümenler, muharebe işaretleri, yürüyüş çizgileri ve
  tahkimat işaretleri çizilmez; bölgelerin sahibi (rengi) her zaman görünür. Görünmeyen
  bölgelerin dolgusu %22 koyulaşır ve biraz griye çekilir (`HaritaZemini.SIS_ISIGI`). Bölge
  panelinde "Birlikler: bilinmiyor" yazar (görülen bölgede "3 · güç 280" ya da "yok").
- Görünürlük her karede değil, yalnızca tümenler ya da sahiplikler değişince
  (`birlikler_degisti`, `bolge_sahipligi_degisti`) yeniden hesaplanır; sonuç değişirse
  `Oyun.gorunurluk_degisti` yayılır ve haritanın durum dokusu bir kez yazılır.
- Sis kapalıyken ya da oyuncu henüz ülke seçmemişken her yer görünür.
- **Yapay zekâ da aynı kuralla görür** (sis seçeneğinden bağımsız): savaş ilanında komşusunun
  gücünü yalnızca gördüğü bölgelerdeki tümenlerinden bilir; tümen türü seçerken yalnızca
  gördüğü bölgelerdeki yabancı tümenlerin türlerine bakar. Saldırı ve tahkimat kararları
  zaten yalnızca komşu bölgelere bakıyordu.

## 10d. Animasyon ve ses

Animasyonlar ve sesler yalnızca sunumdur; simülasyonu değiştirmez ve yavaşlatmaz.

- **Ayarlar** (ana menü → Ayarlar, `user://ayarlar.json`, `sim/ayarlar.gd`): animasyonlar, ses düzeyi,
  sessiz, **grafik** (Düşük: denizde dalga, karada kâğıt dokusu ve kabartma yok; zayıf telefonlar
  için) ve **kare hızı** (30, 60 ya da ekranın en yükseği; varsayılan 60). Oyun kaydından ayrıdır.
- **Harita:** yürüyen tümen kutuları kaynakla hedef arasında, geçen zamana göre kayar
  (`Birlik.cikis_saati`, `Zaman.saat_kesri`). Muharebe işareti hafifçe atar; altındaki küçük
  çubuk savunanın (solda) ve saldıranın güç oranını gösterir. El değiştiren bölge 0,7 saniyelik
  beyaz bir parlamayla yeni sahibinin rengine döner (`Oyun.bolge_el_degistirdi`).
- **Arayüz:** paneller yumuşakça açılıp kapanır, düğmeler basılınca hafifçe küçülür, bildirim
  kartları sağdan kayarak gelir (`arayuz/gecis.gd`). Zafer, kaybetme ve oyuncunun savaştığı bir
  ülkenin teslimi ekranın ortasında kısa, tam genişlikte bir şeritle duyurulur (`SeritPaneli`);
  sonuç penceresi şerit geçince açılır.
- **His ve geri bildirim** (yalnızca oyuncuyu ilgilendiren olaylarda):
  - **Yükselen yazı:** oyuncu bir bölge alınca bölgenin üstünde yeşil "+ Bölge adı", kaybedince
    kırmızı "− Bölge adı"; inşaatı bitince "✓ Piyade tümen" gibi kısa bir yazı 1,6 saniyede
    yükselip solar.
  - **Halka:** aynı olaylarda ve oyuncuyu ilgilendiren bir muharebe başlayınca bölgenin
    ortasından genişleyen bir halka (0,9 sn; muharebede kırmızı).
  - **Sarsıntı:** oyuncuya savaş ilan edilince ve oyuncunun başkenti düşünce kamera kısa
    (0,4 sn) sarsılır.
  - **Titreşim** (telefonda): oyuncuya savaş ilan edilince, oyuncu bölge kaybedince ve oyuncuyu
    ilgilendiren muharebe başlayınca kısa titreşim. Ayarlar'da "Titreşim: Açık / Kapalı";
    animasyon ayarından bağımsızdır.
  - **Hazine:** üst çubuktaki hazine yeni değerine 0,4 saniyede sayarak gelir; büyük bir
    değişimde (en az 50 ya da %10) yazı kısa bir an büyür ve yeşil (artış) ya da kırmızı
    (azalış) yanar.
  - Animasyonlar "Azaltılmış" ya da en yüksek hızdayken yazı, halka, sarsıntı ve sayma olmaz.
- Üst katman yalnızca ekranda süren bir animasyon varken her kare yeniden çizilir. Ekran dışındaki
  tümenler ve parlamalar çizilmez. En yüksek oyun hızında ve "Azaltılmış" seçiliyken tümenler
  kaymaz (eskisi gibi bölgelerinde görünür), işaret atmaz, parlama ve panel geçişi olmaz.
- **Ses** (`tools/ses_uret.py` sentezler, `sounds/*.wav`; dışarıdan dosya yok):
  tıklama (her düğme), onay ve hata (inşa, araştırma, barış sonucu), emir (yürüyüş), muharebe
  başlangıcı, bölge ele geçirme, savaş ilanı, üretim bitti, zafer, kaybetme; ayrıca **barış**
  (oyuncunun barışı), **deniz muharebesi**, **isyan** (oyuncunun bölgesinde), **görev
  tamamlandı**, **başarım** ve **teslim** (oyuncunun savaştığı ülke teslim olunca). Yalnızca
  oyuncuyu ilgilendiren olaylarda çalar (`SesYoneticisi`); aynı ses 0,25 sn'de (en yüksek hızda
  1,2 sn'de) bir kereden sık çalmaz, aynı anda en çok 4 ses çalar.
- **Müzik** (`tools/muzik_uret.py` sentezler, `music/*.wav`; dışarıdan dosya yok, özgün):
  üç döngülü parça: **menü** (sakin), **barış** (ağır, umutlu), **savaş** (gergin, alçak davul
  vuruşlu). Her biri yaklaşık 1 dakika, başı ve sonu kesintisiz birleşir. `MuzikYoneticisi`
  ana menüde menü parçasını, oyunda oyuncu savaştaysa savaş, değilse barış parçasını çalar;
  parça değişince 2 saniyede yumuşak geçiş olur. Ayarlar'da **"Müzik: Açık / Kapalı"**; müzik
  düzeyi ses düzeyinin `MUZIK_ORANI` (0,5) katıdır, "Sessiz" müziği de keser.

## 10d-1. 3B birlik modelleri (deneme)

Harita 2B kalır; yakınlaşınca (`ModelKatmani.GORUNME_YAKINLIGI`) tümen kartlarının üstünde, filo
kartlarının altında ve hava görevi olan bölgelerin üstünde küçük 3B modeller belirir. Yalnızca
sunumdur, simülasyonu etkilemez; bilgi yine kartlardadır.

- **Modeller:** asker grubu, tank, top, savaş gemisi, uçak, başkent, fabrika, liman ve kale (1-3). Önce
  Gemini'ye dört yönden çizdirilmiş referans resimleri (`docs/gorsel/modeller/`) hazırlanmış, modeller bunlara
  bakılarak Blender'da kurulmuştur (`tools/modeller/`). Oyun `assets/models/*.res` ağlarını kullanır; her model tek
  yüzeydir (1.300-5.000 üçgen). Köşe rengine ortam gölgesi işlenmiştir; ülke renginde boyanan yüzeyi rengin
  dördüncü bileşeni söyler (`model.gdshader`), kontur yumuşak normal boyunca şişirilir (`model_kontur.gdshader`).
  Malzemeyi ve yerdeki gölgeyi `gorsel/model_atolyesi.gd` ekler.
- **Modeli değiştirmek:** `tools/modeller/birimler.py` ya da `binalar.py` düzenlenir; `pip install bpy`, sonra
  `python birimler.py <klasör> zirhli` ve `Godot --headless --path . --script res://tools/modeller/agi_kaydet.gd -- <klasör>`.
- **Çizim** (`gorsel/model_katmani.gd`): saydam bir SubViewport'taki tek ortografik kamera; her
  model türü tek bir MultiMesh'tir. Ekranda model yokken hiç çizilmez, hareket yokken yalnızca
  bir şey değişince çizilir.
- Bölgede her tür için bir model; yürüyen birlik ve filo gittiği yöne bakar, asker yürürken
  sallanır. Muharebede iki tarafın en kalabalık türleri karşı karşıya durup ateş eder. Uçak
  görev bölgesinin üstünde daire çizer. Savaş sisine uyar.
- **"Tümen kur" paneli:** seçeneklerin simgesi, aynı modellerin oyuncunun renginde durağan
  resmidir (`gorsel/model_resmi.gd`; bir kez çizilir). 3B modeller kapalıyken de görünür.
- **Şehir binaları:** aynı yakınlıkta bölge adının altında yan yana durur: başkentte hükûmet
  binası, fabrikası olan bölgede fabrika, limanı olan bölgede liman vinci, tahkim edilmiş bölgede
  seviyesi kadar kuleli (1-3) kale. Duvarlar taş, çatı ve bayraklar bölge sahibinin rengindedir.
  Fabrika ve kale, 2B işaretleri gibi savaş sisine uyar ve binalar görünürken o 2B işaretlerin
  yerini alır. Sayısal bilgi bölge panelindedir.
- **Özgün birim ve binalar** (8p): her ülkenin kendi modeli vardır (177 birim, 177 bina). Modeller
  data/national.json'daki tariften kurulur (`gorsel/ozgun_birim_modeli.gd`: gövde kalıbı, başlık, silah,
  ek, eşya, renkler; `gorsel/ozgun_*_modelleri.gd`: binaların kalıpları). Renkler köşelere yazılır, model
  tek yüzeydir (`gorsel/model_tezgahi.gd`). Birimler altın kenarlı, ülke renginde yuvarlak kaidede,
  binalar altın kenarlı dört köşe kaidede durur; bina 2. ve 3. seviyede kaidesinin köşesine altın sancak
  alır. Bölgede özgün tümen varsa modeli hep görünür (muharebede ve yürürken de). Model ilk görünmesinde
  kurulur (`gorsel/ozgun_modeller.gd` saklar); kare takılmasın diye karede en çok `KURMA_SURESI_US`
  kadar kurulur, o ana dek birim türünün sıradan modeliyle durur.
- Ayarlar → **"3B modeller: Açık / Kapalı"** (haritadakiler). "Animasyonlar: Azaltılmış" modelleri durdurur.

## 10e. Android

- Dışa aktarma ön ayarı `export_presets.cfg` → "Android": hiçbir izin yok (internet de),
  yatay ekran (`display/window/handheld/orientation` = sensör yatay), tam ekran (immersive),
  yalnızca arm64-v8a. Paket adı geçici: `com.ornek.yerkure`. Hedef Android sürümü Godot 4.7.2'nin
  varsayılanıdır (API 36; Google Play yeni uygulamalardan bunu ister). Derlemeler `builds/` altına
  çıkar ve depoya girmez.
- **Uygulama simgesi** (`icons/`, `tools/simge_uret.py`): oyunun harita renkleriyle yerküre ve altın
  halka; klasik, uyarlanabilir ve tek renkli (Android 13+ temalı simgeler) biçimleriyle.
- **Geri tuşu** (`application/config/quit_on_go_back=false`): önce açık onay penceresini ya
  da paneli (tür seçimi, ortadaki panel, sonuç) kapatır, sonra bölge seçimini kaldırır;
  bunlar yoksa "Ana menüye dönülsün mü? Oyun kaydedilecek." diye sorar (onaylanınca kaydedip
  ana menüye döner). Ana menüde bir önceki sayfaya döner; ilk ekrandaysa uygulamadan çıkar.
- Uygulama arka plana geçince zaman durur ve oyun kaydedilir. Zaman durmuşken düşük işlemci
  kipi açılır (ekran yalnızca bir şey değişince çizilir); zaman akarken ekran kapanmaz.
- Arayüz güvenli alanın (çentik, yuvarlak köşe) içinde kalır (bkz. 4. Kamera ve dokunma).
- Kurulum ve telefona yükleme: `ANDROID_KURULUM.md`.

## 10e-1. Oyun içi rehber

`arayuz/rehber.gd` (adımların akışı) ve `arayuz/rehber_karti.gd` (kart); adımlar
data/tutorial.json'da (başlık, metin, simge, bitiren olay).

- Oyuncu ülkesini seçince ekranın üstünde, ortada küçük bir kart çıkar: simge, başlık, iki üç
  satır açıklama, "Adım 2/9", "Rehberi kapat" ve "Anladım". Kart orta panellerin (bütçe, ticaret,
  diplomasi…) altında kalır; panel kapanınca yine görünür.
- Her adım ya "Anladım"la ya da anlattığı iş yapılınca (olay) biter: oyunu başlatmak, bütçeyi
  açmak, bir şey inşa etmek, tümen yürütmek, diplomasi panelini açmak, Ticaret panelini açmak,
  harita modunu değiştirmek.
- "Rehberi kapat" bir daha göstermez. İlerleme ve kapalılık ayar dosyasında (Ayarlar) saklanır: rehber bir
  kez bitince ya da atlanınca bir daha çıkmaz; kayıttan devam edilince kaldığı adımdan sürer.
  Ayarlar → Oyun → "Rehber" onu baştan açar.
- Simülasyona dokunmaz; yalnızca arayüz olaylarını dinler.
- **İlk 10 dakika:** rehber önce oyunun özünü öğretir: zamanı başlat → tümen kur → tümen yürüt →
  **ilk hedef** → bütçe, diplomasi, ticaret, harita modları. "İlk hedef" adımında haritada önerilen
  bir bölge iki saniyede bir halkayla parlar ve kamera bir kez oraya gider. Önerilen bölge
  (`HedefOnerisi`, simülasyonda, salt okur): kara komşusu olan, savaş ilan edilebilen (ya da zaten
  savaşta olunan) ülkeler içinde ordusu müttefikleriyle birlikte en zayıf olanın, oyuncuya kara
  komşusu bölgelerinden içinde en az asker olanı (başkent olmayan önce). Adım, oyuncu herhangi bir
  bölge alınca biter; ekranda "İLK ZAFER" şeridi çıkar. Önerilecek bölge yoksa adım atlanır.
  Oyuncuya ilk 90 gün yapay zekâ savaş açmaz (`oyuncuya_dokunulmazlik_gun`), böylece ilk saldırı
  oyuncudan gelir.

## 10e-2. Mağaza ve satın alımlar

Oyun ücretsizdir; satın alımlar tek seferlik ve kalıcıdır. **Satılmayanlar:** hazine, asker,
hızlandırma gibi oyun gücü; şans kutusu; temel özellikler ve erişilebilirlik seçenekleri.

- **Ürünler** data/store.json'da: ad, açıklama, simge, `grup` (mağaza sekmesi) ve `acar` (açtığı
  içerik id'leri). Bir ürünün `acar` listesinde geçen içerik, onu açan ürünlerden en az biri alınana
  kadar kilitlidir; hiçbir üründe geçmeyen herkese açıktır. Üç kademe vardır:
  - **Yerküre Premium** (`tam_surum`): her şey, artı yalnızca Premium'da olan **Altın muhafız** ordu
    görünümü ve **Obsidyen** harita teması. Çıkacak senaryo ve mücadele paketleri de dahildir.
  - **Koleksiyonlar:** **Oynanış** (`oynanis_koleksiyonu`: bütün senaryolar, mücadeleler, seferler, özel
    kurallar, serbest mod) ve **Görünüm** (`gorunum_koleksiyonu`: kamuflajlar, temalar, ses paketleri,
    Bayrak atölyesi). Yeni bir paket, sekmesinin koleksiyonuna ve Premium'a da eklenir (sınanır).
  - **Oynanış paketleri:** `senaryo_paketi_1` (Büyük kriz, Silahlanma yarışı, Ateş çemberi, İttifaklar
    dünyası), `senaryo_paketi_2`, `senaryo_paketi_3` (5a), `mucadele_paketi_1`, `_2`, `_3` (5c),
    `kita_seferleri`, `kita_seferleri_2` (5e), `ozel_kurallar` (5d), `serbest_mod` (5f).
  - **Görünüm paketleri:** `ordu_gorunumleri` (10e-4), `tema_paketi` (Eski kâğıt, Gece),
    `gorunum_paketi`, `gorunum_paketi_2` (10e-3), `bayrak_atolyesi` (5f).
  - **Geliştiriciye destek** (`destek`): kilit açmaz; ana menüde teşekkür yazısı gösterir.
- Paketin bir kısmı zaten alınmışsa kartında kaçının oyuncuda olduğu yazar; hepsi açıksa satılmaz.
- `sim/magaza.gd` (Magaza): ürünler, sahiplik ve kilit sorusu (`acik_mi`). Sahiplik oyun
  kaydından ayrı dosyadadır; kayıt silinse de kalır.
- **Ödeme** `sim/odeme.gd` (Odeme) arkasındadır; arayüz yalnızca bunu bilir. Fiyatı ödeme
  sağlayıcısı verir, oyuna fiyat yazılmaz.
  - `DenemeOdeme`: yalnızca hata ayıklama derlemesinde; para çekmeden hemen onaylar, ekranda
    "Deneme modu" yazar. Sahipliği ayrı dosyadadır (`user://deneme_satin_alimlar.json`), yayın
    sürümü bu dosyayı hiç okumaz.
  - `GooglePlayOdeme`: yayın sürümünde, `addons/GodotGooglePlayBilling` eklentisiyle (Play Billing 8.3).
    Fiyatlar Google Play'den gelir. Ödenen ürün hemen verilir ve **onaylanır** (onaylanmayan alımı Google
    üç gün sonra iade eder). Bekleyen ödemede ürün verilmez; tamamlanınca kendiliğinden açılır. Sahiplik
    açılışta, mağaza açılınca ve oyun ön plana dönünce Google Play'e eşitlenir: yeni telefonda geri
    gelir, iade edilen ürün düşer. İnternet yokken cihazdaki son bilinen sahiplik geçerlidir.
  - Eklenti yoksa mağaza "şu an kullanılamıyor" der ve hiçbir şey satmaz.
- **Mağaza sayfası** (ana menüde sağ altta "Mağaza"): üç sekme. **Öne çıkan**: Premium vitrini (altın
  modeller, içindekiler, ekrandaki tek ana düğme), iki koleksiyon ve destek. **Oynanış** ve **Görünüm**:
  iki sütunda paketler; görünüm paketlerinde renk ve kamuflaj örnekleri. Kilitli bir içerikten gelen
  oyuncu ilgili sekmede başlar. Başlıkta "Satın alımları geri yükle". Premium sahibinin ana menüsünde
  oyunun adının altında "Premium" yazar.
- Yeni oyun sayfasında kilitli bir seçenek seçilince "Kilitli: … ile açılır." yazar ve
  "Başla" yerine "Mağazada gör" çıkar; mağaza kapanınca yeni oyun sayfasına dönülür.
  Başlamış bir oyun, senaryosu kilitli olsa da sürdürülebilir.
- **Harita temaları** data/map_themes.json'da: 9 ülke rengi, deniz renkleri, kâğıt dokusunun
  gücü. Ayarlar → Görüntü'de bütün temalar renk örnekleriyle durur; kilitliye dokunmak mağazayı açar.
  Ücretsiz: Standart ve
  **Kolay ayırt edilen** (renkleri ayırt etmekte zorlananlar için).

## 10e-3. Görünüm paketi

Premium P7. Oyunun gücünü değiştirmez; yalnızca görünüm ve ses.

- **İki harita teması** (data/map_themes.json): **Buzul** (soğuk, açık pastel ülkeler; buz mavisi
  deniz) ve **Çöl** (kum, kil ve toprak tonları; koyu turkuaz deniz). Mağaza kartında renk örnekleri.
- **Ses paketi** (data/sound_packs.json): bir ses paketi, müzik ve efekt dosyalarının klasörüdür.
  **Standart** (music/, sounds/) ücretsizdir. **Seyir** (music/seyir/, sounds/seyir/): üç yeni müzik
  parçası (`tools/muzik_uret.py` farklı akorlar, tempo ve telli çalgıya benzer ezgiyle sentezler) ve
  daha yumuşak, tok efektler (`tools/ses_uret.py` standart efektleri pesleştirip yumuşatır ve hafif
  yankı ekler). Paket Ayarlar → Ses'te seçilir; çalan müzik hemen yeni paketten sürer. Kilitli
  pakete dokunmak mağazayı açar (`acar.ses`).
- Ürün `gorunum_paketi` (`acar.tema: [buzul, col]`, `acar.ses: [seyir]`); Premium da açar.
- **Görünüm paketi 2** (Premium P12; `gorunum_paketi_2`, `acar.tema: [gun_batimi, orman]`,
  `acar.ses: [bozkir]`; Premium da açar):
  - **Gün batımı** teması: sıcak mercan, kehribar, erik ve gül tonları; koyu mor deniz.
  - **Orman** teması: yosun, çam, toprak ve yaban mersini tonları; koyu yeşil-mavi deniz.
  - **Bozkır** ses paketi (music/bozkir/, sounds/bozkir/): üç yeni parça; ezgi flüte benzer (yumuşak
    giriş, hafif titreşim ve nefes sesi), pad yerine uzun tutulan beşli (dem). Efektler standart
    efektlerden biraz pesleştirilip kısa, ahşap oda yansımalarıyla üretilir (Seyir'den daha kuru).

## 10e-4. Ordu görünümleri

Premium P13. Yalnızca görünüştür. Oyuncunun kendi piyade, zırhlı, topçu, filo ve uçak modelleri seçilen
boyayla çizilir; başka ülkelerin modelleri, özgün tümenler ve binalar değişmez.

- Tanımlar data/army_skins.json'da: `desen` (yok, kamuflaj, kare, metal), üç renk ve lekenin sıklığı.
  Boyamayı `model.gdshader` yapar; modellerin yalnızca ülke renginde boyanan yerleri değişir. Oyuncunun
  örnekleri, örnek renginin saydamlık değerinden tanınır (`OrduGorunumleri.oyuncu_rengi`).
- **Ücretsiz:** Ülke rengi, Orman. **Ordu görünümleri** paketi (`ordu_gorunumleri`, `acar.ordu`): Kış, Çöl,
  Gece. **Yalnızca Premium:** Altın muhafız.
- Ayarlar → Görüntü → "Ordu görünümü"nde boyanmış tank resimleriyle seçilir; kilitliye dokunmak mağazayı açar.

## 10f. Ülke bonusları

Her ülkenin tek, küçük bir bonusu vardır; hiçbiri %15'i geçmez. Hepsi `data/bonuses.json`'da
durur (`tools/bonus_uret.py` üretir) ve yalnızca coğrafyaya, nüfusa ve ekonomiye dayanır.
Bonusu yapay zekâ ülkeleri de kullanır (aynı hesaplar herkese uygulanır).

| Tür | Etki |
|---|---|
| gelir | günlük gelir × (1 + değer) |
| fabrika_indirimi | fabrika maliyeti × (1 − değer) |
| piyade_indirimi | piyade maliyeti × (1 − değer) |
| deniz_saldirisi | denizden saldırı cezası çarpanına + değer (en çok 1) |
| kendi_toprak_savunmasi | ev sahibi olduğu bölgeyi savunurken verilen hasar × (1 + değer) |
| arastirma_hizi | araştırma süresi × (1 − değer) |
| hareket_hizi | yürüyüş süresi ÷ (1 + değer) |
| bakim_indirimi | tümen bakımı × (1 − değer) |

- **En büyük 20 ülke** (GSYH'ye göre) özel bonus alır: ABD "Büyük iç pazar" (gelir +%10),
  Çin "Geniş sanayi tabanı" (fabrika %15 ucuz), Japonya ve Birleşik Krallık "Ada ülkesi"
  (deniz cezası %15 az), Almanya "Güçlü mühendislik sanayisi" (araştırma %15 kısa), Hindistan
  "Çok büyük nüfus" (piyade %15 ucuz), Fransa "Verimli tarım toprakları" (bakım %15 ucuz),
  İtalya "Uzun kıyı şeridi" (deniz %10), Brezilya "Geniş orman ve ovalar" (kendi toprağında
  savunma +%10), Kanada "Geniş kuzey toprakları" ve Rusya "En geniş topraklar" (savunma +%15),
  Güney Kore "Yüksek teknoloji sanayisi" (araştırma %10), Avustralya "Ada kıta" (deniz %15),
  İspanya "Hizmet ekonomisi" (gelir +%5), Meksika "Genç ve kalabalık nüfus" (piyade %10),
  Tayvan "Yarı iletken sanayisi" (araştırma %15), Endonezya "Takımadalar" (deniz %15),
  Hollanda "Ticaret limanları" (gelir +%10), Suudi Arabistan "Petrol gelirleri" (gelir +%10),
  Türkiye "İki kıta arasında kara köprüsü" (tümenler %10 hızlı).
- **Diğer ülkeler** verilerine göre dört genel bonustan ilk tutanı alır: kara komşusu yoksa ya
  da bölgelerinin en az yarısı kıyıdaysa "Kıyı ülkesi" (deniz %10); kişi başı GSYH 20 000 $'ı
  geçiyorsa "Güçlü ekonomi" (gelir +%5); km² başına 30 kişiden azsa "Geniş topraklar" (savunma
  +%10); yoksa "Kalabalık nüfus" (piyade %10). Şu an: 78 kıyı ülkesi, 51 kalabalık nüfus,
  22 geniş topraklar, 5 güçlü ekonomi.
- Bonus, bölge panelinde (ülke seçim ekranı da budur) ülke satırının altında tek satırla yazar:
  "Bonus · Geniş topraklar: kendi toprağında savunma +%10". Oyuncunun fabrika/piyade fiyatları
  ve araştırma süreleri panellerde bonuslu yazılır.

## 10g. Dil (Türkçe / English)

- Oyun iki dilde oynanır: **Türkçe** (kaynak dil) ve **English**. Ayarlar → "Dil: Türkçe / English".
  İlk açılışta telefonun dili Türkçe ise Türkçe, değilse English seçilir; seçim ayar dosyasında saklanır.
- Kaynak metinler kodda ve `data/` dosyalarında Türkçe kalır. İngilizce karşılıklar
  `data/translation_en.json`'da "Türkçe metin" → "English text" eşlemesi olarak durur. `Dil`
  (sim, statik) açılışta bu dosyadan bir Godot `Translation` kurar.
- Arayüzde düz metinler (düğme, başlık) Godot'nun kendiliğinden çevirisiyle değişir; biçimli metinler
  (`"%d bölge" % n`) ve birleştirilen metinler kodda `Dil.m("…")` ile çevrilip sonra doldurulur.
- Ülke ve şehir adları Natural Earth'teki İngilizce adlardan (`NAME_EN`) gelir: dönüştürücü
  `world.json` ve `regions.json`'a `ad_en` yazar; `Ulke`/`Bolge` yüklenirken İngilizce seçiliyse
  `ad_en` okunur (`Dil.veri_adi`). Diğer veri dosyalarındaki `ad`, `aciklama`, `baslik`, `metin`
  alanları okunurken (`VeriOkuyucu`) çevrilir; bellekte tutulan tanımlar dil değişince yeniden okunur.
- Sayılarda ondalık ayırıcı Türkçede virgül, İngilizcede noktadır; büyük harf Türkçede "i → İ" kuralıyla
  yapılır. Dar düğmelerde İngilizce kısa karşılık kullanılır ("Recruit", "Fort", "Jan"). Sayılı
  metinler `Dil.adet("%d tümen", n)` ile yazılır: İngilizcede 1 tekildir ("1 division").
- `python tools/metinleri_topla.py` kod ve veri metinlerini tarar, çeviri dosyasına eksikleri ekler ve
  karşılığı boş kalan metinleri sayar. Sınama: çeviri dosyasındaki her biçimli metnin İngilizcesi
  aynı `%` yer tutucularını aynı sırada taşır.
- Dil değişince sahne yeniden kurulur (ana menüde değiştirilir; oyun sırasında ayarlar menüden açılır).
- Simülasyon dili bilmez; yalnızca kullanıcıya giden metinleri (bildirim, haber) `Dil.m` ile kurar.
  Kayıtta saklanan eski haberler yazıldıkları dilde kalır.

## 10h. Yazı boyutu

- Ayarlar → "Yazı boyutu: Normal / Büyük" (`Ayarlar.yazi_buyuk`, ayar dosyasında saklanır).
- "Büyük"te arayüzdeki okunan yazılar (Label: başlıklar, açıklamalar, istatistikler, bildirimler)
  `ArayuzTemasi.YAZI_BUYUK_OLCEGI` (×1,12) kadar büyür. Düğme yazıları değişmez: düğme boyutları
  16:9 ekrana sığacak biçimde sabittir. Arayüz kodu yazı boyutunu `ArayuzTemasi.yazi_ayarla(düğüm, YAZI_…)`
  ile verir (Label ise ölçekler); tema da aynı ölçekle kurulur.
- Değişince sahne yeniden kurulur (dil değişimi gibi, bkz. 10g). Haritadaki yazılar (ülke adları,
  tümen sayıları) değişmez; onları yakınlaştırma büyütür.

## 11. Kayıt

**Güvenli yazma** (`GuvenliDosya`): `user://` dosyaları önce `.yeni` uzantılı geçici dosyaya yazılır, bitince asıl
dosyanın yerine geçer; oyun yazarken kapanırsa eski kayıt sağlam kalır.

**Üç kayıt yuvası** (14b D4): 1. yuva `user://kayit.json` (eski tek kayıt olduğu gibi 1. yuvada
açılır), 2. ve 3. yuva `user://kayit_2.json`, `user://kayit_3.json`. Seçili yuva ayarlarda
(`Ayarlar.kayit_yuvasi`) durur; "Devam et", otomatik kayıt, "Yeni oyun" ve "Kaydı sil" yalnızca seçili
yuvaya dokunur.

- **Ana menü:** kayıt kartında üç sekme ("Kayıt 1", "Kayıt 2", "Kayıt 3"); altında seçili kaydın
  bayrağı, ülkesi ve tarihi (kendi ülkense onun bayrağı ve adı), "Boş kayıt" ya da "Eski sürüm; bu
  kayıt açılamaz." Sekme değişince kayıt yeniden okunur, "Devam et" ona göre açılır ya da kapanır.
  Hiç kayıt yoksa kart görünmez.
  Oyun içinde yuva değiştirilemez (ana menüye dönünce değiştirilir).
- **Özet** (`KayitYoneticisi.yuva_ozeti`): kayıttaki oyuncu ülkesi, zaman ve varsa kendi ülkenin
  tanımı; dosya yoksa boş.

Oyun verisi `data/` altındaki dosyalardan ayrıdır ve
yalnızca buraya yazılır (bkz. 2. Harita verisi'ndeki "Oyun yalnızca data/ altındaki dosyaları
okur" kuralı); kayıt, oyunun DURUMUNU tutar, coğrafyayı değil.

- **Ne kaydedilir** (`Oyun.kaydet_icin_veri()`): oyuncunun ülkesi; değişmiş bölgeler
  (sahip, işgal saati, fabrika sanayisi — hiç değişmemiş bölgeler yer kaplamasın diye
  atlanır; tahkimat ve özgün binanın seviyesi de burada); bütün tümenler (türleriyle, özgün
  olanlar işaretli); savaşlar (ilan saatleriyle);
  hazineler; inşa kuyrukları; teknoloji seviyeleri ve süren araştırmalar.
  Zaman durumu (`Zaman.durumu_al()`) ayrıca eklenir; `KayitYoneticisi` Zaman autoload'ına
  bağlı olmasın diye bu, çağıran taraftan (main.gd) parametre olarak verilir.
- **Sürüm:** dosyada bir `surum` sayısı durur (`KayitYoneticisi.SURUM`, şu an 6). 6. sürümde
  şehir sayısı artırıldı ve bölge kimlikleri değişti; bu yüzden daha eski sürümler açılmaz.
  Eski bir kayıt bulunursa kayıt kartında "Eski sürüm; bu kayıt açılamaz." yazar, "Devam et"
  kapalı kalır, "Yeni oyun" onay sormadan eski kaydı silip başlar. Oyun
  çökmez; eski bir kayıt sessizce bozuk davranışa yol açmaz.
- **Otomatik kayıt:** her oyun günü başında (`Zaman.gun_basladi`) ve uygulama arka plana
  geçince ya da kapatılmak istenince (`NOTIFICATION_APPLICATION_PAUSED`,
  `NOTIFICATION_WM_CLOSE_REQUEST`). Oyuncu henüz ülkesini seçmediyse kaydedilmez (henüz
  korunacak bir ilerleme yok).
- **Yükleme:** oyun açılışta kaydı okur ama hemen uygulamaz; ana menüde oyuncu "Devam et"e
  basınca `Oyun.kayittan_yukle()` (OrduKurucu'nun ürettiği taze orduyu ve dünyanın başlangıç
  sahipliklerini tamamen değiştirir) ve `Zaman.durumu_uygula()` çağrılır (bkz. 5. Ana menü
  ve ülke seçimi). "Yeni oyun" seçilirse hiç uygulanmaz; `Oyun`/`Dunya` zaten taze kurulmuştur.

## 12. Oyun sonu

- **Kaybetme:** oyuncunun ülkesi teslim olunca (bkz. 8. Savaş'taki teslim kuralı)
  `Oyun.oyun_kaybedildi` bir kez yayılır.
- **Zafer:** oyuncunun kıtasındaki bölgelerin (bir bölgenin kıtası, "ev sahibi" ülkesinin
  kıtasıdır, kimin elinde olduğundan bağımsız) `ZAFER_ORANI`'ı (×0,6) kadarı kendisinin
  olunca `Oyun.oyun_kazanildi` bir kez yayılır (`_zafer_kazanildi` bayrağıyla, kayıtta da
  saklanır). Oyun kilitlenmez; "sonrasında oynamaya devam edilebilir".
- Her ikisinde de ekranın ortasında kapatılabilir bir bildirim gösterilir
  (`Arayuz.zaferi_goster()`/`kaybi_goster()`, `SonucPaneli`) ve zaman durur (önemli bir
  olay olduğu için); oyuncu "Kapat"tan sonra "Devam"a basarak sürdürebilir.
- **Güç sıralaması:** sağ kenardaki "Sıralama" düğmesi, hâlâ var olan (en az bir bölgesi
  kalan) her ülkeyi toplam askeri güce göre büyükten küçüğe sıralayan paneli açar
  (`Oyun.guc_siralamasi()`, `SiralamaPaneli`). İlk 10 ülke ve altında, oyuncu ilk 10'da
  değilse ayraçla ayrılmış kendi sırası gösterilir; oyuncunun satırı vurgu rengiyle
  işaretlenir. Zamanı durdurmaz, bilgi amaçlıdır.
- **Bildirimler:** oyuncuyla ilgili önemli olaylarda (`Oyun.bildirim_gonder(metin, bolge_id)`)
  sağ üstte, üst çubuğun altında küçük kartlar birikir (`BildirimKutusu`, en yenisi en
  üstte, en fazla 4 — fazlası okunmadan atılır). Üç olay: sana savaş ilanı (düşmanın
  başkentine odaklar), bölge kaybı/kazancı, üretim bitti (tümen/fabrika). Karta dokunmak
  onu kapatır VE kamerayı `HaritaKamerasi.odaklan()` ile ilgili bölgeye götürür
  (`Bolge.sinir_kutusu()`). Zamanı durdurmaz, oyuncunun KENDİ ülkesini ilgilendirmeyen
  olaylar (ör. iki YZ ülkesi arasında savaş) bildirim üretmez; onlar haberlerdedir (bkz. 12a).
- **Oyun özeti** (`Tarihce`, `OzetGorunumu`): zafer ve kaybetme ekranında, ayrıca istenen her an
  Sıralama panelinin **"Ülkem"** sekmesinde. Başta → şimdi bölge sayısı, günlük gelir ve güç sırası;
  ele geçirilen ve kaybedilen bölgeler; girilen, kazanılan ve kaybedilen savaşlar; teslim alınan
  ülkeler; geçen süre ve zorluk. Altında bölge / gelir / güç arasında değişen bir çizgi grafik.
  - Grafik noktaları 15 günde bir alınır; 72 noktayı geçince her ikincisi silinip aralık iki katına
    çıkar. Kayda yazılır.
  - Kazanılan savaş: savaştığın ülke teslim oldu ya da barış yapılırken ondan, onun senden
    aldığından çok bölge almıştın. Tersi kaybedilen savaştır; eşitlik ikisine de yazılmaz.

## 12a. Dünya haberleri

`sim/haberler.gd` (Haberler, `oyun.haberler`). Dünyada olan bitenin günlüğü; oyunu etkilemez.

- Haber olan olaylar: savaş ilanı (ve ittifakla savaşa giren), barış, başkentin düşmesi, teslim,
  iflas, ittifak kurulması, isyanla ev sahibine dönen bölge, dünya ekonomisi olayları. Son 80 haber
  tutulur ve kaydedilir.
- Soldaki harita modu düğmelerinin altında **Haberler** düğmesi durur; üstündeki rozet okunmamış
  haber sayısıdır. Dokununca haber listesi açılır: tarih, simge ve metin; iki sekme: **Tümü** ve
  **Çevrem** (komşuların, müttefiklerin, savaştığın ülkeler, ticaret ortakların). Bir habere
  dokununca kamera olayın yerine gider.
- Çevrendeki haberler ve uzaktaki önemli olaylar (teslim, başkentin düşmesi, iflas) düğmenin
  yanında birkaç saniye tek satırlık bir şerit olarak da görünür. Kendi olayların zaten bildirim
  kartıdır, şeritte yinelenmez. Haberler zamanı durdurmaz.


## 12b. Oyun tekrarı

`sim/tekrar.gd` (Tekrar, `Oyun.tekrar`): oyuncu ülkesini seçtiği an sahibi ev sahibinden farklı olan
bölgeleri ve kayıt saatini, sonra her el değiştirmeyi (saat, bölge, yeni sahip; `Oyun.bolge_el_degistirdi`)
yazar. Kayıtta saklanır; tekrarı olmayan eski kayıtta "Tekrarı izle" görünmez.

- **Açılış:** oyun özetinde (sonuç ekranı ve Sıralama → Ülkem) **"Tekrarı izle"**. Oyun durur, arayüz
  ve haritanın tümen, filo, model, ticaret ve yazı katmanları gizlenir, dünya görünür.
- **Görünüm:** `gorsel/tekrar_katmani.gd` (TekrarKatmani) haritanın üstünde, aynı kabartma ve kâğıt
  dokusuyla kara dolgularını o anki sahipliğe göre boyar; ülke sınırları ve kıyılar ince çizgidir.
  Renkler tek satırlık bir paletten okunur; bir adımda yalnızca el değiştiren bölgenin rengi yazılır.
  Kaydırma ve yakınlaştırma çalışır, dokunmak bir şey seçmez.
- **Oynatma:** `gorsel/tekrar_oynatici.gd`. Bütün oyun 1× hızda yaklaşık 30 saniyede oynar (kısa
  oyunda saniyede en az 20 gün); hız 1× / 2× / 4×. Sonda durur; "Oynat" baştan başlatır.
- **Alt çubuk** (`arayuz/tekrar_cubugu.gd`, güvenli alanın içinde): "Türkiye · Tekrar" ve tarih,
  ilerleme çubuğu, baştan, oynat/duraklat, hız ("2×"), "Görüntüyü kaydet" ve kapat. Geri tuşu da
  kapatır; oyun durmuş kalır.
- **Görüntüyü kaydet:** düğmeler gizlenip (başlık, tarih ve çubuk kalır) ekran PNG olarak Resimler
  klasörüne, yazılamazsa oyunun klasörüne (`user://goruntuler`) kaydedilir; yolu çubukta yazar.
  Android'de doğrudan paylaşma, Google Play sürümüyle gelecek paylaşma eklentisini bekler.
- Tekrar ücretsizdir: paylaşılan görüntüler oyunu tanıtır.

## 13. Kod mimarisi

```
data/              Oyun verisi (JSON): world.json, regions.json, geometry.json, balance.json…
scenes/main.tscn   Yalnızca kök düğüm; ağaç script'ten kurulur
scripts/main.gd    Veriyi yükler, harita, kamera ve arayüzü kurup birbirine bağlar
scripts/sim/       Saf simülasyon (hiçbir şey çizmez, girdi okumaz)
scripts/gorsel/    Harita çizimi ve kamera
scripts/arayuz/    Ana menü, paneller, ortak bileşenler, tema
tools/             Dönüştürücü ve kaynak veri (oyunun parçası değildir)
```

| Dosya | Görevi |
|---|---|
| `sim/veri_okuyucu.gd` | JSON dosyası okur |
| `sim/ulke.gd` | Bir ülkenin verisi |
| `sim/bolge.gd` | Bir bölgenin verisi: ad, sahip, nüfus, komşular, çokgenler |
| `sim/cokgen.gd` | Bir toprak parçası: noktalar ve ait olduğu bölge |
| `sim/sinir.gd` | İki bölge (ya da bölge ile deniz) arasındaki sınır çizgisi |
| `sim/geometri.gd` | Haritanın ayrıntılı geometrisini (`data/geometry.json`) okur |
| `sim/dunya.gd` | Ülkeleri ve bölgeleri yükler, doğrular, sorguları yanıtlar |
| `sim/oyun.gd` | Oyunun durumu: dünya, oyuncunun ülkesi, tümenler, savaş, hazineler, yapay zekâ |
| `sim/birlik.gd` | Bir tümenin verisi: sahip, tür, bulunduğu bölge, güç |
| `sim/birlik_turleri.gd` | Tümen türlerinin sayıları ve üstünlük üçgeni |
| `sim/teknoloji.gd` | Teknoloji dalları, seviyelerin maliyeti, süresi ve etkisi |
| `sim/ordu_kurucu.gd` | Ülkelerin başlangıç ordusunu üretir |
| `sim/insa_isi.gd` | İnşa kuyruğundaki tek bir iş: tümen (türüyle), fabrika, tahkimat, yol, özgün bina… |
| `sim/ozgun.gd` | Özgün birimler ve binalar: veri, özellikler, sınır, bina katkıları |
| `sim/kayit_yoneticisi.gd` | Oyun durumunu user:// altına JSON olarak kaydeder/yükler |
| `sim/takvim.gd` | Saat sayısını tarihe çevirir |
| `sim/zaman.gd` | Zaman yöneticisi (autoload `Zaman`) |
| `gorsel/harita_zemini.gd` | Değişmeyen harita ağları ve bölge başına renk, sahip, sis, vurgu taşıyan durum dokusu |
| `gorsel/kara`, `sinir`, `cerceve`, `nehir.gdshader` | Dolgu; sabit kalınlıkta sınır, çerçeve ve nehir çizgileri |
| `gorsel/harita_gorunumu.gd` | Zemini yönetir; adları, tümen kartlarını ve işaretleri çizer |
| `gorsel/harita_kamerasi.gd` | Kaydırma, yakınlaştırma, dokunuşu ayırma, ülkeye odaklanma |
| `gorsel/model_katmani.gd`, `model_atolyesi.gd`, `model_resmi.gd` | Haritadaki 3B modeller, sıradan modellerin kuruluşu, arayüzdeki resimleri |
| `gorsel/model_tezgahi.gd`, `doga_modelleri.gd` | Renkli parçalardan tek yüzeyli model kurar; ağaç, dağ, hayvan gibi parçalar |
| `gorsel/ozgun_birim_modeli.gd`, `ozgun_bina_modeli.gd`, `ozgun_anit/yapi/tesis_modelleri.gd`, `ozgun_modeller.gd` | Özgün birim ve bina modelleri ve deposu |
| `arayuz/arayuz.gd` | Oyun içi arayüzün kökü: yerleşim, ortadaki paneller, iletiler |
| `arayuz/ust_cubuk.gd`, `arac_sutunu.gd` | Üst çubuk, sağ kenardaki düğmeler |
| `arayuz/alt_panel.gd` | Alt sayfanın temeli; `bolge_paneli`, `birlik_paneli`, `filo_paneli`, `gecit_paneli` |
| `arayuz/ana_menu.gd`, `menu_sayfasi.gd` | Ana menü ve tam ekran sayfaların temeli |
| `arayuz/yeni_oyun_paneli.gd`, `ayarlar_paneli.gd`, `el_kitabi_paneli.gd`… | Menü sayfaları |
| `arayuz/bilesenler.gd` ve ortak bileşen sınıfları | Düğme, kart, anahtar, sekme… (bkz. STIL.md) |
| `arayuz/arayuz_temasi.gd`, `gecis.gd`, `bicim.gd` | Ortak görünüm, geçiş animasyonları, sayı biçimleme |
| `arayuz/tumen_secim_paneli.gd` | "Tümen kur"un tür seçimi (3B model resimli seçenekler) |
| `arayuz/teknoloji_paneli.gd` | Teknoloji paneli (4 dal × 3 seviye, ilerleme çubuğu) |
| `tests/uzun_kosu.gd` | 5 yıllık tam YZ koşusu ve denge hedefleri raporu |

**Simülasyon sorguları** (`Dunya`):

| Sorgu | Yanıt |
|---|---|
| `bolgenin_sahibi(bolge_id)` | Bölgenin o anki sahibi olan ülke |
| `ulkenin_bolgeleri(ulke_id)` | Ülkenin o an elindeki bölgeler |
| `bolgenin_kara_komsulari(bolge_id)` | Ortak sınırı olan bölgeler |
| `bolgenin_deniz_gecisleri(bolge_id)` | Dar sudan geçilerek ulaşılan bölgeler |
| `bolgenin_komsulari(bolge_id)` | İkisinin birleşimi |
| `noktadaki_cokgen(nokta)`, `en_yakin_cokgen(nokta, uzaklik)` | Dokunulan toprak parçası |
| `ulkeler_komsu_mu(ulke_a, ulke_b)` | İki ülke kara/deniz yoluyla doğrudan komşu mu (savaş ilanı için) |

Görsel taraf oyun durumunu doğrudan değiştirmez; simülasyonun işlevlerini çağırır
(ör. `oyun.oyuncuyu_sec("TUR")`, `Zaman.hiz_sec(2)`) ve sinyallerini dinler. Bir bölgenin
sahibi değiştiğinde harita `HaritaGorunumu.yenile()` ile güncellenir.

## 14. Yol haritası

Her aşama tek başına çalışıp sınanabilir bir oyun bırakır. Bir seferde yalnızca
istenen aşama yapılır.

| # | Durum | Aşama | İçerik |
|---|---|---|---|
| 1 | ✅ | **Dünya haritası temeli** | Harita verisi ve dönüştürücü, harita görünümü, kamera, ülke seçimi, zaman |
| 2 | ✅ | **Ülkeleri bölgelere ayırma** | Şehir verisi, Voronoi bölme, bölge komşulukları ve deniz geçişleri, bölge seçimi ve paneli |
| 3 | ✅ | **Birlikler ve hareket** | Birlik verisi, haritada gösterim, seçme, bölgeden bölgeye yürütme |
| 4 | ✅ | **Savaş** | Savaş ilanı, çarpışma, bölge ele geçirme |
| 5 | ✅ | **Ekonomi ve üretim** | Kaynaklar, gelir, birlik üretimi |
| 6 | ✅ | **Yapay zekâ** | Diğer ülkelerin savunması, saldırısı ve üretimi |
| 7 | ✅ | **Kayıt** | Oyunu kaydetme ve yükleme |
| 7a | ✅ | **Birlik türleri, teknoloji, tahkimat** | Piyade/zırhlı/topçu ve üstünlük üçgeni, 4 dal × 3 seviye araştırma, 3 seviye tahkimat, YZ'nin üçünü de kullanması |
| 7b | ✅ | **Görsel yenileme** | Stil kılavuzu (STIL.md) ve ortak tema, kabartmalı harita, harita modları, bayraklı tümen kartları, yeni arayüz; kurallar değişmedi |
| 7e | ✅ | **Hız çalışması** | Birlik dizini, YZ ticaret araması ve günlük önbellekler; YZ yürüyüş hatası (bkz. DEVAM) |
| 7d | ✅ | **Diplomasi ve deniz kuvvetleri** | Saldırmazlık paktı, savunma ittifakı, yakınlık, diplomasi paneli; filolar, deniz muharebesi, abluka ve deniz hakimiyeti, YZ'nin ikisini de kullanması (bkz. 8a, 8b) |
| 7c | ✅ | **Ekonomi ve ticaret** | Bütçe, bakım, borç ve iflas; petrol/maden piyasası; limanlar, ticaret anlaşmaları, rotalar ve geçitler; Ticaret harita modu; ekonomik olaylar ve tazminat (bkz. 9-9e) |
| 7f | ✅ | **Arazi ve ikmal** | Dağ/çöl/düz bölgeler, nehirli sınırlar, dağda savunma ve yavaş yürüyüş, nehir cezası, ikmalsiz tümenin güç kaybı, haritada nehirler (bkz. 8c) |
| 7g | ✅ | **Barış şartları, istikrar ve isyan** | Savaş puanı, tazminat ve bölge isteyip verme, barış paneli ve kabul önizlemesi, YZ'nin barış istemesi; ülke istikrarı ve gelire etkisi, yabancı bölgelerde isyan ve bastırma (bkz. 8d, 8e) |
| 7h | ✅ | **İnsan gücü** | Nüfusa bağlı asker sınırı ve havuzu, tümen kurmanın asker istemesi, takviye, terhis (bkz. 8f) |
| 7i | ✅ | **Görevler ve başarımlar** | Ödüllü, kendini yenileyen 3 görev ve görev paneli; oyunlar arası kalıcı başarımlar ve ana menüde listesi (bkz. 8g, 8h) |
| 7j | ✅ | **Senaryolar, müzik ve sesler** | 5 kurala dayalı başlangıç senaryosu; sentezlenmiş menü/barış/savaş müziği ve yumuşak geçiş; 6 yeni ses efekti (bkz. 5a, 10d) |
| 7k | ✅ | **Hava kuvvetleri** | Hava kanatları, menzil, görev (destek, bombardıman), hava muharebesi ve üstünlük, YZ'nin kullanması (bkz. 8f-1) |
| 7l | ✅ | **Mağaza** | Ürünler, kilitler, mağaza ekranı ve Google Play ödemesi; gerçek satın alım Play Console dahili testinde denenmeli (bkz. 10e-2) |
| 7m | ✅ | **Zorluk seviyesi** | Kolay, Normal, Zor; yalnızca oyuncuyu etkileyen çarpanlar (bkz. 5b) |
| 7n | ✅ | **Dünya haberleri ve oyun özeti** | Haber günlüğü, okunmamış rozeti ve haber şeridi; zafer/kaybetme ekranında ve Sıralama panelinde grafikli oyun özeti (bkz. 12, 12a) |
| 7o | ✅ | **3B modeller ve şehir binaları** | Yakın görünümde birlik modelleri; başkent, fabrika, liman ve kale binaları (bkz. 10d-1) |
| 7t | ✅ | **Daha akıllı yapay zekâ** | Hedef sırası, birleşik saldırı, cepheye toplanma, kazananın barış istemesi (bkz. 10, 8d) |
| 7q | ✅ | **Ülke olayları ve kararlar** | İki seçenekli olaylar, koşullar, süreli etkiler, karar kartı (bkz. 8i) |
| 7p | ✅ | **His ve geri bildirim** | Yükselen yazılar, halka, kamera sarsıntısı, telefonda titreşim, sayarak değişen hazine (bkz. 10d) |
| 7r | ✅ | **İlk 10 dakika** | Rehberde ilk hedef önerisi, parlayan bölge, "İlk zafer" (bkz. 10e-1) |
| 7s | ✅ | **İngilizce** | Türkçe / English seçimi, çeviri dosyası, İngilizce ülke ve şehir adları (bkz. 10g) |
| 7u | ✅ | **Modernizasyon** | Ayrıntılı harita (1:50 milyon), göller; el değiştirmede yalnızca birkaç pikseli yazan çizim; yeni tasarım dili, menüler, el kitabı, onay pencereleri, uygulama simgesi, kare hızı ayarı; kurallar değişmedi (bkz. 2, 3, 5, STIL.md) |
| 7v | ✅ | **Özgün birimler ve binalar** | Her ülkenin kendine özgü seçkin tümeni ve şehrindeki yapısı: ad, 3B model, üstünlük, geliştirme, YZ'nin kullanması (bkz. 8p) |
| 8 | ◐ | **Android** | Dışa aktarma, gerçek telefonda dokunma ve güvenli alan denemesi, performans |

Kapsam dışı (istenmedikçe eklenmez): odak ağacı,
çok oyunculu oyun.

### 14a. Premium içerik yol haritası

Satılan her şey 10e-2'deki kurala uyar: oyun gücü, hızlandırma ve şans kutusu satılmaz; alımlar
tek seferlik ve kalıcıdır. Her aşama önce ücretsiz bir parçayla gelir ki oyuncu neyi aldığını
bilsin. **Premium**, çıkan ve çıkacak bütün senaryo ve mücadele paketlerini kapsar. Gerçek satış,
Google Play ödemesine (7l) bağlıdır; aşamalar ondan bağımsız yapılıp deneme ödemesiyle sınanır.

| # | Durum | Aşama | İçerik |
|---|---|---|---|
| P1 | ✅ | **Mücadeleler** | Hedefli, süreli, 1-3 yıldızlı bölümler; mücadele ekranı, oyun içi hedef göstergesi, sonuç ekranı, kalıcı en iyi yıldızlar; 2 ücretsiz bölüm (bkz. 5c) |
| P2 | ✅ | **İlk mücadele paketi** | 6 yeni bölüm ve gerektirdiği yeni hedef türleri; mağaza ürünü ve kilit; Premium'a dahil |
| P3 | ✅ | **Özel kurallar** | Yeni oyunda değiştirilebilen kurallar (ekonomi hızı, savaş sıklığı, eşit başlangıç, barışsız dünya…); bu oyunlarda başarım açılmaz |
| P4 | ✅ | **Oyun tekrarı** | Oyun sonunda sınırların yıl yıl değişimini hızlandırılmış izleme ve görüntüsünü paylaşma |
| P5 | ✅ | **Kıta seferleri** | Yalnızca bir kıtada geçen kısa oyunlar |
| P6 | ✅ | **Serbest mod ve kendi ülken** | Haritayı başlamadan düzenleme; bölgelerden ad, renk ve basit bayrakla kendi ülkeni kurma |
| P7 | ✅ | **Görünüm paketleri** | Yeni harita temaları, müzik ve ses paketi |

**İkinci dalga** (aynı kurallar; her aşama Premium'a da eklenir):

| # | Durum | Aşama | İçerik |
|---|---|---|---|
| P8 | ✅ | **Mücadele paketi 2** | 6 yeni bölüm: yeni ülkeler, senaryolu bölümler ve iki cepheli savunma |
| P9 | ✅ | **Bayrak atölyesi** | Kendi ülkene yeni bayrak desenleri (şeritler, haç, çapraz, yıldız) ve daha çok renk |
| P10 | ✅ | **Senaryo paketi 2** | 3 yeni başlangıç senaryosu |
| P11 | ✅ | **Kıta seferleri 2** | Birden çok kıtaya yayılan bölgesel seferler: Akdeniz, İpek Yolu, Güneydoğu Asya ve Okyanusya |
| P12 | ✅ | **Görünüm paketi 2** | İki yeni harita teması ve ikinci ses paketi |

**Üçüncü dalga:**

| # | Durum | Aşama | İçerik |
|---|---|---|---|
| P13 | ✅ | **Ordu görünümleri** | Oyuncunun modellerine kamuflaj; Premium'a özel altın görünüm (bkz. 10e-4) |
| P14 | ✅ | **Senaryo paketi 3 ve Mücadele paketi 3** | 3 başlangıç senaryosu, 6 mücadele; ilk dört senaryo da ayrı paket |
| P15 | ✅ | **Premium vitrini ve koleksiyonlar** | Sekmeli mağaza, iki koleksiyon, Premium'a özel içerik (bkz. 10e-2) |

**Denge hedefleri** (`tests/uzun_kosu.gd`, 5 yıllık tam YZ oyunu): 5-30 ülke teslim olur,
hiçbir ülke dünyadaki bölgelerin %40'ını geçmez, üç tümen türünün her biri üretimin en az
%15'i olur, koşu 120 saniyeden kısa sürer. Ekonomi: 0-10 ülke iflas eder, petrol ve maden
fiyatı taban fiyatın 0,5-3 katında kalır, ticaret ortalama bir ülkenin gelirinin %15-35'i olur,
ülke başına 2-5 anlaşma düşer.

### 14b. Derinlik yol haritası

Bu türdeki oyunlarda olup bizde olmayanlar; oyunun gücünü satmaz, herkese açıktır. Sırayla yapılır,
her aşama ayrı sınanır ve gönderilir.

| # | Durum | Aşama | İçerik |
|---|---|---|---|
| D1 | ✅ | **Birlik tecrübesi** | Savaşan tümen tecrübe kazanır (Acemi → Deneyimli → Usta → Seçkin) ve daha çok hasar verir; takviye tecrübeyi sulandırır (bkz. 8j) |
| D2 | ✅ | **Komutanlar** | Her ülkenin adlı komutanları; tümene atanır, yeteneği bölgedeki muharebeye etki eder, kazandıkça yükselir (bkz. 8k) |
| D3 | ✅ | **Kukla devlet** | Barışta bir ülkeyi yutmak yerine bağlı devlet yapmak: gelir payı, savaşlara katılım, bağımsızlık isteği (bkz. 8l) |
| D4 | ✅ | **Kayıt yuvaları** | Üç ayrı kayıt; ana menüde yuva seçimi (bkz. 11) |
| D5 | ✅ | **Ülke politikaları** | Askerlik ve ekonomi politikası seçimi; değiştirmenin bedeli (bkz. 8m) |
| D6 | ✅ | **Altyapı** | Bölgeye yol yapmak: daha hızlı yürüyüş, daha uzun ikmal (bkz. 8n) |
| D7 | ✅ | **İstihbarat** | Bir ülkeye casus ağı kurup savaş sisinin içini görmek (bkz. 8o) |
| D8 | ✅ | **Yazı boyutu** | Ayarlarda yazı boyutu (okunurluk; bkz. 10h) |
| D9 | ✅ | **Günlük mücadele** | Her gün herkese aynı, tarihten türeyen bir mücadele; sunucusuz (bkz. 5c-1) |

## 15. Geçmiş

2 Ekim 2026'ya kadar oyun, kurgusal Kalmera kıtasında geçen "Altı Sancak" olarak
tasarlanmıştı. O hâli git'te `kalmera-arsiv` etiketiyle durur. Kamera, dokunma, zaman
yöneticisi ve arayüz kodu oradan devralındı; harita üretici, bölge ve ülke verileri,
bloklar, zafer puanı ve 1931–1935 süre sınırı kaldırıldı.
