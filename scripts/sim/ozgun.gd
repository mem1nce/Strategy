class_name Ozgun
extends RefCounted
## Her ülkenin özgün birimi ve özgün binası (TASARIM.md 8p). Kimin nesi olduğu data/national.json'da,
## bütün sayılar data/balance.json → "ozgun"dadır. Çizim ya da girdi yoktur.
##
## Özgün birim, bir tümendir (`Birlik.ozgun`): türü piyade, zırhlı ya da topçudur, ayrıca bütün özgün
## tümenlerin ortak güç payını ve kendi özelliğini taşır:
##
## | özellik       | etkisi                                                          |
## |---------------|-----------------------------------------------------------------|
## | dag           | dağdaki muharebede hasarı × (1 + değer)                         |
## | col           | çöldeki muharebede hasarı × (1 + değer)                         |
## | kiyi          | denizden ve nehirden saldırıda ceza almaz                       |
## | hizli         | yürüyüş süresi ÷ (1 + değer)                                    |
## | vurucu        | saldırırken hasarı × (1 + değer)                                |
## | savunan       | savunurken hasarı × (1 + değer)                                 |
## | dayanikli     | muharebe kaybı × (1 − değer)                                    |
## | tutumlu       | bakımı × (1 − değer)                                            |
## | kidemli       | `değer` tecrübeyle kurulur                                      |
## | cabuk         | günlük takviyesi × değer                                        |
## | kendine_yeter | ikmalsizken güç kaybetmez                                       |
## | duzen         | isyanı bastırması × değer                                       |
## | yurt          | ev sahibi olduğu bölgeyi savunurken hasarı × (1 + değer)        |
## | kusatma       | saldırırken bölgenin tahkimat seviyesi başına hasarı + değer    |
## | avci          | üstün olduğu türe karşı üstünlük payı + değer                   |
##
## Özgün bina bir bölgede durur (`Bolge.ozgun_bina`, `Bolge.ozgun_seviye`); seviyesi × değer kadar
## katkısını bölgenin o anki sahibi alır. Aynı türden katkılar toplanır, toplam en yüksek seviyeli
## `azami_kat` binanın katkısını geçmez:
##
## | etki           | değer neye uygulanır (`deger`in kullanıldığı yer)              |
## |----------------|-----------------------------------------------------------------|
## | gelir          | sanayi geliri × (1 + değer) (Oyun._gelir_carpani)               |
## | ticaret        | anlaşma geliri × (1 + değer) (Ticaret.gunu_isle)                |
## | istikrar       | istikrar hedefine + değer (Istikrar.hedef_ayrintisi)            |
## | arastirma      | araştırma süresi × (1 − değer)                                  |
## | insan_gucu     | asker sınırı × (1 + değer) (InsanGucu.sinirlar)                 |
## | savunma        | ev sahibi olduğu bölgede savunurken hasar × (1 + değer)         |
## | tumen_maliyeti | tümen maliyeti × (1 − değer)                                    |
## | tumen_suresi   | tümen kurma süresi × (1 − değer)                                |
## | tecrube        | yeni tümenler `değer` tecrübeyle başlar                         |
## | bakim          | ordu bakımı × (1 − değer)                                       |
## | fabrika        | fabrika maliyeti × (1 − değer)                                  |
## | hiz            | yürüyüş süresi ÷ (1 + değer)                                    |
## | petrol, maden  | bölgelerinin üretimi × (1 + değer) (Piyasa.bolgenin_uretimi)    |
## | filo           | filo maliyeti × (1 − değer)                                     |
## | takviye        | günlük takviyeye + değer (InsanGucu.gunu_isle)                  |
## | insaat         | tümen, filo ve kanat dışındaki işlerin süresi × (1 − değer)     |

const VERI_DOSYASI: String = "res://data/national.json"
const DENGE_DOSYASI: String = "res://data/balance.json"
## Tümen kurarken tür yerine verilir: "ülkenin özgün birimi" (bkz. Oyun.tumen_sirala).
const SECIM: String = "ozgun"
const OZELLIKLER: Array[String] = ["dag", "col", "kiyi", "hizli", "vurucu", "savunan", "dayanikli", "tutumlu",
		"kidemli", "cabuk", "kendine_yeter", "duzen", "yurt", "kusatma", "avci"]
const ETKILER: Array[String] = ["gelir", "ticaret", "istikrar", "arastirma", "insan_gucu", "savunma",
		"tumen_maliyeti", "tumen_suresi", "tecrube", "bakim", "fabrika", "hiz", "petrol", "maden", "filo",
		"takviye", "insaat"]

