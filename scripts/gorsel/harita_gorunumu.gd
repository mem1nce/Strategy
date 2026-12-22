class_name HaritaGorunumu
extends Node2D
## Dünya haritasını çizer. Dunya verisini yalnızca okur; hiçbir şeyi değiştirmez.
##
## Harita "çokgen -> bölge -> sahip ülke" mantığıyla çizilir: her çokgen, bölgesinin o anki
## sahibinin rengini alır; sınır çizgisinin türü iki yanındaki bölgelerin sahibine göre
## belirlenir. Bir bölge el değiştirince yenile() çağrılır ve harita kendini günceller.
##
## Yüzlerce bölge tek tek düğüm yapılmaz; katmanlar alttan üste şöyledir:
## - Deniz: tek dikdörtgen.
## - Zemin (HaritaZemini): karalar, göller, nehirler, bütün sınırlar. Ağları hiç değişmez; renkler ve
##   sahipler küçük bir dokudan okunur, bu yüzden el değiştirme haritayı yeniden kurmaz.
## - Çerçeveler: seçili bölge ve ülke, oyuncunun ülkesi, savaştıkları, yeni işgaller.
## - Ticaret, 3B modeller, yazılar ve kartlar, filolar. Yazılardan yalnızca ekranda görünenler çizilir.

const DENIZ_GOLGELENDIRICISI: Shader = preload("res://scripts/gorsel/deniz.gdshader")
const CERCEVE_GOLGELENDIRICISI: Shader = preload("res://scripts/gorsel/cerceve.gdshader")

## Deniz katmanı harita alanının bu katı kadar dışa taşar (kamera kenarda boşluk görmesin).
const DENIZ_TASMASI: float = 1.0

# Çerçeveler (kalınlıklar ekran pikseli).
## Seçili bölge: parlak kenar; dolgusu da bu ışıkla aydınlanır (bkz. HaritaZemini.Vurgu.SECILI).
const SECIM_RENGI: Color = Color("#FFF1B8")
const SECIM_KALINLIGI: float = 3.2
const SECIM_ISIGI_RENGI: Color = Color("#FFF4C9")
const SECIM_ISIGI_OPAKLIGI: float = 0.34
## Seçili bölgenin ülkesi daha hafif bir çerçeveyle gösterilir.
const SECILI_ULKE_RENGI: Color = Color(1.0, 1.0, 1.0, 0.55)
const SECILI_ULKE_KALINLIGI: float = 1.8
## Oyuncunun ülkesi her zaman ince altın bir çerçeveyle (arayüzün vurgu rengi) belli olur.
const OYUNCU_RENGI: Color = Color("#F0BE5E")
const OYUNCU_KALINLIGI: float = 2.4
## Oyuncuyla savaştaki ülkeleri işaretler (muharebe işaretiyle aynı kırmızı).
const SAVAS_RENGI: Color = Color("#EF6464")
const SAVAS_KALINLIGI: float = 2.6
## Son "işgal cezası" günü içinde ele geçirilmiş, hâlâ ev sahibine dönmemiş bölgeleri
## işaretler (bkz. Oyun.bolge_isgal_altinda_mi).
const ISGAL_RENGI: Color = Color("#E89A45")
const ISGAL_KALINLIGI: float = 2.4
const CERCEVE_ALT_RENGI: Color = Color(0.0, 0.0, 0.0, 0.5)
## Çerçevelerin altındaki koyu şeridin, çerçevenin her yanından ne kadar taştığı.
const CERCEVE_ALT_PAYI: float = 1.6

# Komşu vurguları.
const KARA_KOMSUSU_RENGI: Color = Color("#2fe0b5")
const DENIZ_GECISI_RENGI: Color = Color("#ff8a2b")
const VURGU_OPAKLIGI: float = 0.62
## Animasyonlar (Ayarlar.animasyonlar_azaltilmis değilse ve en yüksek hızda değilken):
## muharebe işaretinin atışı, altındaki güç çubuğu ve ele geçirilen bölgenin parlaması.
const MUHAREBE_ATIS_HIZI: float = 6.0
const MUHAREBE_ATIS_GENLIGI: float = 0.15
const GUC_CUBUGU_BOYUTU: Vector2 = Vector2(52.0, 8.0)
const PARLAMA_SURESI_MS: int = 700
const PARLAMA_OPAKLIGI: float = 0.55
## Yükselen yazı ve halka efektleri (TASARIM 10d, "His ve geri bildirim"; ekran pikseli).
const YAZI_EFEKTI_SURESI_MS: int = 1600
const YAZI_EFEKTI_YUKSELMESI: float = 70.0
const YAZI_EFEKTI_BOYUTU: int = 30
const HALKA_SURESI_MS: int = 900
const HALKA_YARICAPI: float = 110.0
const HALKA_KALINLIGI: float = 8.0

# Yazılar.
const YAZI_RENGI: Color = Color.WHITE
const YAZI_KENAR_RENGI: Color = Color(0.0, 0.0, 0.0, 0.8)
## Ülke adları: büyük harf, harf aralıklı Cinzel; ülkenin en büyük kara parçasının uzun ekseni
## boyunca döndürülür ve parçaya sığacak boyutta yazılır (bkz. _ulke_olculerini_hesapla).
## Tek bir taban boyutta (MSDF yazı tipi) çizilip ölçeklendiği için her boyutta keskindir.
const ULKE_ADI_TABAN_BOYUTU: int = 64
## Harfler arası ek boşluk (taban boyutun oranı).
const ULKE_ADI_HARF_ARALIGI: float = 0.16
## İki satırlık adlarda satır aralığı (yazı boyunun katı).
const ULKE_ADI_SATIR_ARALIGI: float = 1.05
## Ad karaya sığmazsa en çok bu kadar kez küçültülür.
const ULKE_ADI_SIGDIRMA_DENEMESI: int = 6
## Ad, kara parçasının o yöndeki uzunluğunun en çok bu kadarını kaplar...
const ULKE_ADI_UZUNLUK_PAYI: float = 0.78
## ...ve yazı boyu, parçanın yazıya dik kalınlığının bu kadarını geçmez.
const ULKE_ADI_KALINLIK_PAYI: float = 0.4
## Ad ekranda bundan küçük kalıyorsa yazılmaz (küçük ülkelerin adı yakınlaşınca belirir)...
const ASGARI_ULKE_ADI_EKRAN_BOYU: float = 12.0
## ...ve bundan büyük olmaz (piksel).
const AZAMI_ULKE_ADI_EKRAN_BOYU: float = 110.0
## Ad en çok bu kadar eğilir (dikleşen yazı okunmaz).
const ULKE_ADI_AZAMI_ACI: float = deg_to_rad(65.0)
## Uzunu enine yakın (yuvarlak) parçalarda ad yatay kalır: en/boy oranı bu aralıkta eğime geçer.
const ULKE_ADI_EGIM_BASI: float = 1.2
const ULKE_ADI_EGIM_SONU: float = 1.8
## Ad, zemine göre açık ya da koyu yazılır ve arkasında karşıt renkte yumuşak bir kenar taşır: kum
## rengi bir ülkede de sisin altındaki koyu ülkede de okunur. Mürekkep ülkenin renginden biraz pay alır.
const ULKE_ADI_RENK_PAYI: float = 0.2
const ULKE_ADI_OPAKLIGI: float = 0.92
const ULKE_ADI_ACIK_RENGI: Color = Color("#F6F1E4")
const ULKE_ADI_KOYU_RENGI: Color = Color("#0E1620")
const ULKE_ADI_KENAR_OPAKLIGI: float = 0.4
const ULKE_ADI_KENAR_KALINLIGI: int = 10
## Zeminin parlaklığı bunun üstündeyse ad koyu yazılır.
const ULKE_ADI_PARLAKLIK_SINIRI: float = 0.56
## Bölge adları belirince ülke adları bu opaklığa kadar solar...
const SOLUK_ULKE_ADI_OPAKLIGI: float = 0.3
## ...ve bu iki yakınlık arasında tümüyle kaybolur.
const ULKE_ADI_KAYBOLMA_BASI: float = 3.5
const ULKE_ADI_KAYBOLMA_SONU: float = 6.0
## Bölge adları ülke adlarından küçük ve incedir (Inter, orta ağırlık).
const BOLGE_ADI_BOYUTU: int = 20
## Bölge adı, bölgenin ekrandaki büyüklüğünün bu katından genişse gizlenir.
const BOLGE_ADI_SIGMA_ORANI: float = 1.1
## Bu yakınlıktan sonra bölge adı, bölgeye sığmasa da gösterilir (başka ada çarpmıyorsa).
const BOLGE_ADI_SIGMA_SINIRI: float = 10.0
## İki ad arasında bırakılan en az boşluk (piksel).
const YAZI_ARALIGI: float = 6.0
## Başkent rozeti: koyu daire, altın halka, içinde başkent simgesi (art/icons/baskent.svg).
const YILDIZ_YARICAPI: float = 11.0
const BASKENT_ROZETI_RENGI: Color = Color(0.055, 0.078, 0.114, 0.92)
const BASKENT_HALKASI_RENGI: Color = Color("#E6AE48")
## Aynı bölgedeki bütün tümenler tek kartta gösterilir: solda en güçlü tarafın bayrağı, sonra
## bulunan her tür için simgesi, sağda tümen sayısı; altta ortalama gücü gösteren ince çubuk.
## Kartın kenarı sahibinin renginde, altında hafif gölge. Bölge adları gibi yakınlıktan
## bağımsız sabit ekran boyutundadır; genişlik içerikle değişir.
const BIRLIK_KUTU_BOYUTU: Vector2 = Vector2(76.0, 46.0)
const BIRLIK_KUTU_IC_BOSLUGU: float = 7.0
const BIRLIK_BAYRAK_BOYUTU: Vector2 = Vector2(30.0, 22.0)
## Tür simgesinin kapladığı kare (piksel) ve simgeler arası boşluk.
const TUR_ISARETI_BOYUTU: float = 26.0
const TUR_ISARETI_ARALIGI: float = 2.0
const BIRLIK_KART_RENGI: Color = Color(0.082, 0.114, 0.165, 0.94)
const BIRLIK_KART_KOSESI: int = 8
const BIRLIK_KART_KENARI: int = 2
const BIRLIK_GOLGE_RENGI: Color = Color(0.0, 0.0, 0.0, 0.45)
const BIRLIK_GOLGE_BOYUTU: int = 5
## Seçili tümenlerin kartının çevresindeki parlak halka.
const BIRLIK_SECIM_HALKASI_RENGI: Color = Color("#FFE08A")
const BIRLIK_SECIM_HALKASI_KALINLIGI: int = 3
## Kartın altındaki güç çubuğu (ortalama güç / 100): yüksek yeşil, orta altın, düşük kırmızı.
const GUC_SERIDI_YUKSEKLIGI: float = 5.0
const GUC_SERIDI_ZEMINI: Color = Color(1.0, 1.0, 1.0, 0.12)
const TAM_GUC: float = 100.0
## Tahkimatlı ve fabrikalı bölgenin adının yanındaki küçük simgeler.
const TAHKIMAT_ISARETI_BOYUTU: float = 28.0
const TAHKIMAT_ISARETI_RENGI: Color = Color("#C9D1DE")
const FABRIKA_ISARETI_RENGI: Color = Color("#E6AE48")
const OZGUN_ISARETI_RENGI: Color = Color("#F2CE7A")
## Tümen kartındaki özgün birim yıldızı.
const OZGUN_YILDIZ_BOYUTU: float = 22.0
## İsyandaki bölgenin adının sağındaki işaret (bkz. Istikrar).
const ISYAN_ISARETI_RENGI: Color = Color("#E25B5B")
## Hava görevi olan bölgenin adının yanındaki uçak: oyuncununki altın, başkasınınki kırmızı.
const HAVA_OYUNCU_RENGI: Color = Color("#E6AE48")
const HAVA_YABANCI_RENGI: Color = Color("#E25B5B")
const TAHKIMAT_YAZI_BOYUTU: int = 20
const BIRLIK_KUTU_KENAR_RENGI: Color = Color(0.0, 0.0, 0.0, 0.85)
const BIRLIK_YAZI_BOYUTU: int = 24
const BIRLIK_YAZI_RENGI: Color = Color("#ECEFF4")
## Kutu, bölge adıyla çakışmasın diye etiket noktasının üstüne çizilir. Bu yer başka bir
## kutuya çarpıyorsa solu, sağı ve kat kat daha üstü denenir (bkz. _birlik_kutularini_yerlestir).
const BIRLIK_KONUM_PAYI: Vector2 = Vector2(0.0, -46.0)
## 3B modelin tabanı kartın merkezine göre (kartın üst kenarı), yan yana modellerin ve
## muharebede karşılıklı duranların ortaya uzaklığı (son ikisi model birimi; bkz. ModelKatmani).
const MODEL_PAYI: Vector2 = Vector2(0.0, -34.0)
const MODEL_ARALIGI: float = 2.35
const MODEL_MUHAREBE_PAYI: float = 1.9
## Şehir binaları (bkz. ModelKatmani): bölge adının altındaki yeri (ekran pikseli), yan yana
## aralığı (model birimi), birliklere göre büyüklüğü ve baktığı yön.
const BINA_PAYI: float = 62.0
## Limanında filo duran bölgede binalar filo kartının ve geminin altına iner.
const BINA_FILO_PAYI: float = 105.0
const BINA_ARALIGI: float = 2.5
const BINA_OLCEGI: float = 0.8
## Özgün bina ötekilerden büyüktür ve sıranın ortasında durur.
const OZGUN_BINA_OLCEGI: float = 1.05
const OZGUN_BINA_GENISLIGI: float = 2.75
const BINA_ACISI: float = -0.4
## Kutu için denenen yedek kat sayısı (her katta üst, sol ve sağ).
const BIRLIK_YEDEK_KAT_SAYISI: int = 4
## Tümen kutuları, bölge ayrıntıları (sınırlar, adlar) en az bu oranda belirince çizilir;
## daha uzakta kutular sınırsız bir haritada yığılıp okunmaz oluyordu.
const BIRLIK_GORUNURLUK_ESIGI: float = 0.5
## Yerinden kaymış kutuyu bölgesine bağlayan ince çizgi.
const BIRLIK_BAG_CIZGISI_RENGI: Color = Color(0.0, 0.0, 0.0, 0.7)
const BIRLIK_BAG_CIZGISI_KALINLIGI: float = 2.0
## Yürüyen tümenlerin kaynaktan hedefe çizilen yolu: ok uçlu, kesik çizgili; oyun akarken
## çizgiler hedefe doğru akar. Yakınlıktan bağımsız her zaman görünür (ekran pikseli).
const YOL_CIZGISI_RENGI: Color = Color("#FFE08A")
const YOL_CIZGISI_ALT_RENGI: Color = Color(0.0, 0.0, 0.0, 0.6)
const YOL_CIZGISI_KALINLIGI: float = 5.0
const YOL_KESIK_BOYU: float = 16.0
const YOL_BOSLUK_BOYU: float = 10.0
## Kesiklerin akış hızı (piksel / saniye).
const YOL_AKIS_HIZI: float = 28.0
const YOL_OK_BOYU: float = 26.0
## Ok ucu, hedefteki bölge adına binmesin diye hedef noktasından bu kadar önce biter.
const YOL_HEDEF_PAYI: float = 10.0
## Birden çok ülkenin tümeni bulunan (savaşan) bölgeyi işaretleyen rozet: kırmızı daire içinde
## çapraz kılıçlar (art/icons/muharebe.svg); altında iki tarafın renginde üstünlük çubuğu.
const MUHAREBE_ISARETI_YARICAPI: float = 19.0
const MUHAREBE_ISARETI_RENGI: Color = Color("#E25B5B")
## Ekranın biraz dışındaki adlar da çizilir ki kaydırırken kenarda birden belirmesinler (piksel).
const GORUNUM_PAYI: float = 260.0

