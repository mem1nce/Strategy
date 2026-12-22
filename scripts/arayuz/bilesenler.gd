class_name Bilesenler
extends RefCounted
## Ortak arayüz bileşenlerinin kurucuları (bkz. STIL.md → Ortak bileşenler). Yeni ekranlar
## düğme, kart, rozet ve ilerleme çubuğunu buradan alır; daha büyük bileşenler kendi sınıflarıdır:
## BaslikliPanel, AltPanel, EylemDugmesi, SekmeGrubu, Anahtar, Surgu, AyarSatiri, IstatistikSatiri,
## IstatistikKarosu, ModalYeri, KisaIleti.

const SIMGE_BOYUTU: float = 40.0
const KARO_BOYUTU: float = 56.0
const BOSLUK_YILDIZ: int = 6


## Ekrandaki tek ana eylem: vurgu zeminli düğme. `simge` art/icons içindeki bir addır (boş olabilir).
static func birincil_dugme(metin: String, simge: String = "", boyut: Vector2 = ArayuzTemasi.DUGME_BOYUTU) -> Button:
	var dugme: Button = ikincil_dugme(metin, simge, boyut)
	dugme.theme_type_variation = ArayuzTemasi.BIRINCIL_DUGME
	return dugme


## Varsayılan düğme: yüksek yüzey zeminli, ince kenarlı.
static func ikincil_dugme(metin: String, simge: String = "", boyut: Vector2 = ArayuzTemasi.DUGME_BOYUTU) -> Button:
	var dugme: Button = Button.new()
	dugme.text = metin
	dugme.custom_minimum_size = boyut
	dugme.focus_mode = Control.FOCUS_NONE
	dugme.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if simge != "":
		dugme.icon = Simgeler.doku(simge)
		dugme.expand_icon = false
	return dugme


## Yalnızca simgesi olan kare düğme (96 × 96). `tur` verilmezse zeminsizdir (kapat, geri).
static func simge_dugmesi(simge: String, tur: StringName = ArayuzTemasi.SADE_DUGME) -> Button:
	var dugme: Button = ikincil_dugme("", simge, Vector2.ONE * ArayuzTemasi.DOKUNMA)
	dugme.theme_type_variation = tur
	dugme.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dugme.add_theme_constant_override("icon_max_width", 34)
	return dugme


## Araç düğmesi: üstte simge, altında küçük yazı; açılıp kapanır (ör. Sıralama, Teknoloji).
static func arac_dugmesi(metin: String, simge: String, boyut: Vector2 = Vector2(112.0, 100.0)) -> Button:
	var dugme: Button = ikincil_dugme(metin, simge, boyut)
	dugme.theme_type_variation = ArayuzTemasi.ARAC_DUGMESI
	dugme.toggle_mode = true
	dugme.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dugme.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	dugme.add_theme_constant_override("h_separation", 4)
	ArayuzTemasi.yazi_ayarla(dugme, ArayuzTemasi.YAZI_MINIK)
	dugme.add_theme_constant_override("icon_max_width", 36)
	return dugme


## Simgeli küçük değer: soluk simge ve yanında yarı kalın yazı.
## Yazıya `get_child(1)` ile ulaşılır.
static func simgeli_deger(simge: String, renk: Color = ArayuzTemasi.YAZI) -> HBoxContainer:
	var sonuc: HBoxContainer = sira(6)
	sonuc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sonuc.add_child(Simgeler.dugum(simge, 28.0, ArayuzTemasi.IKINCIL_YAZI))
	sonuc.add_child(deger_yazisi("", ArayuzTemasi.YAZI_KUCUK, renk))
	return sonuc


## Rengin hafif tonunda yuvarlak köşeli kare içinde simge (panel başlığı, liste satırı başı).
static func simge_karosu(simge: String, renk: Color = ArayuzTemasi.VURGU, boyut: float = KARO_BOYUTU) -> PanelContainer:
	var karo: PanelContainer = PanelContainer.new()
	karo.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.hafif(renk), ArayuzTemasi.KOSE, 0))
	karo.custom_minimum_size = Vector2(boyut, boyut)
	karo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	karo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	karo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var resim: TextureRect = Simgeler.dugum(simge, roundf(boyut * 0.6), renk)
	resim.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	karo.add_child(resim)
	return karo


## Panel içindeki ikinci katman kart.
static func kart() -> PanelContainer:
	var sonuc: PanelContainer = PanelContainer.new()
	sonuc.theme_type_variation = ArayuzTemasi.KART
	return sonuc


