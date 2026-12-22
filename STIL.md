# STİL — Yerküre görsel kılavuzu

Her yeni ekran ve panel bu kılavuza ve ortak temaya (`scripts/arayuz/arayuz_temasi.gd`) uyar.
Renk, yazı boyutu, boşluk ya da köşe yarıçapı koda elle yazılmaz; buradaki sabitler kullanılır.
Hedef: koyu, sakin, modern bir strateji haritası. Başka oyunların görselleri, simgeleri, logoları
ya da ekran düzenleri kopyalanmaz.

Bileşenlerin hepsi tek görüntüde: `docs/gorsel/stil_vitrini.jpg` (`tests/bilesen_vitrini.gd` üretir).

## İlkeler

1. **Harita öndedir.** Arayüz kenarlarda durur, ortayı yalnızca oyuncu bir panel açınca kaplar.
2. **Bir ekranda tek ana eylem.** Dolu altın yalnızca birincil düğmededir. Açık sekme, seçili kart
   ve basılı düğme altının hafif tonudur (`ArayuzTemasi.hafif`).
3. **Renk bir şey söyler.** Yeşil kazanç, kırmızı kayıp ve tehlike, mavi bilgi. Süs için kullanılmaz.
4. **Başparmak erişir.** Sık kullanılan düğmeler sol ve sağ kenarda, eylemler alt sayfanın sağındadır.

## Renkler (`ArayuzTemasi`)

| Ad | Değer | Kullanım |
|---|---|---|
| `ZEMIN` | `#0A1019` | En arka zemin, menü örtüsü |
| `YUZEY` | `#101722` (%95 opak) | Haritanın üstünde duran panel |
| `YUKSEK_YUZEY` | `#1B2534` | Panel içindeki kart, ikincil düğme |
| `BASILI_YUZEY` | `#27354A` | Basılı satır ve sade düğme |
| `YUVA` | siyah, %28 | Koyu yüzeye gömülü yer: sekme grubu, grafik |
| `KENAR`, `CIZGI` | `#2B384D`; beyaz %8,5 | Yansız rozet; ince kenarlık ve ayraç |
| `YAZI` | `#EEF2F7` | Birincil yazı |
| `IKINCIL_YAZI` | `#A9B4C6` | Etiketler, açıklamalar |
| `SOLUK_YAZI` | `#6E7B90` | Kapalı düğme, bölüm başlığı |
| `VURGU` | `#EDB54B` (altın) | Birincil düğme, seçim, oyuncunun ülkesi |
| `VURGU_USTU` | `#1C1405` | Altın zemin üstündeki yazı |
| `BASARI` | `#55C48F` | Kazanç, tamamlandı, barış |
| `TEHLIKE`, `TEHLIKE_YAZISI` | `#E45B5B`; `#FF9F99` | Savaş, kayıp, hata; koyu zeminde yazısı |
| `BILGI` | `#6FB0E8` | Yansız bilgi |
| `PERDE_RENGI` | koyu, %62 | Ortadaki pencerenin arkası |

## Yazı

İki yazı tipi (SIL OFL 1.1, `assets/fonts/`, Türkçe harfler doğrulandı):

- **Inter** (arayüz): panel başlığı dahil her şey. Normal 400, düğme 500, değer 600, başlık 700.
- **Cinzel** (gösteriş): yalnızca oyunun adı, zafer ve yenilgi, ülke seçimi ve harita üstündeki
  ülke adları (`Bilesenler.gosteris_basligi`).

Ölçek (1920 × 1080 temel çözünürlükte, piksel):

| Ad | Boyut | Kullanım |
|---|---|---|
| `YAZI_DEV` | 72 | Tam ekran şerit |
| `YAZI_BASLIK` | 38 | Panel başlığı |
| `YAZI_ALT_BASLIK` | 32 | Kart başlığı, bölge adı |
| `YAZI_GOVDE` | 28 | Varsayılan, düğme |
| `YAZI_KUCUK` | 25 | İkincil bilgi, değer |
| `YAZI_MINIK` | 21 | Rozet, karo etiketi, araç düğmesi |

- Yazı boyutu `ArayuzTemasi.yazi_ayarla(düğüm, YAZI_…)` ile verilir ("Yazı boyutu: Büyük" uygulansın).
- İngilizce karşılık çoğu kez uzundur: dar yerde `Bilesenler.sigdir(yazi, genislik)` küçültür.
- Sayılar kısaltılır (`Bicim`): 1 250 → "1,2 B", 3 400 000 → "3,4 Mn", 2,7 milyar → "2,7 Mr".

## Boşluk, köşe, gölge, dokunma

- **8 piksellik ızgara:** `BOSLUK_1` 8, `BOSLUK_2` 16, `BOSLUK_3` 24, `BOSLUK_4` 32, `BOSLUK_6` 48.
- **Köşe yarıçapı:** küçük öğe 10 (`KOSE_KUCUK`), düğme ve kart 16 (`KOSE`), panel 24
  (`KOSE_BUYUK`), hap ve rozet tam yuvarlak (`KOSE_HAP`).
