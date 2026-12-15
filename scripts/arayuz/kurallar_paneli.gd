class_name KurallarPaneli
extends PanelContainer
## Özel kurallar paneli (TASARIM.md 5d, STIL.md): her kural bir kart (simge, ad, seçili seçeneğin
## açıklaması ve dokundukça seçenekler arasında dönen düğme; kilitliyse "Mağazada gör"). Altta
## başarım uyarısı, "Varsayılana dön" ve "Tamam". Oyun durumuna dokunmaz; seçimleri tutar.

signal kapat_basildi
signal magaza_istendi
## Seçimler değişti (yeni oyun panelindeki özet yazısı için).
signal degisti

const GENISLIK: float = 1400.0
const SECENEK_BOYUTU: Vector2 = Vector2(300.0, 104.0)
const ALT_DUGME_BOYUTU: Vector2 = Vector2(360.0, 104.0)
const SIMGE_BOYUTU: float = 56.0

## Kural id'si -> seçenek id'si (yalnızca varsayılandan farklılar; bkz. OzelKurallar.temizle).
var secimler: Dictionary[String, String] = {}
var _kartlar: VBoxContainer = null


func _ready() -> void:
	custom_minimum_size = Vector2(GENISLIK, 0.0)
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	var panel: BaslikliPanel = BaslikliPanel.new("Özel kurallar")
	panel.isaret_ayarla(Simgeler.dugum("ayarlar", 44.0, ArayuzTemasi.VURGU))
	add_child(panel)
	var kapat: Button = Bilesenler.ikincil_dugme("", "kapat", Vector2(96.0, 96.0))
	kapat.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kapat.pressed.connect(func() -> void: kapat_basildi.emit())
	panel.sag_alan.add_child(kapat)
	panel.govde.add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_2)
	panel.govde.add_child(Bilesenler.ikincil_yazi("Oyunun kurallarını değiştir. Oyun başlayınca kurallar değişmez."))
	_kartlar = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	panel.govde.add_child(_kartlar)

	var uyari: Label = Bilesenler.ikincil_yazi("Özel kurallarla başarım açılmaz.")
	uyari.add_theme_color_override("font_color", ArayuzTemasi.VURGU)
	panel.govde.add_child(uyari)
	var alt: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	alt.alignment = BoxContainer.ALIGNMENT_END
	panel.govde.add_child(alt)
	var varsayilan: Button = Bilesenler.ikincil_dugme("Varsayılana dön", "", ALT_DUGME_BOYUTU)
	varsayilan.pressed.connect(func() -> void:
		secimler = {}
		yenile()
		degisti.emit())
	alt.add_child(varsayilan)
	var tamam: Button = Bilesenler.birincil_dugme("Tamam", "", ALT_DUGME_BOYUTU)
	tamam.pressed.connect(func() -> void: kapat_basildi.emit())
	alt.add_child(tamam)
	yenile()


## Kartları baştan kurar (seçim ya da kilit değişince).
func yenile() -> void:
	if _kartlar == null:
		return
	for cocuk: Node in _kartlar.get_children():
		cocuk.queue_free()
	for t: Dictionary in OzelKurallar.tanimlar():
		_kartlar.add_child(_kart(t))


## Kaç kural varsayılandan farklı (yeni oyun panelindeki yazı için).
func degisik_sayisi() -> int:
	return secimler.size()


func _kart(t: Dictionary) -> PanelContainer:
	var id: String = t["id"]
	var kart: PanelContainer = Bilesenler.kart()
	var sira: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_3)
	kart.add_child(sira)
	var simge: TextureRect = Simgeler.dugum(str(t["simge"]), SIMGE_BOYUTU, ArayuzTemasi.VURGU)
	simge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(simge)
	var yazilar: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	yazilar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	yazilar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(yazilar)
	yazilar.add_child(Bilesenler.baslik(str(t["ad"]), ArayuzTemasi.YAZI_ALT_BASLIK))
	var secili: Dictionary = OzelKurallar.secenek(id, secimler.get(id, ""))
	var aciklama: Label = Bilesenler.ikincil_yazi(str(secili.get("aciklama", "")))
	aciklama.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yazilar.add_child(aciklama)

	var dugme: Button
	if Magaza.acik_mi("kural", id):
		var degismis: bool = secimler.has(id)
		dugme = Bilesenler.birincil_dugme(str(secili.get("ad", "")), "", SECENEK_BOYUTU) if degismis \
				else Bilesenler.ikincil_dugme(str(secili.get("ad", "")), "", SECENEK_BOYUTU)
		dugme.pressed.connect(func() -> void: _sonrakine_gec(t))
	else:
		dugme = Bilesenler.ikincil_dugme("Mağazada gör", "magaza", SECENEK_BOYUTU)
		dugme.pressed.connect(func() -> void: magaza_istendi.emit())
	dugme.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sira.add_child(dugme)
	return kart


## Kuralı bir sonraki seçeneğe geçirir (sondaysa başa döner).
func _sonrakine_gec(t: Dictionary) -> void:
	var id: String = t["id"]
	var secenekler: Array = t["secenekler"]
	var simdiki: String = str(OzelKurallar.secenek(id, secimler.get(id, "")).get("id", ""))
	var sira: int = 0
	for i: int in secenekler.size():
		if (secenekler[i] as Dictionary)["id"] == simdiki:
			sira = i
	var yeni: Dictionary = secimler.duplicate()
	yeni[id] = str((secenekler[(sira + 1) % secenekler.size()] as Dictionary)["id"])
	secimler = OzelKurallar.temizle(yeni)
	yenile()
	degisti.emit()