## Rengin hafif tonunda, ince renkli kenarlı kart (uyarı, bilgi, öne çıkan satır).
static func renkli_kart(renk: Color, ic_bosluk: int = ArayuzTemasi.BOSLUK_2) -> PanelContainer:
	var sonuc: PanelContainer = PanelContainer.new()
	var kutu: StyleBoxFlat = ArayuzTemasi.kutu(ArayuzTemasi.hafif(renk), ArayuzTemasi.KOSE, ic_bosluk)
	kutu.border_color = Color(renk, 0.35)
	kutu.set_border_width_all(2)
	sonuc.add_theme_stylebox_override("panel", kutu)
	return sonuc


## Küçük hap: rengin hafif tonunda zemin, aynı rengin açık tonunda yazı. Renk verilmezse yansızdır.
## `dolu` ise zemin rengin kendisidir (ör. okunmamış sayısı) ve yazı ona göre açık ya da koyudur.
static func rozet(metin: String, renk: Color = ArayuzTemasi.IKINCIL_YAZI, dolu: bool = false) -> PanelContainer:
	var sonuc: PanelContainer = PanelContainer.new()
	sonuc.theme_type_variation = ArayuzTemasi.ROZET
	sonuc.add_theme_stylebox_override("panel", ArayuzTemasi.rozet_kutusu(renk if dolu else ArayuzTemasi.hafif(renk)))
	sonuc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sonuc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.theme_type_variation = ArayuzTemasi.MINIK_YAZI_TURU
	yazi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	yazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var yazi_rengi: Color = renk.lightened(0.35)
	if dolu:
		yazi_rengi = ArayuzTemasi.VURGU_USTU if renk.get_luminance() > 0.45 else Color.WHITE
	yazi.add_theme_color_override("font_color", yazi_rengi)
	sonuc.add_child(yazi)
	return sonuc


## İnce, yuvarlak ilerleme çubuğu; dolgu rengi verilebilir (varsayılan vurgu).
static func ilerleme_cubugu(renk: Color = ArayuzTemasi.VURGU, yukseklik: float = 10.0) -> ProgressBar:
	var cubuk: ProgressBar = ProgressBar.new()
	cubuk.custom_minimum_size = Vector2(0.0, yukseklik)
	cubuk.show_percentage = false
	cubuk.max_value = 1.0
	cubuk.step = 0.0
	cubuk.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cubuk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if renk != ArayuzTemasi.VURGU:
		cubuk.add_theme_stylebox_override("fill", ArayuzTemasi.kutu(renk, ArayuzTemasi.KOSE_HAP, 0))
	return cubuk


## Mücadele yıldızları: `dolu` tanesi dolu, kalanı boş üç yıldız.
static func yildizlar(dolu: int, boyut: float) -> HBoxContainer:
	var sonuc: HBoxContainer = sira(BOSLUK_YILDIZ)
	sonuc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in Mucadele.YILDIZ_SAYISI:
		var acik: bool = i < dolu
		sonuc.add_child(Simgeler.dugum("yildiz_dolu" if acik else "yildiz", boyut,
				ArayuzTemasi.VURGU if acik else ArayuzTemasi.SOLUK_YAZI))
	return sonuc


## Panel ve kart başlığı (Inter 700).
static func baslik(metin: String, boyut: int = ArayuzTemasi.YAZI_BASLIK) -> Label:
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.theme_type_variation = ArayuzTemasi.BASLIK_YAZISI
	if boyut != ArayuzTemasi.YAZI_BASLIK:
		ArayuzTemasi.yazi_ayarla(yazi, boyut)
	return yazi


## Gösteriş başlığı (Cinzel): yalnızca oyun adı, zafer / yenilgi, ülke seçimi ve tam ekran şerit.
static func gosteris_basligi(metin: String, boyut: int = ArayuzTemasi.YAZI_BASLIK) -> Label:
	var yazi: Label = baslik(metin, boyut)
	yazi.theme_type_variation = ArayuzTemasi.GOSTERIS_YAZISI
	return yazi


## İkincil renkte küçük yazı.
static func ikincil_yazi(metin: String = "") -> Label:
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.theme_type_variation = ArayuzTemasi.IKINCIL_YAZI_TURU
	return yazi


