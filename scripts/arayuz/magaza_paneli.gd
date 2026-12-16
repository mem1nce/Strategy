class_name MagazaPaneli
extends PanelContainer
## Mağaza ekranı (TASARIM.md 10e-2, STIL.md): her ürün bir kart (simge, ad, açıklama, varsa
## açtığı temaların renk örnekleri, fiyat düğmesi ya da "Alındı"); altta geri yükleme. Ödemeyi
## Odeme yapar; burada yalnızca istenir ve sonucu gösterilir.

signal kapat_basildi
## Sahiplik değişti (satın alım, geri yükleme, sıfırlama): kilitler yenilenmeli.
signal sahiplik_degisti

const GENISLIK: float = 1320.0
const SATIN_AL_BOYUTU: Vector2 = Vector2(280.0, 104.0)
const ALT_DUGME_BOYUTU: Vector2 = Vector2(420.0, 96.0)
const SIMGE_BOYUTU: float = 56.0
const ORNEK_BOYUTU: Vector2 = Vector2(22.0, 22.0)
## Ürün kartlarının kaydırılan alanı (dört ürün ekrana sığmıyor).
const LISTE_YUKSEKLIGI: float = 600.0

var _kartlar: VBoxContainer = null
var _durum: Label = null
var _geri_yukle: Button = null
var _sifirla: Button = null
## Sonucu beklenen ürün; boş değilken düğmeler kapalıdır (aynı ürün iki kez istenmesin).
var _beklenen: String = ""


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Mağaza")
	panel.isaret_ayarla(Simgeler.dugum("magaza", 44.0, ArayuzTemasi.VURGU))
	add_child(panel)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	panel.sag_alan.add_child(kapat)
	panel.govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)

	_durum = Bilesenler.ikincil_yazi()
	panel.govde.add_child(_durum)
	var kaydirici: ScrollContainer = ScrollContainer.new()
	kaydirici.custom_minimum_size = Vector2(0.0, LISTE_YUKSEKLIGI)
	kaydirici.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.govde.add_child(kaydirici)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kartlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirici.add_child(_kartlar)

	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	panel.govde.add_child(alt)
	_geri_yukle = Bilesenler.ikincil_dugme("Satın alımları geri yükle", "", ALT_DUGME_BOYUTU)
	_geri_yukle.pressed.connect(func() -> void: Magaza.odeme.geri_yukle())
	alt.add_child(_geri_yukle)
	_sifirla = Bilesenler.ikincil_dugme("Denemeyi sıfırla", "", ALT_DUGME_BOYUTU)
	_sifirla.pressed.connect(_sifirlama_basildi)
	alt.add_child(_sifirla)

	Magaza.odeme.sonuc.connect(_sonuc_geldi)
	Magaza.odeme.geri_yuklendi.connect(_geri_yuklendi)
	yenile()


## Kartları ve durum yazısını baştan kurar.
func yenile() -> void:
	var odeme: Odeme = Magaza.odeme
	if odeme.deneme_mi():
		_durum_yaz("Deneme modu: gerçek para çekilmez.", ArayuzTemasi.VURGU)
	elif not odeme.hazir_mi():
		_durum_yaz("Mağaza şu an kullanılamıyor. Daha sonra yeniden dene.", ArayuzTemasi.IKINCIL_YAZI)
	else:
		_durum_yaz("Tek seferlik satın alımlar; oyun gücü satılmaz.", ArayuzTemasi.IKINCIL_YAZI)
	_geri_yukle.disabled = not odeme.hazir_mi()
	_sifirla.visible = odeme.deneme_mi()
	for cocuk: Node in _kartlar.get_children():
		cocuk.queue_free()
	for urun: Dictionary in Magaza.urunler():
		_kartlar.add_child(_kart(urun))


