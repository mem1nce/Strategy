class_name Gecis
extends RefCounted
## Arayüzün kısa geçiş animasyonları: panellerin yumuşakça açılıp kapanması ve düğmelerin basılınca
## hafifçe küçülüp geri gelmesi. "Animasyonlar: Azaltılmış" (Ayarlar) seçiliyse hepsi anında olur.
## Simülasyonla ilgisi yoktur; yalnızca görünüşü değiştirir.
##
## Kayma ve büyüme `offset_transform` ile yapılır: düğümün yerleşimi ve dokunma alanı değişmez, bu
## yüzden kapların içindeki düğümlerde de güvenle kullanılır.

const SURE: float = 0.2
const KAPANMA_SURESI: float = 0.13
const BASILI_OLCEK: float = 0.95
const DUGME_SURESI: float = 0.09
## Panelin açılırken nereden geldiği (piksel) ve başlangıç ölçeği.
const KAYMA: float = 36.0
const BUYUME: float = 0.965
const META: StringName = &"gecis_tween"
const DUGME_META: StringName = &"dugme_tween"
const KAPANIYOR: StringName = &"kapaniyor"

## Panelin açılış hareketi: BUYUME ortadaki pencereler, ALTTAN alt sayfa, USTTEN ileti, YANDAN şerit.
enum Hareket { BUYUME, ALTTAN, USTTEN, SOLDAN, SAGDAN, YOK }


## Paneli gösterir; animasyonlar açıksa saydamdan belirirken yerine oturur.
static func ac(panel: CanvasItem, hareket: Hareket = Hareket.BUYUME) -> void:
	_eski_tweeni_durdur(panel)
	if Ayarlar.animasyonlar_azaltilmis or not panel.is_inside_tree():
		panel.modulate.a = 1.0
		panel.show()
		return
	# İşaret show()'dan önce konur: içindeki paneller (belirmeyi_bagla) ayrıca canlanmasın.
	panel.set_meta(META, true)
	panel.show()
	panel.modulate.a = 0.0
	var tween: Tween = panel.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, SURE)
	var dugum: Control = panel as Control
	if dugum != null and hareket != Hareket.YOK:
		dugum.offset_transform_enabled = true
		dugum.offset_transform_position = _baslangic_kaymasi(hareket)
		dugum.offset_transform_scale = Vector2.ONE * (BUYUME if hareket == Hareket.BUYUME else 1.0)
		tween.tween_property(dugum, "offset_transform_position", Vector2.ZERO, SURE * 1.3)
		tween.tween_property(dugum, "offset_transform_scale", Vector2.ONE, SURE * 1.3)
	tween.chain().tween_callback(_bitir.bind(panel))
	panel.set_meta(META, tween)


## Panel zaten açıksa (ve kapanmıyorsa) dokunmaz; içeriği yenilenen panel yeniden belirmesin.
static func ac_gizliyse(panel: CanvasItem, hareket: Hareket = Hareket.BUYUME) -> void:
	if not panel.visible or panel.has_meta(KAPANIYOR):
		ac(panel, hareket)


## Paneli gizler; animasyonlar açıksa solarak kaybolur.
static func kapat(panel: CanvasItem) -> void:
	if not panel.visible or panel.has_meta(KAPANIYOR):
		return
	_eski_tweeni_durdur(panel)
	if Ayarlar.animasyonlar_azaltilmis or not panel.is_inside_tree():
		panel.hide()
		return
	var tween: Tween = panel.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(panel, "modulate:a", 0.0, KAPANMA_SURESI)
	tween.tween_callback(func() -> void:
		panel.hide()
		_bitir(panel))
	panel.set_meta(META, tween)
	panel.set_meta(KAPANIYOR, true)


## Panel açık mı? Solarak kapanmakta olan panel kapalı sayılır.
static func acik_mi(panel: CanvasItem) -> bool:
	return panel.visible and not panel.has_meta(KAPANIYOR)


## Panel her görünür olduğunda (show() ile de açılsa) yumuşakça belirmesini sağlar. Kendisi ya da bir
## üst düğümü zaten canlanıyorsa karışmaz.
static func belirmeyi_bagla(panel: CanvasItem, hareket: Hareket = Hareket.BUYUME) -> void:
	panel.visibility_changed.connect(func() -> void:
		if panel.is_visible_in_tree() and not Ayarlar.animasyonlar_azaltilmis and not _canlaniyor_mu(panel):
			ac(panel, hareket))


static func _canlaniyor_mu(panel: Node) -> bool:
	var dugum: Node = panel
	while dugum != null:
		if dugum.has_meta(META):
			return true
		dugum = dugum.get_parent()
	return false


## Düğme basılınca hafifçe küçülür, bırakılınca geri gelir.
static func dugmeyi_bagla(dugme: BaseButton) -> void:
	dugme.button_down.connect(func() -> void: _olcekle(dugme, BASILI_OLCEK))
	dugme.button_up.connect(func() -> void: _olcekle(dugme, 1.0))


static func _olcekle(dugme: Control, olcek: float) -> void:
	if dugme.has_meta(DUGME_META):
		var eski: Variant = dugme.get_meta(DUGME_META)
		if eski is Tween and (eski as Tween).is_valid():
			(eski as Tween).kill()
		dugme.remove_meta(DUGME_META)
	if Ayarlar.animasyonlar_azaltilmis or not dugme.is_inside_tree():
		dugme.offset_transform_scale = Vector2.ONE
		return
	dugme.offset_transform_enabled = true
	var tween: Tween = dugme.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(dugme, "offset_transform_scale", Vector2(olcek, olcek), DUGME_SURESI)
	dugme.set_meta(DUGME_META, tween)


static func _baslangic_kaymasi(hareket: Hareket) -> Vector2:
	match hareket:
		Hareket.ALTTAN:
			return Vector2(0.0, KAYMA)
		Hareket.USTTEN:
			return Vector2(0.0, -KAYMA)
		Hareket.SOLDAN:
			return Vector2(-KAYMA, 0.0)
		Hareket.SAGDAN:
			return Vector2(KAYMA, 0.0)
	return Vector2.ZERO


static func _bitir(panel: CanvasItem) -> void:
	panel.modulate.a = 1.0
	if panel is Control:
		(panel as Control).offset_transform_enabled = false
		(panel as Control).offset_transform_position = Vector2.ZERO
		(panel as Control).offset_transform_scale = Vector2.ONE
	for isaret: StringName in [META, KAPANIYOR]:
		if panel.has_meta(isaret):
			panel.remove_meta(isaret)


static func _eski_tweeni_durdur(panel: CanvasItem) -> void:
	if panel.has_meta(META):
		var eski: Variant = panel.get_meta(META)
		if eski is Tween and (eski as Tween).is_valid():
			(eski as Tween).kill()
		_bitir(panel)
