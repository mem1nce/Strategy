class_name BaslikliPanel
extends PanelContainer
## Ortak "başlıklı panel" bileşeni (STIL.md): üstte isteğe bağlı bayrak ya da simge ile başlık,
## sağında isteğe bağlı öğeler ve kapat düğmesi, altında `govde`.

## Kapat düğmesine basıldı (bkz. kapat_dugmesi_ekle).
signal kapat_istendi

var baslik_sirasi: HBoxContainer = null
var baslik: Label = null
## Başlık satırının sağındaki öğeler (ör. rozet) buraya eklenir; kapat düğmesi onların sağındadır.
var sag_alan: HBoxContainer = null
var govde: VBoxContainer = null
var _isaret: Control = null


func _init(metin: String = "") -> void:
	var dikey: VBoxContainer = Bilesenler.yigin(ArayuzTemasi.BOSLUK_2)
	add_child(dikey)
	baslik_sirasi = Bilesenler.sira(ArayuzTemasi.BOSLUK_2)
	dikey.add_child(baslik_sirasi)
	baslik = Bilesenler.baslik(metin)
	baslik.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	baslik.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	baslik_sirasi.add_child(baslik)
	sag_alan = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	baslik_sirasi.add_child(sag_alan)
	govde = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	dikey.add_child(govde)
	Gecis.belirmeyi_bagla(self)


func baslik_ayarla(metin: String) -> void:
	baslik.text = metin


## Başlığın soluna bir bayrak ya da simge koyar (öncekinin yerine).
func isaret_ayarla(isaret: Control) -> void:
	if _isaret != null:
		_isaret.queue_free()
	_isaret = isaret
	if isaret != null:
		baslik_sirasi.add_child(isaret)
		baslik_sirasi.move_child(isaret, 0)


## Başlığın soluna altın karolu simge koyar.
func simge_ayarla(simge: String, renk: Color = ArayuzTemasi.VURGU) -> void:
	isaret_ayarla(Bilesenler.simge_karosu(simge, renk))


## Başlığın en sağına kapat düğmesi koyar; basılınca `kapat_istendi` yayılır.
func kapat_dugmesi_ekle() -> Button:
	var dugme: Button = GenisDugme.new("", "kapat", Vector2(72.0, 64.0), ArayuzTemasi.SADE_DUGME)
	dugme.pressed.connect(func() -> void: kapat_istendi.emit())
	baslik_sirasi.add_child(dugme)
	return dugme