static var _ulkeler: Dictionary = {}
static var _dil: String = ""
static var _ayar: Dictionary = {}
static var _ozellik_degerleri: Dictionary = {}
static var _etki_degerleri: Dictionary = {}

## Binası olan bölgeler ve ülke id'si -> binasının durduğu bölge.
var _binalar: Array[Bolge] = []
var _bina_yerleri: Dictionary[String, Bolge] = {}
## Ülke id'si -> {etki -> değer}; bölge sahipliği ya da bina seviyesi değişince yeniden kurulur.
var _tablo: Dictionary[String, Dictionary] = {}
var _tablo_surumu: int = -1


# --- Veri -----------------------------------------------------------------------

static func _yukle() -> void:
	# Dil değişince adlar yeniden (çevrilmiş) okunur.
	if not _ulkeler.is_empty() and _dil == Dil.kod:
		return
	_dil = Dil.kod
	_ulkeler = VeriOkuyucu.sozluk_oku(VERI_DOSYASI).get("ulkeler", {})
	_ayar = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("ozgun", {})
	_ozellik_degerleri = _ayar.get("ozellikler", {})
	_etki_degerleri = _ayar.get("etkiler", {})


## data/balance.json → "ozgun" içindeki bir bölümün (birim, bina) sayısı.
static func _sayi(bolum: String, anahtar: String, varsayilan: float) -> float:
	_yukle()
	return float((_ayar.get(bolum, {}) as Dictionary).get(anahtar, varsayilan))


## Ülkenin özgün birimi: {"ad", "tur", "ozellik", "gorunum"}; yoksa boş sözlük.
static func birim(ulke_id: String) -> Dictionary:
	_yukle()
	return (_ulkeler.get(ulke_id, {}) as Dictionary).get("birim", {})


## Ülkenin özgün binası: {"ad", "etki", "bolge" (yoksa başkent), "gorunum"}; yoksa boş sözlük.
static func bina(ulke_id: String) -> Dictionary:
	_yukle()
	return (_ulkeler.get(ulke_id, {}) as Dictionary).get("bina", {})


static func birim_var_mi(ulke_id: String) -> bool:
	return not birim(ulke_id).is_empty()


static func birim_adi(ulke_id: String) -> String:
	return str(birim(ulke_id).get("ad", ""))


## Özgün birimin temel türü ("piyade", "zirhli" ya da "topcu").
static func birim_turu(ulke_id: String) -> String:
	var tur: String = str(birim(ulke_id).get("tur", ""))
	return tur if BirlikTurleri.gecerli_mi(tur) else BirlikTurleri.VARSAYILAN


static func birim_ozelligi(ulke_id: String) -> String:
	return str(birim(ulke_id).get("ozellik", ""))


static func birim_gorunumu(ulke_id: String) -> Dictionary:
	return birim(ulke_id).get("gorunum", {})


static func bina_adi(ulke_id: String) -> String:
	return str(bina(ulke_id).get("ad", ""))


static func bina_etkisi(ulke_id: String) -> String:
	return str(bina(ulke_id).get("etki", ""))


static func bina_gorunumu(ulke_id: String) -> Dictionary:
	return bina(ulke_id).get("gorunum", {})


## Tümenin adı: özgünse ülkesinin özgün birimi, değilse türü (ör. "Bordo Bereliler", "Piyade").
static func tumen_adi(birlik: Birlik) -> String:
	return birim_adi(birlik.sahip) if birlik.ozgun else BirlikTurleri.ad(birlik.tur)


# --- Metinler -------------------------------------------------------------------

## Özelliğin tek satırlık açıklaması, ör. "dağda gücü +%30".
static func ozellik_metni(ozellik: String) -> String:
	_yukle()
	var d: float = float(_ozellik_degerleri.get(ozellik, 0.0))
	var yuzde: int = roundi(d * 100.0)
	match ozellik:
		"dag":
			return Dil.m("dağda gücü +%%%d") % yuzde
		"col":
			return Dil.m("çölde gücü +%%%d") % yuzde
		"kiyi":
			return Dil.m("deniz ve nehir cezası almaz")
		"hizli":
			return Dil.m("%%%d daha hızlı yürür") % yuzde
		"vurucu":
			return Dil.m("saldırı gücü +%%%d") % yuzde
		"savunan":
			return Dil.m("savunma gücü +%%%d") % yuzde
		"dayanikli":
			return Dil.m("muharebede %%%d az kayıp") % yuzde
		"tutumlu":
			return Dil.m("bakımı %%%d ucuz") % yuzde
		"kidemli":
			return Dil.m("%s olarak kurulur") % Tecrube.ad(Tecrube.seviye(d))
		"cabuk":
			return Dil.m("takviyeyi %d kat hızlı alır") % roundi(d)
		"kendine_yeter":
			return Dil.m("ikmalsizken güç kaybetmez")
		"duzen":
			return Dil.m("isyanı %d kat hızlı bastırır") % roundi(d)
		"yurt":
			return Dil.m("kendi toprağında savunma +%%%d") % yuzde
		"kusatma":
			return Dil.m("tahkimat seviyesi başına saldırı +%%%d") % yuzde
		"avci":
			return Dil.m("üstün olduğu türe karşı +%%%d") % yuzde
	return ""


