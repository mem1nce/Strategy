class_name YeniOyunPaneli
extends MenuSayfasi
## Yeni oyun sayfası (TASARIM.md 5): solda harita (5e), senaryo (5a), zorluk (5b) ve kurallar (savaş
## sisi, özel kurallar 5d); sağda seçilenlerin açıklaması ve "Başla". Kilitli bir seçenek seçilince
## "Başla" yerine "Mağazada gör" çıkar. Oyun durumuna dokunmaz; yalnızca seçimleri tutar.

signal basla_istendi
signal magaza_istendi
signal kurallar_istendi

const OZET_GENISLIGI: float = 540.0
const SECENEK_YUKSEKLIGI: float = 84.0
const SECENEK_ARALIGI: int = 12
const HARITA_SUTUNU: int = 3
const SENARYO_SUTUNU: int = 4

## Seferin ülke sayısını yazmak için (AnaMenu verir).
var dunya: Dunya = null
var kurallar_satiri: AyarSatiri = null
var _haritalar: Array[SecenekKarti] = []
var _senaryolar: Array[SecenekKarti] = []
var _zorluk: SekmeGrubu = null
var _savas_sisi: Anahtar = null
## Sağdaki özetin blokları: ad ve açıklama yazıları.
var _harita_ozeti: Array[Label] = []
var _senaryo_ozeti: Array[Label] = []
var _zorluk_ozeti: Array[Label] = []
var _kilit_karti: PanelContainer = null
var _kilit_yazisi: Label = null
var _basla: Button = null
## Kıta seferi: 0 = bütün dünya, sonrakiler Sefer.tanimlar() sırasıyla.
var _sefer_sirasi: int = 0
var _senaryo_sirasi: int = 0


func _init() -> void:
	super("Yeni oyun")
	var sutunlar: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	sutunlar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(sutunlar)
	var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	kaydirma.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sutunlar.add_child(kaydirma)
	var sol: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_3)
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(sol)
	_haritalari_kur(sol)
	_senaryolari_kur(sol)
	_zorlugu_kur(sol)
	_kurallari_kur(sol)
	Bilesenler.kaydirilabilir_yap(sol)
	sutunlar.add_child(_ozeti_kur())


func _haritalari_kur(ebeveyn: Control) -> void:
	var izgara: GridContainer = _bolum(ebeveyn, "Harita", HARITA_SUTUNU)
	var grup: ButtonGroup = ButtonGroup.new()
	var adlar: Array[String] = ["Bütün dünya"]
	for t: Dictionary in Sefer.tanimlar():
		adlar.append(str(t["ad"]))
	for i: int in adlar.size():
		var kart: SecenekKarti = SecenekKarti.new(adlar[i], Vector2(0.0, SECENEK_YUKSEKLIGI), grup)
		kart.pressed.connect(func() -> void:
			_sefer_sirasi = i
			_ozeti_yaz())
		izgara.add_child(kart)
		_haritalar.append(kart)


func _senaryolari_kur(ebeveyn: Control) -> void:
	var izgara: GridContainer = _bolum(ebeveyn, "Senaryo", SENARYO_SUTUNU)
	var grup: ButtonGroup = ButtonGroup.new()
	for i: int in Senaryo.tanimlar().size():
		var kart: SecenekKarti = SecenekKarti.new(str(Senaryo.tanimlar()[i]["ad"]), Vector2(0.0, SECENEK_YUKSEKLIGI), grup)
		kart.pressed.connect(func() -> void:
			_senaryo_sirasi = i
			_ozeti_yaz())
		izgara.add_child(kart)
		_senaryolar.append(kart)


func _zorlugu_kur(ebeveyn: Control) -> void:
	var bolum: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	ebeveyn.add_child(bolum)
	bolum.add_child(_bolum_adi("Zorluk"))
	_zorluk = SekmeGrubu.new()
	bolum.add_child(_zorluk)
	for t: Dictionary in Zorluk.tanimlar():
		_zorluk.ekle(str(t["ad"]), "", Vector2(0.0, 80.0), true)
	for i: int in Zorluk.tanimlar().size():
		if Zorluk.tanimlar()[i]["id"] == Zorluk.VARSAYILAN:
			_zorluk.sec(i)
	_zorluk.secildi.connect(func(_sira: int) -> void: _ozeti_yaz())


