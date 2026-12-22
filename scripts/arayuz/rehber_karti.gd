class_name RehberKarti
extends PanelContainer
## Rehberin kartı (TASARIM.md 10e-1, STIL.md): solda simge, ortada başlık, "Adım 2/8" rozeti ve
## açıklama, sağda "Anladım" (birincil) ve "Atla". Ekranın üstünde, ortada durur.

signal anladim_basildi
signal atla_basildi

const GENISLIK: float = 1080.0
const DUGME_BOYUTU: Vector2 = Vector2(200.0, 72.0)

var _simge_yeri: HBoxContainer = null
var _baslik: Label = null
var _rozet_yeri: HBoxContainer = null
var _metin: Label = null


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	var zemin: StyleBoxFlat = ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_2)
	zemin.border_color = Color(ArayuzTemasi.VURGU, 0.45)
	zemin.content_margin_left = ArayuzTemasi.BOSLUK_3
	add_theme_stylebox_override("panel", zemin)
	Gecis.belirmeyi_bagla(self, Gecis.Hareket.USTTEN)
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
	ArayuzTemasi.yazi_ayarla(_metin, ArayuzTemasi.YAZI_KUCUK)
	_metin.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	yazilar.add_child(_metin)
	var dugmeler: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	dugmeler.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(dugmeler)
	var anladim: Button = GenisDugme.new("Anladım", "", DUGME_BOYUTU, ArayuzTemasi.BIRINCIL_DUGME)
	anladim.pressed.connect(func() -> void: anladim_basildi.emit())
	dugmeler.add_child(anladim)
	var atla: Button = GenisDugme.new("Rehberi kapat", "", DUGME_BOYUTU, ArayuzTemasi.SADE_DUGME)
	ArayuzTemasi.yazi_ayarla(atla, ArayuzTemasi.YAZI_KUCUK)
	atla.pressed.connect(func() -> void: atla_basildi.emit())
	dugmeler.add_child(atla)
	hide()


## `adim`: data/tutorial.json'daki bir adım; `sira` 1'den başlar.
func goster(adim: Dictionary, sira: int, toplam: int) -> void:
	Bilesenler.bosalt(_simge_yeri)
	_simge_yeri.add_child(Bilesenler.simge_karosu(str(adim.get("simge", "bilgi")), ArayuzTemasi.VURGU, 72.0))
	_baslik.text = str(adim.get("baslik", ""))
	Bilesenler.bosalt(_rozet_yeri)
	_rozet_yeri.add_child(Bilesenler.rozet(Dil.m("Adım %d/%d") % [sira, toplam]))
	_metin.text = str(adim.get("metin", ""))
	Gecis.ac_gizliyse(self)
