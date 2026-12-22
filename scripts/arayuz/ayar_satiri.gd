class_name AyarSatiri
extends PanelContainer
## Ayar satırı (STIL.md): solda simge, ad ve kısa açıklama; sağda denetim (Anahtar, SekmeGrubu, Surgu
## ya da düğme). Anahtarlı satırın tamamına dokunmak anahtarı çevirir. Denetim verilmezse satır başka
## bir sayfaya geçiştir: sağında ok durur, dokununca `basildi` yayılır.

signal basildi

var baslik: Label = null
var aciklama: Label = null
var denetim: Control = null


func _init(simge: String, ad: String, aciklama_metni: String, denetim_: Control = null) -> void:
	denetim = denetim_
	add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE, 0))
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if denetim == null:
		_satiri_dokunulur_yap(basildi.emit)
	elif denetim is Anahtar:
		var anahtar: Anahtar = denetim as Anahtar
		_satiri_dokunulur_yap(func() -> void:
			if not anahtar.disabled:
				anahtar.button_pressed = not anahtar.button_pressed)
	var kenar: MarginContainer = MarginContainer.new()
	kenar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kenar.add_theme_constant_override("margin_left", ArayuzTemasi.BOSLUK_3)
	kenar.add_theme_constant_override("margin_right", ArayuzTemasi.BOSLUK_1 if denetim != null else ArayuzTemasi.BOSLUK_3)
	add_child(kenar)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kenar.add_child(sira)
	if simge != "":
		sira.add_child(Simgeler.dugum(simge, 36.0, ArayuzTemasi.IKINCIL_YAZI))
	# Açıklama iki satıra taşarsa satır uzar; yazı kenara değmez.
	var yazi_kenari: MarginContainer = MarginContainer.new()
	yazi_kenari.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yazi_kenari.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazi_kenari.custom_minimum_size.y = ArayuzTemasi.DOKUNMA + 8.0
	yazi_kenari.add_theme_constant_override("margin_top", ArayuzTemasi.BOSLUK_1)
	yazi_kenari.add_theme_constant_override("margin_bottom", ArayuzTemasi.BOSLUK_1)
	sira.add_child(yazi_kenari)
	var yazilar: VBoxContainer = Bilesenler.yigin(0)
	yazilar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	yazi_kenari.add_child(yazilar)
	baslik = Label.new()
	baslik.text = ad
	baslik.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(500))
	yazilar.add_child(baslik)
	aciklama = Bilesenler.aciklama("", ArayuzTemasi.YAZI_MINIK)
	yazilar.add_child(aciklama)
	aciklama_ayarla(aciklama_metni)
	sira.add_child(denetim if denetim != null else Simgeler.dugum("ok_sag", 32.0, ArayuzTemasi.SOLUK_YAZI))


func aciklama_ayarla(metin: String) -> void:
	aciklama.text = metin
	aciklama.visible = metin != ""


## Satırın arkasına bütün satırı kaplayan bir düğme koyar: yazıya dokunmak da işe yarar.
func _satiri_dokunulur_yap(is_: Callable) -> void:
	var dokunma: Button = Button.new()
	dokunma.focus_mode = Control.FOCUS_NONE
	var bos: StyleBoxEmpty = StyleBoxEmpty.new()
	var basili: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.BASILI_YUZEY, ArayuzTemasi.KOSE, 0)
	for durum: String in ["normal", "hover", "disabled"]:
		dokunma.add_theme_stylebox_override(durum, bos)
	for durum: String in ["pressed", "hover_pressed"]:
		dokunma.add_theme_stylebox_override(durum, basili)
	dokunma.pressed.connect(is_)
	add_child(dokunma)
