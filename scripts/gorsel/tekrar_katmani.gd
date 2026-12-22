class_name TekrarKatmani
extends Node2D
## Oyun tekrarının haritası (TASARIM.md 12b): verilen sahipliğe göre boyanmış ikinci bir zemin
## (HaritaZemini). Haritayla aynı ağları paylaşır, kendi renk dokusu vardır; bir bölge el değiştirince
## yalnızca onun pikselleri yazılır. Oyun durumuna dokunmaz (sahiplik Tekrar'dan gelir).
##
## Zemin, tekrar ilk izlendiğinde kurulur; tekrar izlemeyen oyuncuya açılışta yük olmaz.

var _dunya: Dunya = null
var _zemin: HaritaZemini = null
var _sahipler: Dictionary[String, String] = {}
var _son_yakinlik: float = 0.0


func kur(dunya: Dunya) -> void:
	_dunya = dunya
	hide()


func _zemini_hazirla() -> void:
	if _zemin == null:
		_zemin = HaritaZemini.new()
		_zemin.name = "Zemin"
		add_child(_zemin)
		_zemin.kur(_dunya.geometri, _dunya.boyut)
	HaritaGorunumu.zemin_temasini_ver(_zemin)
	_zemin.ayrintiyi_ayarla(not Ayarlar.grafik_dusuk)


## Bütün sahipliği baştan uygular.
func sahipleri_ayarla(sahipler: Dictionary[String, String]) -> void:
	_zemini_hazirla()
	_sahipler = sahipler.duplicate()
	for bolge_id: String in _sahipler:
		_bolgeyi_yaz(bolge_id)
	degisiklikleri_uygula()


## Bir bölgenin sahibini değiştirir; `bitir` false ise doku, toplu değişiklik bitince
## `degisiklikleri_uygula()` ile bir kez güncellenir.
func bolgeyi_boya(bolge_id: String, sahip: String, bitir: bool = true) -> void:
	if not _dunya.bolgeler.has(bolge_id) or _sahipler.get(bolge_id, "") == sahip:
		return
	_sahipler[bolge_id] = sahip
	_bolgeyi_yaz(bolge_id)
	if bitir:
		degisiklikleri_uygula()


func degisiklikleri_uygula() -> void:
	_zemin.uygula()


func _process(_delta: float) -> void:
	if not visible or _zemin == null:
		return
	var yakinlik: float = get_canvas_transform().get_scale().x
	if not is_equal_approx(yakinlik, _son_yakinlik):
		_son_yakinlik = yakinlik
		_zemin.yakinligi_ayarla(yakinlik)


func _bolgeyi_yaz(bolge_id: String) -> void:
	var bolge: Bolge = _dunya.bolgeler.get(bolge_id)
	if bolge == null:
		return
	var ulke: Ulke = _dunya.ulkeler.get(_sahipler.get(bolge_id, ""))
	_zemin.rengi_yaz(bolge.sira, HaritaGorunumu.ulke_rengi(ulke) if ulke != null else HaritaPaleti.TARAFSIZ_RENGI)
	_zemin.sahibi_yaz(bolge.sira, HaritaPaleti.ulke_numarasi(ulke.id if ulke != null else ""))
