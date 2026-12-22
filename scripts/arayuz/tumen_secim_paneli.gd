class_name TumenSecimPaneli
extends BaslikliPanel
## "Tümen kur"a basınca ortada, arkası karartılmış açılan tür seçimi (ModalYeri): piyade, zırhlı ve
## topçu, bölgenin limanı varsa "Filo" (bkz. Donanma) ve hava kanadı için birer büyük kart (3B resim,
## ad, fiyat, süre, neye karşı güçlü olduğu). Sayılar data/balance.json'dan (BirlikTurleri) okunur;
## oyuncunun ülke bonusuyla değişen fiyatlar fiyatlari_ayarla() ile yazılır.

## Oyuncu bir türe dokunduğunda yayılır ("filo" ve "kanat" dahil); panel kendini kapatır.
signal tur_secildi(tur: String)

## Seçim panelindeki filo ve hava kanadı seçeneklerinin anahtarları.
const FILO: String = "filo"
const KANAT: String = "kanat"
const SECENEK_BOYUTU: Vector2 = Vector2(232.0, 322.0)
const RESIM_BOYUTU: float = 168.0

## Seçenek -> {"dugme", "fiyat", "sure", "aciklama"}.
var _secenekler: Dictionary[String, Dictionary] = {}
var _insan_gucu: Label = null
var _resimler: Array[ModelResmi] = []


func _init() -> void:
	super("Hangi tümeni kuralım?")
	simge_ayarla("ordu")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: Gecis.kapat(self))


func _ready() -> void:
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_insan_gucu = Bilesenler.ikincil_yazi()
	govde.add_child(_insan_gucu)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	govde.add_child(sira)
	for tur: String in BirlikTurleri.SIRA:
		_secenek_ekle(sira, tur, tur, BirlikTurleri.ad(tur), BirlikTurleri.guclu_oldugu_metin(tur))
		_secenegi_yaz(tur, BirlikTurleri.maliyet(tur), BirlikTurleri.sure_saat(tur))
	_secenek_ekle(sira, FILO, "gemi", "Filo", "Denizde savaşır")
	_secenek_ekle(sira, KANAT, "ucak", "Hava kanadı", "Hava desteği")
	(_secenekler[FILO]["dugme"] as Button).hide()
	hide()


## Üstte 3B modelin resmi, altında adı, fiyatı, süresi ve ne işe yaradığı; basılınca `anahtar` yayılır.
func _secenek_ekle(sira: HBoxContainer, anahtar: String, model: String, ad: String, aciklama: String) -> void:
	var resim: ModelResmi = ModelResmi.new(model)
	add_child(resim)
	_resimler.append(resim)
	var dugme: Button = Bilesenler.ikincil_dugme("", "", SECENEK_BOYUTU)
	dugme.pressed.connect(_secildi.bind(anahtar))
	sira.add_child(dugme)
	var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yigin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, ArayuzTemasi.BOSLUK_1 + 4)
	yigin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dugme.add_child(yigin)
	var goruntu: TextureRect = TextureRect.new()
	goruntu.texture = resim.get_texture()
	goruntu.custom_minimum_size = Vector2(0.0, RESIM_BOYUTU)
	goruntu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	goruntu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	goruntu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yigin.add_child(goruntu)
	var baslik_yazisi: Label = Bilesenler.baslik(ad, 27)
	baslik_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yigin.add_child(baslik_yazisi)
	var sayilar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sayilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sayilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yigin.add_child(sayilar)
	var fiyat: Label = _simgeli(sayilar, "para", ArayuzTemasi.VURGU)
	var sure: Label = _simgeli(sayilar, "tarih", ArayuzTemasi.IKINCIL_YAZI)
	var alt: Label = Bilesenler.aciklama(aciklama, ArayuzTemasi.YAZI_MINIK)
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	yigin.add_child(alt)
	_secenekler[anahtar] = {"dugme": dugme, "fiyat": fiyat, "sure": sure}


static func _simgeli(yer: Container, simge: String, renk: Color) -> Label:
	var sira: HBoxContainer = Bilesenler.sira(6)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yer.add_child(sira)
	sira.add_child(Simgeler.dugum(simge, 24.0, renk))
	var yazi: Label = Bilesenler.deger_yazisi("", 24, renk if simge == "para" else ArayuzTemasi.YAZI)
	sira.add_child(yazi)
	return yazi


func _secenegi_yaz(anahtar: String, fiyat: float, sure_saat: int) -> void:
	(_secenekler[anahtar]["fiyat"] as Label).text = str(roundi(fiyat))
	(_secenekler[anahtar]["sure"] as Label).text = _sure_metni(sure_saat)


## Model resimlerini oyuncunun ülkesinin renginde çizer.
func ulkeyi_ayarla(ulke: Ulke) -> void:
	for resim: ModelResmi in _resimler:
		resim.renk_ayarla(HaritaPaleti.ulke_rengi(ulke))


## `fiyatlar`: tür -> oyuncunun ödeyeceği fiyat (ör. piyade indirimi olan ülkede ucuz);
## verilmeyen türde data/balance.json'daki fiyat yazar.
func fiyatlari_ayarla(fiyatlar: Dictionary) -> void:
	for tur: String in BirlikTurleri.SIRA:
		_secenegi_yaz(tur, float(fiyatlar.get(tur, BirlikTurleri.maliyet(tur))), BirlikTurleri.sure_saat(tur))


## Kullanılabilir asker ve tümen başına gereken asker; yetmiyorsa yazı kırmızıdır.
func insan_gucunu_ayarla(havuz: float, tumen_insan: float) -> void:
	_insan_gucu.text = Dil.m("İnsan gücü: %s · tümen başına %s") % [Bicim.kisa(havuz), Bicim.kisa(tumen_insan)]
	_insan_gucu.add_theme_color_override("font_color",
			ArayuzTemasi.IKINCIL_YAZI if havuz >= tumen_insan else ArayuzTemasi.TEHLIKE)


## Hava kanadı seçeneğinin fiyat ve süresi (bkz. HavaKuvvetleri).
func kanat_secenegini_ayarla(maliyet: float, sure_saat: int) -> void:
	_secenegi_yaz(KANAT, maliyet, sure_saat)


## Filo seçeneğini gösterir (seçili bölge limanlı kıyıysa) ya da gizler.
func filo_secenegini_ayarla(gorunur: bool, maliyet: float, sure_saat: int) -> void:
	(_secenekler[FILO]["dugme"] as Button).visible = gorunur
	_secenegi_yaz(FILO, maliyet, sure_saat)


func _secildi(tur: String) -> void:
	Gecis.kapat(self)
	tur_secildi.emit(tur)


## 96 saat -> "4 gün", 30 saat -> "1 gün 6 saat".
static func _sure_metni(saat: int) -> String:
	@warning_ignore("integer_division")
	var gun: int = saat / 24
	var kalan: int = saat % 24
	if gun == 0:
		return Dil.adet("%d saat", kalan)
	if kalan == 0:
		return Dil.adet("%d gün", gun)
	return Dil.m("%d gün %d saat") % [gun, kalan]
