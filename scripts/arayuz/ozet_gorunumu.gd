class_name OzetGorunumu
extends VBoxContainer
## Oyun özeti (TASARIM.md 12): istatistik karoları, altında bölge / gelir / güç grafiği. Zafer ve
## kaybetme ekranında (SonucPaneli) ve Sıralama panelinin "Ülkem" sekmesinde kullanılır.

const GRAFIK_YUKSEKLIGI: float = 200.0
const SUTUN: int = 3
const KARO_GENISLIGI: float = 340.0
const SERILER: Array[Array] = [["Bölge", "bolge"], ["Gelir", "gelir"], ["Güç", "guc"]]

## "Tekrarı izle"ye basıldı (bkz. TekrarOynatici).
signal tekrar_istendi

var _karolar: GridContainer = null
var _grafik: OzetGrafigi = null
var _ozet: Dictionary = {}
var _seri: int = 0
var _tekrar: Button = null


func _init() -> void:
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_karolar = GridContainer.new()
	_karolar.columns = SUTUN
	_karolar.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_1)
	_karolar.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_1)
	add_child(_karolar)
	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	add_child(alt)
	var sekmeler: SekmeGrubu = SekmeGrubu.new()
	for seri: Array in SERILER:
		sekmeler.ekle(seri[0], "", Vector2(150.0, 60.0))
	sekmeler.secildi.connect(func(sira: int) -> void:
		_seri = sira
		_grafigi_yenile())
	alt.add_child(sekmeler)
	alt.add_child(Bilesenler.esnek_bosluk())
	# "Tekrarı izle" yalnızca tekrarı olan oyunda görünür.
	_tekrar = GenisDugme.new("Tekrarı izle", "oynat", Vector2(240.0, 68.0))
	_tekrar.pressed.connect(func() -> void: tekrar_istendi.emit())
	alt.add_child(_tekrar)
	_grafik = OzetGrafigi.new()
	_grafik.custom_minimum_size = Vector2(0.0, GRAFIK_YUKSEKLIGI)
	_grafik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_grafik)


## `ozet`: Tarihce.ozet() + "ilk_tarih", "son_tarih" (main.gd ekler).
func goster(ozet: Dictionary) -> void:
	_ozet = ozet
	Bilesenler.bosalt(_karolar)
	var ilk: Dictionary = ozet["ilk"]
	var son: Dictionary = ozet["son"]
	var sayac: Dictionary = ozet["sayaclar"]
	@warning_ignore("integer_division")
	var gun: int = (int(son["saat"]) - int(ilk["saat"])) / 24
	_karo("siyasi", "Ülke", str(ozet.get("ulke", "")))
	_karo("tarih", "Süre", _sure_yazisi(gun))
	_karo("gosterge", "Zorluk", str(ozet["zorluk"]))
	_karo("alan", "Bölge", Dil.m("%d → %d") % [ilk["bolge"], son["bolge"]], int(son["bolge"]) - int(ilk["bolge"]))
	_karo("gelir", "Günlük gelir", Dil.m("%s → %s") % [Bicim.tutar(ilk["gelir"]), Bicim.tutar(son["gelir"])],
			roundi(float(son["gelir"]) - float(ilk["gelir"])))
	var sira_farki: int = int(ilk["sira"]) - int(son["sira"]) if int(son["sira"]) > 0 else -1
	_karo("siralama", "Güç sırası", Dil.m("%s → %s") % [_sira_yazisi(ilk["sira"]), _sira_yazisi(son["sira"])], sira_farki)
	_karo("savas", "Kazandığın savaş", Dil.m("%d / %d") % [int(sayac.get("savas_kazanilan", 0)), int(sayac.get("savas", 0))])
	_karo("ordu", "Aldığın / verdiğin bölge", Dil.m("%d / %d") % [int(sayac.get("ele_gecirilen", 0)), int(sayac.get("kaybedilen", 0))])
	_karo("baris", "Teslim aldığın ülke", str(int(sayac.get("teslim_alinan", 0))))
	_tekrar.visible = bool(ozet.get("tekrar_var", false))
	_grafigi_yenile()


func _karo(simge: String, etiket: String, deger: String, yon: int = 0) -> void:
	var karo: IstatistikKarosu = IstatistikKarosu.new(simge, etiket, KARO_GENISLIGI)
	karo.etiket.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var renk: Color = ArayuzTemasi.YAZI
	if yon > 0:
		renk = ArayuzTemasi.BASARI
	elif yon < 0:
		renk = ArayuzTemasi.TEHLIKE
	karo.deger_ayarla(deger, renk)
	_karolar.add_child(karo)


func _grafigi_yenile() -> void:
	var degerler: PackedFloat32Array = PackedFloat32Array()
	var saatler: PackedInt32Array = PackedInt32Array()
	for nokta: Dictionary in (_ozet.get("noktalar", []) as Array):
		degerler.append(float(nokta[SERILER[_seri][1]]))
		saatler.append(int(nokta["saat"]))
	_grafik.ayarla(degerler, saatler, str(_ozet.get("ilk_tarih", "")), str(_ozet.get("son_tarih", "")))


static func _sira_yazisi(sira: int) -> String:
	return "%d." % sira if sira > 0 else "–"


## Örnek: "2 yıl 3 ay", "5 ay", "12 gün".
static func _sure_yazisi(gun: int) -> String:
	@warning_ignore("integer_division")
	var yil: int = gun / 365
	@warning_ignore("integer_division")
	var ay: int = (gun % 365) / 30
	if yil > 0:
		return "%s %s" % [Dil.adet("%d yıl", yil), Dil.adet("%d ay", ay)] if ay > 0 else Dil.adet("%d yıl", yil)
	return Dil.adet("%d ay", ay) if ay > 0 else Dil.adet("%d gün", gun)