## Etkinin, binanın verilen seviyesindeki tek satırlık açıklaması, ör. "gelir +%6".
static func etki_metni(etki: String, seviye: int = 1) -> String:
	_yukle()
	var d: float = float(_etki_degerleri.get(etki, 0.0)) * maxi(1, seviye)
	var yuzde: int = roundi(d * 100.0)
	match etki:
		"gelir":
			return Dil.m("gelir +%%%d") % yuzde
		"ticaret":
			return Dil.m("ticaret geliri +%%%d") % yuzde
		"istikrar":
			return Dil.m("istikrar +%d") % roundi(d)
		"arastirma":
			return Dil.m("araştırma %%%d kısa") % yuzde
		"insan_gucu":
			return Dil.m("asker sınırı +%%%d") % yuzde
		"savunma":
			return Dil.m("kendi toprağında savunma +%%%d") % yuzde
		"tumen_maliyeti":
			return Dil.m("tümenler %%%d ucuz") % yuzde
		"tumen_suresi":
			return Dil.m("tümenler %%%d çabuk kurulur") % yuzde
		"tecrube":
			return Dil.m("yeni tümenler %d tecrübeyle başlar") % roundi(d)
		"bakim":
			return Dil.m("bakım %%%d ucuz") % yuzde
		"fabrika":
			return Dil.m("fabrika %%%d ucuz") % yuzde
		"hiz":
			return Dil.m("tümenler %%%d hızlı") % yuzde
		"petrol":
			return Dil.m("petrol üretimi +%%%d") % yuzde
		"maden":
			return Dil.m("maden üretimi +%%%d") % yuzde
		"filo":
			return Dil.m("filo %%%d ucuz") % yuzde
		"takviye":
			return Dil.m("günlük takviye +%d") % roundi(d)
		"insaat":
			return Dil.m("inşaat %%%d çabuk biter") % yuzde
	return ""


# --- Özgün birim ----------------------------------------------------------------

## Tümen özgün mü ve özelliği bu mu?
static func ozelligi_mi(birlik: Birlik, ozellik: String) -> bool:
	return birlik.ozgun and birim_ozelligi(birlik.sahip) == ozellik


## Tümen özgünse ve özelliği buysa özelliğin değeri, değilse `yoksa`.
static func ozellik_degeri(birlik: Birlik, ozellik: String, yoksa: float) -> float:
	if not ozelligi_mi(birlik, ozellik):
		return yoksa
	return float(_ozellik_degerleri.get(ozellik, yoksa))


## Özgün tümenin bir muharebede verdiği hasarın çarpanı (ortak güç payı ve özelliği); üstünlük payı,
## deniz ve nehir cezası Oyun._verilen_hasar'da hesaplanır.
static func hasar_carpani(dunya: Dunya, birlik: Birlik, saldiriyor: bool, bolge: Bolge) -> float:
	if not birlik.ozgun:
		return 1.0
	var carpan: float = 1.0 + _sayi("birim", "guc_payi", 0.0)
	var ozellik: String = birim_ozelligi(birlik.sahip)
	var d: float = float(_ozellik_degerleri.get(ozellik, 0.0))
	match ozellik:
		"dag", "col":
			if dunya.arazi_turu(bolge.id) == ozellik:
				carpan *= 1.0 + d
		"vurucu":
			if saldiriyor:
				carpan *= 1.0 + d
		"savunan":
			if not saldiriyor:
				carpan *= 1.0 + d
		"yurt":
			if not saldiriyor and bolge.sahip == birlik.sahip and bolge.ev_sahibi == birlik.sahip:
				carpan *= 1.0 + d
		"kusatma":
			if saldiriyor:
				carpan *= 1.0 + d * bolge.tahkimat
	return carpan