## Bölge ayrıntıları (bölge sınırları, bölge adları, başkent yıldızları) bu iki
## yakınlık arasında yavaşça belirir. Daha uzaktan harita sade kalır.
## Bölgeler sıklaştıkça (1095 bölge) eşik de yükseldi: eskiden 1,7-2,6 idi.
const BOLGE_BELIRME_BASI: float = 2.4
const BOLGE_BELIRME_SONU: float = 3.4

var _dunya: Dunya = null
var _oyun: Oyun = null
var _merkez: Vector2 = Vector2.ZERO
var _yakinlik: float = 1.0
var _ekran: Vector2 = Vector2(1920.0, 1080.0)
## Seçili bölgenin id'si; seçim yoksa boş.
var _secili_bolge: String = ""
## Oyuncunun ülkesinin id'si; seçilmediyse boş.
var _oyuncu: String = ""
var _komsular_gorunur: bool = false

var _yazi_tipi: Font = null
## Ele geçirilip parlayan bölgeler: bölge id'si -> başlangıç (ms).
var _parlamalar: Dictionary[String, int] = {}
## Süren efektler: {"tur": "yazi"/"halka", "bolge_id", "metin", "renk", "bas"}.
var _efektler: Array[Dictionary] = []
## Yürüyen tümenler (kayarak çizilir): "kaynak>hedef|sahip" -> özet.
var _yuruyen_ozetler: Dictionary[String, Dictionary] = {}
## Son çizimde ekranda süren bir animasyon (kayan tümen, atan muharebe işareti, parlama)
## vardı mı? Varsa hareketli katmanlar her kare yeniden çizilir; yoksa yalnızca bir şey değişince.
var _animasyon_suruyor: bool = false
var _ust_katman: Node2D = null
## Üst katmanın çocukları (sırayla üst üste): yollar ve efektler, yazılar ve kartlar, yürüyen
## kartlar ve muharebe işaretleri. Animasyon sürerken yalnızca hareketli iki katman yeniden çizilir;
## yüzlerce ad ve kart ancak bir şey değişince.
var _yol_katmani: Node2D = null
var _yazi_katmani: Node2D = null
var _hareket_katmani: Node2D = null
## Çizim yardımcılarının o an çizdiği katman (her katmanın çiziminin başında ayarlanır).
var _cizim: Node2D = null
## Ekrandaki tümenlerin özeti, kartlarının yeri ve binalar; `_ozet_eski` iken yeniden hesaplanır.
var _ozetler: Dictionary[String, Dictionary] = {}
var _kutu_yerleri: Dictionary[String, Vector2] = {}
var _kutu_alanlari: Array[Rect2] = []
var _binalar: Array[Dictionary] = []
var _ozet_eski: bool = true
var _ticaret_katmani: TicaretKatmani = null
var _filo_katmani: FiloKatmani = null
var _model_katmani: ModelKatmani = null
var _deniz: Node2D = null
var _zemin: HaritaZemini = null
## Dalgaların zamanı (saniye); yalnızca oyun akarken ilerler (bkz. _process).
var _dalga_zamani: float = 0.0
## Çerçeveler, alttan üste: ad -> düğüm (bkz. _cerceve_ekle) ve o an çizdiği sınırların sıraları.
var _cerceveler: Dictionary[String, MeshInstance2D] = {}
var _cerceve_sinirlari: Dictionary[String, PackedInt32Array] = {}
## Ülke adlarının yerleşimi, en büyük kara parçası büyükten küçüğe (adlar bu sırayla yazılır):
## {"ulke": Ulke, "ad": büyük harfli ad, "merkez": Vector2, "aci": float (radyan),
## "boy": yazı boyu (harita birimi), "genislik": taban boyuttaki yazı genişliği (piksel)}.
var _ulke_adlari: Array[Dictionary] = []
var _ad_yazi_tipi: Font = null
var _kalin_yazi_tipi: Font = null
## Tümen kartlarının zeminleri (kenar rengi -> kutu) ve seçili kartın halkası.
var _kart_kutulari: Dictionary[Color, StyleBoxFlat] = {}
var _secim_halkasi: StyleBoxFlat = null
## Birlik kartı açık olan (seçili tümenlerin bulunduğu) bölge; yoksa boş.
var _secili_birlik_bolgesi: String = ""
var _mod: HaritaPaleti.Mod = HaritaPaleti.Mod.SIYASI
## Ekonomi modunda bölge id'si -> 0-1 arası sanayi oranı (bkz. _sanayi_oranlarini_hesapla).
var _sanayi_oranlari: Dictionary[String, float] = {}
## Ülke id'si -> adının yerleşimi (_ulke_adlari öğesi; toprağı yoksa boş) ve her bölgenin adlar en son
## yerleştirilirkenki sahibi: yalnızca toprağı değişen ülkelerin adı yeniden yerleştirilir.
var _ad_onbellegi: Dictionary[String, Dictionary] = {}
var _yerlesen_sahipler: PackedStringArray = PackedStringArray()
## Her bölgenin adının görünmeye başladığı yakınlık (Dunya.bolge_listesi ile aynı sırada).
var _bolge_adi_esigi: PackedFloat32Array = PackedFloat32Array()
var _bolge_adi_genisligi: PackedFloat32Array = PackedFloat32Array()

## Ülkenin haritadaki rengi (bkz. HaritaPaleti).
static func ulke_rengi(ulke: Ulke) -> Color:
	return HaritaPaleti.ulke_rengi(ulke)


func kur(dunya: Dunya, oyun: Oyun) -> void:
	_dunya = dunya
	_oyun = oyun
	_yazi_tipi = ArayuzTemasi.arayuz_fontu(500)
	_kalin_yazi_tipi = ArayuzTemasi.arayuz_fontu(600)
	_secim_halkasi = StyleBoxFlat.new()
	_secim_halkasi.draw_center = false
	_secim_halkasi.set_corner_radius_all(BIRLIK_KART_KOSESI + BIRLIK_SECIM_HALKASI_KALINLIGI)
	_secim_halkasi.set_border_width_all(BIRLIK_SECIM_HALKASI_KALINLIGI)
	_secim_halkasi.set_expand_margin_all(BIRLIK_SECIM_HALKASI_KALINLIGI + 1)
	_secim_halkasi.border_color = BIRLIK_SECIM_HALKASI_RENGI
	_secim_halkasi.anti_aliasing = true
	var ad_yazi_tipi: FontVariation = FontVariation.new()
	ad_yazi_tipi.base_font = load(ArayuzTemasi.CINZEL)
	ad_yazi_tipi.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 700}
	ad_yazi_tipi.spacing_glyph = roundi(ULKE_ADI_TABAN_BOYUTU * ULKE_ADI_HARF_ARALIGI)
	_ad_yazi_tipi = ad_yazi_tipi

	# Deniz, harita alanından taşan tek bir dikdörtgendir.
	_deniz = Node2D.new()
	_deniz.name = "Deniz"
	var deniz_malzemesi: ShaderMaterial = ShaderMaterial.new()
	deniz_malzemesi.shader = DENIZ_GOLGELENDIRICISI
	deniz_malzemesi.set_shader_parameter("kabartma", HaritaZemini.KABARTMA)
	deniz_malzemesi.set_shader_parameter("harita_boyutu", _dunya.boyut)
	_deniz.material = deniz_malzemesi
	add_child(_deniz)
	_deniz.draw.connect(func() -> void:
		_deniz.draw_rect(Rect2(Vector2.ZERO, _dunya.boyut).grow(_dunya.boyut.x * DENIZ_TASMASI), Color.WHITE))

	_zemin = HaritaZemini.new()
	_zemin.name = "Zemin"
	add_child(_zemin)
	_zemin.kur(_dunya.geometri, _dunya.boyut)
	_yerlesen_sahipler.resize(_dunya.bolge_listesi.size())

	grafigi_uygula()
	HaritaPaleti.temayi_uygula()
	_tema_renklerini_ver()
	_bolge_adi_esiklerini_hesapla()

	_cerceve_ekle("savas", SAVAS_RENGI, SAVAS_KALINLIGI)
	_cerceve_ekle("isgal", ISGAL_RENGI, ISGAL_KALINLIGI)
	_cerceve_ekle("oyuncu", OYUNCU_RENGI, OYUNCU_KALINLIGI)
	_cerceve_ekle("secili_ulke", SECILI_ULKE_RENGI, SECILI_ULKE_KALINLIGI)
	_cerceve_ekle("secili_bolge", SECIM_RENGI, SECIM_KALINLIGI)

	_ticaret_katmani = TicaretKatmani.new()
	_ticaret_katmani.name = "TicaretKatmani"
	add_child(_ticaret_katmani)
	_ticaret_katmani.kur(_dunya, _oyun)

	# 3B birlik modelleri kartların ve adların altında kalır ki bilgi hep okunsun.
	_model_katmani = ModelKatmani.new()
	_model_katmani.name = "ModelKatmani"
	add_child(_model_katmani)
	_model_katmani.kur(_dunya, _oyun)

	_ust_katman = Node2D.new()
	_ust_katman.name = "UstKatman"
	# Simgeler ve bayraklar asıl boyutlarından küçük çizilir; mipmap'le pürüzsüz küçülürler.
	_ust_katman.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_ust_katman)
	_yol_katmani = _alt_katman_ekle(_yol_katmanini_ciz)
	_yazi_katmani = _alt_katman_ekle(_yazi_katmanini_ciz)
	_hareket_katmani = _alt_katman_ekle(_hareket_katmanini_ciz)

	# Filolar adların ve tümen kartlarının üstünde çizilir (bkz. FiloKatmani).
	_filo_katmani = FiloKatmani.new()
	_filo_katmani.name = "FiloKatmani"
	add_child(_filo_katmani)
	_filo_katmani.kur(_dunya, _oyun)
	_filo_katmani.modeller = _model_katmani

	yenile()


## Kamera kaydığında ya da yakınlığı değiştiğinde çağrılır.
func gorunumu_ayarla(merkez: Vector2, yakinlik: float, ekran: Vector2) -> void:
	_merkez = merkez
	_ekran = ekran
	var yeni_yakinlik: float = maxf(yakinlik, 0.01)
	if not is_equal_approx(yeni_yakinlik, _yakinlik):
		_yakinlik = yeni_yakinlik
		_yakinligi_yay()
	if _ticaret_katmani != null:
		var gorunen: Rect2 = _gorunen_alan()
		_ticaret_katmani.gorunumu_ayarla(gorunen, _yakinlik)
		_filo_katmani.gorunumu_ayarla(gorunen, _yakinlik)
		_model_katmani.gorunumu_ayarla(_merkez, _yakinlik, _ekran, gorunen)
	_ust_katmani_yenile()


## Yeni yakınlığı gölgelendiricilere bildirir; çizgi kalınlıkları ekranda sabit kalır.
func _yakinligi_yay() -> void:
	_zemin.yakinligi_ayarla(_yakinlik)
	(_deniz.material as ShaderMaterial).set_shader_parameter("yakinlik", _yakinlik)
	for ad: String in _cerceveler:
		(_cerceveler[ad].material as ShaderMaterial).set_shader_parameter("yakinlik", _yakinlik)


## Seçili bölgeyi değiştirir. Seçimi kaldırmak için boş metin verilir.
func secimi_ayarla(bolge_id: String) -> void:
	_secili_bolge = bolge_id
	_cerceveleri_guncelle()
	_vurgulari_yaz()
	_ust_katmani_yenile()


## Birlik kartı açık olan bölgeyi verir: o bölgenin tümen kartı parlak bir halkayla çizilir.
## Seçim yoksa boş metin.
func birlik_secimini_ayarla(bolge_id: String) -> void:
	_secili_birlik_bolgesi = bolge_id
	_ust_katmani_yenile()


## Oyuncunun ülkesini belirgin bir çerçeveyle işaretler.
func oyuncuyu_ayarla(ulke_id: String) -> void:
	_oyuncu = ulke_id
	_ticaret_katmani.oyuncuyu_ayarla(ulke_id)
	_filo_katmani.oyuncuyu_ayarla(ulke_id)
	_cerceveleri_guncelle()
	if _mod != HaritaPaleti.Mod.SIYASI:
		_modu_yenile()
	sisi_yenile()


## Seçili bölgenin ülkesine kara ve deniz komşusu ülkeleri renkle vurgular ya da vurguyu kaldırır.
func komsulari_goster(acik: bool) -> void:
	_komsular_gorunur = acik
	_vurgulari_yaz()
	_ust_katmani_yenile()


## Oyuncunun gördüğü bölgeler değişince (Oyun.gorunurluk_degisti) çağrılır: sisli bölgeler
## koyulaşır, görünmeyen bölgelerdeki yabancı tümenler çizilmez olur.
func sisi_yenile() -> void:
	_filo_katmani.yenile()
	for bolge: Bolge in _dunya.bolge_listesi:
		_zemin.sisi_yaz(bolge.sira, not _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id))
	_zemin.uygula()
	_ust_katmani_yenile()