- **Gölge** yalnızca haritanın üstünde duran panellerdedir (`panel_kutusu`). Bulanıklaştırma (blur)
  gölgelendiricisi kullanılmaz (pil).
- **Dokunma:** her dokunulabilir öğe en az 96 × 96 (`DOKUNMA`). İnce satırda görünen boyu daha
  küçük olan düğme `GenisDugme`'dir: dokunma alanı yine 96'ya tamamlanır.

## Hareket (`Gecis`)

- Açılış 0,2 sn, kapanış 0,13 sn. Ortadaki pencere büyüyerek, alt sayfa alttan, ileti üstten, menü
  sayfası sağdan gelir. Düğme basılınca %5 küçülür.
- Kayma ve büyüme `offset_transform` ile yapılır: yerleşim ve dokunma alanı değişmez.
- "Animasyonlar" kapalıysa hepsi anında olur.

## Ortak bileşenler (`scripts/arayuz/`)

| Bileşen | İşlev ya da sınıf | Kullanım |
|---|---|---|
| Birincil düğme | `Bilesenler.birincil_dugme` | Ekrandaki tek ana eylem |
| İkincil düğme | `Bilesenler.ikincil_dugme` | Diğer eylemler |
| Tehlike düğmesi | `TEHLIKE_DUGME`, `TEHLIKE_ANA_DUGME` | Küçük zor eylem (terhis) hafif, ana eylem (savaş ilanı) dolu kırmızı |
| Onay düğmesi | `ONAY_DUGMESI` | Teklifi kabul: yeşilin hafif tonu |
| Simge düğmesi | `Bilesenler.simge_dugmesi` | Yalnızca simge (kapat, geri) |
| Eylem düğmesi | `EylemDugmesi` | Alt sayfada: üstte simge, altında ad, seviye ve fiyat |
| Araç düğmesi | `Bilesenler.arac_dugmesi` | Sağ kenardaki sütun |
| Sekme | `SekmeGrubu` | Panel sekmesi ya da "iki üç seçenekten biri" ayarı |
| Seçim kartı | `SecenekKarti` | Izgarada seçim (senaryo, harita, tema); kilitliyse kilit |
| Anahtar, sürgü | `Anahtar`, `Surgu` | Aç/kapa ve ses düzeyi |
| Ayar satırı | `AyarSatiri` | Simge, ad, açıklama ve sağda denetim; denetimsizse başka sayfaya geçiş |
| Kart | `Bilesenler.kart`, `renkli_kart` | Panel içinde ikinci katman; uyarı ya da öne çıkan satır |
| Karo | `IstatistikKarosu` | Etiket ve değer; değere göre genişler |
| Özgün kart | `OzgunKarti` | Ülkenin özgün birimi ya da binası: altın kenar, 3B resim, ad, ne kattığı; yanına düğme eklenebilir |
| İstatistik satırı | `IstatistikSatiri` | Simge, etiket, sağda değer |
| Simge karosu | `Bilesenler.simge_karosu` | Panel başlığı ve liste satırının başı |
| Rozet, çubuk | `Bilesenler.rozet`, `ilerleme_cubugu` | Kısa durum; oran |
| Başlıklı panel | `BaslikliPanel` | Ortadaki paneller: simge ya da bayrak, başlık, ×, gövde |
| Alt sayfa | `AltPanel` | Seçilen bölge, ordu, filo, geçit: solda bilgi, sağda eylemler |
| Alt çubuk | `AltCubuk` | Harita düzenleme ve tekrar denetimleri |
| Pencere yeri | `ModalYeri` | Arkası karartılmış ortadaki pencereler |
| Onay penceresi | `OnayPenceresi` | Geri alınamayan işten önce soru |
| Kısa ileti | `KisaIleti` | Oyuncunun kendi eylemine yanıt; üstte birkaç saniye |
| Bildirim kartı | `BildirimKutusu` | Dünyada olan biten ve teklifler; sağda |
| Menü sayfası | `MenuSayfasi`, `YanMenu` | Ana menünün tam ekran sayfaları; soldaki bölüm listesi |

Bir panelde kaydırma varsa içerik eklendikten sonra `Bilesenler.kaydirilabilir_yap(icerik)` çağrılır:
düğmeye basılı tutup sürüklemek de kaydırır.

## Simgeler (`art/icons/`, `tools/simgeler_uret.py`)

- 24 × 24 ızgara, **tek çizgi kalınlığı**, yuvarlak uç ve köşe, dolgusuz (küçük nokta vurguları
  hariç), beyaz çizilir; renk `modulate` ile verilir.
- Hepsi bu projede çizilmiştir. Yeni simge aynı betiğe eklenir; içe aktarma ayarında mipmap açıktır.

## Harita

