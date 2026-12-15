class_name RehberKarti
extends PanelContainer
## Rehberin kartı (TASARIM.md 10e-1, STIL.md): solda simge, ortada başlık, "Adım 2/8" rozeti ve
## açıklama, sağda "Anladım" (birincil) ve "Atla". Ekranın üstünde, ortada durur.

signal anladim_basildi
signal atla_basildi

const GENISLIK: float = 1000.0
const DUGME_BOYUTU: Vector2 = Vector2(190.0, 96.0)

var _simge_yeri: HBoxContainer = null
var _baslik: Label = null
var _rozet_yeri: HBoxContainer = null
var _metin: Label = null


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	var zemin: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.YUZEY, ArayuzTemasi.KOSE_BUYUK, ArayuzTemasi.BOSLUK_2)
	zemin.border_color = ArayuzTemasi.VURGU
	zemin.border_width_left = 6
	zemin.shadow_color = ArayuzTemasi.GOLGE_RENGI
	zemin.shadow_size = 10
	zemin.shadow_offset = Vector2(0.0, 4.0)
	add_theme_stylebox_override("panel", zemin)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	add_child(sira)
	_simge_yeri = Bilesenler.sira(0)
	_simge_yeri.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(_simge_yeri)
	var yazilar: VBoxContainer = Bilesenler.yigin(4)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(yazilar)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	yazilar.add_child(ust)
	_baslik = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK)
	ust.add_child(_baslik)
	_rozet_yeri = Bilesenler.sira(0)
	_rozet_yeri.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ust.add_child(_rozet_yeri)
	_metin = Label.new()
	_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_metin.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	_metin.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	yazilar.add_child(_metin)
	var dugmeler: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	dugmeler.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(dugmeler)
	var anladim: Button = Bilesenler.birincil_dugme("Anladım", "", DUGME_BOYUTU)
	anladim.pressed.connect(func() -> void: anladim_basildi.emit())
	dugmeler.add_child(anladim)
	var atla: Button = Bilesenler.ikincil_dugme("Rehberi kapat", "", DUGME_BOYUTU)
	atla.add_theme_font_size_override("font_size", ArayuzTemasi.YAZI_KUCUK)
	atla.pressed.connect(func() -> void: atla_basildi.emit())
	dugmeler.add_child(atla)
	hide()


## `adim`: data/tutorial.json'daki bir adım; `sira` 1'den başlar.
func goster(adim: Dictionary, sira: int, toplam: int) -> void:
	for cocuk: Node in _simge_yeri.get_children():
		cocuk.queue_free()
	_simge_yeri.add_child(Simgeler.dugum(str(adim.get("simge", "bilgi")), 48.0, ArayuzTemasi.VURGU))
	_baslik.text = str(adim.get("baslik", ""))
	for cocuk: Node in _rozet_yeri.get_children():
		cocuk.queue_free()
	_rozet_yeri.add_child(Bilesenler.rozet(Dil.m("Adım %d/%d") % [sira, toplam]))
	_metin.text = str(adim.get("metin", ""))
	show()
