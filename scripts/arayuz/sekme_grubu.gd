class_name SekmeGrubu
extends PanelContainer
## Ortak "sekme" bileşeni (STIL.md): koyu bir yuva içinde yan yana (ya da `dikey` ise alt alta)
## düğmeler; aynı anda yalnızca biri seçilidir. Seçim değişince `secildi(sira)` yayılır. Hem panel
## sekmesi hem de "iki üç seçenekten biri" ayarı (ör. Zorluk: Kolay / Normal / Zor) için kullanılır.

signal secildi(sira: int)

var _sira: BoxContainer = null
var _grup: ButtonGroup = ButtonGroup.new()


func _init(dikey: bool = false) -> void:
	if dikey:
		# Haritanın kenarında kendi başına durur: panel gibi gölgeli yüzey.
		add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(6))
		_sira = Bilesenler.yigin(4)
	else:
		add_theme_stylebox_override("panel", ArayuzTemasi.kutu(ArayuzTemasi.YUVA, ArayuzTemasi.KOSE + 4, 4))
		_sira = Bilesenler.sira(4)
	add_child(_sira)


## Bir sekme ekler ve düğmesini döndürür. İlk eklenen seçili başlar. `esnek` ise sekmeler eldeki
## genişliği eşit paylaşır. 96 pikselden alçak sekmenin dokunma alanı yine 96 pikseldir (GenisDugme).
func ekle(metin: String, simge: String = "", boyut: Vector2 = Vector2(104.0, 96.0), esnek: bool = false) -> Button:
	var sekme: Button = GenisDugme.new(metin, simge, boyut, ArayuzTemasi.SEKME)
	sekme.toggle_mode = true
	sekme.button_group = _grup
	if esnek:
		sekme.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sira: int = _sira.get_child_count()
	sekme.toggled.connect(func(acik: bool) -> void:
		if acik:
			secildi.emit(sira))
	_sira.add_child(sekme)
	if sira == 0:
		sekme.set_pressed_no_signal(true)
	return sekme


## Seçili sekmeyi sinyal yaymadan değiştirir.
func sec(sira: int) -> void:
	if sira < 0 or sira >= _sira.get_child_count():
		return
	for i: int in _sira.get_child_count():
		(_sira.get_child(i) as Button).set_pressed_no_signal(i == sira)


## Seçili sekmenin sırası.
func secili() -> int:
	for i: int in _sira.get_child_count():
		if (_sira.get_child(i) as Button).button_pressed:
			return i
	return -1


## Verilen sıradaki sekmenin düğmesi (ör. kilit simgesi koymak için).
func dugme(sira: int) -> Button:
	return _sira.get_child(sira) as Button
