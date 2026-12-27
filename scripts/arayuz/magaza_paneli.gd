class_name MagazaPaneli
extends MenuSayfasi
## Mağaza sayfası (TASARIM.md 10e-2, STIL.md): üç sekme (Öne çıkan, Oynanış, Görünüm). Öne çıkanda en üstte
## Premium vitrini, altında iki koleksiyon ve destek; ötekilerde iki sütunda paketler. Ödemeyi Odeme yapar;
## burada yalnızca istenir ve sonucu gösterilir.

## Sahiplik değişti (satın alım, geri yükleme, sıfırlama): kilitler yenilenmeli.
signal sahiplik_degisti

const SUTUN: int = 2
const SATIN_AL_BOYUTU: Vector2 = Vector2(208.0, 96.0)
const PREMIUM_DUGMESI: Vector2 = Vector2(420.0, 104.0)
const SEKMELER: Array[Array] = [["one_cikan", "Öne çıkan", "yildiz_dolu"], ["oynanis", "Oynanış", "dunya"], ["gorunum", "Görünüm", "renk"]]
const SEKME_BOYUTU: Vector2 = Vector2(232.0, 72.0)
## Premium vitrinindeki modeller ve ekrandaki boyları.
const VITRIN_MODELLERI: Array[Array] = [["piyade", 170.0], ["zirhli", 230.0], ["ucak", 170.0]]
const VITRIN_GORUNUMU: String = "altin"
const VITRIN_TEMASI: String = "obsidyen"
const VITRIN_GENISLIGI: float = 640.0
const KART_MODELI: String = "zirhli"
const KART_MODEL_YUKSEKLIGI: float = 84.0
const MADDE_SIMGESI: float = 30.0

var _sekmeler: SekmeGrubu = null
var _kaydirma: ScrollContainer = null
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
	var ust: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	govde.add_child(ust)
	_sekmeler = SekmeGrubu.new()
	for s: Array in SEKMELER:
		_sekmeler.ekle(s[1], s[2], SEKME_BOYUTU)
	_sekmeler.secildi.connect(func(_sira: int) -> void:
		_kaydirma.scroll_vertical = 0
		_kartlari_kur())
	ust.add_child(_sekmeler)
	_durum = Bilesenler.aciklama()
	_durum.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_durum.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_durum.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ust.add_child(_durum)
	_kaydirma = Bilesenler.kaydirma_alani(0.0)
	_kaydirma.size_flags_vertical = Control.SIZE_EXPAND_FILL
	govde.add_child(_kaydirma)
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	_kartlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kaydirma.add_child(_kartlar)
	Magaza.odeme.sonuc.connect(_sonuc_geldi)
	Magaza.odeme.geri_yuklendi.connect(_geri_yuklendi)
	Magaza.odeme.geri_yuklenemedi.connect(func() -> void:
		_durum_yaz("Google Play'e bağlanılamadı. İnternetini denetleyip yeniden dene.", ArayuzTemasi.TEHLIKE_YAZISI))
	Magaza.odeme.degisti.connect(yenile)
	yenile()


## Sayfa açılırken fiyatlar ve sahiplik tazelenir.
func ac() -> void:
	super()
	Magaza.odeme.tazele()


## Verilen gruptaki ("one_cikan", "oynanis", "gorunum") sekmeyi açar.
func sekme_ac(grup: String) -> void:
	for i: int in SEKMELER.size():
		if SEKMELER[i][0] == grup:
			_sekmeler.sec(i)
	_kaydirma.scroll_vertical = 0
	yenile()


## Kartları ve durum yazısını baştan kurar.
func yenile() -> void:
	var odeme: Odeme = Magaza.odeme
	if odeme.deneme_mi():
		_durum_yaz("Deneme modu: gerçek para çekilmez.", ArayuzTemasi.VURGU)
	elif not odeme.hazir_mi():
		_durum_yaz("Mağaza şu an kullanılamıyor. İnternetini denetle.", ArayuzTemasi.IKINCIL_YAZI)
	else:
		_durum_yaz("Bir kez öde, hep senin. Oyun gücü satılmaz.", ArayuzTemasi.IKINCIL_YAZI)
	_sifirla.visible = odeme.deneme_mi()
	_kartlari_kur()