## İkincil renkte, birden çok satıra bölünen açıklama.
static func aciklama(metin: String = "", boyut: int = ArayuzTemasi.YAZI_KUCUK) -> Label:
	var yazi: Label = ikincil_yazi(metin)
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if boyut != ArayuzTemasi.YAZI_KUCUK:
		ArayuzTemasi.yazi_ayarla(yazi, boyut)
	return yazi


## Yarı kalın değer yazısı (sayılar).
static func deger_yazisi(metin: String = "", boyut: int = ArayuzTemasi.YAZI_KUCUK, renk: Color = ArayuzTemasi.YAZI) -> Label:
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.add_theme_font_override("font", ArayuzTemasi.arayuz_fontu(600))
	ArayuzTemasi.yazi_ayarla(yazi, boyut)
	yazi.add_theme_color_override("font_color", renk)
	return yazi


## Yazı verilen genişliğe sığmıyorsa boyutunu küçültür (en az `en_kucuk`). Satıra bölünen yazıda en uzun
## sözcük ölçülür ki sözcük ortasından bölünmesin (İngilizce karşılıklar çoğu kez daha uzundur).
static func sigdir(yazi: Label, genislik: float, en_kucuk: int = 17) -> void:
	var font: Font = yazi.get_theme_font("font")
	var boyut: int = yazi.get_theme_font_size("font_size")
	var metin: String = yazi.tr(yazi.text)
	var parcalar: PackedStringArray = PackedStringArray([metin]) if yazi.autowrap_mode == TextServer.AUTOWRAP_OFF else metin.split(" ")
	var en_uzun: float = 0.0
	for parca: String in parcalar:
		en_uzun = maxf(en_uzun, font.get_string_size(parca, HORIZONTAL_ALIGNMENT_LEFT, -1.0, boyut).x)
	if en_uzun > genislik:
		yazi.add_theme_font_size_override("font_size", maxi(en_kucuk, floori(boyut * genislik / en_uzun)))


## Bölüm başlığı: listeleri ayıran küçük, soluk, yarı kalın yazı.
static func bolum_basligi(metin: String) -> Label:
	return deger_yazisi(metin, ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.SOLUK_YAZI)


## Kalan yeri dolduran boşluk (dokunuşu yutmaz).
static func esnek_bosluk() -> Control:
	var bosluk: Control = Control.new()
	bosluk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bosluk.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bosluk.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bosluk


## Yatay sıra (8'in katı aralıkla).
static func sira(aralik: int = ArayuzTemasi.BOSLUK_2) -> HBoxContainer:
	var sonuc: HBoxContainer = HBoxContainer.new()
	sonuc.add_theme_constant_override("separation", aralik)
	return sonuc


## Dikey yığın (8'in katı aralıkla).
static func yigin(aralik: int = ArayuzTemasi.BOSLUK_1) -> VBoxContainer:
	var sonuc: VBoxContainer = VBoxContainer.new()
	sonuc.add_theme_constant_override("separation", aralik)
	return sonuc


## Yer kalmayınca alt satıra geçen sıra.
static func akis(aralik: int = ArayuzTemasi.BOSLUK_1) -> HFlowContainer:
	var sonuc: HFlowContainer = HFlowContainer.new()
	sonuc.add_theme_constant_override("h_separation", aralik)
	sonuc.add_theme_constant_override("v_separation", aralik)
	return sonuc


## Parmakla kaydırılan dikey alan. İçindeki düğmelere basılı tutup sürüklemek de kaydırır; bunun için
## içerik eklendikten sonra `kaydirilabilir_yap(icerik)` çağrılır.
static func kaydirma_alani(yukseklik: float) -> ScrollContainer:
	var alan: ScrollContainer = ScrollContainer.new()
	alan.custom_minimum_size = Vector2(0.0, yukseklik)
	alan.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	alan.scroll_deadzone = 12
	return alan


## Verilen düğümün ve altındakilerin dokunuşu, basmayı engellemeden kaydırma alanına da iletmesini sağlar.
static func kaydirilabilir_yap(dugum: Node) -> void:
	var kontrol: Control = dugum as Control
	if kontrol != null and kontrol.mouse_filter == Control.MOUSE_FILTER_STOP and not (kontrol is Range and kontrol is not ProgressBar):
		kontrol.mouse_filter = Control.MOUSE_FILTER_PASS
	for cocuk: Node in dugum.get_children():
		kaydirilabilir_yap(cocuk)


## Kabın içindekileri siler (yeniden doldurmadan önce).
static func bosalt(kap: Node) -> void:
	for cocuk: Node in kap.get_children():
		kap.remove_child(cocuk)
		cocuk.queue_free()
