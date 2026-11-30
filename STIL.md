# STİL — Yerküre görsel kılavuzu

Her yeni ekran ve panel bu kılavuza ve ortak temaya (`scripts/arayuz/arayuz_temasi.gd`) uyar.
Renk, yazı boyutu, boşluk ya da köşe yarıçapı koda elle yazılmaz; buradaki sabitler kullanılır.
Hedef: koyu, sakin, modern bir strateji haritası. Başka oyunların görselleri, simgeleri, logoları
ya da ekran düzenleri kopyalanmaz.

## Renkler (`ArayuzTemasi`)

| Ad | Değer | Kullanım |
|---|---|---|
| `ZEMIN` | `#0E141D` | En arka zemin, ana menü karartması |
| `YUZEY` | `#151D2A` (%95 opak) | Panel ve kart zemini |
| `YUKSEK_YUZEY` | `#1E2838` | Kart içindeki kart, ikincil düğme |
| `BASILI_YUZEY` | `#28354A` | Basılı ikincil düğme, sekme seçili değilken |
| `KENAR` | `#2E3B52` | İnce kenarlık, ayraç |
| `YAZI` | `#ECEFF4` | Birincil yazı |
| `IKINCIL_YAZI` | `#A3ADBF` | Etiketler, açıklamalar |
| `SOLUK_YAZI` | `#677287` | Kapalı düğme, ipucu |
| `VURGU` | `#E6AE48` (altın-kehribar) | Tek sıcak vurgu: birincil düğme, seçim, oyuncunun ülkesi |
| `BASILI_VURGU` | `#C8902F` | Basılı birincil düğme |
| `VURGU_USTU` | `#1B1406` | Vurgu zemin üstündeki yazı |
| `BASARI` | `#4FB985` | Olumlu durum: kazanç, tamamlandı, barış |
| `TEHLIKE` | `#E25B5B` | Olumsuz durum: savaş, kayıp, hata |

Vurgu rengi ekranda azdır: bir panelde en çok bir birincil düğme. Başarı ve tehlike yalnızca
durum bildirir, süs için kullanılmaz.

## Yazı

İki yazı tipi (SIL OFL 1.1, `assets/fonts/`, Türkçe harfler doğrulandı):

- **Cinzel** (başlık): oyun adı, panel başlıkları, harita üstündeki ülke adları. Kalın (700).
- **Inter** (arayüz): her şeyin geri kalanı. Normal (400), vurgu için yarı kalın (600).

Ölçek (1920 × 1080 temel çözünürlükte, piksel):

| Ad | Boyut | Kullanım |
|---|---|---|
| `YAZI_DEV` | 72 | Oyun adı |
| `YAZI_BASLIK` | 44 | Panel başlığı |
| `YAZI_ALT_BASLIK` | 34 | Kart başlığı, bölge adı |
| `YAZI_GOVDE` | 30 | Varsayılan |
| `YAZI_KUCUK` | 25 | İkincil bilgi, istatistik etiketi |
| `YAZI_MINIK` | 21 | Rozet, harita üstü küçük yazılar |

Sayılar kısaltılır (`Bicim`): 1 250 → "1,2 B", 3 400 000 → "3,4 Mn", 2,7 milyar → "2,7 Mr".

## Boşluk, köşe, gölge

- **8 piksellik ızgara:** bütün boşluklar 8'in katıdır: `BOSLUK_1` 8, `BOSLUK_2` 16,
  `BOSLUK_3` 24, `BOSLUK_4` 32, `BOSLUK_6` 48.
- **Köşe yarıçapı:** düğme ve küçük kart 12 (`KOSE`), panel 16 (`KOSE_BUYUK`), hap ve rozet
  tam yuvarlak (`KOSE_HAP`).
- **Gölge:** paneller ve harita rozetleri altta hafif, keskin olmayan bir gölge taşır
  (`GOLGE_RENGI` siyah %40, boyut 10, aşağı 4). Bulanıklaştırma (blur) gölgelendiricisi
  kullanılmaz.
- **Dokunma:** her dokunulabilir öğe en az 96 × 96 (CLAUDE.md).

## Ortak bileşenler (`scripts/arayuz/bilesenler.gd`)

| Bileşen | İşlev | Görünüm |
|---|---|---|
| Birincil düğme | `Bilesenler.birincil_dugme(metin, simge)` | Vurgu zeminli, koyu yazı; ekrandaki tek ana eylem |
| İkincil düğme | `Bilesenler.ikincil_dugme(metin, simge)` | Yüksek yüzey zeminli, ince kenarlı |
| Araç düğmesi | `Bilesenler.arac_dugmesi(metin, simge)` | Üst çubukta: üstte simge, altta minik yazı; açılıp kapanır; yanlarda dar iç boşluk (`ARAC_DUGMESI` tema türü) |
| Kart | `Bilesenler.kart()` | Yüksek yüzey, köşe 12, iç boşluk 16 |
| Başlıklı panel | `BaslikliPanel` | Yüzey zemin, gölge; üstte isteğe bağlı bayrak/simge + Cinzel başlık, altında ince ayraç |
| İstatistik satırı | `IstatistikSatiri` | Soluk simge, ikincil renkte etiket, sağda kalın değer |
| Sekme | `SekmeGrubu` | Hap içinde yan yana düğmeler; seçili olan vurgu renginde |
| İlerleme çubuğu | `Bilesenler.ilerleme_cubugu(renk)` | Köşe yarıçaplı ince çubuk, dolgu vurgu (ya da verilen) renk |
| Rozet | `Bilesenler.rozet(metin, renk)` | Küçük hap, renkli zemin, minik yazı |
| Bildirim kartı | `BildirimKutusu` | Solda bayrak ve simge, sağda metin; kart zemin, sol kenarda durum rengi |