## Tümenin bakımının çarpanı ("tutumlu" özelliği).
static func bakim_carpani(birlik: Birlik) -> float:
	return 1.0 - ozellik_degeri(birlik, "tutumlu", 0.0)


## Yeni kurulan özgün tümenin tecrübesi ("kidemli" özelliği).
static func baslangic_tecrubesi(birlik: Birlik) -> float:
	return ozellik_degeri(birlik, "kidemli", 0.0)


static func maliyet_carpani() -> float:
	return _sayi("birim", "maliyet_carpani", 1.5)


static func sure_carpani() -> float:
	return _sayi("birim", "sure_carpani", 1.25)


static func guc_payi() -> float:
	return _sayi("birim", "guc_payi", 0.1)


## Ülkenin elindeki ve kuyruğundaki özgün tümenlerin sayısı.
static func sayi(oyun: Oyun, ulke_id: String) -> int:
	var toplam: int = 0
	for birlik: Birlik in oyun.birlikler:
		if birlik.ozgun and birlik.sahip == ulke_id:
			toplam += 1
	for is_: InsaIsi in (oyun.insa_kuyruklari.get(ulke_id, []) as Array):
		if is_.ozgun and is_.tur == InsaIsi.Tur.TUMEN:
			toplam += 1
	return toplam


## Ülkenin aynı anda sahip olabileceği özgün tümen sayısı: toprağı büyüdükçe artar.
static func sinir(oyun: Oyun, ulke_id: String) -> int:
	if not birim_var_mi(ulke_id):
		return 0
	var ek: int = floori(oyun.dunya.ulkenin_bolge_sayisi(ulke_id) / maxf(1.0, _sayi("birim", "bolge_basina", 8.0)))
	return mini(int(_sayi("birim", "azami_sinir", 8.0)), int(_sayi("birim", "taban_sinir", 2.0)) + ek)


static func kurulabilir_mi(oyun: Oyun, ulke_id: String) -> bool:
	return sayi(oyun, ulke_id) < sinir(oyun, ulke_id)


## Başlangıç ordularında her ülkenin başkentindeki bir tümen özgündür: varsa özgün birimin türünden olan,
## yoksa ilki. İlki seçilirse türünü ülkenin başka bir tümeniyle değiştirir ki ordunun tür dağılımı
## aynı kalsın (öyle bir tümen yoksa yalnızca kendi türü değişir). Harita değişince yeniden çağrılabilir.
static func baslangicta_dagit(dunya: Dunya, birlikler: Array[Birlik]) -> void:
	var secilen: Dictionary[String, Birlik] = {}
	var turdesler: Dictionary[String, Birlik] = {}
	for birlik: Birlik in birlikler:
		if birlik.ozgun:
			birlik.ozgun = false
			birlik.tecrube = 0.0
		var ulke: Ulke = dunya.ulkeler.get(birlik.sahip)
		if ulke == null or not birim_var_mi(ulke.id):
			continue
		var turdes: bool = birlik.tur == birim_turu(ulke.id)
		if birlik.bolge_id == ulke.baskent_bolgesi:
			var onceki: Birlik = secilen.get(ulke.id)
			if onceki == null or (turdes and onceki.tur != birlik.tur):
				secilen[ulke.id] = birlik
		elif turdes:
			turdesler[ulke.id] = birlik
	for ulke_id: String in secilen:
		var birlik: Birlik = secilen[ulke_id]
		var tur: String = birim_turu(ulke_id)
		if birlik.tur != tur and turdesler.has(ulke_id):
			turdesler[ulke_id].tur = birlik.tur
		birlik.tur = tur
		birlik.ozgun = true
		birlik.tecrube = baslangic_tecrubesi(birlik)


# --- Özgün bina -----------------------------------------------------------------

static func bina_azami_seviye() -> int:
	return int(_sayi("bina", "azami_seviye", 3.0))


