class_name BasarimlarPaneli
extends MenuSayfasi
## Başarımlar sayfası (TASARIM.md 8h): başlıkta kaç tanesinin açıldığı, altında kartlar; açılanlar
## renkli simge ve tarihle, açılmayanlar soluk ve kilitli.

const SUTUN: int = 3
const CUBUK_GENISLIGI: float = 280.0

var _sayac: Label = null
var _cubuk: ProgressBar = null
var _izgara: GridContainer = null


func _init() -> void:
	super("Başarımlar")
	_cubuk = Bilesenler.ilerleme_cubugu()
	_cubuk.custom_minimum_size.x = CUBUK_GENISLIGI
	sag_alan.add_child(_cubuk)
	_sayac = Bilesenler.deger_yazisi("", ArayuzTemasi.YAZI_GOVDE)
	sag_alan.add_child(_sayac)
	var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(kaydirma)
	_izgara = GridContainer.new()
	_izgara.columns = SUTUN
	_izgara.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_izgara.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	_izgara.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
	kaydirma.add_child(_izgara)


## Kartları baştan doldurur (sayfa açılırken).
func yenile() -> void:
	Bilesenler.bosalt(_izgara)
	var sayi: int = 0
	for t: Dictionary in Basarimlar.tanimlar():
		var acik: bool = Basarimlar.acilanlar.has(str(t["id"]))
		sayi += int(acik)
		_izgara.add_child(_kart(t, acik))
	_sayac.text = "%d / %d" % [sayi, Basarimlar.tanimlar().size()]
	_cubuk.value = float(sayi) / maxi(1, Basarimlar.tanimlar().size())
	Bilesenler.kaydirilabilir_yap(_izgara)


func _kart(t: Dictionary, acik: bool) -> PanelContainer:
	var kart: PanelContainer = Bilesenler.renkli_kart(ArayuzTemasi.VURGU, ArayuzTemasi.BOSLUK_3) if acik else PanelContainer.new()
	if not acik:
		kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE,
				ArayuzTemasi.BOSLUK_3))
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	sira.add_child(Bilesenler.simge_karosu(str(t.get("simge", "basarim")),
			ArayuzTemasi.VURGU if acik else ArayuzTemasi.SOLUK_YAZI, 72.0))
	var yazilar: VBoxContainer = Bilesenler.yigin(4)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	var ad: Label = Bilesenler.baslik(str(t["ad"]), ArayuzTemasi.YAZI_GOVDE)
	yazilar.add_child(ad)
	yazilar.add_child(Bilesenler.aciklama(str(t["aciklama"])))
	if acik:
		var gun: int = Takvim.tarihten_unix(str(Basarimlar.acilanlar[str(t["id"])]))
		var tarih: Label = Bilesenler.deger_yazisi(Dil.m("Açıldı: %s") % Takvim.gun_metni(gun, 0),
				ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.VURGU)
		yazilar.add_child(tarih)
	else:
		ad.add_theme_color_override("font_color", ArayuzTemasi.IKINCIL_YAZI)
	return kart
