class_name ModelResmi
extends SubViewport
## Tek bir 3B birlik modelinin durağan resmi (arayüz düğmeleri için; TASARIM.md 10d-1). Yalnızca
## kurulunca ve rengi değişince bir kare çizilir. Ağaca eklenir, get_texture() ile kullanılır.

const BOYUT: Vector2i = Vector2i(340, 230)
## Modelin baktığı yön ve her modelin kareye sığdığı görüş yüksekliği ile orta noktası.
const ACI: float = -0.6
const GORUS: Dictionary[String, float] = {
	"piyade": 2.5, "zirhli": 2.0, "topcu": 2.1, "gemi": 2.2, "ucak": 1.9,
}
const ORTA: Dictionary[String, float] = {
	"piyade": 0.85, "zirhli": 0.5, "topcu": 0.7, "gemi": 0.55, "ucak": 0.1,
}

var _ag: MultiMesh = null


func _init(tur: String, renk: Color = Color.WHITE) -> void:
	size = BOYUT
	var kamera: Camera3D = ModelAtolyesi.kamera_ve_isik_ekle(self)
	kamera.size = GORUS[tur]
	_ag = MultiMesh.new()
	_ag.transform_format = MultiMesh.TRANSFORM_3D
	_ag.use_colors = true
	_ag.mesh = ModelAtolyesi.model(tur)
	_ag.instance_count = 1
	_ag.set_instance_transform(0, Transform3D(Basis(Vector3.UP, ACI), Vector3(0.0, -ORTA[tur], 0.0)))
	var dugum: MultiMeshInstance3D = MultiMeshInstance3D.new()
	dugum.multimesh = _ag
	add_child(dugum)
	renk_ayarla(renk)


## Gövde rengi (ülkenin haritadaki rengi).
func renk_ayarla(renk: Color) -> void:
	_ag.set_instance_color(0, renk)
	render_target_update_mode = SubViewport.UPDATE_ONCE