func _kartlari_kur() -> void:
	Bilesenler.bosalt(_kartlar)
	var grup: String = SEKMELER[_sekmeler.secili()][0]
	var izgara: GridContainer = GridContainer.new()
	izgara.columns = SUTUN
	izgara.add_theme_constant_override("h_separation", ArayuzTemasi.BOSLUK_2)
	izgara.add_theme_constant_override("v_separation", ArayuzTemasi.BOSLUK_2)
	for urun: Dictionary in Magaza.urunler():
		if urun["grup"] != grup:
			continue
		if urun["id"] == Magaza.PREMIUM:
			_kartlar.add_child(_premium_karti(urun))
		else:
			izgara.add_child(_kart(urun))
	_kartlar.add_child(izgara)
	Bilesenler.kaydirilabilir_yap(_kartlar)


# --- Premium vitrini ------------------------------------------------------------

## Solda ad, içindekiler ve düğme; sağda yalnızca Premium'da olan ordu ve harita teması.
func _premium_karti(urun: Dictionary) -> PanelContainer:
	var kart: PanelContainer = Bilesenler.renkli_kart(ArayuzTemasi.VURGU, ArayuzTemasi.BOSLUK_4)
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_4)
	kart.add_child(sira)
	var sol: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(sol)
	var baslik: Label = Bilesenler.gosteris_basligi(str(urun["ad"]), ArayuzTemasi.YAZI_BASLIK + 14)
	baslik.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	sol.add_child(baslik)
	sol.add_child(Bilesenler.aciklama(str(urun["aciklama"]), ArayuzTemasi.YAZI_KUCUK))
	var maddeler: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 2)
	sol.add_child(maddeler)
	for m: Dictionary in (urun["maddeler"] as Array):
		maddeler.add_child(_madde(str(m["simge"]), str(m["metin"])))

	var sag: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	sag.custom_minimum_size.x = VITRIN_GENISLIGI
	sag.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(sag)
	var modeller: HBoxContainer = Bilesenler.sira(0)
	modeller.alignment = BoxContainer.ALIGNMENT_CENTER
	sag.add_child(modeller)
	for m: Array in VITRIN_MODELLERI:
		modeller.add_child(_model_goruntusu(m[0], OrduGorunumleri.tanim(VITRIN_GORUNUMU), m[1]))
	for t: Dictionary in HaritaPaleti.temalar():
		if t["id"] == VITRIN_TEMASI:
			sag.add_child(RenkSeridi.new(HaritaPaleti.tema_renkleri(t), 28.0))
	var alt: Label = Bilesenler.ikincil_yazi("%s · %s" % [
			str(OrduGorunumleri.tanim(VITRIN_GORUNUMU)["ad"]), _tema_adi(VITRIN_TEMASI)])
	alt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sag.add_child(alt)
	var dugme: Control = _satin_al_alani(urun, PREMIUM_DUGMESI, true)
	dugme.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sag.add_child(dugme)
	var pay: String = _sahip_payi(urun)
	if pay != "":
		var yazi: Label = Bilesenler.ikincil_yazi(pay)
		yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sag.add_child(yazi)
	return kart


func _madde(simge: String, metin: String) -> HBoxContainer:
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	sira.add_child(Simgeler.dugum(simge, MADDE_SIMGESI, ArayuzTemasi.VURGU))
	var yazi: Label = Bilesenler.aciklama(metin, ArayuzTemasi.YAZI_KUCUK)
	yazi.add_theme_color_override("font_color", ArayuzTemasi.YAZI)
	yazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(yazi)
	return sira


static func _tema_adi(id: String) -> String:
	for t: Dictionary in HaritaPaleti.temalar():
		if t["id"] == id:
			return str(t["ad"])
	return ""


## Bir ordu görünümüyle boyanmış modelin resmi.
static func _model_goruntusu(model: String, gorunum: Dictionary, yukseklik: float) -> TextureRect:
	var goruntu: TextureRect = TextureRect.new()
	var resim: ModelResmi = ModelResmi.new(model, HaritaPaleti.VITRIN_RENGI, gorunum)
	goruntu.add_child(resim)
	goruntu.texture = resim.get_texture()
	goruntu.custom_minimum_size = Vector2(yukseklik * ModelResmi.BOYUT.x / ModelResmi.BOYUT.y, yukseklik)
	goruntu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	goruntu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	goruntu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	goruntu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return goruntu