func _process(delta: float) -> void:
	if _animasyon_suruyor:
		# Hâlâ süren animasyon, çizilirken bayrağı yeniden kaldırır.
		_animasyon_suruyor = false
		_yol_katmani.queue_redraw()
		_hareket_katmani.queue_redraw()
	if not _parlamalar.is_empty():
		_parlamalari_ilerlet()
	# Dalgalar yalnızca oyun akarken kıpırdar: dururken ekran yeniden çizilmez ve işlemci
	# dinlenir (bkz. main.gd, _guc_modunu_guncelle).
	if _deniz != null and not Zaman.durdu and not Zaman.kilitli and not Ayarlar.animasyonlar_azaltilmis \
			and not Ayarlar.grafik_dusuk:
		_dalga_zamani = fmod(_dalga_zamani + delta, 3600.0)
		(_deniz.material as ShaderMaterial).set_shader_parameter("zaman", _dalga_zamani)


## Seçili harita temasını uygular: ülke ve deniz renkleri, kâğıt dokusu (bkz. HaritaPaleti).
func temayi_uygula() -> void:
	HaritaPaleti.temayi_uygula()
	OzgunModeller.renkleri_unut()
	_tema_renklerini_ver()
	yenile()


func _tema_renklerini_ver() -> void:
	var deniz: Dictionary = HaritaPaleti.tema()["deniz"]
	var malzeme: ShaderMaterial = _deniz.material
	malzeme.set_shader_parameter("derin_renk", Color(str(deniz["derin"])))
	# Harita dışı da açık deniz rengindedir.
	RenderingServer.set_default_clear_color(Color(str(deniz["derin"])))
	malzeme.set_shader_parameter("orta_renk", Color(str(deniz["orta"])))
	malzeme.set_shader_parameter("kiyi_renk", Color(str(deniz["kiyi"])))
	zemin_temasini_ver(_zemin)


## Temanın kâğıt dokusunu, göl, nehir ve kıyı renklerini bir zemine verir (oyun tekrarının zemini de
## aynı temayı kullanır). Su renkleri temanın denizinden türetilir.
static func zemin_temasini_ver(zemin: HaritaZemini) -> void:
	var tema: Dictionary = HaritaPaleti.tema()
	var orta: Color = Color(str(tema["deniz"]["orta"]))
	var kiyi: Color = Color(str(tema["deniz"]["kiyi"]))
	zemin.temayi_ayarla(float(tema["kagit_gucu"]), orta.lerp(kiyi, 0.55), Color(kiyi.lightened(0.18), 0.85),
			Color(Color(str(tema["deniz"]["derin"])).darkened(0.25), 0.9))


## "Grafik: Yüksek / Düşük" ayarını gölgelendiricilere uygular (açılışta ve ayar değişince).
func grafigi_uygula() -> void:
	_zemin.ayrintiyi_ayarla(not Ayarlar.grafik_dusuk)
	(_deniz.material as ShaderMaterial).set_shader_parameter("ayrinti", 0.0 if Ayarlar.grafik_dusuk else 1.0)
	if _ticaret_katmani != null:
		_ticaret_katmani.grafigi_uygula()


## "3B modeller" ayarı değişti.
func modelleri_uygula() -> void:
	_model_katmani.guncelle()
	_ust_katmani_yenile()
	_filo_katmani.yenile()


## Oyun tekrarı sürerken haritanın kendi zemini, çerçeveleri ve üstündeki tümen, filo, model, ticaret,
## yazı katmanları gizlenir (tekrar kendi zeminini çizer; deniz görünür kalır).
func tekrar_modu(acik: bool) -> void:
	for katman: CanvasItem in [_zemin, _ust_katman, _filo_katmani, _model_katmani, _ticaret_katmani]:
		katman.visible = not acik
	for ad: String in _cerceveler:
		_cerceveler[ad].visible = not acik


## Animasyonlar şu an oynatılsın mı? Ayarlarda azaltılmışsa ya da oyun en yüksek hızda
## akarken oynatılmaz (simülasyonu yavaşlatmasın, göz yormasın).
func _animasyon_acik() -> bool:
	if Ayarlar.animasyonlar_azaltilmis:
		return false
	return not (Zaman.hiz >= Zaman.hiz_sayisi() and not Zaman.durdu)


## Ele geçirilen bölgeyi kısa bir parlamayla vurgular (Oyun.bolge_el_degistirdi). Oyuncunun
## görmediği bölgede ya da animasyonlar kapalıyken bir şey yapmaz.
func parlat(bolge_id: String) -> void:
	if _oyun == null or not _animasyon_acik() or not _dunya.bolgeler.has(bolge_id) \
			or not _oyun.oyuncu_bolgeyi_goruyor_mu(bolge_id):
		return
	_parlamalar[bolge_id] = Time.get_ticks_msec()


## Parlayan bölgelerin rengi beyaza yakın başlar, kendi rengine iner.
func _parlamalari_ilerlet() -> void:
	var simdi: int = Time.get_ticks_msec()
	for bolge_id: String in _parlamalar.keys():
		var t: float = float(simdi - _parlamalar[bolge_id]) / PARLAMA_SURESI_MS
		var bolge: Bolge = _dunya.bolgeler[bolge_id]
		var renk: Color = _bolge_dolgu_rengi(bolge)
		if t >= 1.0:
			_parlamalar.erase(bolge_id)
		else:
			renk = renk.lerp(Color.WHITE, PARLAMA_OPAKLIGI * (1.0 - t))
		_zemin.rengi_yaz(bolge.sira, renk)
	_zemin.uygula()


## Bölgenin üstünde yükselip solan kısa bir yazı (ör. "+ Dedeağaç").
func yazi_efekti(bolge_id: String, metin: String, renk: Color) -> void:
	_efekt_ekle({"tur": "yazi", "bolge_id": bolge_id, "metin": metin, "renk": renk})


## Bölgenin ortasından genişleyen bir halka.
func halka_efekti(bolge_id: String, renk: Color) -> void:
	_efekt_ekle({"tur": "halka", "bolge_id": bolge_id, "renk": renk})


func _efekt_ekle(efekt: Dictionary) -> void:
	if _oyun == null or not _animasyon_acik() or not _dunya.bolgeler.has(efekt["bolge_id"]) \
			or not _oyun.oyuncu_bolgeyi_goruyor_mu(efekt["bolge_id"]):
		return
	efekt["bas"] = Time.get_ticks_msec()
	_efektler.append(efekt)
	_animasyon_suruyor = true
	_ust_katmani_yenile()


func _efektleri_ciz(olcek: float) -> void:
	var simdi: int = Time.get_ticks_msec()
	var gorunen: Rect2 = _gorunen_alan()
	for efekt: Dictionary in _efektler.duplicate():
		var yazi: bool = efekt["tur"] == "yazi"
		var t: float = float(simdi - int(efekt["bas"])) / float(YAZI_EFEKTI_SURESI_MS if yazi else HALKA_SURESI_MS)
		if t >= 1.0:
			_efektler.erase(efekt)
			continue
		_animasyon_suruyor = true
		var merkez: Vector2 = _dunya.bolgeler[efekt["bolge_id"]].etiket
		if not gorunen.has_point(merkez):
			continue
		var renk: Color = efekt["renk"]
		_cizim.draw_set_transform(merkez, 0.0, Vector2(olcek, olcek))
		if yazi:
			# Hızlı belirir, yavaşça yükselir, son üçte birde solar.
			var opaklik: float = clampf(t * 8.0, 0.0, 1.0) * clampf((1.0 - t) * 3.0, 0.0, 1.0)
			var metin: String = efekt["metin"]
			var genislik: float = _kalin_yazi_tipi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, YAZI_EFEKTI_BOYUTU).x
			var konum: Vector2 = Vector2(-genislik * 0.5, -40.0 - YAZI_EFEKTI_YUKSELMESI * ease(t, 0.4))
			_cizim.draw_string_outline(_kalin_yazi_tipi, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
					YAZI_EFEKTI_BOYUTU, 7, Color(YAZI_KENAR_RENGI, YAZI_KENAR_RENGI.a * opaklik))
			_cizim.draw_string(_kalin_yazi_tipi, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
					YAZI_EFEKTI_BOYUTU, Color(renk, opaklik))
		else:
			var yaricap: float = HALKA_YARICAPI * ease(t, 0.5)
			_cizim.draw_arc(Vector2.ZERO, yaricap, 0.0, TAU, 48, Color(renk, 1.0 - t), HALKA_KALINLIGI * (1.0 - t * 0.6), true)
	_cizim.draw_set_transform(Vector2.ZERO)


## Tümenler hareket edince ya da güçleri değişince çağrılır.
func birlikleri_yenile() -> void:
	_ust_katmani_yenile()


## Bir bölgede isyan çıkınca, bastırılınca ya da bölge kopunca çağrılır.
func isyanlari_yenile() -> void:
	_ust_katmani_yenile()


## Savaş ilan edilince ya da barış yapılınca çağrılır; savaştaki ülkelerin kırmızı
## çerçevesini günceller.
func savaslari_yenile() -> void:
	_cerceveleri_guncelle()
	if _mod == HaritaPaleti.Mod.DIPLOMASI:
		_modu_yenile()
	_ust_katmani_yenile()


## Her oyun günü başında çağrılır: son işgal cezası günü içinde ele geçirilmiş, hâlâ ev
## sahibine dönmemiş bölgeleri turuncu bir çerçeveyle işaretler (bkz. Oyun.bolge_isgal_altinda_mi).
func isgalleri_yenile(su_anki_saat: int) -> void:
	var isgalliler: Dictionary[String, bool] = {}
	for bolge: Bolge in _dunya.bolge_listesi:
		if _oyun.bolge_isgal_altinda_mi(bolge, su_anki_saat):
			isgalliler[bolge.id] = true

	var siralar: Dictionary[int, bool] = {}
	for bolge_id: String in isgalliler:
		for i: int in _dunya.geometri.bolge_sinirlari[_dunya.bolgeler[bolge_id].sira]:
			siralar[i] = true
	_cerceveyi_ciz("isgal", PackedInt32Array(siralar.keys()))
	# Sanayi her gün değişebilir (fabrika bitti, işgal cezası doldu).
	if _mod == HaritaPaleti.Mod.EKONOMI:
		_modu_yenile()
	_ust_katmani_yenile()


## Bölgelerin sahipliği değiştiğinde (ya da renkler başka bir nedenle eskidiğinde) haritayı günceller.
## Ağlar değişmez: renkler ve sahipler durum dokusuna yazılır, sınırların türünü gölgelendirici bulur.
func yenile() -> void:
	if _mod == HaritaPaleti.Mod.EKONOMI:
		_sanayi_oranlarini_hesapla()
	for bolge: Bolge in _dunya.bolge_listesi:
		_zemin.sahibi_yaz(bolge.sira, HaritaPaleti.ulke_numarasi(bolge.sahip))
	_renkleri_yaz()
	_ulke_adlarini_yerlestir()
	_cerceveleri_guncelle()
	_vurgulari_yaz()
	_ust_katmani_yenile()


func _ust_katmani_yenile() -> void:
	if _ust_katman == null:
		return
	_ozet_eski = true
	for katman: Node2D in [_ust_katman, _yol_katmani, _yazi_katmani, _hareket_katmani]:
		katman.queue_redraw()


func _alt_katman_ekle(cizen: Callable) -> Node2D:
	var katman: Node2D = Node2D.new()
	_ust_katman.add_child(katman)
	katman.draw.connect(cizen)
	return katman


# --- Dolgular --------------------------------------------------------------

## Bütün bölgelerin rengini harita moduna göre yeniden yazar. Ekonomi modu dışında renk yalnızca
## sahibe bağlıdır; ülke başına bir kez hesaplanır.
func _renkleri_yaz() -> void:
	var ulke_renkleri: Dictionary[String, Color] = {}
	for bolge: Bolge in _dunya.bolge_listesi:
		if _mod == HaritaPaleti.Mod.EKONOMI:
			_zemin.rengi_yaz(bolge.sira, _bolge_dolgu_rengi(bolge))
			continue
		if not ulke_renkleri.has(bolge.sahip):
			ulke_renkleri[bolge.sahip] = _bolge_dolgu_rengi(bolge)
		_zemin.rengi_yaz(bolge.sira, ulke_renkleri[bolge.sahip])
	_zemin.uygula()


## Bölgenin dolgu rengi harita moduna göre: siyasi modda sahibinin rengi, diplomasi modunda
## sahibinin oyuncuyla ilişkisi, ekonomi modunda sanayisi. Savaş sisini gölgelendirici ekler.
func _bolge_dolgu_rengi(bolge: Bolge) -> Color:
	var sahip: String = bolge.sahip
	var renk: Color = ulke_rengi(_dunya.ulkeler[sahip])
	match _mod:
		HaritaPaleti.Mod.DIPLOMASI:
			if sahip == _oyuncu:
				renk = HaritaPaleti.BEN_RENGI
			elif _oyuncu != "" and _oyun.savasta_mi(_oyuncu, sahip):
				renk = HaritaPaleti.DUSMAN_RENGI
			elif _oyuncu != "" and _oyun.diplomasi.muttefik_mi(_oyuncu, sahip):
				renk = HaritaPaleti.MUTTEFIK_RENGI
			elif _oyuncu != "" and _oyun.diplomasi.pakt_var_mi(_oyuncu, sahip):
				renk = HaritaPaleti.PAKT_RENGI
			else:
				renk = HaritaPaleti.TARAFSIZ_RENGI
		HaritaPaleti.Mod.EKONOMI:
			renk = HaritaPaleti.ekonomi_rengi(_sanayi_oranlari.get(bolge.id, 0.0))
		HaritaPaleti.Mod.TICARET:
			renk = renk.lerp(HaritaPaleti.TARAFSIZ_RENGI, HaritaPaleti.TICARET_SOLUKLUGU) \
					.darkened(HaritaPaleti.TICARET_KOYULUGU)
	if _oyun != null and not _oyun.seferde_mi(sahip):
		return renk.lerp(HaritaPaleti.TARAFSIZ_RENGI, HaritaPaleti.SEFER_DISI_SOLUKLUGU) \
				.darkened(HaritaPaleti.SEFER_DISI_KOYULUGU)
	return renk


## Harita modunu değiştirir (bkz. HaritaPaleti.Mod).
func modu_ayarla(yeni_mod: HaritaPaleti.Mod) -> void:
	_mod = yeni_mod
	_ticaret_katmani.modu_ayarla(yeni_mod)
	_modu_yenile()


func mod() -> HaritaPaleti.Mod:
	return _mod


## Filolar değişince (kuruldu, yürüdü, çarpıştı) çağrılır.
func filolari_yenile() -> void:
	_filo_katmani.yenile()


