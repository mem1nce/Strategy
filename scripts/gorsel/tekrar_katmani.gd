class_name TekrarKatmani
extends Node2D
## Oyun tekrarının haritası (TASARIM.md 12b): kara dolguları, verilen sahipliğe göre boyanır; ülke
## sınırları ve kıyılar üstüne çizilir. Haritayla aynı dünya koordinatlarındadır ve onun üstüne
## eklenir; oyun durumuna dokunmaz (sahiplik Tekrar'dan gelir).
##
## Dolgu ağı bir kez kurulur: her köşenin UV.x'i bölgesinin sırasıdır, renk tek satırlık bir
## paletten okunur (kara.gdshader, palet_kullan). Bir bölge el değiştirince yalnızca onun pikseli
## değişir.

const ULKE_SINIRI_RENGI: Color = Color(0.08, 0.08, 0.1, 0.85)
const KIYI_RENGI: Color = Color(0.1, 0.12, 0.16, 0.6)

var _dunya: Dunya = null
var _harita: HaritaGorunumu = null
var _ag: ArrayMesh = null
var _palet_resmi: Image = null
var _palet: ImageTexture = null
## Bölge id'si -> paletteki sırası.
var _sira: Dictionary[String, int] = {}
var _sahipler: Dictionary[String, String] = {}
## Her sınırın çizgi parçaları (draw_multiline için ikişer nokta).
var _sinir_parcalari: Array[PackedVector2Array] = []
var _kiyilar: PackedVector2Array = PackedVector2Array()
var _ulke_sinirlari: PackedVector2Array = PackedVector2Array()
var _sinirlar_eski: bool = true
var _cizgiler: Node2D = null
## Son çizimdeki ekran ölçeği; yakınlık değişince çizgiler aynı piksel kalınlığında yeniden çizilir.
var _son_olcek: float = 0.0


func kur(dunya: Dunya, harita: HaritaGorunumu) -> void:
	_dunya = dunya
	_harita = harita
	for i: int in dunya.bolge_listesi.size():
		_sira[dunya.bolge_listesi[i].id] = i
	_palet_resmi = Image.create(maxi(1, dunya.bolge_listesi.size()), 1, false, Image.FORMAT_RGBA8)
	_palet = ImageTexture.create_from_image(_palet_resmi)
	material = harita.tekrar_malzemesi(_palet)
	_agi_kur()
	for sinir: Sinir in dunya.sinirlar:
		var parcalar: PackedVector2Array = PackedVector2Array()
		for i: int in range(sinir.noktalar.size() - 1):
			parcalar.append(sinir.noktalar[i])
			parcalar.append(sinir.noktalar[i + 1])
		_sinir_parcalari.append(parcalar)
		if sinir.kiyi_mi():
			_kiyilar.append_array(parcalar)
	# Çizgiler ayrı düğümde: dolgunun gölgelendiricisi onlara uygulanmasın.
	_cizgiler = Node2D.new()
	add_child(_cizgiler)
	_cizgiler.draw.connect(_cizgileri_ciz)
	hide()


## Bütün sahipliği baştan uygular.
func sahipleri_ayarla(sahipler: Dictionary[String, String]) -> void:
	_sahipler = sahipler.duplicate()
	for bolge_id: String in _sahipler:
		_pikseli_yaz(bolge_id)
	_palet.update(_palet_resmi)
	_sinirlar_eski = true
	_cizgiler.queue_redraw()


## Bir bölgenin sahibini değiştirir; `bitir` false ise palet, toplu değişiklik bitince
## `degisiklikleri_uygula()` ile bir kez güncellenir.
func bolgeyi_boya(bolge_id: String, sahip: String, bitir: bool = true) -> void:
	if not _sira.has(bolge_id) or _sahipler.get(bolge_id, "") == sahip:
		return
	_sahipler[bolge_id] = sahip
	_pikseli_yaz(bolge_id)
	_sinirlar_eski = true
	if bitir:
		degisiklikleri_uygula()


func degisiklikleri_uygula() -> void:
	_palet.update(_palet_resmi)
	_cizgiler.queue_redraw()


func _process(_delta: float) -> void:
	# Kâğıt dokusu yakınlaştıkça incelir; haritanın malzemesiyle aynı yakınlıkta kalsın.
	if not visible or _harita == null:
		return
	(material as ShaderMaterial).set_shader_parameter("yakinlik",
			(_harita.material as ShaderMaterial).get_shader_parameter("yakinlik"))
	if not is_equal_approx(get_canvas_transform().get_scale().x, _son_olcek):
		_cizgiler.queue_redraw()


func _pikseli_yaz(bolge_id: String) -> void:
	var ulke: Ulke = _dunya.ulkeler.get(_sahipler.get(bolge_id, ""))
	var renk: Color = HaritaGorunumu.ulke_rengi(ulke) if ulke != null else HaritaPaleti.TARAFSIZ_RENGI
	_palet_resmi.set_pixel(_sira[bolge_id], 0, renk)


func _agi_kur() -> void:
	var koseler: PackedVector2Array = PackedVector2Array()
	var uvler: PackedVector2Array = PackedVector2Array()
	var indisler: PackedInt32Array = PackedInt32Array()
	var genislik: float = float(maxi(1, _dunya.bolge_listesi.size()))
	for cokgen: Cokgen in _dunya.cokgenler:
		var ucgenler: PackedInt32Array = Geometry2D.triangulate_polygon(cokgen.noktalar)
		if ucgenler.is_empty() or not _sira.has(cokgen.bolge_id):
			continue
		var taban: int = koseler.size()
		var uv: Vector2 = Vector2((_sira[cokgen.bolge_id] + 0.5) / genislik, 0.5)
		koseler.append_array(cokgen.noktalar)
		for n: int in cokgen.noktalar.size():
			uvler.append(uv)
		for indis: int in ucgenler:
			indisler.append(taban + indis)
	var diziler: Array = []
	diziler.resize(Mesh.ARRAY_MAX)
	diziler[Mesh.ARRAY_VERTEX] = koseler
	diziler[Mesh.ARRAY_TEX_UV] = uvler
	diziler[Mesh.ARRAY_INDEX] = indisler
	_ag = ArrayMesh.new()
	_ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, diziler)


func _draw() -> void:
	if _ag != null:
		draw_mesh(_ag, null)


## Ülke sınırları (iki yanı farklı sahipli sınırlar) ve kıyılar; ekranda bir iki piksel kalınlıkta.
func _cizgileri_ciz() -> void:
	if _sinirlar_eski:
		_ulke_sinirlari = PackedVector2Array()
		for s: int in _dunya.sinirlar.size():
			var sinir: Sinir = _dunya.sinirlar[s]
			if not sinir.kiyi_mi() and _sahipler.get(sinir.a, "") != _sahipler.get(sinir.b, ""):
				_ulke_sinirlari.append_array(_sinir_parcalari[s])
		_sinirlar_eski = false
	_son_olcek = get_canvas_transform().get_scale().x
	var olcek: float = maxf(_son_olcek, 0.0001)
	if not _kiyilar.is_empty():
		_cizgiler.draw_multiline(_kiyilar, KIYI_RENGI, 1.0 / olcek)
	if not _ulke_sinirlari.is_empty():
		_cizgiler.draw_multiline(_ulke_sinirlari, ULKE_SINIRI_RENGI, 2.0 / olcek)
