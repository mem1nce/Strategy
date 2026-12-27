class_name ModelResmi
extends SubViewport
## Tek bir 3B modelin durağan resmi (arayüz düğmeleri ve özgün kartlar için; TASARIM.md 10d-1). Yalnızca
## kurulunca, rengi ya da modeli değişince bir kare çizilir. Ağaca eklenir, get_texture() ile kullanılır.

const BOYUT: Vector2i = Vector2i(340, 230)
## Modelin baktığı yön ve her modelin kareye sığdığı görüş yüksekliği ile orta noktası.
const ACI: float = -0.6
const GORUS: Dictionary[String, float] = {
	"piyade": 2.5, "zirhli": 2.0, "topcu": 2.25, "gemi": 2.2, "ucak": 1.9,
}
const ORTA: Dictionary[String, float] = {
	"piyade": 0.85, "zirhli": 0.5, "topcu": 0.7, "gemi": 0.55, "ucak": 0.1,
}

## agi_goster()'de modelin çevresinde kalan boşluk (kontur kareye sığsın).
const PAY: float = 1.05

var _ag: MultiMesh = null
var _kamera: Camera3D = null


## `tur`: ModelAtolyesi modeli; boş bırakılırsa model sonra agi_goster() ile verilir. `gorunum`: ordu görünümü
## vitrini (TASARIM.md 10e-4); boşsa seçili görünüm.
func _init(tur: String = "", renk: Color = Color.WHITE, gorunum: Dictionary = {}) -> void:
	size = BOYUT
	_kamera = ModelAtolyesi.kamera_ve_isik_ekle(self)
	_ag = MultiMesh.new()
	_ag.transform_format = MultiMesh.TRANSFORM_3D
	_ag.use_colors = true
	_ag.instance_count = 1
	var dugum: MultiMeshInstance3D = MultiMeshInstance3D.new()
	dugum.multimesh = _ag
	add_child(dugum)
	if tur == "":
		return
	_ag.mesh = ModelAtolyesi.model(tur, gorunum)
	_kamera.size = GORUS[tur]
	_ag.set_instance_transform(0, Transform3D(Basis(Vector3.UP, ACI), Vector3(0.0, -ORTA[tur], 0.0)))
	renk_ayarla(renk)


## Herhangi bir modeli kareye sığdırıp gösterir (özgün birim ve binalar; renkleri modelin içindedir).
func agi_goster(model: ArrayMesh) -> void:
	var donus: Basis = Basis(Vector3.UP, ACI)
	# Kutunun köşeleri değil noktaların kendisi ölçülür: model kareyi boşluksuz doldurur.
	var sag: Vector3 = donus.inverse() * _kamera.basis.x
	var yukari: Vector3 = donus.inverse() * _kamera.basis.y
	var alt: Vector2 = Vector2(INF, INF)
	var ust: Vector2 = Vector2(-INF, -INF)
	for yuzey: int in model.get_surface_count():
		for nokta: Vector3 in (model.surface_get_arrays(yuzey)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var ekranda: Vector2 = Vector2(nokta.dot(sag), nokta.dot(yukari))
			alt = alt.min(ekranda)
			ust = ust.max(ekranda)
	var orta: Vector2 = (alt + ust) * 0.5
	_kamera.size = maxf(ust.y - alt.y, (ust.x - alt.x) * float(BOYUT.y) / BOYUT.x) * PAY
	_ag.mesh = model
	_ag.set_instance_transform(0, Transform3D(donus, -_kamera.basis.x * orta.x - _kamera.basis.y * orta.y))
	renk_ayarla(Color.WHITE)


## Gövde rengi (oyuncunun ülkesinin haritadaki rengi).
func renk_ayarla(renk: Color) -> void:
	_ag.set_instance_color(0, OrduGorunumleri.oyuncu_rengi(renk))
	render_target_update_mode = SubViewport.UPDATE_ONCE