## Filo kartı açık olan kıyı bölgesi (kartı altın halkayla çizilir); seçim yoksa boş.
func filo_secimini_ayarla(bolge_id: String) -> void:
	_filo_katmani.secimi_ayarla(bolge_id)


## Dokunulan noktadaki oyuncu filo kartının bölgesi (bkz. FiloKatmani.filo_bul); yoksa boş.
func filo_bul(nokta: Vector2) -> String:
	return _filo_katmani.filo_bul(nokta)


## Paktlar ya da ittifaklar değişince çağrılır: Diplomasi modundaysa renkler yenilenir.
func diplomasiyi_yenile() -> void:
	if _mod == HaritaPaleti.Mod.DIPLOMASI:
		_modu_yenile()


## Ticaret anlaşmaları, rotaları, limanlar ya da geçit sahipleri değişince çağrılır.
func ticareti_yenile() -> void:
	_ticaret_katmani.yenile()


## Ticaret modunda dokunulan noktadaki geçidin id'si (bkz. TicaretKatmani.gecit_bul); yoksa boş.
func gecit_bul(nokta: Vector2) -> String:
	return _ticaret_katmani.gecit_bul(nokta) if _mod == HaritaPaleti.Mod.TICARET else ""


## Diplomasi ve ekonomi modlarında renkler oyun durumuna bağlıdır; durum değişince çağrılır.
func _modu_yenile() -> void:
	if _mod == HaritaPaleti.Mod.EKONOMI:
		_sanayi_oranlarini_hesapla()
	_renkleri_yaz()
	_ust_katmani_yenile()


## Ekonomi modu için her bölgenin sanayisini en sanayili bölgeye oranlar. Logaritmik ölçek:
## az sanayili bölgeler arasındaki fark da görünsün.
func _sanayi_oranlarini_hesapla() -> void:
	_sanayi_oranlari = {}
	if _oyun == null:
		return
	var saat: int = Zaman.toplam_saat
	var en_cok: float = 0.0
	var sanayiler: Dictionary[String, float] = {}
	for bolge: Bolge in _dunya.bolge_listesi:
		var sanayi: float = maxf(_oyun.bolge_sanayisi(bolge, saat), 0.0)
		sanayiler[bolge.id] = sanayi
		en_cok = maxf(en_cok, sanayi)
	var bolen: float = log(1.0 + en_cok)
	for bolge_id: String in sanayiler:
		_sanayi_oranlari[bolge_id] = log(1.0 + sanayiler[bolge_id]) / bolen if bolen > 0.0 else 0.0


## Seçili bölgenin dolgusunu aydınlatır; "Komşu ülkeler" açıkken onun ülkesine kara ve deniz komşusu
## ülkeleri de işaretler.
func _vurgulari_yaz() -> void:
	var vurgular: Dictionary[String, HaritaZemini.Vurgu] = {}
	var secili: Bolge = _dunya.bolgeler.get(_secili_bolge)
	if _komsular_gorunur and secili != null:
		var komsular: Dictionary[String, Array] = _dunya.komsu_ulkeler(secili.sahip)
		for ulke_id: String in komsular["kara"]:
			vurgular[ulke_id] = HaritaZemini.Vurgu.KARA_KOMSUSU
		for ulke_id: String in komsular["deniz"]:
			vurgular[ulke_id] = HaritaZemini.Vurgu.DENIZ_KOMSUSU
	for bolge: Bolge in _dunya.bolge_listesi:
		_zemin.vurguyu_yaz(bolge.sira, vurgular.get(bolge.sahip, HaritaZemini.Vurgu.YOK))
	if secili != null:
		_zemin.vurguyu_yaz(secili.sira, HaritaZemini.Vurgu.SECILI)
	_zemin.uygula()


## Bölge ayrıntılarının verilen yakınlıktaki görünürlüğü: uzaktan 0, yakından 1.
static func bolge_gorunurlugu(yakinlik: float) -> float:
	return smoothstep(BOLGE_BELIRME_BASI, BOLGE_BELIRME_SONU, yakinlik)


func _bolge_gorunurlugu() -> float:
	return bolge_gorunurlugu(_yakinlik)


# --- Çerçeveler ------------------------------------------------------------

func _cerceve_ekle(ad: String, renk: Color, kalinlik: float) -> void:
	var malzeme: ShaderMaterial = ShaderMaterial.new()
	malzeme.shader = CERCEVE_GOLGELENDIRICISI
	malzeme.set_shader_parameter("renk", renk)
	malzeme.set_shader_parameter("kalinlik", kalinlik)
	malzeme.set_shader_parameter("alt_renk", CERCEVE_ALT_RENGI)
	malzeme.set_shader_parameter("alt_pay", CERCEVE_ALT_PAYI)
	var dugum: MeshInstance2D = MeshInstance2D.new()
	dugum.name = "Cerceve_" + ad
	dugum.material = malzeme
	add_child(dugum)
	_cerceveler[ad] = dugum
	_cerceve_sinirlari[ad] = PackedInt32Array()


## Çerçeveye verilen sınırları çizdirir: çizgi ağının ilgili parçaları art arda dizilir (üçgen şeridi;
## bkz. Geometri). Sınırlar değişmediyse bir şey yapmaz.
func _cerceveyi_ciz(ad: String, sinir_siralari: PackedInt32Array) -> void:
	if _cerceve_sinirlari[ad] == sinir_siralari:
		return
	_cerceve_sinirlari[ad] = sinir_siralari
	var koseler: PackedVector2Array = PackedVector2Array()
	var yonler: PackedVector2Array = PackedVector2Array()
	var bilgiler: PackedByteArray = PackedByteArray()
	var kutu: Rect2 = Rect2()
	for i: int in sinir_siralari:
		var sinir: Sinir = _dunya.sinirlar[i]
		var ag: Dictionary = _dunya.geometri.yakin["kiyi" if sinir.kiyi_mi() else "kara_siniri"][sinir.parca]
		koseler.append_array((ag["kose"] as PackedVector2Array).slice(sinir.ilk, sinir.ilk + sinir.adet))
		yonler.append_array((ag["yon"] as PackedVector2Array).slice(sinir.ilk, sinir.ilk + sinir.adet))
		bilgiler.append_array((ag["bilgi"] as PackedByteArray).slice(sinir.ilk * 4, (sinir.ilk + sinir.adet) * 4))
	var dugum: MeshInstance2D = _cerceveler[ad]
	dugum.mesh = HaritaZemini.ag_kur(koseler, yonler, bilgiler)
	if dugum.mesh != null:
		var alan: AABB = dugum.mesh.get_aabb()
		kutu = Rect2(alan.position.x, alan.position.y, alan.size.x, alan.size.y).grow(HaritaZemini.PARCA_PAYI)
	RenderingServer.canvas_item_set_custom_rect(dugum.get_canvas_item(), dugum.mesh != null, kutu)


## Verilen ülkelerin birlikte oluşturduğu toprağın dış sınırları (aralarındaki sınırlar hariç).
func _dis_sinirlar(ulke_idleri: Array) -> PackedInt32Array:
	var kume: Dictionary[String, bool] = {}
	for ulke_id: String in ulke_idleri:
		kume[ulke_id] = true
	var sonuc: PackedInt32Array = PackedInt32Array()
	for ulke_id: String in kume:
		for bolge: Bolge in _dunya.ulkenin_bolgeleri(ulke_id):
			for i: int in _dunya.geometri.bolge_sinirlari[bolge.sira]:
				var sinir: Sinir = _dunya.sinirlar[i]
				var karsi: int = sinir.b_sira if sinir.a_sira == bolge.sira else sinir.a_sira
				if karsi < 0 or not kume.has(_dunya.bolge_listesi[karsi].sahip):
					sonuc.append(i)
	return sonuc


## Seçili bölgenin, onun ülkesinin, oyuncunun ülkesinin ve savaştığı ülkelerin çerçevelerini günceller.
func _cerceveleri_guncelle() -> void:
	var secili: Bolge = _dunya.bolgeler.get(_secili_bolge)
	var bolge_sinirlari: PackedInt32Array = PackedInt32Array()
	if secili != null:
		bolge_sinirlari = _dunya.geometri.bolge_sinirlari[secili.sira]
	_cerceveyi_ciz("secili_bolge", bolge_sinirlari)
	_cerceveyi_ciz("secili_ulke", _dis_sinirlar([secili.sahip] if secili != null else []))
	_cerceveyi_ciz("oyuncu", _dis_sinirlar([_oyuncu] if _oyuncu != "" else []))
	var savastakiler: Array = []
	if _oyuncu != "":
		for ulke: Ulke in _dunya.ulke_listesi:
			if ulke.id != _oyuncu and _oyun.savasta_mi(_oyuncu, ulke.id):
				savastakiler.append(ulke.id)
	_cerceveyi_ciz("savas", _dis_sinirlar(savastakiler))


# --- Üst katman ------------------------------------------------------------

## Ekranda görünen alan (kenardaki yazılar için biraz payla), harita biriminde.
func _gorunen_alan() -> Rect2:
	var olcek: float = 1.0 / _yakinlik
	return Rect2(_merkez - _ekran * 0.5 * olcek, _ekran * olcek).grow(GORUNUM_PAYI * olcek)


## Yürüyüş yolları, yükselen yazılar ve halkalar (hareketli).
func _yol_katmanini_ciz() -> void:
	if _dunya == null:
		return
	_cizim = _yol_katmani
	_yol_cizgilerini_ciz(1.0 / _yakinlik)
	if not _efektler.is_empty():
		_efektleri_ciz(1.0 / _yakinlik)


## Ülke ve bölge adları, şehir işaretleri, duran tümen kartları.
func _yazi_katmanini_ciz() -> void:
	if _dunya == null:
		return
	_ozetleri_hazirla()
	_cizim = _yazi_katmani
	var olcek: float = 1.0 / _yakinlik
	var gorunen: Rect2 = _gorunen_alan()
	_ulke_adlarini_ciz(gorunen, olcek)
	_bolge_adlarini_ciz(gorunen, olcek, _kutu_alanlari)
	_birlikleri_ciz(olcek, _ozetler, _kutu_yerleri)


## Muharebe işaretleri, yürüyen tümen kartları ve 3B modeller (hareketli).
func _hareket_katmanini_ciz() -> void:
	if _dunya == null:
		return
	_ozetleri_hazirla()
	_cizim = _hareket_katmani
	var olcek: float = 1.0 / _yakinlik
	var gorunen: Rect2 = _gorunen_alan()
	for bolge_id: String in _ozetler:
		if (_ozetler[bolge_id]["sahipler"] as Dictionary).size() > 1:
			var bolge: Bolge = _dunya.bolgeler[bolge_id]
			_cizim.draw_set_transform(bolge.etiket, 0.0, Vector2(olcek, olcek))
			_muharebe_isareti_ciz(_kutu_yerleri.get(bolge_id, BIRLIK_KONUM_PAYI), _ozetler[bolge_id], bolge)
	_yuruyenleri_ciz(gorunen, olcek)
	_modelleri_yerlestir(gorunen, _ozetler, _kutu_yerleri)


## Tümen özetlerini ve kartların yerini bir kez hesaplar. Bölge adları kartlara çarpıyorsa yazılmaz
## (tümen bilgisi bölge adından önemlidir; ad yakınlaşınca yine görünür).
func _ozetleri_hazirla() -> void:
	if not _ozet_eski:
		return
	_ozet_eski = false
	var gorunen: Rect2 = _gorunen_alan()
	_kutu_alanlari = []
	_ozetler = _birlik_ozetleri(gorunen)
	_kutu_yerleri = _birlik_kutularini_yerlestir(_ozetler, _kutu_alanlari)
	_binalar = _bina_yerleri(gorunen)


## Tümen kartlarının üstünde duracak 3B modelleri bildirir (bkz. ModelKatmani).
func _modelleri_yerlestir(gorunen: Rect2, ozetler: Dictionary[String, Dictionary],
		kutu_yerleri: Dictionary[String, Vector2]) -> void:
	var yerler: Array[Dictionary] = []
	if _model_katmani.acik_mi():
		for bolge_id: String in ozetler:
			var ozet: Dictionary = ozetler[bolge_id]
			var taban: Vector2 = kutu_yerleri.get(bolge_id, BIRLIK_KONUM_PAYI) + MODEL_PAYI
			var sahipler: Array = (ozet["sahipler"] as Dictionary).keys()
			if sahipler.size() > 1:
				# Muharebe: bölgenin sahibi sağda, karşısındaki en güçlü taraf solda; yüz yüze.
				var savunan: String = _dunya.bolgeler[bolge_id].sahip
				sahipler.sort_custom(func(a: String, b: String) -> bool:
					return float(ozet["sahipler"][a]) > float(ozet["sahipler"][b]))
				var sag: String = savunan if sahipler.has(savunan) else str(sahipler[0])
				sahipler.erase(sag)
				_modelleri_diz(yerler, ozet, str(sahipler[0]), _dunya.bolgeler[bolge_id].etiket,
						taban, ModelKatmani.DURUS_ACISI * 0.3, 1, false, true, -MODEL_MUHAREBE_PAYI)
				_modelleri_diz(yerler, ozet, sag, _dunya.bolgeler[bolge_id].etiket,
						taban, PI - ModelKatmani.DURUS_ACISI * 0.3, 1, false, true, MODEL_MUHAREBE_PAYI)
			else:
				_modelleri_diz(yerler, ozet, ozet["baskin"], _dunya.bolgeler[bolge_id].etiket, taban,
						ModelKatmani.DURUS_ACISI, BirlikTurleri.SIRA.size(), false, false)
		for anahtar: String in _yuruyen_ozetler:
			var ozet: Dictionary = _yuruyen_ozetler[anahtar]
			if ozet.has("konum") and gorunen.has_point(ozet["konum"]):
				_modelleri_diz(yerler, ozet, ozet["baskin"], ozet["konum"], MODEL_PAYI, ozet["aci"], 1, true, false)
	_model_katmani.karayi_ayarla(yerler, _binalar)


