class_name TumenSecimPaneli
extends BaslikliPanel
## "Tümen kur"a basınca ortada, arkası karartılmış açılan tür seçimi (ModalYeri): ülkenin özgün birimi
## (altın kenarlı, geniş; bkz. Ozgun), piyade, zırhlı ve topçu, bölgenin limanı varsa "Filo" (bkz.
## Donanma) ve hava kanadı için birer büyük kart (3B resim, ad, fiyat, süre, neye karşı güçlü olduğu).
## Sayılar data/balance.json'dan (BirlikTurleri) okunur; oyuncunun ülkesine göre değişen fiyat ve süreler
## tumenleri_ayarla() ile yazılır.

## Oyuncu bir türe dokunduğunda yayılır ("ozgun", "filo" ve "kanat" dahil); panel kendini kapatır.
signal tur_secildi(tur: String)

## Seçim panelindeki filo ve hava kanadı seçeneklerinin anahtarları.
const FILO: String = "filo"
const KANAT: String = "kanat"
const SECENEK_BOYUTU: Vector2 = Vector2(244.0, 336.0)
const OZGUN_BOYUTU: Vector2 = Vector2(352.0, 336.0)
const RESIM_BOYUTU: float = 168.0
## Özgün kartta resim, rozet satırından ve yazılardan kalan yeri doldurur (en az bu kadar).
const OZGUN_EN_KUCUK_RESIM: float = 96.0

## Seçenek -> {"dugme", "resim", "ad", "fiyat", "sure", "aciklama"}.
var _secenekler: Dictionary[String, Dictionary] = {}
var _insan_gucu: Label = null
var _resimler: Array[ModelResmi] = []
var _ozgun_resmi: ModelResmi = null
## Özgün kartın sol üst köşesindeki rozetin ("Özgün · Piyade") yeri, sağ üstteki "1/3" yazısı
## (elindeki ve kuyruktaki / sınır) ve sınır dolunca yanında çıkan kilit.
var _ozgun_rozeti: HBoxContainer = null
var _ozgun_sayisi: Label = null
var _ozgun_kilidi: TextureRect = null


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
	_ozgun_secenegini_kur(sira)
	for tur: String in BirlikTurleri.SIRA:
		_secenek_ekle(sira, tur, tur, BirlikTurleri.ad(tur), BirlikTurleri.guclu_oldugu_metin(tur))
		_secenegi_yaz(tur, BirlikTurleri.maliyet(tur), BirlikTurleri.sure_saat(tur))
	_secenek_ekle(sira, FILO, "gemi", "Filo", "Denizde savaşır")
	_secenek_ekle(sira, KANAT, "ucak", "Hava kanadı", "Hava desteği")
	(_secenekler[FILO]["dugme"] as Button).hide()
	hide()


## Oyuncunun özgün birimi: altın kenarlı geniş kart, sol üstte türünün rozeti, sağ üstte sayı ve sınır.
func _ozgun_secenegini_kur(sira: HBoxContainer) -> void:
	_ozgun_resmi = _secenek_ekle(sira, Ozgun.SECIM, "", "", "", OZGUN_BOYUTU)
	var dugme: Button = _secenekler[Ozgun.SECIM]["dugme"]
	var basili: StyleBoxFlat = OzgunKarti.kutu()
	basili.bg_color = ArayuzTemasi.BASILI_YUZEY
	for durum: String in ["normal", "hover", "disabled"]:
		dugme.add_theme_stylebox_override(durum, OzgunKarti.kutu(0.5 if durum == "disabled" else 1.6))
	dugme.add_theme_stylebox_override("pressed", basili)
	var goruntu: TextureRect = _secenekler[Ozgun.SECIM]["resim"]
	goruntu.custom_minimum_size.y = OZGUN_EN_KUCUK_RESIM
	goruntu.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ust: HBoxContainer = Bilesenler.sira(4)
	ust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	goruntu.get_parent().add_child(ust)
	goruntu.get_parent().move_child(ust, 0)
	_ozgun_rozeti = Bilesenler.sira(0)
	_ozgun_rozeti.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ust.add_child(_ozgun_rozeti)
	ust.add_child(Bilesenler.esnek_bosluk())
	_ozgun_sayisi = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.VURGU)
	ust.add_child(_ozgun_sayisi)
	_ozgun_kilidi = Simgeler.dugum("kilit", 22.0)
	ust.add_child(_ozgun_kilidi)