func _kurallari_kur(ebeveyn: Control) -> void:
	var sira: HBoxContainer = Bilesenler.sira(SECENEK_ARALIGI)
	ebeveyn.add_child(sira)
	_savas_sisi = Anahtar.new(true)
	sira.add_child(AyarSatiri.new("sis", "Savaş sisi", "Uzaktaki düşman tümenleri görünmez.", _savas_sisi))
	kurallar_satiri = AyarSatiri.new("kural", "Özel kurallar", "")
	kurallar_satiri.basildi.connect(func() -> void: kurallar_istendi.emit())
	sira.add_child(kurallar_satiri)
	kural_sayisini_yaz(0)


## Sağdaki özet kartı: üç blok, varsa kilit uyarısı ve ana düğme.
func _ozeti_kur() -> PanelContainer:
	var kart: PanelContainer = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE_BUYUK,
			ArayuzTemasi.BOSLUK_3))
	kart.custom_minimum_size.x = OZET_GENISLIGI
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	kart.add_child(dikey)
	var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dikey.add_child(kaydirma)
	var bloklar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	bloklar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(bloklar)
	_harita_ozeti = _ozet_blogu(bloklar, "dunya")
	bloklar.add_child(HSeparator.new())
	_senaryo_ozeti = _ozet_blogu(bloklar, "kitap")
	bloklar.add_child(HSeparator.new())
	_zorluk_ozeti = _ozet_blogu(bloklar, "gosterge")
	Bilesenler.kaydirilabilir_yap(bloklar)
	_kilit_karti = Bilesenler.renkli_kart(ArayuzTemasi.VURGU)
	var kilit: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	_kilit_karti.add_child(kilit)
	kilit.add_child(Simgeler.dugum("kilit", 30.0, ArayuzTemasi.VURGU))
	_kilit_yazisi = Bilesenler.aciklama()
	_kilit_yazisi.add_theme_color_override("font_color", ArayuzTemasi.YAZI)
	kilit.add_child(_kilit_yazisi)
	dikey.add_child(_kilit_karti)
	_basla = Bilesenler.birincil_dugme("Başla", "", Vector2(0.0, 108.0))
	_basla.pressed.connect(func() -> void: (basla_istendi if acik_mi() else magaza_istendi).emit())
	dikey.add_child(_basla)
	return kart


## Simgeli ad ve altında açıklama; ikisinin yazısını döndürür.
func _ozet_blogu(ebeveyn: Control, simge: String) -> Array[Label]:
	var blok: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	ebeveyn.add_child(blok)
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1 + 4)
	blok.add_child(ust)
	ust.add_child(Simgeler.dugum(simge, 34.0, ArayuzTemasi.VURGU))
	var ad: Label = Bilesenler.baslik("", ArayuzTemasi.YAZI_ALT_BASLIK - 2)
	ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ust.add_child(ad)
	var aciklama: Label = Bilesenler.aciklama()
	blok.add_child(aciklama)
	return [ad, aciklama]


func _bolum(ebeveyn: Control, ad: String, sutun: int) -> GridContainer:
	var bolum: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	ebeveyn.add_child(bolum)
	bolum.add_child(_bolum_adi(ad))
	var izgara: GridContainer = GridContainer.new()
	izgara.columns = sutun
	izgara.add_theme_constant_override("h_separation", SECENEK_ARALIGI)
	izgara.add_theme_constant_override("v_separation", SECENEK_ARALIGI)
	bolum.add_child(izgara)
	return izgara


static func _bolum_adi(ad: String) -> Label:
	return Bilesenler.deger_yazisi(ad, ArayuzTemasi.YAZI_KUCUK, ArayuzTemasi.IKINCIL_YAZI)


## Kilitleri ve özeti yeniler (satın alımdan sonra, sayfa açılırken).
func yenile() -> void:
	for i: int in _haritalar.size():
		_haritalar[i].kilitle(i > 0 and not Magaza.acik_mi("sefer", str(Sefer.tanimlar()[i - 1]["id"])))
	for i: int in _senaryolar.size():
		_senaryolar[i].kilitle(not Magaza.acik_mi("senaryo", str(Senaryo.tanimlar()[i]["id"])))
	_ozeti_yaz()


