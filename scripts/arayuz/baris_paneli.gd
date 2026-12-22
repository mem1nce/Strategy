class_name BarisPaneli
extends PanelContainer
## Barış paneli (TASARIM.md 8d, STIL.md): başlıkta karşı ülke; savaş puanı çubuğu ve gerekçeleri;
## "Tazminat" ve "Bölge" sekmeleri (Öde/Ver … Yok … İste; tazminatta son seçenek "Kukla": karşı taraf
## kukla devlet olur, TASARIM 8l); devredilecek bölgelerin adları; kabul
## önizlemesi ve "Teklif et". Yalnızca gösterir: şart değişince `sart_degisti` yayılır, main.gd
## yeni özeti (bkz. main.gd, _baris_ozeti) hazırlayıp goster()'i yeniden çağırır.

signal kapat_basildi
signal sart_degisti(ulke_id: String, tazminat: int, bolge: int)
signal teklif_istendi(ulke_id: String, tazminat: int, bolge: int)

const GENISLIK: float = 1120.0
const BAYRAK_YUKSEKLIGI: float = 48.0
const SEKME_BOYUTU: Vector2 = Vector2(96.0, 64.0)
## Tazminat sekmelerinde "Kukla" seçeneğinin sinyalle giden değeri (gerçek tazminat değildir).
const KUKLA_TAZMINATI: int = 1000

var _panel: BaslikliPanel = null
var _puan_cubugu: ProgressBar = null
var _puan_yazisi: Label = null
var _gerekceler: VBoxContainer = null
var _tazminat_yeri: VBoxContainer = null
var _bolge_yeri: VBoxContainer = null
var _tazminat_sekmeleri: SekmeGrubu = null
var _bolge_sekmeleri: SekmeGrubu = null
var _bolge_adlari: Label = null
var _onizleme_rozeti: HBoxContainer = null
var _onizleme: Label = null
var _teklif: Button = null
var _ulke_id: String = ""
## Sekme sırası -> şart değeri (tazminat yüzdesi ya da bölge sayısı).
var _tazminat_degerleri: Array[int] = []
var _bolge_degerleri: Array[int] = []
var _tazminat: int = 0
var _bolge: int = 0


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_panel = BaslikliPanel.new("")
	add_child(_panel)
	_panel.kapat_dugmesi_ekle()
	_panel.kapat_istendi.connect(func() -> void: kapat_basildi.emit())

	var govde: VBoxContainer = _panel.govde
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)

	var kart: PanelContainer = Bilesenler.kart()
	govde.add_child(kart)
	var kart_ici: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	kart.add_child(kart_ici)
	var puan_sirasi: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	kart_ici.add_child(puan_sirasi)
	puan_sirasi.add_child(Bilesenler.baslik("Savaş puanın", ArayuzTemasi.YAZI_KUCUK))
	_puan_cubugu = Bilesenler.ilerleme_cubugu(ArayuzTemasi.VURGU, 12.0)
	_puan_cubugu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	puan_sirasi.add_child(_puan_cubugu)
	_puan_yazisi = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_ALT_BASLIK)
	_puan_yazisi.custom_minimum_size.x = 80.0
	_puan_yazisi.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	puan_sirasi.add_child(_puan_yazisi)
	_gerekceler = Bilesenler.yigin(2)
	kart_ici.add_child(_gerekceler)

	_tazminat_yeri = _sart_sirasi(govde, "Tazminat")
	_bolge_yeri = _sart_sirasi(govde, "Bölge")
	_bolge_adlari = Bilesenler.ikincil_yazi()
	_bolge_adlari.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	govde.add_child(_bolge_adlari)

	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	govde.add_child(alt)
	_onizleme_rozeti = Bilesenler.sira(0)
	alt.add_child(_onizleme_rozeti)
	_onizleme = Bilesenler.ikincil_yazi()
	_onizleme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_onizleme.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alt.add_child(_onizleme)
	_teklif = Bilesenler.birincil_dugme("Teklif et", "", Vector2(280.0, 96.0))
	_teklif.pressed.connect(func() -> void: teklif_istendi.emit(_ulke_id, _tazminat, _bolge))
	alt.add_child(_teklif)
	hide()


## Başlığı üstte, sekmeleri altta duran bir şart bölümü (sekmeler _sekmeleri_kur'da eklenir).
func _sart_sirasi(govde: VBoxContainer, ad: String) -> VBoxContainer:
	var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	govde.add_child(yigin)
	yigin.add_child(Bilesenler.bolum_basligi(ad))
	return yigin


## Sekmeler ilk gösterimde, denge dosyasındaki adım ve sınırlardan kurulur.
func _sekmeleri_kur(adim: int, azami_tazminat: int, azami_bolge: int) -> void:
	_tazminat_sekmeleri = SekmeGrubu.new()
	_tazminat_yeri.add_child(_tazminat_sekmeleri)
	var t: int = -azami_tazminat
	while t <= azami_tazminat:
		_tazminat_degerleri.append(t)
		var metin: String = "Yok" if t == 0 else (Dil.m("Öde %%%d") % -t if t < 0 else Dil.m("İste %%%d") % t)
		_kucuk_yazi(_tazminat_sekmeleri.ekle(metin, "", SEKME_BOYUTU, true))
		t += adim
	_tazminat_degerleri.append(KUKLA_TAZMINATI)
	_kucuk_yazi(_tazminat_sekmeleri.ekle("Kukla", "", SEKME_BOYUTU, true))
	_tazminat_sekmeleri.secildi.connect(func(sira: int) -> void:
		_tazminat = _tazminat_degerleri[sira]
		sart_degisti.emit(_ulke_id, _tazminat, _bolge))
	_bolge_sekmeleri = SekmeGrubu.new()
	_bolge_yeri.add_child(_bolge_sekmeleri)
	for b: int in range(-azami_bolge, azami_bolge + 1):
		_bolge_degerleri.append(b)
		var metin: String = "Yok" if b == 0 else (Dil.m("Ver %d") % -b if b < 0 else Dil.m("İste %d") % b)
		_kucuk_yazi(_bolge_sekmeleri.ekle(metin, "", SEKME_BOYUTU, true))
	_bolge_sekmeleri.secildi.connect(func(sira: int) -> void:
		_bolge = _bolge_degerleri[sira]
		sart_degisti.emit(_ulke_id, _tazminat, _bolge))


