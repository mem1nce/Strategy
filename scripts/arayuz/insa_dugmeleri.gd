class_name InsaDugmeleri
extends RefCounted
## Bölge ve birlik panellerindeki "Tümen kur" / "Fabrika" / "Tahkimat" / "Yol" / "Liman" düğmelerini
## ve özgün bina kartındaki "Geliştir" düğmesini kurar (EylemDugmesi: simge, ad, altında seviye ve fiyat).
##
## Düğmeler panel açılırken (maliyetler henüz bilinmeden) kurulur; main.gd oyun kurulunca
## fabrika maliyetini, bölge seçildikçe de o bölgenin tahkimat, liman, yol ve özgün bina durumunu
## bildirir. Tümen düğmesinde fiyat yazmaz; fiyatlar tür seçim panelinde (TumenSecimPaneli) görünür.

static var _dugmeler: Array[EylemDugmesi] = []
static var _fabrika_maliyeti: float = -1.0
## Seçili bölgenin tahkimat seviyesi ve bir sonraki seviyenin maliyeti (en yüksek
## seviyedeyse 0).
static var _tahkimat_seviyesi: int = 0
static var _tahkimat_maliyeti: float = -1.0
## Tahkimatın en yüksek seviyesi (panellerde "Tahkimat: 1/3" yazmak için).
static var tahkimat_azami: int = 0
## Seçili bölge kıyıdaysa true: "Liman" düğmesi yalnızca o zaman görünür.
static var liman_kurulabilir: bool = false
## Seçili bölgenin liman seviyesi ve bir sonraki seviyenin maliyeti (en yüksekteyse 0).
static var _liman_seviyesi: int = 0
static var _liman_maliyeti: float = -1.0
## Seçili bölgenin altyapı (yol) seviyesi, bir sonraki seviyenin maliyeti (en yüksekteyse 0) ve en
## yüksek seviye (TASARIM 8n).
static var _yol_seviyesi: int = 0
static var _yol_maliyeti: float = -1.0
static var yol_azami: int = 2
## Seçili bölgedeki özgün binanın seviyesi ve bir sonraki seviyenin maliyeti (en yüksekteyse 0).
static var _ozgun_seviyesi: int = 0
static var _ozgun_maliyeti: float = -1.0

const LIMAN_AZAMI: int = 3
## Düğmelerin adları ve simgeleri (art/icons).
const TURLER: Dictionary[String, Array] = {"tumen": ["Tümen kur", "ordu"], "fabrika": ["Fabrika", "fabrika"],
	"tahkimat": ["Tahkimat", "tahkimat"], "liman": ["Liman", "liman"], "yol": ["Yol", "kamyon"],
	"ozgun_bina": ["Geliştir", ""]}


## `tur`, TURLER'in anahtarlarından biridir. Düğmeye basılınca `sinyal` bu türle yayılır.
## `birincil` ise düğme panelin tek ana eylemi olarak vurgu renginde çizilir.
static func dugme_olustur(tur: String, sinyal: Signal, birincil: bool = false,
		boyut: Vector2 = EylemDugmesi.BOYUT) -> EylemDugmesi:
	var dugme: EylemDugmesi = EylemDugmesi.new(TURLER[tur][0], TURLER[tur][1],
			ArayuzTemasi.BIRINCIL_DUGME if birincil else &"", boyut)
	dugme.set_meta("tur", tur)
	dugme.pressed.connect(func() -> void: sinyal.emit(tur))
	_dugmeler.append(dugme)
	_yaziyi_yenile(dugme)
	return dugme


## Fabrika maliyetini (Oyun.fabrika_maliyeti) düğmelere yazar ve tahkimatın en yüksek
## seviyesini (Oyun.tahkimat_azami_seviye) saklar.
static func maliyetleri_ayarla(fabrika: float, azami_tahkimat: int) -> void:
	_fabrika_maliyeti = fabrika
	tahkimat_azami = azami_tahkimat
	_hepsini_yenile()


## Seçili bölgenin tahkimat seviyesini ve bir sonraki seviyenin maliyetini yazar; `maliyet`
## 0 ise bölge (kuyruktakilerle birlikte) en yüksek seviyededir ve düğme kapanır.
static func tahkimat_durumunu_ayarla(seviye: int, maliyet: float) -> void:
	_tahkimat_seviyesi = seviye
	_tahkimat_maliyeti = maliyet
	_hepsini_yenile()


## Seçili bölgenin limanını yazar: kıyıda değilse düğme gizlenir; `maliyet` 0 ise liman
## (kuyruktakilerle birlikte) en yüksek seviyededir ve düğme kapanır.
static func liman_durumunu_ayarla(kiyi: bool, seviye: int, maliyet: float) -> void:
	liman_kurulabilir = kiyi
	_liman_seviyesi = seviye
	_liman_maliyeti = maliyet
	_hepsini_yenile()


## Seçili bölgenin altyapısını yazar; `maliyet` 0 ise (kuyruktakilerle birlikte) en yüksek seviyededir
## ve düğme kapanır.
static func yol_durumunu_ayarla(seviye: int, maliyet: float, azami: int) -> void:
	_yol_seviyesi = seviye
	_yol_maliyeti = maliyet
	yol_azami = azami
	_hepsini_yenile()


## Seçili bölgedeki özgün binayı yazar; `maliyet` 0 ise (kuyruktakilerle birlikte) en yüksek
## seviyededir ve düğme kapanır.
static func ozgun_bina_durumunu_ayarla(seviye: int, maliyet: float) -> void:
	_ozgun_seviyesi = seviye
	_ozgun_maliyeti = maliyet
	_hepsini_yenile()


static func _hepsini_yenile() -> void:
	# Sahne yeniden kurulunca (dil, ana menü) eski düğmeler listeden düşer.
	_dugmeler = _dugmeler.filter(func(d: Variant) -> bool: return is_instance_valid(d))
	for dugme: EylemDugmesi in _dugmeler:
		_yaziyi_yenile(dugme)


static func _yaziyi_yenile(dugme: EylemDugmesi) -> void:
	match str(dugme.get_meta("tur")):
		"fabrika":
			_yaz(dugme, "", _fabrika_maliyeti)
		"tahkimat":
			_yaz(dugme, "%d/%d" % [_tahkimat_seviyesi, tahkimat_azami], _tahkimat_maliyeti)
		"liman":
			_yaz(dugme, "%d/%d" % [_liman_seviyesi, LIMAN_AZAMI], _liman_maliyeti)
		"yol":
			_yaz(dugme, "%d/%d" % [_yol_seviyesi, yol_azami], _yol_maliyeti)
		"ozgun_bina":
			_yaz(dugme, "%d/%d" % [_ozgun_seviyesi, Ozgun.bina_azami_seviye()], _ozgun_maliyeti)


## Seviye ve fiyat; maliyet 0 ise "Tam" (düğme kapanır), bilinmiyorsa (< 0) yalnızca seviye.
static func _yaz(dugme: EylemDugmesi, seviye: String, maliyet: float) -> void:
	dugme.kapali_ayarla(maliyet == 0.0)
	if maliyet == 0.0:
		dugme.alt_satiri_yaz(Dil.m("%s · Tam") % seviye)
	else:
		dugme.alt_satiri_yaz(seviye, str(roundi(maliyet)) if maliyet > 0.0 else "")