# --- Paket kartı ----------------------------------------------------------------

func _kart(urun: Dictionary) -> PanelContainer:
	var kart: PanelContainer = PanelContainer.new()
	kart.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUKSEK_YUZEY, ArayuzTemasi.KOSE,
			ArayuzTemasi.BOSLUK_3))
	kart.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	var karo: PanelContainer = Bilesenler.simge_karosu(str(urun["simge"]), ArayuzTemasi.VURGU, 60.0)
	karo.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	sira.add_child(karo)
	var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(urun["ad"]), ArayuzTemasi.YAZI_GOVDE))
	yazilar.add_child(Bilesenler.aciklama(str(urun["aciklama"]), ArayuzTemasi.YAZI_MINIK + 2))
	var acar: Dictionary = urun["acar"]
	if urun["grup"] == "gorunum":
		if acar.has("ordu"):
			var ordular: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
			yazilar.add_child(ordular)
			for id: Variant in (acar["ordu"] as Array):
				ordular.add_child(_model_goruntusu(KART_MODELI, OrduGorunumleri.tanim(str(id)), KART_MODEL_YUKSEKLIGI))
		if acar.has("tema"):
			yazilar.add_child(_tema_ornekleri(acar["tema"]))
	var pay: String = _sahip_payi(urun)
	if pay != "":
		var yazi: Label = Bilesenler.aciklama(pay, ArayuzTemasi.YAZI_MINIK + 2)
		yazi.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
		yazilar.add_child(yazi)
	sira.add_child(_satin_al_alani(urun, SATIN_AL_BOYUTU, false))
	return kart


## Paketin bir kısmı zaten alınmışsa bunu açıkça yazar (oyuncu bilerek alsın); değilse boş.
func _sahip_payi(urun: Dictionary) -> String:
	if Magaza.sahip_mi(str(urun["id"])) or Magaza.zaten_acik_mi(urun):
		return ""
	var tekiller: Array[Dictionary] = Magaza.icindekiler(urun).filter(func(u: Dictionary) -> bool:
		return Magaza.icindekiler(u).is_empty())
	var sahip: int = tekiller.filter(func(u: Dictionary) -> bool:
		return Magaza.sahip_mi(str(u["id"])) or Magaza.zaten_acik_mi(u)).size()
	return Dil.m("İçindeki %d paketin %d tanesi sende zaten var.") % [tekiller.size(), sahip] if sahip > 0 else ""


## "Alındı" rozeti ya da fiyat düğmesi.
func _satin_al_alani(urun: Dictionary, boyut: Vector2, one_cikan: bool) -> Control:
	var id: String = urun["id"]
	var zaten_acik: bool = Magaza.zaten_acik_mi(urun)
	if Magaza.sahip_mi(id) or zaten_acik:
		return Bilesenler.rozet("Sende zaten var" if zaten_acik else "Alındı", ArayuzTemasi.BASARI)
	var fiyat: String = Magaza.odeme.fiyat(id)
	var satin_al: Button = null
	# Ekrandaki tek ana eylem Premium'dur.
	if one_cikan:
		satin_al = Bilesenler.birincil_dugme("Premium'u al" if fiyat == "" else Dil.m("Premium'u al · %s") % fiyat, "", boyut)
	else:
		satin_al = Bilesenler.ikincil_dugme("Satın al" if fiyat == "" else Dil.m("Satın al\n%s") % fiyat, "", boyut)
		ArayuzTemasi.yazi_ayarla(satin_al, ArayuzTemasi.YAZI_KUCUK)
	satin_al.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	satin_al.disabled = not Magaza.odeme.hazir_mi() or fiyat == "" or _beklenen != ""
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


# --- Satın alma -----------------------------------------------------------------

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
		Odeme.Durum.BEKLIYOR:
			_durum_yaz("Ödemen bekleniyor. Tamamlanınca paket kendiliğinden açılır.", ArayuzTemasi.VURGU)
		Odeme.Durum.HATA:
			_durum_yaz("Satın alım tamamlanamadı. Ücret alınmadıysa yeniden deneyebilirsin.", ArayuzTemasi.TEHLIKE_YAZISI)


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