## Üstte 3B modelin resmi, altında adı, fiyatı, süresi ve ne işe yaradığı; basılınca `anahtar` yayılır.
func _secenek_ekle(sira: HBoxContainer, anahtar: String, model: String, ad: String, aciklama: String,
		boyut: Vector2 = SECENEK_BOYUTU) -> ModelResmi:
	var resim: ModelResmi = ModelResmi.new(model)
	add_child(resim)
	if model != "":
		_resimler.append(resim)
	var dugme: Button = Bilesenler.ikincil_dugme("", "", boyut)
	dugme.pressed.connect(_secildi.bind(anahtar))
	sira.add_child(dugme)
	var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yigin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE,
			ArayuzTemasi.BOSLUK_1 + 4)
	yigin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yigin.alignment = BoxContainer.ALIGNMENT_CENTER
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
	_secenekler[anahtar] = {"dugme": dugme, "resim": goruntu, "ad": baslik_yazisi, "fiyat": fiyat, "sure": sure,
			"aciklama": alt}
	return resim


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


## Model resimlerini oyuncunun ülkesinin renginde çizer, özgün kartı ülkenin birimiyle doldurur.
func ulkeyi_ayarla(ulke: Ulke) -> void:
	var renk: Color = HaritaPaleti.ulke_rengi(ulke)
	for resim: ModelResmi in _resimler:
		resim.renk_ayarla(renk)
	var secenek: Dictionary = _secenekler[Ozgun.SECIM]
	(secenek["dugme"] as Button).visible = Ozgun.birim_var_mi(ulke.id)
	if not Ozgun.birim_var_mi(ulke.id):
		return
	_ozgun_resmi.agi_goster(OzgunModeller.birim(ulke.id, renk))
	var ad: Label = secenek["ad"]
	ad.text = Ozgun.birim_adi(ulke.id)
	Bilesenler.sigdir(ad, OZGUN_BOYUTU.x - 2.0 * (ArayuzTemasi.BOSLUK_1 + 4))
	Bilesenler.bosalt(_ozgun_rozeti)
	_ozgun_rozeti.add_child(Bilesenler.rozet(Dil.m("Özgün · %s") % BirlikTurleri.ad(Ozgun.birim_turu(ulke.id)),
			ArayuzTemasi.VURGU))
	(secenek["aciklama"] as Label).text = Ozgun.ozellik_metni(Ozgun.birim_ozelligi(ulke.id))


## `tumenler`: tür (ve Ozgun.SECIM) -> {"fiyat": oyuncunun ödeyeceği, "sure": saat}; özgünde ayrıca
## {"sayi", "sinir"}. Sınır dolunca özgün kart kapanır.
func tumenleri_ayarla(tumenler: Dictionary) -> void:
	for tur: String in tumenler:
		_secenegi_yaz(tur, float(tumenler[tur]["fiyat"]), int(tumenler[tur]["sure"]))
	if not tumenler.has(Ozgun.SECIM):
		return
	var ozgun: Dictionary = tumenler[Ozgun.SECIM]
	var dolu: bool = int(ozgun["sayi"]) >= int(ozgun["sinir"])
	_ozgun_sayisi.text = "%d/%d" % [ozgun["sayi"], ozgun["sinir"]]
	_ozgun_kilidi.visible = dolu
	_ozgun_sayisi.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI if dolu else ArayuzTemasi.VURGU)
	(_secenekler[Ozgun.SECIM]["dugme"] as Button).disabled = dolu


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


## 96 saat -> "4 gün", 114 saat -> "4,8 gün", 18 saat -> "18 saat".
static func _sure_metni(saat: int) -> String:
	if saat < 24:
		return Dil.adet("%d saat", saat)
	if saat % 24 == 0:
		return Dil.adet("%d gün", floori(saat / 24.0))
	return Dil.m("%s gün") % Bicim.ondalik("%.1f" % (saat / 24.0))
