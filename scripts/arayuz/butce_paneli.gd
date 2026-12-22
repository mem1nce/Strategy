class_name ButcePaneli
extends BaslikliPanel
## Üst çubuktaki ülke kartına dokununca açılan Bütçe paneli (STIL.md): üstte hazine, günlük net ve borç
## karoları; ortada gelir ve gider kalemleri; altta petrol ve maden durumu ile son 90 günün hazine
## grafiği. Yalnızca gösterir; veriyi main.gd hazırlar (bkz. main.gd, _butce_ozeti).

signal kapat_basildi
## "Politikalar" düğmesi (TASARIM 8m).
signal politikalar_basildi

const GENISLIK: float = 1280.0
const GRAFIK_BOYUTU: Vector2 = Vector2(0.0, 120.0)

var _hazine: IstatistikKarosu = null
var _net: IstatistikKarosu = null
var _borc: IstatistikKarosu = null
var _borc_cubugu: ProgressBar = null
var _gelirler: VBoxContainer = null
var _giderler: VBoxContainer = null
var _durum_yeri: HBoxContainer = null
var _grafik: HazineGrafigi = null
var _kaynaklar: GridContainer = null


func _init() -> void:
	super("Bütçe")
	custom_minimum_size.x = GENISLIK
	simge_ayarla("para")
	kapat_dugmesi_ekle()
	kapat_istendi.connect(func() -> void: kapat_basildi.emit())


func _ready() -> void:
	_durum_yeri = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	_durum_yeri.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sag_alan.add_child(_durum_yeri)
	var politikalar: Button = GenisDugme.new("Politikalar", "siyasi", Vector2(230.0, 64.0))
	politikalar.pressed.connect(func() -> void: politikalar_basildi.emit())
	sag_alan.add_child(politikalar)

	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1 + 4)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	govde.add_child(ust)
	_hazine = IstatistikKarosu.new("para", "Hazine", 300.0)
	_net = IstatistikKarosu.new("gelir", "Günlük net", 300.0)
	_borc = IstatistikKarosu.new("bildirim", "Borç / limit (90 günlük gelir)", 420.0)
	for karo: IstatistikKarosu in [_hazine, _net, _borc]:
		ust.add_child(karo)
	_borc_cubugu = Bilesenler.ilerleme_cubugu(ArayuzTemasi.TEHLIKE, 8.0)
	_borc.deger.get_parent().add_child(_borc_cubugu)

	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	govde.add_child(sutunlar)
	_gelirler = _kart_ekle(sutunlar, "Gelir (günlük)", ArayuzTemasi.BASARI)
	_giderler = _kart_ekle(sutunlar, "Gider (günlük)", ArayuzTemasi.TEHLIKE)

	# Kaynak tablosu ile hazine grafiği yan yana: panel 16:9 ekrana (büyük yazıyla da) sığsın.
	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	govde.add_child(alt)
	var kaynak_yeri: VBoxContainer = _kart_ekle(alt, "Kaynaklar", ArayuzTemasi.IKINCIL_YAZI, false)
	_kaynaklar = GridContainer.new()
	_kaynaklar.columns = 5
	_kaynaklar.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_3)
	_kaynaklar.add_theme_constant_override("v_separation", 6)
	kaynak_yeri.add_child(_kaynaklar)
	var grafik_yeri: VBoxContainer = _kart_ekle(alt, "Hazine, son 90 gün", ArayuzTemasi.IKINCIL_YAZI)
	_grafik = HazineGrafigi.new()
	_grafik.custom_minimum_size = GRAFIK_BOYUTU
	_grafik.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grafik_yeri.add_child(_grafik)
	hide()


## Küçük başlıklı kart; dönen yığına içeriği eklenir.
func _kart_ekle(ust: HBoxContainer, baslik_metni: String, renk: Color, genisler: bool = true) -> VBoxContainer:
	var kart: PanelContainer = Bilesenler.kart()
	if genisler:
		kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ust.add_child(kart)
	var yigin: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	kart.add_child(yigin)
	var yazi: Label = Bilesenler.bolum_basligi(baslik_metni)
	yazi.add_theme_color_override("font_color", renk)
	yigin.add_child(yazi)
	var icerik: VBoxContainer = Bilesenler.yigin(4)
	icerik.size_flags_vertical = Control.SIZE_EXPAND_FILL
	yigin.add_child(icerik)
	return icerik