## Görünen bölgelerin binaları: kale, başkent, özgün bina, fabrika, liman sırasıyla yan yana (TASARIM 10d-1).
func _bina_yerleri(gorunen: Rect2) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	if not _model_katmani.acik_mi():
		return sonuc
	var filolu: Dictionary[String, bool] = {}
	for filo: Filo in _oyun.donanma.filolar:
		if not filo.yuruyor_mu():
			filolu[filo.bolge_id] = true
	for bolge: Bolge in _dunya.bolge_listesi:
		if not gorunen.has_point(bolge.etiket):
			continue
		var gorunur: bool = _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id)
		var turler: Array[String] = []
		if bolge.tahkimat > 0 and gorunur:
			turler.append("kale_%d" % clampi(bolge.tahkimat, 1, 3))
		if bolge.baskent:
			turler.append("baskent")
		if bolge.ozgun_bina != "":
			turler.append("%s%s:%d" % [ModelKatmani.OZGUN_BINA, bolge.ozgun_bina, bolge.ozgun_seviye])
		if bolge.fabrika_sanayisi > 0.0 and gorunur:
			turler.append("fabrika")
		if bolge.liman > 0:
			turler.append("liman")
		if turler.is_empty():
			continue
		var renk: Color = ulke_rengi(_dunya.ulkeler[bolge.sahip])
		var pay: float = BINA_PAYI + (YILDIZ_YARICAPI if bolge.baskent else 0.0) \
				+ (BINA_FILO_PAYI if filolu.has(bolge.id) else 0.0)
		var en: float = 0.0
		for tur: String in turler:
			en += OZGUN_BINA_GENISLIGI if tur.begins_with(ModelKatmani.OZGUN_BINA) else BINA_ARALIGI * BINA_OLCEGI
		var x: float = -en * 0.5
		for tur: String in turler:
			var ozgun: bool = tur.begins_with(ModelKatmani.OZGUN_BINA)
			var genislik: float = OZGUN_BINA_GENISLIGI if ozgun else BINA_ARALIGI * BINA_OLCEGI
			var olcek: float = OZGUN_BINA_OLCEGI if ozgun else BINA_OLCEGI
			sonuc.append({"tur": tur, "konum": bolge.etiket, "renk": renk, "aci": BINA_ACISI,
				"olcek": olcek, "kayma": Vector2(0.0, pay), "yan": (x + genislik * 0.5) / olcek})
			x += genislik
	return sonuc


## Bir ülkenin özetteki türlerinden `azami` tanesini yan yana dizer: önce özgün birimi, sonra en
## kalabalık türler.
func _modelleri_diz(yerler: Array[Dictionary], ozet: Dictionary, sahip: String, konum: Vector2, kayma: Vector2,
		aci: float, azami: int, yuruyor: bool, ates: bool, yan: float = 0.0) -> void:
	var sayilar: Dictionary = (ozet["turler"] as Dictionary).get(sahip, {})
	var turler: Array = sayilar.keys()
	turler.sort_custom(func(a: String, b: String) -> bool:
		var a_ozgun: bool = a.begins_with(ModelKatmani.OZGUN_BIRIM)
		return a_ozgun if a_ozgun != b.begins_with(ModelKatmani.OZGUN_BIRIM) else int(sayilar[a]) > int(sayilar[b]))
	turler = turler.slice(0, azami)
	var ulke: Ulke = _dunya.ulkeler.get(sahip)
	var renk: Color = ulke_rengi(ulke) if ulke != null else Color.GRAY
	for i: int in turler.size():
		yerler.append({"tur": turler[i], "yedek": Ozgun.birim_turu(sahip), "konum": konum, "renk": renk, "aci": aci,
				"yuruyor": yuruyor, "ates": ates, "kayma": kayma,
				"yan": yan + (i - (turler.size() - 1) * 0.5) * MODEL_ARALIGI})


## Her ülkenin adının yerini, açısını ve boyunu bulur (sahiplik her değiştiğinde).
##
## Ad, ülkenin en büyük kara parçasına (kara komşuluğuyla birbirine bağlı bölgelerin en geniş
## öbeği) yazılır. Parçanın ağırlık merkezi ve ikinci momentlerinden uzun ekseni bulunur; ad
## bu eksen boyunca döner ve parçayı eşdeğer bir elips sayarak o yöne sığacak boyda yazılır.
## Toprağı değişmeyen ülkenin yerleşimi yeniden hesaplanmaz.
func _ulke_adlarini_yerlestir() -> void:
	var degisenler: Dictionary[String, bool] = {}
	for bolge: Bolge in _dunya.bolge_listesi:
		if _yerlesen_sahipler[bolge.sira] != bolge.sahip:
			degisenler[_yerlesen_sahipler[bolge.sira]] = true
			degisenler[bolge.sahip] = true
			_yerlesen_sahipler[bolge.sira] = bolge.sahip
	for ulke_id: String in degisenler:
		var ulke: Ulke = _dunya.ulkeler.get(ulke_id)
		var bolgeler: Array[Bolge] = _dunya.ulkenin_bolgeleri(ulke_id)
		_ad_onbellegi[ulke_id] = {} if ulke == null or bolgeler.is_empty() \
				else _ad_yerlesimi(ulke, _en_buyuk_kara_parcasi(bolgeler))
	_ulke_adlari = []
	for ulke_id: String in _ad_onbellegi:
		if not _ad_onbellegi[ulke_id].is_empty():
			_ulke_adlari.append(_ad_onbellegi[ulke_id])
	_ulke_adlari.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["alan"] > b["alan"])


## Bir ülkenin bölgelerinden, kara komşuluğuyla birbirine bağlı en geniş öbek.
func _en_buyuk_kara_parcasi(bolgeler: Array) -> Array[Bolge]:
	var kalan: Dictionary[String, Bolge] = {}
	for bolge: Bolge in bolgeler:
		kalan[bolge.id] = bolge
	var en_buyuk: Array[Bolge] = []
	var en_buyuk_alan: float = -1.0
	while not kalan.is_empty():
		var ilk: String = kalan.keys()[0]
		var obek: Array[Bolge] = [kalan[ilk]]
		kalan.erase(ilk)
		var alan: float = 0.0
		var i: int = 0
		while i < obek.size():
			alan += obek[i].alan
			for komsu: String in obek[i].kara_komsulari:
				if kalan.has(komsu):
					obek.append(kalan[komsu])
					kalan.erase(komsu)
			i += 1
		if alan > en_buyuk_alan:
			en_buyuk_alan = alan
			en_buyuk = obek
	return en_buyuk


## Kara parçasının (bölgelerinin önceden hesaplanmış momentlerinden) alanı, ağırlık merkezi ve ikinci
## momentleri; bunlardan adın merkezi, açısı ve boyu. Parça boşsa boş sözlük döner.
func _ad_yerlesimi(ulke: Ulke, parca: Array[Bolge]) -> Dictionary:
	var m: PackedFloat64Array = _dunya.geometri.momentler
	var s: float = 0.0
	var sx: float = 0.0
	var sy: float = 0.0
	var sxx: float = 0.0
	var syy: float = 0.0
	var sxy: float = 0.0
	for bolge: Bolge in parca:
		var k: int = bolge.sira * Geometri.MOMENT_SAYISI
		s += m[k]
		sx += m[k + 1]
		sy += m[k + 2]
		sxx += m[k + 3]
		syy += m[k + 4]
		sxy += m[k + 5]
	if s <= 0.0:
		return {}
	var merkez: Vector2 = Vector2(sx / s, sy / s)
	var cxx: float = maxf(sxx / s - merkez.x * merkez.x, 0.0)
	var cyy: float = maxf(syy / s - merkez.y * merkez.y, 0.0)
	var cxy: float = sxy / s - merkez.x * merkez.y
	var yari_fark: float = sqrt((cxx - cyy) * (cxx - cyy) * 0.25 + cxy * cxy)
	# Düzgün bir dikdörtgende varyans uzunluk² / 12'dir: eşdeğer uzunluk ve kalınlık.
	var uzunluk: float = sqrt(12.0 * ((cxx + cyy) * 0.5 + yari_fark))
	var kalinlik: float = sqrt(12.0 * maxf((cxx + cyy) * 0.5 - yari_fark, 0.0))
	var eksen_acisi: float = 0.5 * atan2(2.0 * cxy, cxx - cyy)
	var egim: float = smoothstep(ULKE_ADI_EGIM_BASI, ULKE_ADI_EGIM_SONU, uzunluk / maxf(kalinlik, 0.001))
	var aci: float = clampf(eksen_acisi * egim, -ULKE_ADI_AZAMI_ACI, ULKE_ADI_AZAMI_ACI)

	# Yazının yönünde ve ona dik yönde parçanın (elips sayılarak) ne kadar yer verdiği.
	var fark: float = aci - eksen_acisi
	var yer: float = _elips_capi(uzunluk, kalinlik, fark)
	var dik_yer: float = _elips_capi(uzunluk, kalinlik, fark + PI * 0.5)
	# Ad tek satırda ya da (birden çok sözcükse) iki satırda yazılır; hangisi daha büyük
	# sığıyorsa o seçilir ("ÇİN HALK / CUMHURİYETİ").
	var en_iyi: Dictionary = {}
	for satirlar: PackedStringArray in _satir_secenekleri(Bicim.buyuk_harf(ulke.ad)):
		var genislikler: PackedFloat32Array = PackedFloat32Array()
		var genislik: float = 0.0
		for satir: String in satirlar:
			var g: float = _ad_yazi_tipi.get_string_size(satir, HORIZONTAL_ALIGNMENT_LEFT, -1.0,
					ULKE_ADI_TABAN_BOYUTU).x
			genislikler.append(g)
			genislik = maxf(genislik, g)
		var yukseklik: float = 1.0 + ULKE_ADI_SATIR_ARALIGI * (satirlar.size() - 1)
		var boy: float = minf(yer * ULKE_ADI_UZUNLUK_PAYI * ULKE_ADI_TABAN_BOYUTU / maxf(genislik, 1.0),
				dik_yer * ULKE_ADI_KALINLIK_PAYI / yukseklik)
		if en_iyi.is_empty() or boy > float(en_iyi["boy"]) * 1.1:
			en_iyi = {"satirlar": satirlar, "satir_genislikleri": genislikler, "genislik": genislik, "boy": boy}

	# Ağırlık merkezi parçanın dışına düşüyorsa (hilal biçimli ülkeler) en geniş bölgenin
	# etiket noktası kullanılır.
	var zemin_bolgesi: Bolge = null
	var en_genis: Bolge = parca[0]
	for bolge: Bolge in parca:
		if bolge.alan > en_genis.alan:
			en_genis = bolge
		if zemin_bolgesi == null and _bolge_noktayi_iceriyor_mu(bolge, merkez):
			zemin_bolgesi = bolge
	if zemin_bolgesi == null:
		zemin_bolgesi = en_genis
		merkez = en_genis.etiket

	# Elips yaklaşımı eğri ülkelerde (ör. İtalya) adı denize taşırabilir: adın orta çizgisi
	# boyunca birkaç nokta karada değilse ad küçültülür.
	var yon: Vector2 = Vector2.RIGHT.rotated(aci)
	var boy_son: float = en_iyi["boy"]
	for deneme: int in ULKE_ADI_SIGDIRMA_DENEMESI:
		var yari_uzunluk: float = float(en_iyi["genislik"]) * boy_son / ULKE_ADI_TABAN_BOYUTU * 0.5
		var hepsi_karada: bool = true
		for k: int in 7:
			var nokta: Vector2 = merkez + yon * yari_uzunluk * (float(k) / 3.0 - 1.0)
			if not _parca_noktayi_iceriyor_mu(parca, nokta):
				hepsi_karada = false
				break
		if hepsi_karada:
			break
		boy_son *= 0.82
	en_iyi["boy"] = boy_son
	en_iyi.merge({"ulke": ulke, "merkez": merkez, "aci": aci, "alan": s, "zemin": zemin_bolgesi.sira})
	return en_iyi


## Adın yazılabileceği satır düzenleri: tek satır ve (birden çok sözcükse) iki satırlık en
## dengeli bölünüş.
static func _satir_secenekleri(ad: String) -> Array[PackedStringArray]:
	var secenekler: Array[PackedStringArray] = [PackedStringArray([ad])]
	var sozcukler: PackedStringArray = ad.split(" ", false)
	if sozcukler.size() < 2:
		return secenekler
	var en_iyi: PackedStringArray = PackedStringArray()
	var en_iyi_fark: int = 1 << 30
	for i: int in range(1, sozcukler.size()):
		var ust: String = " ".join(sozcukler.slice(0, i))
		var alt: String = " ".join(sozcukler.slice(i))
		var fark: int = absi(ust.length() - alt.length())
		if fark < en_iyi_fark:
			en_iyi_fark = fark
			en_iyi = PackedStringArray([ust, alt])
	secenekler.append(en_iyi)
	return secenekler


static func _parca_noktayi_iceriyor_mu(parca: Array[Bolge], nokta: Vector2) -> bool:
	for bolge: Bolge in parca:
		if _bolge_noktayi_iceriyor_mu(bolge, nokta):
			return true
	return false


static func _bolge_noktayi_iceriyor_mu(bolge: Bolge, nokta: Vector2) -> bool:
	for cokgen: Cokgen in bolge.cokgenler:
		if cokgen.icinde_mi(nokta):
			return true
	return false


## Uzunluğu `uzunluk`, kalınlığı `kalinlik` olan elipsin, büyük ekseninden `aci` kadar dönük
## yöndeki çapı.
static func _elips_capi(uzunluk: float, kalinlik: float, aci: float) -> float:
	var a: float = maxf(uzunluk, 0.001)
	var b: float = maxf(kalinlik, 0.001)
	return 1.0 / sqrt(pow(cos(aci) / a, 2.0) + pow(sin(aci) / b, 2.0))


