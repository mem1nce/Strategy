class_name ModelAtolyesi
extends RefCounted
## Haritadaki 3B birlik ve bina modelleri (TASARIM.md 10d-1). Ağlar assets/models/ altındadır;
## tools/modeller/ üretir (Blender). Köşe rengi ağın içindedir, ülke renginde boyanan yerleri ağ kendisi
## bildirir (bkz. model.gdshader). Modeller +X yönüne bakar, tabanları y = 0'dadır ve yaklaşık 2,5 birimdir.

const MODEL_KLASORU: String = "res://assets/models/"
## Modellerin altındaki elips gölgenin yarıçapları (x, z); burada olmayanın gölgesi yoktur.
const GOLGELER: Dictionary[String, Vector2] = {
	"piyade": Vector2(1.0, 0.95), "zirhli": Vector2(1.35, 0.85), "topcu": Vector2(1.35, 0.8), "gemi": Vector2(1.45, 0.55),
	"baskent": Vector2(1.5, 1.0), "fabrika": Vector2(1.5, 1.0), "liman": Vector2(1.5, 0.95),
	"kale_1": Vector2(1.5, 1.0), "kale_2": Vector2(1.5, 1.0), "kale_3": Vector2(1.5, 1.0),
}
const GOLGE_RENGI: Color = Color(0.0, 0.0, 0.0, 0.38)
const ALEV_RENGI: Color = Color("#FFC15A")
## Kameranın yere bakış açısı ve merkeze uzaklığı (ortografik; uzaklık boyu etkilemez).
const KAMERA_EGIMI: float = deg_to_rad(38.0)
const KAMERA_UZAKLIGI: float = 2000.0
const ISIK_YONU: Vector3 = Vector3(-50.0, -35.0, 0.0)
const ISIK_GUCU: float = 1.1
const ORTAM_RENGI: Color = Color("#AEBBD0")
const ORTAM_GUCU: float = 0.5
## Modelleri zeminden ayıran koyu kontur: kalınlığı model biriminde.
const KONTUR_RENGI: Color = Color("#10151D")
const KONTUR_KALINLIGI: float = 0.02

static var _malzeme: ShaderMaterial = null
static var _golge_malzemesi: StandardMaterial3D = null


## Saydam bir 3B tuval hazırlar: merkeze eğik bakan ortografik kamera, ışık ve ortam. Kamerayı
## döndürür (boyunu çağıran verir).
static func kamera_ve_isik_ekle(tuval: SubViewport) -> Camera3D:
	tuval.own_world_3d = true
	tuval.transparent_bg = true
	tuval.msaa_3d = Viewport.MSAA_4X
	var kamera: Camera3D = Camera3D.new()
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.basis = Basis(Vector3.RIGHT, -KAMERA_EGIMI)
	kamera.position = kamera.basis.z * KAMERA_UZAKLIGI
	kamera.near = 1.0
	kamera.far = KAMERA_UZAKLIGI * 2.0
	var ortam: Environment = Environment.new()
	ortam.background_mode = Environment.BG_CLEAR_COLOR
	ortam.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ortam.ambient_light_color = ORTAM_RENGI
	ortam.ambient_light_energy = ORTAM_GUCU
	kamera.environment = ortam
	tuval.add_child(kamera)
	var isik: DirectionalLight3D = DirectionalLight3D.new()
	isik.rotation_degrees = ISIK_YONU
	isik.light_energy = ISIK_GUCU
	tuval.add_child(isik)
	return kamera


## `gorunum` verilirse model o ordu görünümüyle (vitrin için), verilmezse seçili olanla boyanır.
static func model(ad: String, gorunum: Dictionary = {}) -> ArrayMesh:
	if ad == "alev":
		return _alev()
	# Dosyadaki ağ paylaşılır; malzeme ve gölge kopyasına eklenir.
	var m: ArrayMesh = (load(MODEL_KLASORU + ad + ".res") as ArrayMesh).duplicate()
	var malzeme: ShaderMaterial = _model_malzemesi()
	if not gorunum.is_empty():
		malzeme = malzeme.duplicate()
		OrduGorunumleri.malzemeye_yaz(malzeme, gorunum)
	m.surface_set_material(0, malzeme)
	if GOLGELER.has(ad):
		_golge_ekle(m, GOLGELER[ad])
	return m


## Bütün modellerin ortak malzemesi: köşe rengi × ülke rengi, üstünde koyu kontur.
static func _model_malzemesi() -> ShaderMaterial:
	if _malzeme == null:
		var kontur: ShaderMaterial = ShaderMaterial.new()
		kontur.shader = preload("res://scripts/gorsel/model_kontur.gdshader")
		kontur.set_shader_parameter("renk", KONTUR_RENGI)
		kontur.set_shader_parameter("kalinlik", KONTUR_KALINLIGI)
		_malzeme = ShaderMaterial.new()
		_malzeme.shader = preload("res://scripts/gorsel/model.gdshader")
		_malzeme.next_pass = kontur
		ordu_gorunumunu_uygula()
	return _malzeme


## Seçili ordu görünümünü haritadaki bütün modellerin malzemesine yazar (TASARIM.md 10e-4).
static func ordu_gorunumunu_uygula() -> void:
	OrduGorunumleri.malzemeye_yaz(_model_malzemesi(), OrduGorunumleri.secili())


## Yerde düz, elips biçimli gölge (yarıçaplar x ve z).
static func _golge_ekle(m: ArrayMesh, yaricap: Vector2) -> void:
	var sekil: CylinderMesh = CylinderMesh.new()
	sekil.bottom_radius = 1.0
	sekil.top_radius = 1.0
	sekil.height = 0.001
	sekil.radial_segments = 24
	sekil.rings = 1
	var arac: SurfaceTool = SurfaceTool.new()
	arac.append_from(sekil, 0, Transform3D(Basis.from_scale(Vector3(yaricap.x, 1.0, yaricap.y)), Vector3(0.0, 0.005, 0.0)))
	arac.commit(m)
	if _golge_malzemesi == null:
		_golge_malzemesi = StandardMaterial3D.new()
		_golge_malzemesi.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_golge_malzemesi.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_golge_malzemesi.albedo_color = GOLGE_RENGI
	m.surface_set_material(1, _golge_malzemesi)


## Namlu alevi: kendinden ışıklı, iki kat küre.
static func _alev() -> ArrayMesh:
	var sekil: SphereMesh = SphereMesh.new()
	sekil.radius = 0.24
	sekil.height = 0.36
	sekil.radial_segments = 8
	sekil.rings = 4
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sekil.get_mesh_arrays())
	var malzeme: StandardMaterial3D = StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.albedo_color = ALEV_RENGI
	m.surface_set_material(0, malzeme)
	return m


## Şişirilmiş arka yüzlerden koyu kontur.
static func _kontur() -> StandardMaterial3D:
	var malzeme: StandardMaterial3D = StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.cull_mode = BaseMaterial3D.CULL_FRONT
	malzeme.albedo_color = KONTUR_RENGI
	malzeme.grow = true
	malzeme.grow_amount = KONTUR_KALINLIGI
	return malzeme
