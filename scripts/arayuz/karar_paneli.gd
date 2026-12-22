class_name KararPaneli
extends BaslikliPanel
## Ülke olayı kartı (bkz. TASARIM.md 8i): simge, başlık, kısa metin ve yan yana iki büyük seçenek (ad ve
## etkisi). Hiçbir seçenek öne çıkarılmaz: karar oyuncunundur. Seçim yapılmadan kapanmaz; seçilince
## `secildi(sira)` yayılır ve panel gizlenir.

signal secildi(sira: int)

const GENISLIK: float = 1080.0
const SECENEK_YUKSEKLIGI: float = 176.0

var _metin: Label = null
var _secenekler: HBoxContainer = null
## Seçim bekleniyor mu (kapanma geçişi sırasında ikinci dokunuş sayılmasın).
var bekliyor: bool = false


func _init() -> void:
	super("")
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_3)
	_metin = Bilesenler.aciklama("", ArayuzTemasi.YAZI_GOVDE)
	govde.add_child(_metin)
	_secenekler = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	govde.add_child(_secenekler)
	hide()


## `ozet`: Kararlar.ozet() ({baslik, metin, simge, secenekler: [{ad, etki}]}).
func goster(ozet: Dictionary) -> void:
	baslik_ayarla(str(ozet.get("baslik", "")))
	simge_ayarla(str(ozet.get("simge", "bilgi")))
	_metin.text = str(ozet.get("metin", ""))
	Bilesenler.bosalt(_secenekler)
	var secenekler: Array = ozet.get("secenekler", [])
	for i: int in secenekler.size():
		_secenekler.add_child(_secenek(secenekler[i], i))
	bekliyor = true
	Gecis.ac(self)


func _secenek(secenek: Dictionary, sira: int) -> Button:
	var dugme: Button = Bilesenler.ikincil_dugme("", "", Vector2(0.0, SECENEK_YUKSEKLIGI))
	dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ic: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, ArayuzTemasi.BOSLUK_3)
	ic.alignment = BoxContainer.ALIGNMENT_CENTER
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dugme.add_child(ic)
	var ad: Label = Bilesenler.baslik(str(secenek.get("ad", "")), ArayuzTemasi.YAZI_GOVDE)
	ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ad.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	ic.add_child(ad)
	ic.add_child(Bilesenler.aciklama(str(secenek.get("etki", ""))))
	dugme.pressed.connect(func() -> void:
		if not bekliyor:
			return
		bekliyor = false
		Gecis.kapat(self)
		secildi.emit(sira))
	return dugme