## Binaları yerlerine koyar (hepsi 1. seviye). Kendi ülkenin (HaritaDuzeni.ID) binası başkentine, orada
## başka bir ülkenin binası varsa binasız en kalabalık bölgesine dikilir. Harita düzenlenince yeniden
## çağrılır.
func kur(dunya: Dunya) -> void:
	for bolge: Bolge in _binalar:
		bolge.ozgun_bina = ""
		bolge.ozgun_seviye = 0
	_binalar = []
	_bina_yerleri = {}
	for ulke: Ulke in dunya.ulke_listesi:
		var tanim: Dictionary = bina(ulke.id)
		if tanim.is_empty() or ulke.id == HaritaDuzeni.ID:
			continue
		var bolge: Bolge = dunya.bolgeler.get(str(tanim.get("bolge", ulke.ozgun_baskent)))
		if bolge != null:
			_yerlestir(bolge, ulke.id)
	var kendi: Ulke = dunya.ulkeler.get(HaritaDuzeni.ID)
	if kendi != null and not bina(kendi.id).is_empty():
		var yer: Bolge = null
		for bolge: Bolge in dunya.bolge_listesi:
			if bolge.ev_sahibi != kendi.id or bolge.ozgun_bina != "":
				continue
			if yer == null or bolge.id == kendi.baskent_bolgesi \
					or (yer.id != kendi.baskent_bolgesi and bolge.nufus > yer.nufus):
				yer = bolge
		if yer != null:
			_yerlestir(yer, kendi.id)
	seviye_degisti()


func _yerlestir(bolge: Bolge, ulke_id: String) -> void:
	bolge.ozgun_bina = ulke_id
	bolge.ozgun_seviye = 1
	_binalar.append(bolge)
	_bina_yerleri[ulke_id] = bolge


## Ülkenin özgün binasının durduğu bölge (sahibi değişmiş olabilir); binası yoksa null.
func bina_yeri(ulke_id: String) -> Bolge:
	return _bina_yerleri.get(ulke_id)


## Binası olan bütün bölgeler.
func bina_bolgeleri() -> Array[Bolge]:
	return _binalar


## Ülkenin elindeki binalar.
func elindekiler(ulke_id: String) -> Array[Bolge]:
	var sonuc: Array[Bolge] = []
	for bolge: Bolge in _binalar:
		if bolge.sahip == ulke_id:
			sonuc.append(bolge)
	return sonuc


## Bir binanın seviyesi değişti: etki tablosu yeniden kurulacak.
func seviye_degisti() -> void:
	_tablo_surumu = -1


## Ülkenin elindeki binaların bu etkideki toplam değeri (yoksa 0). Çok sık sorulduğu için tablodan.
func deger(ulke_id: String, etki: String) -> float:
	if _tablo_surumu != Bolge.sahiplik_surumu:
		_tabloyu_kur()
	var satir: Variant = _tablo.get(ulke_id)
	return float((satir as Dictionary).get(etki, 0.0)) if satir != null else 0.0


func _tabloyu_kur() -> void:
	_yukle()
	_tablo_surumu = Bolge.sahiplik_surumu
	_tablo = {}
	var azami_kat: float = _sayi("bina", "azami_kat", 2.0) * bina_azami_seviye()
	for bolge: Bolge in _binalar:
		var etki: String = bina_etkisi(bolge.ozgun_bina)
		var birim_deger: float = float(_etki_degerleri.get(etki, 0.0))
		var satir: Dictionary = _tablo.get_or_add(bolge.sahip, {})
		satir[etki] = minf(float(satir.get(etki, 0.0)) + birim_deger * bolge.ozgun_seviye, birim_deger * azami_kat)


## Bir ülkenin, elindeki binayı `seviye`ye geliştirme bedeli: ülkenin geliriyle büyür.
static func gelistirme_bedeli(oyun: Oyun, ulke_id: String, seviye: int) -> float:
	var taban: float = _sayi("bina", "taban_maliyet", 60.0) \
			+ _sayi("bina", "gelir_gun", 8.0) * maxf(0.0, oyun.ekonomi.gunluk_gelir(oyun, ulke_id))
	return roundf(taban * maxi(1, seviye - 1))


static func gelistirme_suresi(seviye: int) -> int:
	return int(_sayi("bina", "sure_saat", 480.0)) * maxi(1, seviye - 1)


# --- Yapay zekâ -----------------------------------------------------------------

## Kuracağı tümen özgün birimin türündense yapay zekânın özgün birimi seçme olasılığı.
static func yz_birim_olasiligi() -> float:
	return _sayi("birim", "yz_olasilik", 0.25)


## Barıştaki yapay zekânın (günde bir) elindeki bir binayı geliştirmeyi düşünme olasılığı ve bunun için
## hazinesinde bedelin kaç katı bulunması gerektiği.
static func yz_bina_olasiligi() -> float:
	return _sayi("bina", "yz_olasilik", 0.01)


static func yz_bina_hazine_kati() -> float:
	return _sayi("bina", "yz_hazine_kati", 3.0)
