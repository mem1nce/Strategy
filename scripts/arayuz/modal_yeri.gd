class_name ModalYeri
extends Control
## Ortada, arkası karartılmış pencerelerin yeri (STIL.md): seçim ve sonuç kartları. İçindeki
## panellerden biri görünürken karartma belirir ve haritaya dokunulmaz; hepsi gizlenince kaybolur.

## Pencerenin dışına dokunuldu.
signal disina_dokunuldu

var _perde: ColorRect = null
var _orta: CenterContainer = null


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_perde = ColorRect.new()
	_perde.color = ArayuzTemasi.PERDE_RENGI
	_perde.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_perde.gui_input.connect(func(olay: InputEvent) -> void:
		var dugme: InputEventMouseButton = olay as InputEventMouseButton
		if dugme != null and dugme.pressed and dugme.button_index == MOUSE_BUTTON_LEFT:
			disina_dokunuldu.emit())
	_perde.hide()
	add_child(_perde)
	_orta = CenterContainer.new()
	_orta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_orta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_orta)


## Bir pencere ekler; görünürlüğü karartmayı yönetir.
func ekle(panel: Control) -> void:
	_orta.add_child(panel)
	panel.visibility_changed.connect(_perdeyi_yenile)
	_perdeyi_yenile()


func _perdeyi_yenile() -> void:
	var gerekli: bool = false
	for panel: Node in _orta.get_children():
		gerekli = gerekli or (panel as Control).visible
	if gerekli and not _perde.visible:
		Gecis.ac(_perde, Gecis.Hareket.YOK)
	elif not gerekli and _perde.visible:
		Gecis.kapat(_perde)
