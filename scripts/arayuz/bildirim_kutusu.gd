class_name BildirimKutusu
extends VBoxContainer
## Dünyada olup oyuncuyu ilgilendiren olayları (sana savaş ilanı, bölge kaybı/kazancı, üretim bitti)
## sağda küçük kartlar olarak üst üste gösterir. Karta dokunmak onu kapatır ve (bölge id'si varsa)
## kamerayı ilgili bölgeye götürür. Zaman akarken kart bir süre sonra kendiliğinden solar; oyun
## duruyorken bekler ki oyuncu okuyabilsin. Teklif kartları (kabul / reddet) yanıtlanana kadar kalır.
##
## Ortada bir panel açıkken kartlar yalnızca simgelerini gösterecek kadar daralır (`daralt`): panelin
## üstüne binmezler. Zamanı durdurmaz.

## Bir bildirim kartına dokunulduğunda, ilgili bölge id'siyle (yoksa boş) yayılır.
signal bildirime_dokunuldu(bolge_id: String)
## Teklif kartında "Kabul" ya da "Reddet" basıldı (`tur`: "ticaret", "pakt", "ittifak").
signal teklif_yanitlandi(ulke_id: String, kabul: bool, tur: String)

const GENISLIK: float = 540.0
const DAR_GENISLIK: float = 96.0
const KART_YUKSEKLIGI: float = 96.0
const TEKLIF_DUGMESI: Vector2 = Vector2(80.0, 68.0)
## Aynı anda en fazla bu kadar kart gösterilir; yenisi gelince en eski olay kartı atılır.
const AZAMI_KART: int = 4
## Zaman akarken bir olay kartının ekranda kaldığı süre (gerçek saniye).
const OMUR: float = 16.0
const KAYMA_SURESI: float = 0.28

var _dar: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1)


func _process(delta: float) -> void:
	if Zaman.durdu:
		return
	for kart: Node in get_children():
		if kart.has_meta("kalan") and not kart.is_queued_for_deletion():
			var kalan: float = float(kart.get_meta("kalan")) - delta
			kart.set_meta("kalan", kalan)
			if kalan <= 0.0:
				_karti_kapat(kart)


## Yeni bir bildirim kartı ekler; en yeni en üstte durur. Kart: solda konunun renginde karo içinde
## simge (`simge`, art/icons), varsa ilgili ülkenin bayrağı, sağda metin.
func ekle(metin: String, bolge_id: String, ulke: Ulke = null, simge: String = "bildirim",
		vurgu: Color = ArayuzTemasi.VURGU) -> void:
	var kart: Button = Button.new()
	kart.focus_mode = Control.FOCUS_NONE
	kart.set_meta("kalan", OMUR)
	for durum: String in ["normal", "hover", "pressed", "hover_pressed"]:
		kart.add_theme_stylebox_override(durum, ArayuzTemasi.panel_kutusu(0, ArayuzTemasi.KOSE + 4))
	kart.pressed.connect(func() -> void:
		bildirime_dokunuldu.emit(bolge_id)
		_karti_kapat(kart))
	var icerik: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	icerik.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icerik.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icerik.offset_left = 18.0
	icerik.offset_right = -ArayuzTemasi.BOSLUK_2
	kart.add_child(icerik)
	icerik.add_child(Bilesenler.simge_karosu(simge, vurgu, 60.0))
	var genis: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	genis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	genis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	icerik.add_child(genis)
	kart.set_meta("genis", genis)
	genis.add_child(_metin_yazisi(metin))
	if ulke != null:
		genis.add_child(Bayraklar.dugum(ulke, 34.0))
	_karti_yerlestir(kart)