func _ozeti_yaz() -> void:
	for i: int in _haritalar.size():
		_haritalar[i].set_pressed_no_signal(i == _sefer_sirasi)
	for i: int in _senaryolar.size():
		_senaryolar[i].set_pressed_no_signal(i == _senaryo_sirasi)
	var sefer: Dictionary = Sefer.tanim(secili_sefer()) if secili_sefer() != "" else {}
	if sefer.is_empty():
		_harita_ozeti[0].text = "Bütün dünya"
		_harita_ozeti[1].text = Dil.m("Bütün ülkeler oyunda. Kazanmak için kıtandaki bölgelerin %%%d ya da fazlası.") \
				% roundi(Oyun.ZAFER_ORANI * 100)
	else:
		_harita_ozeti[0].text = str(sefer["ad"])
		_harita_ozeti[1].text = str(sefer.get("aciklama", ""))
		if dunya != null:
			_harita_ozeti[1].text += Dil.m("\n%d ülke; ötekiler donmuş. Kazanmak için bölgelerin %%%d ya da fazlası.") \
					% [Sefer.ulke_sayisi(dunya, secili_sefer()), roundi(Sefer.zafer_orani() * 100)]
	var senaryo: Dictionary = Senaryo.tanim(secili_senaryo())
	_senaryo_ozeti[0].text = str(senaryo.get("ad", ""))
	_senaryo_ozeti[1].text = str(senaryo.get("aciklama", ""))
	var zorluk: Dictionary = Zorluk.tanim(secili_zorluk())
	_zorluk_ozeti[0].text = str(zorluk.get("ad", ""))
	_zorluk_ozeti[1].text = str(zorluk.get("aciklama", ""))

	_kilit_karti.visible = not acik_mi()
	_kilit_yazisi.text = Dil.m("Kilitli: %s ile açılır.") % str(_acan_urun().get("ad", ""))
	_basla.text = "Başla" if acik_mi() else "Mağazada gör"


## Kilitli seçimlerin hepsini birden açan en dar ürün.
func _acan_urun() -> Dictionary:
	var senaryo_kilitli: bool = not Magaza.acik_mi("senaryo", secili_senaryo())
	if not Magaza.acik_mi("sefer", secili_sefer()):
		# İkisi de kilitliyse ikisini de açan tam sürümdür (ilk ürün).
		return Magaza.urunler()[0] if senaryo_kilitli else Magaza.paketi("sefer", secili_sefer())
	return Magaza.paketi("senaryo", secili_senaryo())


## Seçilenlerin hepsi açık mı (hiçbiri kilitli değil mi)?
func acik_mi() -> bool:
	return Magaza.acik_mi("senaryo", secili_senaryo()) and Magaza.acik_mi("sefer", secili_sefer())


func secili_senaryo() -> String:
	return str(Senaryo.tanimlar()[_senaryo_sirasi]["id"]) if not _senaryolar.is_empty() else Senaryo.VARSAYILAN


## Seçili seferin id'si; bütün dünya seçiliyse boş.
func secili_sefer() -> String:
	return str(Sefer.tanimlar()[_sefer_sirasi - 1]["id"]) if _sefer_sirasi > 0 else ""


func secili_zorluk() -> String:
	return str(Zorluk.tanimlar()[_zorluk.secili()]["id"]) if _zorluk.secili() >= 0 else Zorluk.VARSAYILAN


func savas_sisi() -> bool:
	return _savas_sisi.button_pressed


func senaryoyu_sec(senaryo_id: String) -> void:
	for i: int in _senaryolar.size():
		if str(Senaryo.tanimlar()[i]["id"]) == senaryo_id:
			_senaryo_sirasi = i
	_ozeti_yaz()


## Boş id bütün dünyadır.
func seferi_sec(sefer_id: String) -> void:
	_sefer_sirasi = 0
	for i: int in Sefer.tanimlar().size():
		if str(Sefer.tanimlar()[i]["id"]) == sefer_id:
			_sefer_sirasi = i + 1
	_ozeti_yaz()


func kural_sayisini_yaz(sayi: int) -> void:
	kurallar_satiri.aciklama_ayarla(Dil.m("%d kural değişik") % sayi if sayi > 0 else Dil.m("Hepsi olağan"))
	kurallar_satiri.aciklama.add_theme_color_override("font_color",
			ArayuzTemasi.VURGU if sayi > 0 else ArayuzTemasi.IKINCIL_YAZI)
