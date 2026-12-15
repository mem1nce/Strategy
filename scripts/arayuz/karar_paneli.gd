class_name KararPaneli
extends BaslikliPanel
## Ülke olayı kartı (bkz. TASARIM.md 8i): simge, başlık, kısa metin ve iki büyük seçenek düğmesi.
## Seçim yapılmadan kapanmaz; seçilince `secildi(sira)` yayılır ve panel gizlenir.

signal secildi(sira: int)

const GENISLIK: float = 1040.0
const DUGME_YUKSEKLIGI: float = 132.0
const SIMGE_BOYUTU: float = 48.0

var _metin: Label = null
var _secenekler: VBoxContainer = null
## Seçim bekleniyor mu (kapanma geçişi sırasında ikinci dokunuş sayılmasın).
var bekliyor: bool = false


func _init() -> void:
	super("")
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_metin = Bilesenler.ikincil_yazi()
	_metin.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_GOVDE)
	_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	govde.add_child(_metin)
	_secenekler = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	govde.add_child(_secenekler)
	hide()


## `ozet`: Kararlar.ozet() ({baslik, metin, simge, secenekler: [{ad, etki}]}).
func goster(ozet: Dictionary) -> void:
	baslik_ayarla(str(ozet.get("baslik", "")))
	isaret_ayarla(Simgeler.dugum(str(ozet.get("simge", "bilgi")), SIMGE_BOYUTU, ArayuzTemasi.VURGU))
	_metin.text = str(ozet.get("metin", ""))
	for eski: Node in _secenekler.get_children():
		eski.queue_free()
	var secenekler: Array = ozet.get("secenekler", [])
	for i: int in secenekler.size():
		var secenek: Dictionary = secenekler[i]
		var metin: String = "%s\n%s" % [str(secenek.get("ad", "")), str(secenek.get("etki", ""))]
		var dugme: Button = Bilesenler.birincil_dugme(metin, "", Vector2(0.0, DUGME_YUKSEKLIGI)) \
				if i == 0 else Bilesenler.ikincil_dugme(metin, "", Vector2(0.0, DUGME_YUKSEKLIGI))
		dugme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dugme.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sira: int = i
		dugme.pressed.connect(func() -> void:
			if not bekliyor:
				return
			bekliyor = false
			Gecis.kapat(self)
			secildi.emit(sira))
		_secenekler.add_child(dugme)
	bekliyor = true
	Gecis.ac(self)
