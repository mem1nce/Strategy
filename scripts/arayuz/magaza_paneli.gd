class_name MagazaPaneli
extends MenuSayfasi
## Mağaza sayfası (TASARIM.md 10e-2, STIL.md): en üstte tam sürüm, altında iki sütunda öteki ürünler
## (simge, ad, açıklama, varsa açtığı temaların renkleri, fiyat düğmesi ya da "Alındı"). Ödemeyi Odeme
## yapar; burada yalnızca istenir ve sonucu gösterilir.

## Sahiplik değişti (satın alım, geri yükleme, sıfırlama): kilitler yenilenmeli.
signal sahiplik_degisti

const SUTUN: int = 2
const SATIN_AL_BOYUTU: Vector2 = Vector2(208.0, 96.0)

var _kartlar: VBoxContainer = null
var _durum: Label = null
var _geri_yukle: Button = null
var _sifirla: Button = null
## Sonucu beklenen ürün; boş değilken düğmeler kapalıdır (aynı ürün iki kez istenmesin).
var _beklenen: String = ""


func _init() -> void:
	super("Mağaza")
	_sifirla = Bilesenler.ikincil_dugme("Denemeyi sıfırla")
	_sifirla.pressed.connect(_sifirlama_basildi)
	sag_alan.add_child(_sifirla)
	_geri_yukle = Bilesenler.ikincil_dugme("Satın alımları geri yükle", "bastan")
	_geri_yukle.pressed.connect(func() -> void: Magaza.odeme.geri_yukle())
	sag_alan.add_child(_geri_yukle)
	for dugme: Button in [_sifirla, _geri_yukle]:
		ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_KUCUK)
	govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	_durum = Bilesenler.aciklama()
	govde.add_child(_durum)
	var kaydirma: ScrollContainer = Bilesenler.kaydirma_alani(0.0)
	kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(kaydirma)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kartlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kaydirma.add_child(_kartlar)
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
	Bilesenler.bosalt(_kartlar)
	var izgara: GridContainer = GridContainer.new()
	izgara.columns = SUTUN
	izgara.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	izgara.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
	for urun: Dictionary in Magaza.urunler():
		# İlk ürün (tam sürüm) öne çıkar: bütün genişlikte, vurgulu kart.
		if _kartlar.get_child_count() == 0:
			_kartlar.add_child(_kart(urun, true))
			_kartlar.add_child(izgara)
		else:
			izgara.add_child(_kart(urun, false))
	Bilesenler.kaydirilabilir_yap(_kartlar)


func _kart(urun: Dictionary, one_cikan: bool) -> PanelContainer:
	var id: String = urun["id"]
	var kart: PanelContainer = null
	if one_cikan:
		kart = Bilesenler.renkli_kart(ArayuzTemasi.VURGU, ArayuzTemasi.BOSLUK_3)
	else:
		kart = PanelContainer.new()
		kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE,
				ArayuzTemasi.BOSLUK_3))
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	var karo: PanelContainer = Bilesenler.simge_karosu(str(urun["simge"]), ArayuzTemasi.VURGU, 72.0 if one_cikan else 60.0)
	karo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	sira.add_child(karo)
	var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(urun["ad"]), ArayuzTemasi.YAZI_ALT_BASLIK if one_cikan else ArayuzTemasi.YAZI_GOVDE))
	yazilar.add_child(Bilesenler.aciklama(str(urun["aciklama"]), ArayuzTemasi.YAZI_KUCUK if one_cikan else ArayuzTemasi.YAZI_MINIK + 2))
	var temalar: Array = (urun["acar"] as Dictionary).get("tema", [])
	if not temalar.is_empty() and not one_cikan:
		yazilar.add_child(_tema_ornekleri(temalar))
	sira.add_child(_satin_al_alani(urun, id, one_cikan))
	return kart


## Kartın sağı: "Alındı" rozeti ya da fiyat düğmesi.
func _satin_al_alani(urun: Dictionary, id: String, one_cikan: bool) -> Control:
	var zaten_acik: bool = Magaza.zaten_acik_mi(urun)
	if Magaza.sahip_mi(id) or zaten_acik:
		return Bilesenler.rozet("Sende zaten var" if zaten_acik else "Alındı", ArayuzTemasi.BASARI)
	var fiyat: String = Magaza.odeme.fiyat(id)
	var satin_al: Button = Bilesenler.ikincil_dugme("Satın al" if fiyat == "" else Dil.m("Satın al\n%s") % fiyat, "",
			SATIN_AL_BOYUTU)
	ArayuzTemasi.yazi_ayarla(satin_al, ArayuzTemasi.YAZI_KUCUK)
	# Ekrandaki tek ana eylem öne çıkan üründür (tam sürüm).
	if one_cikan:
		satin_al.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	satin_al.disabled = not Magaza.odeme.hazir_mi() or _beklenen != ""
	satin_al.pressed.connect(_satin_al_basildi.bind(id))
	return satin_al


## Her temanın adı ve renk şeridi yan yana.
func _tema_ornekleri(idler: Array) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	for t: Dictionary in HaritaPaleti.temalar():
		if not idler.has(t["id"]):
			continue
		var tema: VBoxContainer = Bilesenler.yigin(4)
		tema.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ad: Label = Bilesenler.ikincil_yazi(str(t["ad"]))
		ArayuzTemasi.yazi_ayarla(ad, ArayuzTemasi.YAZI_MINIK)
		tema.add_child(ad)
		tema.add_child(RenkSeridi.new(HaritaPaleti.tema_renkleri(t)))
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