## `ozet`: {"gelirler": [[simge, ad, değer]], "giderler": [[simge, ad, değer]], "net": float,
## "hazine": float, "borc": float, "limit": float, "iflas": bool, "gecmis": PackedFloat32Array}
func goster(ozet: Dictionary) -> void:
	_listeyi_doldur(_gelirler, ozet.get("gelirler", []), ArayuzTemasi.BASARI)
	_listeyi_doldur(_giderler, ozet.get("giderler", []), ArayuzTemasi.TEHLIKE)
	var hazine: float = float(ozet.get("hazine", 0.0))
	_hazine.deger_ayarla(Bicim.tutar(hazine), ArayuzTemasi.VURGU if hazine >= 0.0 else ArayuzTemasi.TEHLIKE)
	var net: float = float(ozet.get("net", 0.0))
	_net.deger_ayarla(Dil.m("%s%s/gün") % ["+" if net >= 0.0 else "", Bicim.tutar(net)],
			ArayuzTemasi.BASARI if net >= 0.0 else ArayuzTemasi.TEHLIKE)
	var borc: float = float(ozet.get("borc", 0.0))
	var limit: float = maxf(float(ozet.get("limit", 1.0)), 1.0)
	_borc.deger_ayarla(Dil.m("%s / %s") % [Bicim.kisa(borc), Bicim.kisa(limit)],
			ArayuzTemasi.TEHLIKE if borc > 0.0 else ArayuzTemasi.YAZI)
	_borc_cubugu.value = clampf(borc / limit, 0.0, 1.0)
	Bilesenler.bosalt(_durum_yeri)
	if bool(ozet.get("iflas", false)):
		_durum_yeri.add_child(Bilesenler.rozet("İflas: inşaat durdu", ArayuzTemasi.TEHLIKE))
	elif borc > 0.0:
		_durum_yeri.add_child(Bilesenler.rozet("Borçta: faiz işliyor", ArayuzTemasi.VURGU))
	_grafik.degerleri_ayarla(ozet.get("gecmis", PackedFloat32Array()))
	_kaynaklari_doldur(ozet.get("kaynaklar", []))
	Gecis.ac_gizliyse(self)


## Petrol ve maden: üretim, tüketim, dünya fiyatı (eğilim okuyla) ve durum (ihraç / ithal / açık).
## Her satır: [simge, ad, üretim, tüketim, fiyat, önceki fiyat, açık].
func _kaynaklari_doldur(satirlar: Array) -> void:
	Bilesenler.bosalt(_kaynaklar)
	for sutun: String in ["Kaynak", "Üretim", "Tüketim", "Dünya fiyatı", "Durum"]:
		var yazi: Label = Bilesenler.ikincil_yazi(sutun)
		ArayuzTemasi.yazi_ayarla(yazi, ArayuzTemasi.YAZI_MINIK)
		_kaynaklar.add_child(yazi)
	for satir: Array in satirlar:
		var ad: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
		ad.add_child(Simgeler.dugum(satir[0], 28.0))
		ad.add_child(_deger_yazisi(satir[1], ArayuzTemasi.YAZI))
		_kaynaklar.add_child(ad)
		var uretim: float = satir[2]
		var talep: float = satir[3]
		_kaynaklar.add_child(_deger_yazisi(Bicim.tutar(uretim), ArayuzTemasi.YAZI))
		_kaynaklar.add_child(_deger_yazisi(Bicim.tutar(talep), ArayuzTemasi.YAZI))
		var fiyat: float = satir[4]
		var onceki: float = satir[5]
		var ok: String = "→"
		var ok_rengi: Color = ArayuzTemasi.IKINCIL_YAZI
		if fiyat > onceki + 0.0005:
			ok = "↑"
			ok_rengi = ArayuzTemasi.TEHLIKE
		elif fiyat < onceki - 0.0005:
			ok = "↓"
			ok_rengi = ArayuzTemasi.BASARI
		_kaynaklar.add_child(_deger_yazisi(Dil.m("%s %s") % [Bicim.ondalik("%.2f" % fiyat), ok], ok_rengi))
		var acik: float = satir[6]
		var durum: String = "Dengede"
		var renk: Color = ArayuzTemasi.IKINCIL_YAZI
		if acik > 0.005:
			durum = Dil.m("Açık: %s (alınamıyor)") % Bicim.tutar(acik)
			renk = ArayuzTemasi.TEHLIKE
		elif uretim - talep > 0.005:
			durum = Dil.m("İhraç: %s") % Bicim.tutar(uretim - talep)
			renk = ArayuzTemasi.BASARI
		elif talep - uretim > 0.005:
			durum = Dil.m("İthal: %s") % Bicim.tutar(talep - uretim)
			renk = ArayuzTemasi.VURGU
		_kaynaklar.add_child(_deger_yazisi(durum, renk))


static func _deger_yazisi(metin: String, renk: Color) -> Label:
	return Bilesenler.deger_yazisi(metin, ArayuzTemasi.YAZI_KUCUK, renk)


func _listeyi_doldur(liste: VBoxContainer, satirlar: Array, renk: Color) -> void:
	Bilesenler.bosalt(liste)
	for satir: Array in satirlar:
		var oge: IstatistikSatiri = IstatistikSatiri.new(satir[0], satir[1])
		var deger: float = float(satir[2])
		oge.deger_ayarla(Bicim.tutar(deger), renk if absf(deger) >= 0.05 else ArayuzTemasi.SOLUK_YAZI)
		liste.add_child(oge)