- **Ülke paleti** ton çemberine yayılmış, birbirine yakın doygunlukta dokuz renktir; tonu yakın olanların
  açıklığı farklıdır, böylece hangi iki indeks komşu olursa olsun ayırt edilir
  (`data/map_themes.json`; komşular Natural Earth MAPCOLOR9'dan farklı indeks alır).
- **Deniz** (`deniz.gdshader`): açıkta koyu lacivert, kıyıya yaklaştıkça açılır (kıyıya yakınlık
  kabartma dokusunun deniz piksellerinde saklıdır), hafif dalga. Dalga yalnızca oyun akarken kıpırdar.
- **Kara** (`kara.gdshader`): ülke rengi × kabartma × hafif kâğıt dokusu. Yakınlaştıkça kabartma
  yumuşar. "Grafik: Düşük"te dalga, kâğıt ve kabartma kapanır. Göller deniz rengindedir. Savaş sisi
  altındaki bölge koyulaşır ama ülkesinin rengi tanınır (`HaritaZemini.SIS_ISIGI`, `SIS_GRILIGI`).
- **Çizgiler** (`sinir.gdshader`): ülke sınırı koyu ve net, iki yanında ülke renginin koyusu; bölge
  sınırı ince ve soluk; kıyı açık mavi. Nehirler ince mavi (`nehir.gdshader`), yakınlaşınca.
- **Çerçeveler** (`cerceve.gdshader`): oyuncunun ülkesi ince altın, savaşılan ülke kırmızı, yeni
  işgal turuncu. Seçili bölgenin dolgusu parlar ve kenarı beyazdır; komşular dolgusuyla vurgulanır.
- **Ülke adları** Cinzel 700, büyük harf, harf aralıklı; mürekkep zeminin açıklığına göre koyu ya da
  açıktır. Ülkenin en büyük kara parçasının uzun eksenine göre döner, parçaya sığacak boyda yazılır;
  uzun adlar iki satıra bölünebilir. Ekranda 12 pikselden küçük kalan ad yazılmaz.
- **Bölge adları** Inter 500, 20 px, koyu kenarlı beyaz. Başkent: koyu daire, altın halka, yıldız.
- **Tümen kartı** (bölge başına bir tane, sabit ekran boyu): koyu yüzey, köşe 8, kenarı en güçlü
  tarafın ülke renginde; içinde bayrak, özgün tümen varsa altın yıldız, türlerin simgeleri, tümen sayısı
  ve altta ortalama güç çubuğu (yeşil > %66, altın > %33, kırmızı). Seçili kartta parlak altın halka.
- **Yürüyüş yolu:** koyu alt çizgili açık altın kesik çizgi, hedefte ok ucu; oyun akarken akar.
- **Muharebe:** kırmızı daire içinde çapraz kılıçlar (hafifçe atar), altında üstünlük çubuğu.
- **Bölge simgeleri** koyu yuvarlak zemin üstünde: tahkimat (gri, yanında seviye), fabrika (altın),
  başkent (altın halkalı yıldız), özgün bina (açık altın anıt). 3B modeller görünürken fabrika, tahkimat ve
  anıt simgelerinin yerini modeller alır.
- **Altın, özgün içeriğin rengidir:** özgün birim ve binaların kaidesi, kartı, yıldızı ve sancağı. Birimin
  kaidesinin iç halkası ülke rengindedir.
- **Filo kartı** tümen kartının eşidir ama bölge adının altında durur; yürüyen filo deniz yolunda
  kayar. Oyuncunun ablukadaki kıyısı kırmızı halkalı abluka simgesi taşır.
- **Harita modları:** Siyasi, Diplomasi (sen yeşil / müttefik mavi / pakt açık mavi / savaştığın
  kırmızı / tarafsız gri), Ekonomi (logaritmik merdiven), Ticaret (soluk ülke renkleri üstünde
  rotalar, limanlar, geçitler; oyuncunun rotaları altın). Siyasi dışındaki modlarda açıklama kartı çıkar.

## Ekranlar

- **Oyun içi:** üstte solda ülke kartı ve kaynaklar (dokununca Bütçe), sağda tarih ve hız; sol kenarda
  harita modları ve haberler; sağ kenarda araç sütunu (Görevler, Sıralama, Teknoloji, Ticaret, Ordu
  YZ); sağ üstte bildirim kartları; altta seçilen yerin sayfası. Rehber kartı ve mücadele göstergesi
  üstte ortadadır; bildirimler onlara binecekse altlarından başlar.
- **Ortadaki panel** açılınca alt sayfa gizlenir, bildirim kartları simgeye daralır. Aynı anda tek
  panel açıktır; haritaya dokunmak onu kapatır.
- **Alt sayfa:** başlıkta bayrak, ad, rozetler ve sekmeler (tümen varsa "Ordu / Bölge"); solda
  karolar, sağda eylem düğmeleri.
- **Ana menü:** arkada yavaşça kayan harita, soldan koyulaşan örtü; solda oyunun adı, kayıt kartı ve
  düğmeler, sağ altta günün mücadelesi, Başarımlar ve Mağaza.
- **Menü sayfaları** tam ekrandır: üstte geri düğmesi ve başlık, altında içerik. Ayarlar ve Nasıl
  oynanır'da solda bölüm listesi vardır.