func _kart(urun: Dictionary) -> PanelContainer:
	var id: String = urun["id"]
	var kart: PanelContainer = Bilesenler.kart()
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	sira.add_child(Simgeler.dugum(str(urun["simge"]), SIMGE_BOYUTU, ArayuzTemasi.VURGU))
	var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(urun["ad"]), ArayuzTemasi.YAZI_ALT_BASLIK))
	var aciklama: Label = Bilesenler.ikincil_yazi(str(urun["aciklama"]))
	aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazilar.add_child(aciklama)
	var temalar: Array = (urun["acar"] as Dictionary).get("tema", [])
	if not temalar.is_empty():
		yazilar.add_child(_tema_ornekleri(temalar))

	var zaten_acik: bool = Magaza.zaten_acik_mi(urun)
	if Magaza.sahip_mi(id) or zaten_acik:
		var rozet: PanelContainer = Bilesenler.rozet("Sende zaten var" if zaten_acik else "Alındı",
				ArayuzTemasi.BASARI, ArayuzTemasi.VURGU_USTU)
		rozet.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sira.add_child(rozet)
		return kart
	var fiyat: String = Magaza.odeme.fiyat(id)
	var satin_al: Button = Bilesenler.ikincil_dugme("Satın al" if fiyat == "" else Dil.m("Satın al\n%s") % fiyat, "",
			SATIN_AL_BOYUTU)
	# Ekrandaki tek ana eylem ilk üründür (tam sürüm).
	if id == str(Magaza.urunler()[0]["id"]):
		satin_al.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	satin_al.disabled = not Magaza.odeme.hazir_mi() or _beklenen != ""
	satin_al.pressed.connect(_satin_al_basildi.bind(id))
	sira.add_child(satin_al)
	return kart


## Her temanın adı ve ülke renklerinden küçük kareler; sığmayan tema alt satıra geçer (tam sürüm
## kartında bütün temalar var).
func _tema_ornekleri(idler: Array) -> HFlowContainer:
	var sira: HFlowContainer = HFlowContainer.new()
	sira.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_3)
	sira.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_1)
	for t: Dictionary in HaritaPaleti.temalar():
		if not idler.has(t["id"]):
			continue
		var tema: HBoxContainer = Bilesenler.sira(0)
		var ad: Label = Bilesenler.ikincil_yazi(Dil.m("%s  ") % t["ad"])
		tema.add_child(ad)
		for renk: Variant in (t["ulkeler"] as Array):
			var kare: ColorRect = ColorRect.new()
			kare.color = Color(str(renk))
			kare.custom_minimum_size = ORNEK_BOYUTU
			kare.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tema.add_child(kare)
		sira.add_child(tema)
	return sira


func _satin_al_basildi(urun_id: String) -> void:
	if _beklenen != "":
		return
	_beklenen = urun_id
	yenile()
	Magaza.odeme.satin_al(urun_id)


func _sonuc_geldi(_urun_id: String, durum: Odeme.Durum) -> void:
	_beklenen = ""
	yenile()
	match durum:
		Odeme.Durum.TAMAM:
			_durum_yaz("Teşekkürler! Satın alım tamamlandı.", ArayuzTemasi.BASARI)
			sahiplik_degisti.emit()
		Odeme.Durum.IPTAL:
			_durum_yaz("Satın alım iptal edildi.", ArayuzTemasi.IKINCIL_YAZI)
		Odeme.Durum.HATA:
			_durum_yaz("Satın alım tamamlanamadı. Ücret alınmadıysa yeniden deneyebilirsin.", ArayuzTemasi.TEHLIKE)


func _geri_yuklendi(sayi: int) -> void:
	yenile()
	_durum_yaz(Dil.m("Geri yüklendi: %d ürün.") % sayi, ArayuzTemasi.BASARI)
	sahiplik_degisti.emit()


func _sifirlama_basildi() -> void:
	(Magaza.odeme as DenemeOdeme).sifirla()
	yenile()
	sahiplik_degisti.emit()


func _durum_yaz(metin: String, renk: Color) -> void:
	_durum.text = metin
	_durum.add_theme_color_override("font_color", renk)
