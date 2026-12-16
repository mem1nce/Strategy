class_name InsaDugmeleri
extends RefCounted
## Bölge ve birlik panellerindeki "Tümen kur" / "Fabrika" / "Tahkimat" / "Liman" / "Yol" düğmelerini
## kurar. Panellere sığsınlar diye ikincil düğmelerin simgesi üstte, yazısı iki satırdır (ad ve
## seviye / fiyat).
##
## Düğmeler panel açılırken (maliyetler henüz bilinmeden) kurulur; main.gd oyun kurulunca
## fabrika maliyetini, bölge seçildikçe de o bölgenin tahkimat durumunu bildirir. Tümen
## düğmesinde fiyat yazmaz; fiyatlar tür seçim panelinde (TumenSecimPaneli) görünür.

static var _dugmeler: Array[Button] = []
static var _fabrika_maliyeti: float = -1.0
## Seçili bölgenin tahkimat seviyesi ve bir sonraki seviyenin maliyeti (en yüksek
## seviyedeyse 0). Düğme ikisini de yazar: "Tahkimat 1/3" ve "Kur (160)".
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


## Simgesi üstte duran (ikincil) inşa düğmelerinin en küçük genişliği.
const DAR_GENISLIK: float = 128.0
## Düğmelerin simgeleri (art/icons).
const SIMGELER: Dictionary[String, String] = {"tumen": "ordu", "fabrika": "fabrika", "tahkimat": "tahkimat",
	"liman": "liman", "yol": "kamyon"}


## `tur` "tumen", "fabrika", "tahkimat" ya da "liman"dır. Düğmeye basılınca `sinyal` bu türle yayılır.
## `birincil` ise düğme panelin tek ana eylemi olarak vurgu renginde çizilir.
static func dugme_olustur(tur: String, boyut: Vector2, sinyal: Signal, birincil: bool = false) -> Button:
	var dugme: Button = Bilesenler.birincil_dugme("", SIMGELER[tur], boyut) if birincil \
			else Bilesenler.ikincil_dugme("", SIMGELER[tur], boyut)
	dugme.add_theme_constant_override("icon_max_width", 34)
	ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
	if not birincil:
		dugme.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		dugme.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dugme.add_theme_constant_override("icon_max_width", 26)
		dugme.add_theme_constant_override("h_separation", 0)
		dugme.custom_minimum_size.x = minf(boyut.x, DAR_GENISLIK)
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


static func _hepsini_yenile() -> void:
	for dugme: Button in _dugmeler:
		if is_instance_valid(dugme):
			_yaziyi_yenile(dugme)


static func _yaziyi_yenile(dugme: Button) -> void:
	match str(dugme.get_meta("tur")):
		"tumen":
			dugme.text = "Tümen kur"
		"fabrika":
			dugme.text = Dil.m("Fabrika") if _fabrika_maliyeti < 0.0 else Dil.m("Fabrika\n%d") % roundi(_fabrika_maliyeti)
		"tahkimat":
			dugme.disabled = _tahkimat_maliyeti == 0.0
			dugme.text = _iki_satir(Dil.m("Tahkimat %d/%d") % [_tahkimat_seviyesi, tahkimat_azami], _tahkimat_maliyeti)
		"liman":
			dugme.disabled = _liman_maliyeti == 0.0
			dugme.text = _iki_satir(Dil.m("Liman %d/3") % _liman_seviyesi, _liman_maliyeti)
		"yol":
			dugme.disabled = _yol_maliyeti == 0.0
			dugme.text = _iki_satir(Dil.m("Yol %d/%d") % [_yol_seviyesi, yol_azami], _yol_maliyeti)


## "Ad seviye" ve altında fiyat (maliyet 0 ise "Tam", bilinmiyorsa yalnızca ad).
static func _iki_satir(ust: String, maliyet: float) -> String:
	if maliyet == 0.0:
		return ust + "\n" + Dil.m("Tam")
	if maliyet < 0.0:
		return ust
	return "%s\n%d" % [ust, roundi(maliyet)]
