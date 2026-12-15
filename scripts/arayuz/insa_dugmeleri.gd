class_name InsaDugmeleri
extends RefCounted
## Bölge ve birlik panellerindeki "Tümen kur" / "Fabrika kur" / "Tahkimat kur" / "Liman kur"
## düğmelerini kurar.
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


## Düğmelerin simgeleri (art/icons).
const SIMGELER: Dictionary[String, String] = {"tumen": "ordu", "fabrika": "fabrika", "tahkimat": "tahkimat",
	"liman": "liman"}


## `tur` "tumen", "fabrika", "tahkimat" ya da "liman"dır. Düğmeye basılınca `sinyal` bu türle yayılır.
## `birincil` ise düğme panelin tek ana eylemi olarak vurgu renginde çizilir.
static func dugme_olustur(tur: String, boyut: Vector2, sinyal: Signal, birincil: bool = false) -> Button:
	var dugme: Button = Bilesenler.birincil_dugme("", SIMGELER[tur], boyut) if birincil \
			else Bilesenler.ikincil_dugme("", SIMGELER[tur], boyut)
	dugme.add_theme_constant_override("icon_max_width", 34)
	dugme.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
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


static func _hepsini_yenile() -> void:
	for dugme: Button in _dugmeler:
		if is_instance_valid(dugme):
			_yaziyi_yenile(dugme)


static func _yaziyi_yenile(dugme: Button) -> void:
	match str(dugme.get_meta("tur")):
		"tumen":
			dugme.text = "Tümen kur"
		"fabrika":
			dugme.text = "Fabrika kur" if _fabrika_maliyeti < 0.0 else Dil.m("Fabrika kur\n(%d)") % roundi(_fabrika_maliyeti)
		"tahkimat":
			dugme.disabled = _tahkimat_maliyeti == 0.0
			var ust: String = Dil.m("Tahkimat %d/%d") % [_tahkimat_seviyesi, tahkimat_azami]
			if _tahkimat_maliyeti == 0.0:
				dugme.text = ust + Dil.m("\nTam")
			elif _tahkimat_maliyeti < 0.0:
				dugme.text = "Tahkimat kur"
			else:
				dugme.text = ust + Dil.m("\nKur (%d)") % roundi(_tahkimat_maliyeti)
		"liman":
			dugme.disabled = _liman_maliyeti == 0.0
			var ust: String = Dil.m("Liman %d/3") % _liman_seviyesi if _liman_seviyesi > 0 else Dil.m("Liman kur")
			if _liman_maliyeti == 0.0:
				dugme.text = ust + Dil.m("\nTam")
			elif _liman_maliyeti < 0.0:
				dugme.text = ust
			else:
				dugme.text = ust + (Dil.m("\nKur (%d)") if _liman_seviyesi > 0 else "\n(%d)") % roundi(_liman_maliyeti)
