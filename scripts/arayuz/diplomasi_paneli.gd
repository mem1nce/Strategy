class_name DiplomasiPaneli
extends PanelContainer
## Yabancı bir ülkenin Diplomasi paneli (TASARIM.md 8a, STIL.md): başlıkta bayrak, ülke adı ve durum
## rozetleri; solda yakınlık çubuğu, gerekçeleri ve ülkenin müttefikleri; sağda eylemler (ittifak,
## saldırmazlık paktı, ticaret, ambargo, casus ağı). Yalnızca gösterir; veriyi main.gd hazırlar
## (bkz. main.gd, _diplomasi_ozeti) ve düğmeler `eylem_istendi` ile bildirilir.

signal kapat_basildi
## `eylem`: "ittifak", "ittifak_cik", "pakt", "ticaret", "ticaret_bitir", "ambargo", "ambargo_kaldir", "casus".
signal eylem_istendi(ulke_id: String, eylem: String)

const GENISLIK: float = 1200.0
const BAYRAK_YUKSEKLIGI: float = 48.0
const DUGME_BOYUTU: Vector2 = Vector2(460.0, 80.0)

var _panel: BaslikliPanel = null
var _rozetler: HBoxContainer = null
var _yakinlik_cubugu: ProgressBar = null
var _yakinlik_yazisi: Label = null
var _gerekceler: VBoxContainer = null
var _muttefikler: Label = null
var _ittifak: Button = null
var _pakt: Button = null
var _ticaret: Button = null
var _ambargo: Button = null
var _casus: Button = null
var _ulke_id: String = ""
var _ozet: Dictionary = {}


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_panel = BaslikliPanel.new("")
	add_child(_panel)
	_panel.kapat_dugmesi_ekle()
	_panel.kapat_istendi.connect(func() -> void: kapat_basildi.emit())

	_rozetler = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_panel.sag_alan.add_child(_rozetler)
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_panel.govde.add_child(sutunlar)

	var kart: PanelContainer = Bilesenler.kart()
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sutunlar.add_child(kart)
	var kart_ici: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 4)
	kart.add_child(kart_ici)
	var yakinlik_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	kart_ici.add_child(yakinlik_sirasi)
	var etiket: Label = Bilesenler.baslik("Sana yakınlığı", ArayuzTemasi.YAZI_KUCUK)
	etiket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yakinlik_sirasi.add_child(etiket)
	_yakinlik_yazisi = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_ALT_BASLIK)
	yakinlik_sirasi.add_child(_yakinlik_yazisi)
	_yakinlik_cubugu = Bilesenler.ilerleme_cubugu(ArayuzTemasi.VURGU, 12.0)
	kart_ici.add_child(_yakinlik_cubugu)
	_gerekceler = Bilesenler.yigin(4)
	kart_ici.add_child(_gerekceler)
	kart_ici.add_child(HSeparator.new())
	_muttefikler = Bilesenler.aciklama()
	kart_ici.add_child(_muttefikler)

	var eylemler: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	sutunlar.add_child(eylemler)
	_ittifak = _dugme(eylemler, "ittifak")
	_pakt = _dugme(eylemler, "baris")
	_ticaret = _dugme(eylemler, "ticaret")
	_ambargo = _dugme(eylemler, "ambargo")
	# Casus ağı: TASARIM 8o.
	_casus = _dugme(eylemler, "goz")
	_casus.pressed.connect(func() -> void: eylem_istendi.emit(_ulke_id, "casus"))
	_ittifak.pressed.connect(func() -> void:
		eylem_istendi.emit(_ulke_id, "ittifak_cik" if bool(_ozet.get("muttefik", false)) else "ittifak"))
	_pakt.pressed.connect(func() -> void: eylem_istendi.emit(_ulke_id, "pakt"))
	_ticaret.pressed.connect(func() -> void:
		eylem_istendi.emit(_ulke_id, "ticaret_bitir" if bool(_ozet.get("ticaret", false)) else "ticaret"))
	_ambargo.pressed.connect(func() -> void:
		eylem_istendi.emit(_ulke_id, "ambargo_kaldir" if bool(_ozet.get("ambargo_sen", false)) else "ambargo"))
	hide()


func _dugme(yer: Container, simge: String) -> Button:
	var dugme: Button = GenisDugme.new("", simge, DUGME_BOYUTU)
	dugme.alignment = HORIZONTAL_ALIGNMENT_LEFT
	dugme.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	dugme.add_theme_constant_override("icon_max_width", 34)
	dugme.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
	yer.add_child(dugme)
	return dugme