## Ülke adlarını yazar. Küçük ülkelerin adı ekranda okunacak boya gelince (yakınlaşınca)
## belirir. Bölge adları belirince ülke adları solar ve sonra kaybolur. Adlar üst üste binmez:
## büyük parçadan küçüğe yazılır, önceki bir ada çarpan ad atlanır. Oyuncunun ülkesinin adı
## her zaman yazılır.
func _ulke_adlarini_ciz(gorunen: Rect2, _olcek: float) -> void:
	var opaklik: float = ULKE_ADI_OPAKLIGI * lerpf(1.0, SOLUK_ULKE_ADI_OPAKLIGI, _bolge_gorunurlugu()) \
			* (1.0 - smoothstep(ULKE_ADI_KAYBOLMA_BASI, ULKE_ADI_KAYBOLMA_SONU, _yakinlik))
	if opaklik <= 0.0:
		return
	var dolu_alanlar: Array[PackedVector2Array] = []
	for yerlesim: Dictionary in _ulke_adlari:
		var merkez: Vector2 = yerlesim["merkez"]
		if not gorunen.has_point(merkez):
			continue
		var ulke: Ulke = yerlesim["ulke"]
		var zorunlu: bool = ulke.id == _oyuncu
		var ekran_boyu: float = float(yerlesim["boy"]) * _yakinlik
		if ekran_boyu < ASGARI_ULKE_ADI_EKRAN_BOYU:
			if not zorunlu:
				continue
			ekran_boyu = ASGARI_ULKE_ADI_EKRAN_BOYU
		ekran_boyu = minf(ekran_boyu, AZAMI_ULKE_ADI_EKRAN_BOYU)
		var olcu: float = ekran_boyu / ULKE_ADI_TABAN_BOYUTU
		var aci: float = yerlesim["aci"]
		var satirlar: PackedStringArray = yerlesim["satirlar"]
		var satir_sayisi: int = satirlar.size()
		# Adın ekranda kapladığı döndürülmüş dikdörtgen (yalnızca yakınlığa bağlı koordinatlarla).
		var yari: Vector2 = Vector2(float(yerlesim["genislik"]) * olcu * 0.5 + YAZI_ARALIGI,
				ekran_boyu * (0.42 + ULKE_ADI_SATIR_ARALIGI * 0.5 * (satir_sayisi - 1)) + YAZI_ARALIGI)
		var x: Vector2 = Vector2.RIGHT.rotated(aci) * yari.x
		var y: Vector2 = Vector2.DOWN.rotated(aci) * yari.y
		var orta: Vector2 = merkez * _yakinlik
		var alan: PackedVector2Array = PackedVector2Array([orta - x - y, orta + x - y, orta + x + y, orta - x + y])
		if not zorunlu:
			var carpiyor: bool = false
			for dolu: PackedVector2Array in dolu_alanlar:
				if _dortgenler_kesisiyor(dolu, alan):
					carpiyor = true
					break
			if carpiyor:
				continue
		dolu_alanlar.append(alan)
		var harita_olcusu: float = olcu / _yakinlik
		_cizim.draw_set_transform(merkez, aci, Vector2(harita_olcusu, harita_olcusu))
		var zemin_rengi: Color = Color(_zemin.gorunen_rengi(int(yerlesim["zemin"])), 1.0)
		var koyu_yazi: bool = zemin_rengi.get_luminance() > ULKE_ADI_PARLAKLIK_SINIRI
		var ad_rengi: Color = (ULKE_ADI_KOYU_RENGI if koyu_yazi else ULKE_ADI_ACIK_RENGI).lerp(zemin_rengi, ULKE_ADI_RENK_PAYI)
		var kenar_rengi: Color = ULKE_ADI_ACIK_RENGI if koyu_yazi else ULKE_ADI_KOYU_RENGI
		var genislikler: PackedFloat32Array = yerlesim["satir_genislikleri"]
		for i: int in satir_sayisi:
			var taban_y: float = ULKE_ADI_TABAN_BOYUTU * (0.35 + ULKE_ADI_SATIR_ARALIGI * (i - (satir_sayisi - 1) * 0.5))
			var yer: Vector2 = Vector2(-genislikler[i] * 0.5, taban_y)
			_cizim.draw_string_outline(_ad_yazi_tipi, yer, satirlar[i], HORIZONTAL_ALIGNMENT_LEFT, -1.0,
					ULKE_ADI_TABAN_BOYUTU, ULKE_ADI_KENAR_KALINLIGI, Color(kenar_rengi, ULKE_ADI_KENAR_OPAKLIGI * opaklik))
			_cizim.draw_string(_ad_yazi_tipi, yer, satirlar[i], HORIZONTAL_ALIGNMENT_LEFT, -1.0,
					ULKE_ADI_TABAN_BOYUTU, Color(ad_rengi, opaklik))


## İki dışbükey dörtgen (köşeleri sırayla) kesişiyor mu? Ayırıcı eksen sınaması.
static func _dortgenler_kesisiyor(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	for kume: PackedVector2Array in [a, b]:
		for i: int in 2:
			var eksen: Vector2 = (kume[i + 1] - kume[i]).orthogonal()
			var a_en_az: float = INF
			var a_en_cok: float = -INF
			var b_en_az: float = INF
			var b_en_cok: float = -INF
			for nokta: Vector2 in a:
				var d: float = nokta.dot(eksen)
				a_en_az = minf(a_en_az, d)
				a_en_cok = maxf(a_en_cok, d)
			for nokta: Vector2 in b:
				var d: float = nokta.dot(eksen)
				b_en_az = minf(b_en_az, d)
				b_en_cok = maxf(b_en_cok, d)
			if a_en_cok < b_en_az or b_en_cok < a_en_az:
				return false
	return true


## Her bölge adının hangi yakınlıktan sonra görüneceğini bir kez hesaplar.
##
## Ad şu iki koşul sağlanınca görünür: bölge ekranda adına yetecek kadar büyüktür ve ad,
## kendinden öncelikli (başkent ya da daha kalabalık) hiçbir bölgenin adına çarpmaz.
## Adların ekrandaki boyutu sabit olduğu için iki adın çarpışmayı bıraktığı yakınlık
## baştan bellidir; çizim sırasında yalnızca bu eşiğe bakılır.
func _bolge_adi_esiklerini_hesapla() -> void:
	var adet: int = _dunya.bolge_listesi.size()
	_bolge_adi_esigi = PackedFloat32Array()
	_bolge_adi_esigi.resize(adet)
	_bolge_adi_genisligi = PackedFloat32Array()
	_bolge_adi_genisligi.resize(adet)
	var yukseklikler: PackedFloat32Array = PackedFloat32Array()
	yukseklikler.resize(adet)

	var sira: Array[int] = []
	for i: int in adet:
		var bolge: Bolge = _dunya.bolge_listesi[i]
		var genislik: float = _yazi_tipi.get_string_size(bolge.ad, HORIZONTAL_ALIGNMENT_LEFT, -1.0, BOLGE_ADI_BOYUTU).x
		_bolge_adi_genisligi[i] = genislik
		# Başkentlerde adın üstünde yıldız da yer kaplar.
		yukseklikler[i] = BOLGE_ADI_BOYUTU * 1.2 + (YILDIZ_YARICAPI * 2.0 if bolge.baskent else 0.0)
		var sigma_esigi: float = genislik / (maxf(sqrt(bolge.alan), 0.01) * BOLGE_ADI_SIGMA_ORANI)
		_bolge_adi_esigi[i] = maxf(BOLGE_BELIRME_BASI, minf(sigma_esigi, BOLGE_ADI_SIGMA_SINIRI))
		sira.append(i)
	sira.sort_custom(func(a: int, b: int) -> bool:
		var bolge_a: Bolge = _dunya.bolge_listesi[a]
		var bolge_b: Bolge = _dunya.bolge_listesi[b]
		if bolge_a.baskent != bolge_b.baskent:
			return bolge_a.baskent
		return bolge_a.nufus > bolge_b.nufus)

	# İki ad, yatayda ya da dikeyde birbirinden ayrıldığı yakınlıkta çarpışmayı bırakır. En uzak bakışta
	# (BOLGE_BELIRME_BASI) bile birbirine değemeyecek kadar uzak adlar karşılaştırılmaz: adlar bir
	# ızgaraya konur, her ad yalnızca komşu gözlerdekilere bakar.
	var en_genis: float = 0.0
	var en_yuksek: float = 0.0
	for i: int in adet:
		en_genis = maxf(en_genis, _bolge_adi_genisligi[i])
		en_yuksek = maxf(en_yuksek, yukseklikler[i])
	var goz: Vector2 = Vector2(en_genis + YAZI_ARALIGI, en_yuksek + YAZI_ARALIGI) / BOLGE_BELIRME_BASI
	var izgara: Dictionary[Vector2i, PackedInt32Array] = {}
	for i: int in sira:
		var konum: Vector2 = _dunya.bolge_listesi[i].etiket
		var esik: float = _bolge_adi_esigi[i]
		var yer: Vector2i = Vector2i((konum / goz).floor())
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				for j: int in izgara.get(yer + Vector2i(dx, dy), PackedInt32Array()):
					var fark: Vector2 = (_dunya.bolge_listesi[j].etiket - konum).abs()
					var yatay: float = ((_bolge_adi_genisligi[i] + _bolge_adi_genisligi[j]) * 0.5 + YAZI_ARALIGI) / maxf(fark.x, 0.001)
					var dikey: float = ((yukseklikler[i] + yukseklikler[j]) * 0.5 + YAZI_ARALIGI) / maxf(fark.y, 0.001)
					esik = maxf(esik, minf(yatay, dikey))
		_bolge_adi_esigi[i] = esik
		if not izgara.has(yer):
			izgara[yer] = PackedInt32Array()
		izgara[yer].append(i)


## Bölge adlarını ve başkent yıldızlarını çizer. Uzaktan hiçbiri görünmez (seçili bölgeninki
## de: uzaktan ülke adının üstüne biniyordu; seçimi sarı çerçeve ve alt panel zaten
## gösteriyor). Yalnızca ekrandaki bölgeler çizilir. Yakından seçili bölgenin adı, eşiğe
## bakılmadan yazılır. Bir tümen kutusuna (`kutu_alanlari`) çarpan ad yazılmaz.
func _bolge_adlarini_ciz(gorunen: Rect2, olcek: float, kutu_alanlari: Array[Rect2]) -> void:
	var opaklik: float = _bolge_gorunurlugu()
	if opaklik <= 0.0:
		return
	# 3B binalar görünürken kale, fabrika ve özgün binanın 2B işaretleri çizilmez.
	var binalar: bool = _model_katmani.acik_mi()
	# Yazılan adların ekrandaki yerleri; adlar bitince konacak özgün bina simgeleri: [bölge, adın yanındaki
	# olası yerleri, opaklık].
	var ad_alanlari: Array[Rect2] = []
	var anitlar: Array[Array] = []
	for i: int in _dunya.bolge_listesi.size():
		var bolge: Bolge = _dunya.bolge_listesi[i]
		var secili: bool = bolge.id == _secili_bolge
		if not gorunen.has_point(bolge.etiket):
			continue
		var ad_gorunur: bool = secili or _yakinlik >= _bolge_adi_esigi[i]
		var taban_y: float = YILDIZ_YARICAPI * 0.6 + BOLGE_ADI_BOYUTU if bolge.baskent else BOLGE_ADI_BOYUTU * 0.35
		if ad_gorunur:
			var genislik: float = _bolge_adi_genisligi[i]
			var ad_alani: Rect2 = Rect2(bolge.etiket * _yakinlik + Vector2(-genislik * 0.5, taban_y - BOLGE_ADI_BOYUTU * 0.8),
					Vector2(genislik, BOLGE_ADI_BOYUTU))
			ad_gorunur = secili or not _carpiyor_mu(ad_alani, kutu_alanlari)
			if ad_gorunur:
				ad_alanlari.append(ad_alani)
		var fabrikali: bool = not binalar and bolge.fabrika_sanayisi > 0.0 and _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id)
		# Özgün bina simgesi yalnızca adı yazan bölgede: harita kalabalıklaşmasın.
		var ozgun_binali: bool = not binalar and bolge.ozgun_bina != "" and ad_gorunur
		var isyanda: bool = bolge.isyan > 0.0 and _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id)
		var hava: Dictionary = _oyun.hava.bolgedeki_guc(bolge.id) if _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id) else {}
		if not ad_gorunur and not bolge.baskent and bolge.tahkimat == 0 and not fabrikali and not isyanda \
				and hava.is_empty():
			continue
		var oge_opakligi: float = 1.0 if secili else opaklik

		_cizim.draw_set_transform(bolge.etiket, 0.0, Vector2(olcek, olcek))
		if not binalar and bolge.tahkimat > 0 and _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id):
			# Ad yazılıyorsa solunda, yazılmıyorsa etiket noktasının biraz altında durur.
			var tahkimat_yeri: Vector2 = Vector2(0.0, TAHKIMAT_ISARETI_BOYUTU)
			if ad_gorunur:
				# Simgenin sağındaki seviye rakamı da ada çarpmasın diye biraz daha solda.
				tahkimat_yeri = Vector2(-_bolge_adi_genisligi[i] * 0.5 - TAHKIMAT_ISARETI_BOYUTU * 1.5,
						taban_y - BOLGE_ADI_BOYUTU * 0.35)
			_tahkimat_isareti_ciz(tahkimat_yeri, bolge.tahkimat, oge_opakligi)
		if fabrikali:
			# Ad yazılıyorsa sağında, yazılmıyorsa etiket noktasının biraz altında (tahkimatın sağında).
			var fabrika_yeri: Vector2 = Vector2(TAHKIMAT_ISARETI_BOYUTU * 1.3 if bolge.tahkimat > 0 else 0.0,
					TAHKIMAT_ISARETI_BOYUTU)
			if ad_gorunur:
				fabrika_yeri = Vector2(_bolge_adi_genisligi[i] * 0.5 + TAHKIMAT_ISARETI_BOYUTU * 0.85,
						taban_y - BOLGE_ADI_BOYUTU * 0.35)
			_harita_simgesi_ciz("fabrika", fabrika_yeri, Color(FABRIKA_ISARETI_RENGI, oge_opakligi), oge_opakligi)
		# Adın sağındaki simgeler: fabrika, özgün bina (sağda yer yoksa ve boşsa solda), isyan.
		var sagdaki: float = 0.85 + (1.3 if fabrikali else 0.0)
		if ozgun_binali:
			var yer: Vector2 = Vector2(_bolge_adi_genisligi[i] * 0.5 + TAHKIMAT_ISARETI_BOYUTU * sagdaki,
					taban_y - BOLGE_ADI_BOYUTU * 0.35)
			var olasi: Array[Vector2] = [yer]
			if bolge.tahkimat == 0 and hava.is_empty():
				olasi.append(Vector2(-_bolge_adi_genisligi[i] * 0.5 - TAHKIMAT_ISARETI_BOYUTU * 0.85, yer.y))
			anitlar.append([bolge, olasi, oge_opakligi])
			sagdaki += 1.3
		if isyanda:
			# Adın (ve sağındaki simgelerin) sağında; ad yoksa etiket noktasının solunda.
			var isyan_yeri: Vector2 = Vector2(-TAHKIMAT_ISARETI_BOYUTU * 1.3, TAHKIMAT_ISARETI_BOYUTU)
			if ad_gorunur:
				isyan_yeri = Vector2(_bolge_adi_genisligi[i] * 0.5 + TAHKIMAT_ISARETI_BOYUTU * sagdaki,
						taban_y - BOLGE_ADI_BOYUTU * 0.35)
			_harita_simgesi_ciz("savas", isyan_yeri, Color(ISYAN_ISARETI_RENGI, oge_opakligi), oge_opakligi)
		if not hava.is_empty():
			# Adın üstünde ortada; oyuncunun kanadı varsa altın, yoksa kırmızı.
			var renk: Color = HAVA_OYUNCU_RENGI if hava.has(_oyun.oyuncu_ulkesi) else HAVA_YABANCI_RENGI
			var hava_yeri: Vector2 = Vector2(0.0, -TAHKIMAT_ISARETI_BOYUTU * 1.2)
			if ad_gorunur:
				hava_yeri = Vector2(-_bolge_adi_genisligi[i] * 0.5 - TAHKIMAT_ISARETI_BOYUTU * (2.9 if bolge.tahkimat > 0 else 0.85),
						taban_y - BOLGE_ADI_BOYUTU * 0.35)
			_harita_simgesi_ciz("ucak", hava_yeri, Color(renk, oge_opakligi), oge_opakligi)
		if bolge.baskent:
			_yildiz_ciz(Vector2(0.0, -YILDIZ_YARICAPI * 0.6), oge_opakligi)
		if ad_gorunur:
			_yazi_ciz(bolge.ad, Vector2(-_bolge_adi_genisligi[i] * 0.5, taban_y), BOLGE_ADI_BOYUTU, oge_opakligi)
	ad_alanlari.append_array(kutu_alanlari)
	_ozgun_simgelerini_ciz(anitlar, ad_alanlari, olcek)