func _kucuk_yazi(dugme: Button) -> void:
	ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
	# Sekiz sekme yan yana sığsın diye yanlardaki iç boşluk dardır.
	for durum: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var kutu: StyleBoxFlat = (dugme.get_theme_stylebox(durum) as StyleBoxFlat).duplicate()
		kutu.content_margin_left = ArayuzTemasi.BOSLUK_1
		kutu.content_margin_right = ArayuzTemasi.BOSLUK_1
		dugme.add_theme_stylebox_override(durum, kutu)


## `ozet`: {"ulke": Ulke, "sart": Baris.sart_ozeti() sözlüğü, "bolge_adlari": Array[String],
## "tazminat_adimi": int, "azami_tazminat": int, "azami_bolge": int}.
func goster(ozet: Dictionary) -> void:
	var ulke: Ulke = ozet["ulke"]
	var sart: Dictionary = ozet["sart"]
	if _tazminat_sekmeleri == null:
		_sekmeleri_kur(int(ozet.get("tazminat_adimi", 10)), int(ozet.get("azami_tazminat", 30)),
				int(ozet.get("azami_bolge", 3)))
	# Seçili şart her zaman özetten gelir (main.gd saklar).
	_ulke_id = ulke.id
	_tazminat = KUKLA_TAZMINATI if bool(sart.get("kukla", false)) else int(sart["tazminat"])
	_bolge = int(sart["bolge"])
	_tazminat_sekmeleri.sec(_tazminat_degerleri.find(_tazminat))
	_bolge_sekmeleri.sec(_bolge_degerleri.find(_bolge))
	_panel.baslik_ayarla(Dil.m("Barış · %s") % ulke.ad)
	_panel.isaret_ayarla(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI))

	var puan: float = float(sart["puan"])
	_puan_cubugu.value = (puan + 100.0) / 200.0
	var renk: Color = ArayuzTemasi.BASARI if puan > 0.0 else (ArayuzTemasi.VURGU if puan == 0.0 else ArayuzTemasi.TEHLIKE)
	_puan_cubugu.add_theme_stylebox_override("fill", ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE_HAP, 0))
	_puan_yazisi.text = "%+d" % roundi(puan)
	_puan_yazisi.add_theme_color_override("font_color", renk)
	Bilesenler.bosalt(_gerekceler)
	var engel: String = str(sart.get("engel", ""))
	if engel != "":
		var engel_yazisi: Label = Bilesenler.ikincil_yazi(engel)
		engel_yazisi.add_theme_color_override("font_color", ArayuzTemasi.TEHLIKE)
		_gerekceler.add_child(engel_yazisi)
	var gerekceler: Array = sart.get("gerekceler", [])
	if gerekceler.is_empty() and engel == "":
		_gerekceler.add_child(Bilesenler.ikincil_yazi("Savaş başabaş gidiyor."))
	for gerekce: Array in gerekceler:
		var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
		var metin: Label = Bilesenler.ikincil_yazi(str(gerekce[0]))
		metin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		satir.add_child(metin)
		var deger: Label = Bilesenler.ikincil_yazi("%+d" % roundi(float(gerekce[1])))
		deger.add_theme_color_override("font_color", ArayuzTemasi.BASARI if float(gerekce[1]) > 0.0 else ArayuzTemasi.TEHLIKE)
		satir.add_child(deger)
		_gerekceler.add_child(satir)

	var adlar: Array = ozet.get("bolge_adlari", [])
	var gercek: int = int(sart["bolge"])
	var kukla_notu: String = ""
	if bool(sart.get("kukla", false)):
		kukla_notu = Dil.m("%s kuklan olur: gelirinin %%%d'ini sana öder, savaşlarına katılır. ") \
				% [ulke.ad, roundi(float(ozet.get("kukla_payi", 0.2)) * 100.0)]
	if _bolge == 0:
		_bolge_adlari.text = Dil.m("Bölge alışverişi yok.")
	elif adlar.is_empty():
		_bolge_adlari.text = Dil.m("Sınırda devredilebilecek bölge yok.")
	else:
		_bolge_adlari.text = Dil.m("%s: %s") % [Dil.m("İstenen") if gercek > 0 else Dil.m("Verilecek"), ", ".join(PackedStringArray(adlar))]
	_bolge_adlari.text = kukla_notu + _bolge_adlari.text

	Bilesenler.bosalt(_onizleme_rozeti)
	var kabul: bool = bool(sart["kabul"])
	_onizleme_rozeti.add_child(Bilesenler.rozet("Kabul eder" if kabul else "Reddeder",
			ArayuzTemasi.BASARI if kabul else ArayuzTemasi.TEHLIKE))
	_onizleme.text = engel if engel != "" else Dil.m("Puanın %+d · bu şart %+d istiyor") % [roundi(puan), roundi(float(sart["bedel"]))]
	Gecis.ac_gizliyse(self)


func ulke_id() -> String:
	return _ulke_id if Gecis.acik_mi(self) else ""