## `ozet`: {"ulke": Ulke, "yakinlik": float, "gerekceler": [[metin, puan]], "ittifak_esigi": float,
## "muttefik": bool, "pakt_gun": int (pakt yoksa 0), "ticaret": bool, "ambargo_sen": bool,
## "ambargo_ona": bool, "savasta": bool, "ateskes_gun": int (barış sonrası ateşkes yoksa 0), "muttefikleri": Array[String] (adlar),
## "ittifak_dolu": bool (iki taraftan birinin müttefik sınırı dolu), "casus": float (ağın doluluğu
## 0-1, ağ yoksa -1), "casus_bedeli": int}.
func goster(ozet: Dictionary) -> void:
	_ozet = ozet
	var ulke: Ulke = ozet["ulke"]
	_ulke_id = ulke.id
	_panel.baslik_ayarla(ulke.ad)
	_panel.isaret_ayarla(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))

	Bilesenler.bosalt(_rozetler)
	var savasta: bool = bool(ozet.get("savasta", false))
	var pakt_gun: int = int(ozet.get("pakt_gun", 0))
	if savasta:
		_rozetler.add_child(Bilesenler.rozet("Savaşta", ArayuzTemasi.TEHLIKE))
	var kukla_bagimsizlik: int = int(ozet.get("kukla_bagimsizlik", -1))
	if kukla_bagimsizlik >= 0:
		_rozetler.add_child(Bilesenler.rozet(Dil.m("Kuklan · bağımsızlık %%%d") % kukla_bagimsizlik, HaritaPaleti.MUTTEFIK_RENGI))
	elif str(ozet.get("efendi", "")) != "":
		_rozetler.add_child(Bilesenler.rozet(Dil.m("%s kuklası") % str(ozet["efendi"])))
	elif bool(ozet.get("muttefik", false)):
		_rozetler.add_child(Bilesenler.rozet("Müttefik", HaritaPaleti.MUTTEFIK_RENGI))
	if pakt_gun > 0:
		_rozetler.add_child(Bilesenler.rozet(Dil.adet("Saldırmazlık paktı · %d gün", pakt_gun), HaritaPaleti.PAKT_RENGI))
	var ateskes_gun: int = int(ozet.get("ateskes_gun", 0))
	if ateskes_gun > 0:
		_rozetler.add_child(Bilesenler.rozet(Dil.adet("Ateşkes · %d gün", ateskes_gun)))
	if bool(ozet.get("ticaret", false)):
		_rozetler.add_child(Bilesenler.rozet("Ticaret ortağı", ArayuzTemasi.BASARI))
	if bool(ozet.get("ambargo_sen", false)) or bool(ozet.get("ambargo_ona", false)):
		_rozetler.add_child(Bilesenler.rozet("Ambargo", ArayuzTemasi.VURGU))
	var casus: float = float(ozet.get("casus", -1.0))
	if casus >= 1.0:
		_rozetler.add_child(Bilesenler.rozet("Casus ağı · görüyorsun", ArayuzTemasi.BASARI))
	elif casus >= 0.0:
		_rozetler.add_child(Bilesenler.rozet(Dil.m("Casus ağı %%%d") % floori(casus * 100.0)))
	if _rozetler.get_child_count() == 0:
		_rozetler.add_child(Bilesenler.rozet("Tarafsız"))

	var yakinlik: float = float(ozet.get("yakinlik", 0.0))
	var esik: float = float(ozet.get("ittifak_esigi", 35.0))
	_yakinlik_cubugu.value = (yakinlik + 100.0) / 200.0
	var renk: Color = ArayuzTemasi.BASARI if yakinlik >= esik else (ArayuzTemasi.VURGU if yakinlik >= 0.0 else ArayuzTemasi.TEHLIKE)
	_yakinlik_cubugu.add_theme_stylebox_override("fill", ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE_HAP, 0))
	_yakinlik_yazisi.text = "%+d" % roundi(yakinlik)
	_yakinlik_yazisi.add_theme_color_override("font_color", renk)
	Bilesenler.bosalt(_gerekceler)
	var gerekceler: Array = ozet.get("gerekceler", [])
	if gerekceler.is_empty():
		_gerekceler.add_child(Bilesenler.ikincil_yazi("Aranızda özel bir ilişki yok."))
	for gerekce: Array in gerekceler:
		var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		satir.add_child(Bilesenler.aciklama(str(gerekce[0])))
		var puan: Label = Bilesenler.ikincil_yazi("%+d" % roundi(float(gerekce[1])))
		puan.add_theme_color_override("font_color", ArayuzTemasi.BASARI if float(gerekce[1]) > 0.0 else ArayuzTemasi.TEHLIKE)
		satir.add_child(puan)
		_gerekceler.add_child(satir)
	_gerekceler.add_child(Bilesenler.aciklama(Dil.m("İttifak için yakınlık en az %+d olmalı.") % roundi(esik)))
	var muttefikleri: Array = ozet.get("muttefikleri", [])
	_muttefikler.text = Dil.m("Müttefikleri: %s") % (", ".join(PackedStringArray(muttefikleri)) if not muttefikleri.is_empty() else Dil.m("yok"))

	var muttefik: bool = bool(ozet.get("muttefik", false))
	_ittifak.text = ("Bağımsızlık ver" if kukla_bagimsizlik >= 0 else "İttifaktan çık") if muttefik else "İttifak teklif et"
	_ittifak.theme_type_variation = ArayuzTemasi.TEHLIKE_DUGME if muttefik else &""
	_ittifak.disabled = savasta or (not muttefik and (bool(ozet.get("ittifak_dolu", false)) or str(ozet.get("efendi", "")) != ""))
	_pakt.text = Dil.adet("Pakt sürüyor (%d gün)", pakt_gun) if pakt_gun > 0 else "Saldırmazlık paktı teklif et"
	_pakt.disabled = savasta or pakt_gun > 0
	var ticaret: bool = bool(ozet.get("ticaret", false))
	_ticaret.text = "Ticaret anlaşmasını bitir" if ticaret else "Ticaret anlaşması teklif et"
	_ticaret.disabled = savasta or (not ticaret and bool(ozet.get("ambargo_sen", false)))
	var ambargo: bool = bool(ozet.get("ambargo_sen", false))
	_ambargo.text = "Ambargoyu kaldır" if ambargo else "Ambargo uygula"
	_ambargo.disabled = savasta
	_casus.text = "Casus ağını dağıt" if casus >= 0.0 else Dil.m("Casus ağı kur (%d)") % int(ozet.get("casus_bedeli", 0))
	_casus.theme_type_variation = ArayuzTemasi.TEHLIKE_DUGME if casus >= 0.0 else &""
	Gecis.ac_gizliyse(self)


func ulke_id() -> String:
	return _ulke_id if Gecis.acik_mi(self) else ""