## Özgün bina simgelerini bir ada ya da tümen kutusuna çarpmadıkları ilk olası yere çizer; yer yoksa
## simge çizilmez (yakınlaşınca çıkar). `anitlar`: bkz. _bolge_adlarini_ciz.
func _ozgun_simgelerini_ciz(anitlar: Array[Array], dolu_alanlar: Array[Rect2], olcek: float) -> void:
	var boy: float = TAHKIMAT_ISARETI_BOYUTU + 4.0
	for anit: Array in anitlar:
		var bolge: Bolge = anit[0]
		var opaklik: float = anit[2]
		for yer: Vector2 in (anit[1] as Array[Vector2]):
			var merkez: Vector2 = bolge.etiket * _yakinlik + yer
			if _carpiyor_mu(Rect2(merkez - Vector2.ONE * boy * 0.5, Vector2.ONE * boy), dolu_alanlar):
				continue
			_cizim.draw_set_transform(bolge.etiket, 0.0, Vector2(olcek, olcek))
			_harita_simgesi_ciz("anit", yer, Color(OZGUN_ISARETI_RENGI, opaklik), opaklik)
			break


static func _carpiyor_mu(alan: Rect2, dolu_alanlar: Array[Rect2]) -> bool:
	for dolu: Rect2 in dolu_alanlar:
		if dolu.intersects(alan):
			return true
	return false


## Yürüyen tümenlerin kaynak-hedef çizgisini çizer. Aynı yolu paylaşan tümenler tek
## çizgide birleşir.
func _yol_cizgilerini_ciz(olcek: float) -> void:
	if _oyun == null:
		return
	var cizilen: Dictionary[String, bool] = {}
	for birlik: Birlik in _oyun.birlikler:
		if not birlik.yuruyor_mu():
			continue
		if birlik.sahip != _oyun.oyuncu_ulkesi and not _oyun.oyuncu_bolgeyi_goruyor_mu(birlik.bolge_id):
			continue  # Savaş sisi: görmediği yerdeki yabancı yürüyüşü bilmez.
		var anahtar: String = "%s>%s" % [birlik.bolge_id, birlik.hedef_bolge_id]
		if cizilen.has(anahtar):
			continue
		cizilen[anahtar] = true
		var kaynak: Bolge = _dunya.bolgeler.get(birlik.bolge_id)
		var hedef: Bolge = _dunya.bolgeler.get(birlik.hedef_bolge_id)
		if kaynak == null or hedef == null:
			continue
		_yol_oku_ciz(kaynak.etiket, hedef.etiket, olcek)
	if not cizilen.is_empty() and _animasyon_acik() and not Zaman.durdu:
		_animasyon_suruyor = true


## Kaynaktan hedefe ok uçlu, akan kesik çizgi. Uzunluklar ekran pikseli; `olcek` ile harita
## birimine çevrilir. Kesikler oyun akarken (animasyonlar açıksa) hedefe doğru kayar.
func _yol_oku_ciz(bas: Vector2, son: Vector2, olcek: float) -> void:
	var fark: Vector2 = son - bas
	var uzunluk: float = fark.length() / olcek
	if uzunluk < 1.0:
		return
	var yon: Vector2 = fark.normalized()
	var bitis: float = maxf(uzunluk - YOL_HEDEF_PAYI, 0.0)
	var ok_dibi: float = maxf(bitis - YOL_OK_BOYU, 0.0)
	var adim: float = YOL_KESIK_BOYU + YOL_BOSLUK_BOYU
	var kayma: float = 0.0
	if _animasyon_acik():
		kayma = fmod(Time.get_ticks_msec() / 1000.0 * YOL_AKIS_HIZI, adim)
	# Önce koyu alt çizgiler (okunaklılık), sonra açık kesikler.
	for kat: int in 2:
		var renk: Color = YOL_CIZGISI_ALT_RENGI if kat == 0 else YOL_CIZGISI_RENGI
		var kalinlik: float = (YOL_CIZGISI_KALINLIGI + (3.0 if kat == 0 else 0.0)) * olcek
		var t: float = kayma - adim
		while t < ok_dibi:
			var a: float = maxf(t, 0.0)
			var b: float = minf(t + YOL_KESIK_BOYU, ok_dibi)
			if b > a:
				_cizim.draw_line(bas + yon * a * olcek, bas + yon * b * olcek, renk, kalinlik, true)
			t += adim
		var uc: Vector2 = bas + yon * bitis * olcek
		var dik: Vector2 = yon.orthogonal() * YOL_OK_BOYU * 0.55 * olcek
		var dip: Vector2 = bas + yon * ok_dibi * olcek
		var ok: PackedVector2Array = PackedVector2Array([uc, dip + dik, dip - dik])
		if kat == 0:
			# Alt katman oktan biraz taşar.
			var tas: float = 2.5 * olcek
			ok = PackedVector2Array([uc + yon * tas, dip + dik * 1.25 - yon * tas, dip - dik * 1.25 - yon * tas])
		_cizim.draw_colored_polygon(ok, renk)


## Ekrandaki her tümenli bölgenin özeti: bölge id'si -> {"guc": toplam güç, "sayilar": tür ->
## tümen sayısı, "sahipler": ülke id'si kümesi, "genislik": kutunun ekran genişliği}.
## Yalnızca yakınlaşınca (bölge ayrıntıları en az yarı belirmişken) dolar; uzaktan dünya genelinde
## yüzlerce kutu haritayı karmaşıklaştırmasın diye.
func _birlik_ozetleri(gorunen: Rect2) -> Dictionary[String, Dictionary]:
	var ozetler: Dictionary[String, Dictionary] = {}
	_yuruyen_ozetler = {}
	if _oyun == null or _bolge_gorunurlugu() < BIRLIK_GORUNURLUK_ESIGI:
		return ozetler
	var kaydir: bool = _animasyon_acik()
	for birlik: Birlik in _oyun.birlikler:
		if kaydir and birlik.hedef_bolge_id != "":
			_yuruyene_ekle(birlik)
			continue
		var ozet: Dictionary = ozetler.get(birlik.bolge_id, {})
		if ozet.is_empty():
			var bolge: Bolge = _dunya.bolgeler.get(birlik.bolge_id)
			if bolge == null or not gorunen.has_point(bolge.etiket):
				continue
			# Savaş sisi: görünmeyen bölgede (orada oyuncunun tümeni de olamaz) hiçbir tümen ve
			# dolayısıyla muharebe işareti çizilmez.
			if not _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id):
				continue
			ozet = {"guc": 0.0, "sayilar": {}, "sahipler": {}, "turler": {}}
			ozetler[birlik.bolge_id] = ozet
		ozet["guc"] += birlik.guc
		ozet["sayilar"][birlik.tur] = int(ozet["sayilar"].get(birlik.tur, 0)) + 1
		ozet["sahipler"][birlik.sahip] = float(ozet["sahipler"].get(birlik.sahip, 0.0)) + birlik.guc
		_ture_ekle(ozet, birlik)
	for bolge_id: String in ozetler:
		var ozet: Dictionary = ozetler[bolge_id]
		# Kartın bayrağı ve kenar rengi bölgedeki en güçlü tarafındır.
		var baskin: String = ""
		for sahip: String in ozet["sahipler"]:
			if baskin == "" or float(ozet["sahipler"][sahip]) > float(ozet["sahipler"][baskin]):
				baskin = sahip
		ozet["baskin"] = baskin
		ozet["genislik"] = _birlik_kutusu_genisligi(ozet)
	return ozetler


## Yürüyen tümeni, aynı yolda aynı ülkenin yürüyen tümenleriyle tek kutuda toplar. Savaş
## sisi: yabancı tümen yalnızca yola çıktığı bölge görünüyorsa gösterilir.
func _yuruyene_ekle(birlik: Birlik) -> void:
	if birlik.sahip != _oyun.oyuncu_ulkesi and not _oyun.oyuncu_bolgeyi_goruyor_mu(birlik.bolge_id):
		return
	var anahtar: String = "%s>%s|%s" % [birlik.bolge_id, birlik.hedef_bolge_id, birlik.sahip]
	var ozet: Dictionary = _yuruyen_ozetler.get(anahtar, {})
	if ozet.is_empty():
		ozet = {"guc": 0.0, "sayilar": {}, "sahipler": {}, "turler": {}, "birlik": birlik, "baskin": birlik.sahip}
		_yuruyen_ozetler[anahtar] = ozet
	ozet["guc"] += birlik.guc
	ozet["sayilar"][birlik.tur] = int(ozet["sayilar"].get(birlik.tur, 0)) + 1
	ozet["sahipler"][birlik.sahip] = true
	_ture_ekle(ozet, birlik)


## Özetin "turler"i: ülke id'si -> {model adı: tümen sayısı} (3B modeller için; özgün tümenin kendi
## modeli vardır). "ozgun": özetteki özgün tümen sayısı (karttaki yıldız için).
func _ture_ekle(ozet: Dictionary, birlik: Birlik) -> void:
	var sayilar: Dictionary = (ozet["turler"] as Dictionary).get_or_add(birlik.sahip, {})
	var model: String = ModelKatmani.OZGUN_BIRIM + birlik.sahip if birlik.ozgun else birlik.tur
	sayilar[model] = int(sayilar.get(model, 0)) + 1
	ozet["ozgun"] = int(ozet.get("ozgun", 0)) + int(birlik.ozgun)


## Yürüyen tümen kutularını kaynakla hedef arasındaki yolda, geçen zamana göre kaydırarak
## çizer (saatler arasında da akıcı olsun diye Zaman.saat_kesri kullanılır).
func _yuruyenleri_ciz(gorunen: Rect2, olcek: float) -> void:
	if _yuruyen_ozetler.is_empty():
		return
	var simdi: float = float(Zaman.toplam_saat) + (0.0 if Zaman.durdu else Zaman.saat_kesri())
	for anahtar: String in _yuruyen_ozetler:
		var ozet: Dictionary = _yuruyen_ozetler[anahtar]
		var birlik: Birlik = ozet["birlik"]
		var kaynak: Bolge = _dunya.bolgeler.get(birlik.bolge_id)
		var hedef: Bolge = _dunya.bolgeler.get(birlik.hedef_bolge_id)
		if kaynak == null or hedef == null:
			continue
		var cikis: int = birlik.cikis_saati if birlik.cikis_saati >= 0 else birlik.varis_saati
		var t: float = clampf((simdi - cikis) / maxf(1.0, float(birlik.varis_saati - cikis)), 0.0, 1.0)
		var konum: Vector2 = kaynak.etiket.lerp(hedef.etiket, t)
		if not gorunen.has_point(konum):
			continue
		ozet["genislik"] = _birlik_kutusu_genisligi(ozet)
		ozet["konum"] = konum
		ozet["aci"] = ModelKatmani.yon_acisi(hedef.etiket - kaynak.etiket)
		_cizim.draw_set_transform(konum, 0.0, Vector2(olcek, olcek))
		_birlik_kutusu_ciz(ozet, Vector2.ZERO, false)
		if not Zaman.durdu:
			_animasyon_suruyor = true


## Kartın genişliği: iç boşluk + bayrak + (özgün tümen varsa) yıldız + bulunan her tür için simge +
## tümen sayısı + iç boşluk.
func _birlik_kutusu_genisligi(ozet: Dictionary) -> float:
	var genislik: float = BIRLIK_KUTU_IC_BOSLUGU * 3.0 + BIRLIK_BAYRAK_BOYUTU.x + 2.0
	for tur: String in BirlikTurleri.SIRA:
		if int(ozet["sayilar"].get(tur, 0)) > 0:
			genislik += TUR_ISARETI_BOYUTU + TUR_ISARETI_ARALIGI
	if int(ozet.get("ozgun", 0)) > 0:
		genislik += OZGUN_YILDIZ_BOYUTU + TUR_ISARETI_ARALIGI
	genislik += _yazi_genisligi(str(_tumen_sayisi(ozet)))
	return maxf(genislik, BIRLIK_KUTU_BOYUTU.x)


func _tumen_sayisi(ozet: Dictionary) -> int:
	var toplam: int = 0
	for tur: String in ozet["sayilar"]:
		toplam += int(ozet["sayilar"][tur])
	return toplam


func _yazi_genisligi(metin: String) -> float:
	return _kalin_yazi_tipi.get_string_size(metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, BIRLIK_YAZI_BOYUTU).x


## Aynı bölgedeki tümenleri tek kutuda çizer (bkz. _birlik_ozetleri).
## `kutu_yerleri`, _birlik_kutularini_yerlestir()'in seçtiği yerlerdir.
func _birlikleri_ciz(olcek: float, ozetler: Dictionary[String, Dictionary],
		kutu_yerleri: Dictionary[String, Vector2]) -> void:
	for bolge_id: String in ozetler:
		var bolge: Bolge = _dunya.bolgeler[bolge_id]
		var yer: Vector2 = kutu_yerleri.get(bolge_id, BIRLIK_KONUM_PAYI)
		_cizim.draw_set_transform(bolge.etiket, 0.0, Vector2(olcek, olcek))
		if yer != BIRLIK_KONUM_PAYI:
			# Kutu kalabalık yüzünden bölgesinden uzaklaştı: hangi bölgenin olduğu belli olsun.
			_cizim.draw_line(Vector2.ZERO, yer + Vector2(0.0, BIRLIK_KUTU_BOYUTU.y * 0.5),
					BIRLIK_BAG_CIZGISI_RENGI, BIRLIK_BAG_CIZGISI_KALINLIGI, true)
		_birlik_kutusu_ciz(ozetler[bolge_id], yer, bolge_id == _secili_birlik_bolgesi)