## Teklif kartı (ticaret, pakt, ittifak): solda bayrak, ortada ülkenin adı ve altında teklif (ör.
## "Ticaret anlaşması +1,0/gün"), sağda reddet (çarpı) ve kabul (onay işareti). Karta dokunmak bir şey
## yapmaz; yanıt verilince kapanır ve `teklif_yanitlandi` yayılır.
func teklif_ekle(metin: String, ulke: Ulke, tur: String = "ticaret") -> void:
	teklifi_kaldir(ulke.id, tur)
	var kart: PanelContainer = PanelContainer.new()
	kart.set_meta("teklif", "%s:%s" % [tur, ulke.id])
	var kutu: StyleBoxFlat = ArayuzTemasi.panel_kutusu(0, ArayuzTemasi.KOSE + 4)
	kutu.border_color = Color(ArayuzTemasi.BASARI, 0.5)
	kutu.content_margin_left = 18.0
	kutu.content_margin_right = 12.0
	kart.add_theme_stylebox_override("panel", kutu)
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	kart.add_child(sira)
	sira.add_child(Bayraklar.dugum(ulke, 45.0))
	var genis: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	genis.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sira.add_child(genis)
	kart.set_meta("genis", genis)
	var yazilar: VBoxContainer = Bilesenler.yigin(-2)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.alignment = BoxContainer.ALIGNMENT_CENTER
	genis.add_child(yazilar)
	var ad: Label = Bilesenler.deger_yazisi(ulke.ad)
	ad.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(ad)
	var teklif: Label = Bilesenler.deger_yazisi(metin, ArayuzTemasi.YAZI_MINIK, ArayuzTemasi.BASARI.lightened(0.25))
	teklif.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazilar.add_child(teklif)
	var ulke_id: String = ulke.id
	for secenek: Array in [["kapat", false, &""], ["onay", true, ArayuzTemasi.ONAY_DUGMESI]]:
		var dugme: Button = GenisDugme.new("", secenek[0], TEKLIF_DUGMESI, secenek[2])
		dugme.add_theme_constant_override("icon_max_width", 32)
		var kabul: bool = secenek[1]
		dugme.pressed.connect(func() -> void:
			_karti_kapat(kart)
			teklif_yanitlandi.emit(ulke_id, kabul, tur))
		genis.add_child(dugme)
	_karti_yerlestir(kart)


## Verilen ülkenin o türdeki teklif kartını (varsa) kaldırır: teklif yanıtlandı ya da düştü.
func teklifi_kaldir(ulke_id: String, tur: String = "ticaret") -> void:
	for cocuk: Node in get_children():
		if cocuk.get_meta("teklif", "") == "%s:%s" % [tur, ulke_id]:
			_karti_kapat(cocuk)


## Kartları yalnızca simgeleri görünecek kadar daraltır (ortada panel açıkken) ya da geri açar.
func daralt(dar: bool) -> void:
	if dar == _dar:
		return
	_dar = dar
	for kart: Node in get_children():
		_genisligi_uygula(kart as Control)


## Kartların şu anki genişliği (daraltılmışsa yalnızca simge kadar).
func genislik() -> float:
	return DAR_GENISLIK if _dar else GENISLIK


func _genisligi_uygula(kart: Control) -> void:
	kart.size_flags_horizontal = Control.SIZE_SHRINK_END
	kart.custom_minimum_size = Vector2(genislik(), KART_YUKSEKLIGI)
	(kart.get_meta("genis") as Control).visible = not _dar


static func _metin_yazisi(metin: String) -> Label:
	var yazi: Label = Label.new()
	yazi.text = metin
	yazi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# Yazı kartın bütün boyunu alır ve ortalanır: taşarsa "…" ile ikinci satırda kesilir.
	yazi.size_flags_vertical = Control.SIZE_FILL
	yazi.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	yazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazi.max_lines_visible = 2
	yazi.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	yazi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	yazi.add_theme_constant_override("line_spacing", -2)
	ArayuzTemasi.yazi_ayarla(yazi, 24)
	return yazi


func _karti_yerlestir(kart: Control) -> void:
	_genisligi_uygula(kart)
	add_child(kart)
	move_child(kart, 0)
	if not Ayarlar.animasyonlar_azaltilmis:
		kart.offset_transform_enabled = true
		kart.offset_transform_position = Vector2(GENISLIK, 0.0)
		kart.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT) \
				.tween_property(kart, "offset_transform_position", Vector2.ZERO, KAYMA_SURESI)
	_sigdir()


## Kart solarak kaybolur; animasyonlar azaltılmışsa hemen silinir.
func _karti_kapat(kart: Node) -> void:
	if kart.is_queued_for_deletion() or kart.has_meta("kapaniyor"):
		return
	kart.set_meta("kapaniyor", true)
	if Ayarlar.animasyonlar_azaltilmis or not is_inside_tree():
		kart.queue_free()
		return
	(kart as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween: Tween = kart.create_tween()
	tween.tween_property(kart, "modulate:a", 0.0, Gecis.KAPANMA_SURESI)
	tween.tween_callback(kart.queue_free)


## Kart sayısı sınırı aşınca en eski olay kartı atılır (teklifler yanıt beklediği için kalır).
func _sigdir() -> void:
	var kartlar: Array[Node] = []
	for cocuk: Node in get_children():
		if not cocuk.is_queued_for_deletion() and not cocuk.has_meta("kapaniyor"):
			kartlar.append(cocuk)
	if kartlar.size() <= AZAMI_KART:
		return
	for i: int in range(kartlar.size() - 1, -1, -1):
		if not kartlar[i].has_meta("teklif"):
			_karti_kapat(kartlar[i])
			return
	_karti_kapat(kartlar[kartlar.size() - 1])