## Simgeler (`art/icons/`, `tools/simgeler_uret.py`)

- 24 × 24 ızgara, **tek çizgi kalınlığı (2)**, yuvarlak uç ve köşe, dolgusuz (küçük nokta
  vurguları hariç), beyaz çizilir; renk `modulate` ile verilir.
- Hepsi bu projede çizilmiştir. Yeni simge aynı betiğe eklenir.

## Harita

- Ülke paleti ton çemberine yayılmış dokuz orta-açık renktir; tonu yakın olanların açıklığı
  farklıdır, böylece hangi iki indeks komşu olursa olsun ayırt edilir (`HaritaPaleti.PALET`;
  komşular Natural Earth MAPCOLOR9'dan farklı indeks alır).
- Deniz (`deniz.gdshader`): açık denizde koyu lacivert, kıyıya yaklaştıkça açılan geçiş (kıyıya
  yakınlık kabartma dokusunun deniz piksellerinde saklıdır), iki sinüs katmanlı hafif dalga.
  Dalga yalnızca oyun akarken kıpırdar.
- Kara (`kara.gdshader`): ülke rengi × kabartma × hafif kâğıt dokusu. Yakınlaştıkça kabartma
  yumuşar (doku büyütülünce bulanık lekelere dönmesin). "Grafik: Düşük" ayarında dalga,
  kâğıt ve kabartma kapanır.
- Ülke sınırı koyu ve net; iki yanında o yandaki ülke renginin koyusuyla içe doğru solan
  yumuşak bir bant (`sinir_bandi.gdshader`). Bölge sınırı ince ve soluk; kıyı koyu mavi.
- Ülke adları Cinzel 700, büyük harf, harf aralıklı, ülke renginin koyusuyla yarı saydam.
  Ülkenin en büyük kara parçasının uzun eksenine göre döner ve parçaya sığacak boyda yazılır;
  uzun adlar iki satıra bölünebilir. Ekranda 12 pikselden küçük kalan ad yazılmaz (küçük
  ülkelerinki yakınlaşınca belirir).
- Bölge adları Inter 500, 20 px, koyu kenarlı beyaz. Başkent: koyu daire, altın halka, yıldız.
- Oyuncunun ülkesi her zaman ince altın çerçeve; seçili bölge parlak kenar ve içe doğru
  solan açık parıltı.
- Tümen kartı (bölge başına bir tane, sabit ekran boyu): koyu yüzey, köşe 8, kenarı en güçlü
  tarafın ülke renginde, hafif gölge; içinde o tarafın bayrağı, bulunan türlerin simgeleri
  (piyade / zırhlı / topçu), tümen sayısı ve altta ortalama güç çubuğu (yeşil > %66, altın
  > %33, kırmızı). Birlik kartı açık olan bölgenin kartında parlak altın halka.
- Yürüyüş yolu: koyu alt çizgili açık altın kesik çizgi, hedefte ok ucu; oyun akarken
  kesikler hedefe doğru akar.
- Muharebe: kırmızı daire içinde çapraz kılıçlar (hafifçe atar), altında savunan (sol) ve
  saldıranın (sağ) renginde üstünlük çubuğu.
- Bölge simgeleri koyu yuvarlak zemin üstünde: tahkimat (gri, yanında seviye), fabrika
  (altın), başkent (altın halkalı yıldız).
- Filo kartı tümen kartının eşidir (koyu yüzey, köşe 8, sahibinin renginde kenar, bayrak, gemi
  simgesi, sayı, güç çubuğu) ama bölge adının altında durur; aynı kıyıdaki ülkelerin kartları yan
  yana dizilir. Yürüyen filo deniz yolunda kayar, oyuncununkinin kalan yolu soluk altın çizgidir.
  Deniz muharebesi kartın sağında kırmızı daire; oyuncunun ablukadaki kıyısı kırmızı halkalı
  abluka simgesi.
- Harita modları sol kenarda dikey sekmelerdir: Siyasi, Diplomasi (sen yeşil / müttefik mavi /
  saldırmazlık paktı açık mavi / savaştığın kırmızı / tarafsız gri), Ekonomi (bölge sanayisi, logaritmik
  merdiven), Ticaret (soluk ülke renkleri üstünde rotalar, limanlar, geçitler, kaynaklar ve
  gemi/kamyon simgeleri; oyuncunun rotaları altın). Siyasi dışındaki modlarda renklerin ve
  simgelerin anlamı küçük bir kartta yazar.

## Ekranlar

- Üst çubuk: solda ülke kartı (bayrak, Cinzel ad, simgeli kaynaklar), ortada seçimden önce
  "Ülkeni seç" hapı, sağda tarih ve hız denetimi tek hapta, yanında simgeli araç düğmeleri.
- Alt panel: bayraklı başlık + rozetler, iki sütun simgeli istatistik satırı, bonus satırı ve
  sağda düğmeler. Her panelde en çok bir birincil düğme; geri dönüşü zor eylem (savaş ilanı)
  tehlike düğmesidir.
- Ortadaki paneller (`BaslikliPanel`): simge + Cinzel başlık, ince ayraç, gövde.
- Bildirim kartı: koyu yüzey, konunun renginde 6 px sol kenar, konu simgesi, ilgili ülkenin
  bayrağı, en çok iki satır metin.
- Ana menü: arkada yavaşça kayan harita, soldan koyulaşan örtü, solda başlık ve simgeli düğmeler.