## Ekrandaki tümen kutularına, birbirlerinin üstüne binmeyecek yerler seçer: güçlü bölgeden
## zayıfa, her kutu için etiketin üstü, solu, sağı ve kat kat daha üstü sırayla denenir
## (hiçbiri boş değilse varsayılan yer kullanılır). Seçilen
## yerleri (bölge id'si -> etikete göre ekran pikseli) döndürür; kutuların kapladığı alanları
## da `kutu_alanlari`na (kamera kaymasından bağımsız, yalnızca yakınlığa bağlı koordinatlarla) ekler.
func _birlik_kutularini_yerlestir(ozetler: Dictionary[String, Dictionary],
		kutu_alanlari: Array[Rect2]) -> Dictionary[String, Vector2]:
	var yerler: Dictionary[String, Vector2] = {}
	var bolge_idleri: Array[String] = []
	bolge_idleri.assign(ozetler.keys())
	bolge_idleri.sort_custom(func(a: String, b: String) -> bool: return ozetler[a]["guc"] > ozetler[b]["guc"])

	for bolge_id: String in bolge_idleri:
		var genislik: float = ozetler[bolge_id]["genislik"]
		# Muharebe işareti kutunun sağında durduğu için alan sağa doğru biraz geniş tutulur.
		var boyut: Vector2 = Vector2(genislik + MUHAREBE_ISARETI_YARICAPI * 2.0 + 10.0, BIRLIK_KUTU_BOYUTU.y)
		var yan: float = genislik * 0.5 + MUHAREBE_ISARETI_YARICAPI + 20.0
		var adim: float = BIRLIK_KUTU_BOYUTU.y + YAZI_ARALIGI
		var adaylar: Array[Vector2] = []
		for kat: int in BIRLIK_YEDEK_KAT_SAYISI:
			var orta: Vector2 = BIRLIK_KONUM_PAYI + Vector2(0.0, -adim * kat)
			adaylar.append_array([orta, orta + Vector2(-yan, 0.0), orta + Vector2(yan, 0.0)])
		var temel: Vector2 = _dunya.bolgeler[bolge_id].etiket * _yakinlik
		var yarim: Vector2 = Vector2(genislik, BIRLIK_KUTU_BOYUTU.y) * 0.5
		var secilen: Vector2 = BIRLIK_KONUM_PAYI
		for aday: Vector2 in adaylar:
			var alan: Rect2 = Rect2(temel + aday - yarim, boyut).grow(YAZI_ARALIGI * 0.5)
			var carpiyor: bool = false
			for dolu: Rect2 in kutu_alanlari:
				if dolu.intersects(alan):
					carpiyor = true
					break
			if not carpiyor:
				secilen = aday
				break
		yerler[bolge_id] = secilen
		kutu_alanlari.append(Rect2(temel + secilen - yarim, boyut))
	return yerler


## `merkez` (BIRLIK_KONUM_PAYI) ölçeklenmiş yerel çerçeve içinde uygulanır ki kutu,
## yakınlıktan bağımsız olarak bölge etiketine göre hep aynı ekran uzaklığında kalsın
## (konum dönüşüm köküne eklenseydi, kamera yakınlığıyla birlikte ekranda büyürdü).
func _birlik_kutusu_ciz(ozet: Dictionary, merkez: Vector2 = BIRLIK_KONUM_PAYI, secili: bool = false) -> void:
	var yarim: Vector2 = Vector2(ozet["genislik"], BIRLIK_KUTU_BOYUTU.y) * 0.5
	var alan: Rect2 = Rect2(merkez - yarim, yarim * 2.0)
	var sahip: Ulke = _dunya.ulkeler.get(ozet.get("baskin", ""))
	var renk: Color = ulke_rengi(sahip) if sahip != null else Color.GRAY
	_cizim.draw_style_box(_kart_kutusu(renk), alan)
	if secili:
		_cizim.draw_style_box(_secim_halkasi, alan)

	# Üst sıra: bayrak, tür simgeleri, tümen sayısı (kartın üst kısmında, altta çubuğa yer kalır).
	var orta_y: float = merkez.y - GUC_SERIDI_YUKSEKLIGI * 0.5 - 1.0
	var x: float = alan.position.x + BIRLIK_KUTU_IC_BOSLUGU
	if sahip != null:
		var bayrak: Rect2 = Rect2(Vector2(x, orta_y - BIRLIK_BAYRAK_BOYUTU.y * 0.5), BIRLIK_BAYRAK_BOYUTU)
		_cizim.draw_texture_rect(Bayraklar.doku(sahip), bayrak, false)
		_cizim.draw_rect(bayrak, Color(0.0, 0.0, 0.0, 0.5), false, 1.0)
	x += BIRLIK_BAYRAK_BOYUTU.x + BIRLIK_KUTU_IC_BOSLUGU
	if int(ozet.get("ozgun", 0)) > 0:
		_cizim.draw_texture_rect(Simgeler.doku("yildiz_dolu"),
				Rect2(Vector2(x, orta_y - OZGUN_YILDIZ_BOYUTU * 0.5), Vector2.ONE * OZGUN_YILDIZ_BOYUTU), false,
				ArayuzTemasi.VURGU)
		x += OZGUN_YILDIZ_BOYUTU + TUR_ISARETI_ARALIGI
	for tur: String in BirlikTurleri.SIRA:
		if int(ozet["sayilar"].get(tur, 0)) == 0:
			continue
		_cizim.draw_texture_rect(Simgeler.doku(tur),
				Rect2(Vector2(x, orta_y - TUR_ISARETI_BOYUTU * 0.5), Vector2.ONE * TUR_ISARETI_BOYUTU), false, BIRLIK_YAZI_RENGI)
		x += TUR_ISARETI_BOYUTU + TUR_ISARETI_ARALIGI
	x += 2.0
	_cizim.draw_string(_kalin_yazi_tipi, Vector2(x, orta_y + BIRLIK_YAZI_BOYUTU * 0.36), str(_tumen_sayisi(ozet)),
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, BIRLIK_YAZI_BOYUTU, BIRLIK_YAZI_RENGI)

	# Alt: ortalama güç çubuğu.
	var oran: float = clampf(float(ozet["guc"]) / maxf(_tumen_sayisi(ozet) * TAM_GUC, 1.0), 0.0, 1.0)
	var cubuk: Rect2 = Rect2(alan.position.x + BIRLIK_KUTU_IC_BOSLUGU, alan.end.y - GUC_SERIDI_YUKSEKLIGI - 5.0,
			alan.size.x - BIRLIK_KUTU_IC_BOSLUGU * 2.0, GUC_SERIDI_YUKSEKLIGI)
	_cizim.draw_rect(cubuk, GUC_SERIDI_ZEMINI)
	_cizim.draw_rect(Rect2(cubuk.position, Vector2(cubuk.size.x * oran, cubuk.size.y)), _guc_rengi(oran))


static func _guc_rengi(oran: float) -> Color:
	if oran > 0.66:
		return Color("#4FB985")
	if oran > 0.33:
		return Color("#E6AE48")
	return Color("#E25B5B")


## Kart zemini: koyu yüzey, sahibinin renginde ince kenar, yumuşak gölge. Renk başına bir kez kurulur.
func _kart_kutusu(renk: Color) -> StyleBoxFlat:
	if _kart_kutulari.has(renk):
		return _kart_kutulari[renk]
	var kutu: StyleBoxFlat = StyleBoxFlat.new()
	kutu.bg_color = BIRLIK_KART_RENGI
	kutu.set_corner_radius_all(BIRLIK_KART_KOSESI)
	kutu.set_border_width_all(BIRLIK_KART_KENARI)
	kutu.border_color = renk
	kutu.shadow_color = BIRLIK_GOLGE_RENGI
	kutu.shadow_size = BIRLIK_GOLGE_BOYUTU
	kutu.shadow_offset = Vector2(0.0, 2.0)
	kutu.anti_aliasing = true
	_kart_kutulari[renk] = kutu
	return kutu


## Tahkimatlı bölgenin küçük kale simgesi (art/icons/tahkimat.svg) ve yanında seviyesi.
## `merkez`, bölge etiketinin ölçeklenmiş yerel çerçevesindedir.
func _tahkimat_isareti_ciz(merkez: Vector2, seviye: int, opaklik: float) -> void:
	_harita_simgesi_ciz("tahkimat", merkez, Color(TAHKIMAT_ISARETI_RENGI, opaklik), opaklik)
	_yazi_ciz(str(seviye), merkez + Vector2(TAHKIMAT_ISARETI_BOYUTU * 0.55, TAHKIMAT_YAZI_BOYUTU * 0.75),
			TAHKIMAT_YAZI_BOYUTU, opaklik)


## Haritadaki küçük simge: koyu yuvarlak zemin üstünde verilen renkte simge (adlarla aynı
## okunaklılık için).
func _harita_simgesi_ciz(ad: String, merkez: Vector2, renk: Color, opaklik: float) -> void:
	var r: float = TAHKIMAT_ISARETI_BOYUTU * 0.5
	_cizim.draw_circle(merkez, r + 2.0, Color(BASKENT_ROZETI_RENGI, BASKENT_ROZETI_RENGI.a * opaklik))
	var boyut: float = TAHKIMAT_ISARETI_BOYUTU * 0.78
	_cizim.draw_texture_rect(Simgeler.doku(ad), Rect2(merkez - Vector2.ONE * boyut * 0.5, Vector2.ONE * boyut),
			false, renk)


## Tümen kutusunun sağına, birden çok ülkenin tümeni bulunan (savaşan) bölgeyi işaretleyen
## kırmızı bir daire çizer. `_birlik_kutusu_ciz` ile aynı ölçeklenmiş yerel çerçevede çalışır.
## Animasyonlar açıksa işaret hafifçe atar. Altındaki küçük çubuk tarafların güç oranını
## gösterir: solda savunanın (bölgenin sahibi), sağda saldıranların rengi.
func _muharebe_isareti_ciz(kutu_merkezi: Vector2, ozet: Dictionary, bolge: Bolge) -> void:
	var merkez: Vector2 = kutu_merkezi + Vector2(float(ozet["genislik"]) * 0.5 + MUHAREBE_ISARETI_YARICAPI + 10.0, 0.0)
	var yaricap: float = MUHAREBE_ISARETI_YARICAPI
	if _animasyon_acik():
		yaricap *= 1.0 + MUHAREBE_ATIS_GENLIGI * sin(Time.get_ticks_msec() / 1000.0 * MUHAREBE_ATIS_HIZI)
		_animasyon_suruyor = true
	_cizim.draw_circle(merkez + Vector2(0.0, 2.0), yaricap + 1.5, BIRLIK_GOLGE_RENGI)
	_cizim.draw_circle(merkez, yaricap, MUHAREBE_ISARETI_RENGI)
	_cizim.draw_arc(merkez, yaricap, 0.0, TAU, 28, Color.WHITE, 2.0, true)
	var simge: float = yaricap * 1.25
	_cizim.draw_texture_rect(Simgeler.doku("muharebe"),
			Rect2(merkez - Vector2.ONE * simge * 0.5, Vector2.ONE * simge), false, Color.WHITE)

	var gucler: Dictionary = ozet["sahipler"]
	var toplam: float = maxf(float(ozet["guc"]), 0.001)
	var savunan_guc: float = float(gucler.get(bolge.sahip, 0.0))
	var saldiran_sahip: String = ""
	for sahip: String in gucler:
		if sahip != bolge.sahip:
			saldiran_sahip = sahip
			break
	var savunan_rengi: Color = ulke_rengi(_dunya.ulkeler[bolge.sahip])
	var saldiran: Ulke = _dunya.ulkeler.get(saldiran_sahip)
	var saldiran_rengi: Color = ulke_rengi(saldiran) if saldiran != null else Color.GRAY
	var sol_ust: Vector2 = merkez + Vector2(-GUC_CUBUGU_BOYUTU.x * 0.5, MUHAREBE_ISARETI_YARICAPI + 6.0)
	var savunan_payi: float = GUC_CUBUGU_BOYUTU.x * clampf(savunan_guc / toplam, 0.0, 1.0)
	var cubuk: Rect2 = Rect2(sol_ust, GUC_CUBUGU_BOYUTU)
	_cizim.draw_rect(cubuk.grow(2.0), BIRLIK_KUTU_KENAR_RENGI)
	_cizim.draw_rect(cubuk, saldiran_rengi)
	_cizim.draw_rect(Rect2(sol_ust, Vector2(savunan_payi, GUC_CUBUGU_BOYUTU.y)), savunan_rengi)
	# Taraflar arasındaki ince beyaz çizgi: hangi rengin nerede bittiği net görünsün.
	_cizim.draw_line(sol_ust + Vector2(savunan_payi, 0.0), sol_ust + Vector2(savunan_payi, GUC_CUBUGU_BOYUTU.y),
			Color.WHITE, 2.0)


## Yazıyı okunaklı olsun diye koyu kenarlıkla çizer. `konum`, yazının sol alt köşesidir.
func _yazi_ciz(metin: String, konum: Vector2, boyut: int, opaklik: float) -> void:
	_cizim.draw_string_outline(_yazi_tipi, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, boyut,
			maxi(5, roundi(boyut * 0.3)), Color(YAZI_KENAR_RENGI, YAZI_KENAR_RENGI.a * opaklik))
	_cizim.draw_string(_yazi_tipi, konum, metin, HORIZONTAL_ALIGNMENT_LEFT, -1.0, boyut,
			Color(YAZI_RENGI, opaklik))


## Başkent rozeti (bkz. YILDIZ_YARICAPI).
func _yildiz_ciz(konum: Vector2, opaklik: float) -> void:
	_cizim.draw_circle(konum, YILDIZ_YARICAPI, Color(BASKENT_ROZETI_RENGI, BASKENT_ROZETI_RENGI.a * opaklik))
	# Simgenin kendi halkası (24'lük kutuda yarıçap 9) rozetin kenarına oturur.
	var boyut: float = (YILDIZ_YARICAPI - 1.5) / 0.375
	_cizim.draw_texture_rect(Simgeler.doku("baskent"), Rect2(konum - Vector2.ONE * boyut * 0.5, Vector2.ONE * boyut),
			false, Color(BASKENT_HALKASI_RENGI, opaklik))
