class_name FiloKatmani
extends Node2D
## Haritadaki filolar (TASARIM.md 8b, STIL.md → Harita). Oyun durumunu yalnızca okur.
##
## - Duran filolar, kıyı bölgesinin adının altında, tümen kartına benzer bir kartla çizilir: kenar
##   sahibinin renginde, bayrak, gemi simgesi, filo sayısı ve ortalama güç çubuğu. Aynı kıyıda
##   birden çok ülkenin filosu varsa kartlar yan yana dizilir; deniz muharebesi sürüyorsa yanında
##   kırmızı işaret olur.
## - Yürüyen filolar deniz yolunda kayarak çizilir; oyuncununkilerin kalan yolu soluk altın çizgidir.
## - Oyuncunun ablukadaki kıyılarının üstünde kırmızı halkalı abluka işareti çizilir.
## - Savaş sisi: oyuncunun görmediği kıyılardaki yabancı filolar çizilmez.
## Kartlar yakınlıktan bağımsız sabit ekran boyundadır.

const KART_BOYUTU: Vector2 = Vector2(96.0, 46.0)
const KART_IC_BOSLUGU: float = 7.0
## Gemi modelinin tabanı kartın merkezine göre (kartın altında; ekran pikseli).
const MODEL_PAYI: Vector2 = Vector2(0.0, 72.0)
const KART_ARALIGI: float = 6.0
## Kart, bölge etiketinin bu kadar altına çizilir (adın altına; tümen kartı adın üstündedir).
const KART_KONUM_PAYI: float = 38.0
const BAYRAK_BOYUTU: Vector2 = Vector2(30.0, 22.0)
const SIMGE_BOYUTU: float = 26.0
const YAZI_BOYUTU: int = 24
const KART_RENGI: Color = Color(0.082, 0.114, 0.165, 0.94)
const KART_KOSESI: int = 8
const KART_KENARI: int = 2
const YAZI_RENGI: Color = Color("#ECEFF4")
const GUC_SERIDI_YUKSEKLIGI: float = 5.0
const GUC_SERIDI_ZEMINI: Color = Color(1.0, 1.0, 1.0, 0.12)
const SECIM_RENGI: Color = Color("#FFE08A")
const MUHAREBE_RENGI: Color = Color("#E25B5B")
const MUHAREBE_YARICAPI: float = 17.0
const YOL_RENGI: Color = Color(0.902, 0.682, 0.282, 0.7)
const YOL_KALINLIGI: float = 3.0
const ABLUKA_RENGI: Color = Color("#E25B5B")
const ABLUKA_YARICAPI: float = 18.0
const ROZET_RENGI: Color = Color(0.055, 0.078, 0.114, 0.92)

## Filoların 3B modelleri buraya bildirilir (bkz. ModelKatmani); HaritaGorunumu verir.
var modeller: ModelKatmani = null
var _model_yerleri: Array[Dictionary] = []
var _dunya: Dunya = null
var _oyun: Oyun = null
var _oyuncu: String = ""
var _yakinlik: float = 1.0
var _gorunen: Rect2 = Rect2()
var _yazi_tipi: Font = null
var _kutular: Dictionary[Color, StyleBoxFlat] = {}
var _secim_halkasi: StyleBoxFlat = null
## Filo kartı açık olan (seçili oyuncu filolarının durduğu) kıyı bölgesi; yoksa boş.
var _secili_bolge: String = ""
## Son çizimde oyuncunun filo kartlarının harita alanları: [Rect2, bölge id'si].
var _isabetler: Array = []


func kur(dunya: Dunya, oyun: Oyun) -> void:
	_dunya = dunya
	_oyun = oyun
	_yazi_tipi = ArayuzTemasi.arayuz_fontu(600)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_secim_halkasi = StyleBoxFlat.new()
	_secim_halkasi.draw_center = false
	_secim_halkasi.set_corner_radius_all(KART_KOSESI + 3)
	_secim_halkasi.set_border_width_all(3)
	_secim_halkasi.set_expand_margin_all(4)
	_secim_halkasi.border_color = SECIM_RENGI
	_secim_halkasi.anti_aliasing = true


func oyuncuyu_ayarla(ulke_id: String) -> void:
	_oyuncu = ulke_id
	queue_redraw()


func gorunumu_ayarla(gorunen: Rect2, yakinlik: float) -> void:
	_gorunen = gorunen
	_yakinlik = yakinlik
	queue_redraw()


func secimi_ayarla(bolge_id: String) -> void:
	_secili_bolge = bolge_id
	queue_redraw()


func yenile() -> void:
	queue_redraw()


## Verilen harita noktasındaki oyuncu filo kartının bölgesi; yoksa boş.
func filo_bul(nokta: Vector2) -> String:
	for isabet: Array in _isabetler:
		if (isabet[0] as Rect2).has_point(nokta):
			return isabet[1]
	return ""


func _process(_delta: float) -> void:
	# Yürüyen filo varken ve oyun akarken her kare yeniden çizilir (kayma).
	if _oyun != null and not Zaman.durdu:
		for filo: Filo in _oyun.donanma.filolar:
			if filo.yuruyor_mu():
				queue_redraw()
				return


func _draw() -> void:
	_model_yerleri = []
	_filolari_ciz()
	if modeller != null:
		modeller.denizi_ayarla(_model_yerleri)


## Kartın altında duracak gemi modeli.
func _model_ekle(sahip: String, konum: Vector2, kayma: Vector2, aci: float) -> void:
	var ulke: Ulke = _dunya.ulkeler.get(sahip)
	_model_yerleri.append({"tur": "gemi", "konum": konum, "kayma": kayma + MODEL_PAYI, "aci": aci,
		"renk": HaritaPaleti.ulke_rengi(ulke) if ulke != null else Color.GRAY})


func _filolari_ciz() -> void:
	_isabetler = []
	if _oyun == null or _oyun.donanma.filolar.is_empty():
		return
	var olcek: float = 1.0 / _yakinlik
	_ablukalari_ciz(olcek)
	# Duran filolar: bölge -> sahip -> filolar.
	var gruplar: Dictionary[String, Dictionary] = {}
	var zaman: float = float(Zaman.toplam_saat) + Zaman.saat_kesri()
	for filo: Filo in _oyun.donanma.filolar:
		if filo.yuruyor_mu():
			_yuruyeni_ciz(filo, zaman, olcek)
			continue
		if filo.sahip != _oyuncu and not _oyun.oyuncu_bolgeyi_goruyor_mu(filo.bolge_id):
			continue
		if not gruplar.has(filo.bolge_id):
			gruplar[filo.bolge_id] = {}
		var sahipler: Dictionary = gruplar[filo.bolge_id]
		if not sahipler.has(filo.sahip):
			sahipler[filo.sahip] = []
		(sahipler[filo.sahip] as Array).append(filo)
	for bolge_id: String in gruplar:
		var bolge: Bolge = _dunya.bolgeler.get(bolge_id)
		if bolge == null or not _gorunen.has_point(bolge.etiket):
			continue
		var sahipler: Dictionary = gruplar[bolge_id]
		var toplam_genislik: float = sahipler.size() * KART_BOYUTU.x + (sahipler.size() - 1) * KART_ARALIGI
		var x: float = -toplam_genislik * 0.5 + KART_BOYUTU.x * 0.5
		draw_set_transform(bolge.etiket, 0.0, Vector2.ONE * olcek)
		for sahip: String in sahipler:
			var merkez: Vector2 = Vector2(x, KART_KONUM_PAYI)
			_kart_ciz(sahip, sahipler[sahip], merkez, sahip == _oyuncu and bolge_id == _secili_bolge)
			_model_ekle(sahip, bolge.etiket, merkez, ModelKatmani.DURUS_ACISI)
			if sahip == _oyuncu:
				var alan: Rect2 = Rect2(bolge.etiket + (merkez - KART_BOYUTU * 0.5) * olcek, KART_BOYUTU * olcek)
				_isabetler.append([alan.grow(4.0 * olcek), bolge_id])
			x += KART_BOYUTU.x + KART_ARALIGI
		if _oyun.donanma.muharebeler.has(bolge_id):
			var m: Vector2 = Vector2(toplam_genislik * 0.5 + MUHAREBE_YARICAPI + 6.0, KART_KONUM_PAYI)
			draw_circle(m, MUHAREBE_YARICAPI, MUHAREBE_RENGI)
			var boyut: float = MUHAREBE_YARICAPI * 1.3
			draw_texture_rect(Simgeler.doku("muharebe"), Rect2(m - Vector2.ONE * boyut * 0.5, Vector2.ONE * boyut), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _kart_ciz(sahip_id: String, liste: Array, merkez: Vector2, secili: bool) -> void:
	var alan: Rect2 = Rect2(merkez - KART_BOYUTU * 0.5, KART_BOYUTU)
	var sahip: Ulke = _dunya.ulkeler.get(sahip_id)
	var renk: Color = HaritaPaleti.ulke_rengi(sahip) if sahip != null else Color.GRAY
	draw_style_box(_kutu(renk), alan)
	if secili:
		draw_style_box(_secim_halkasi, alan)
	var orta_y: float = merkez.y - GUC_SERIDI_YUKSEKLIGI * 0.5 - 1.0
	var x: float = alan.position.x + KART_IC_BOSLUGU
	if sahip != null:
		var bayrak: Rect2 = Rect2(Vector2(x, orta_y - BAYRAK_BOYUTU.y * 0.5), BAYRAK_BOYUTU)
		draw_texture_rect(Bayraklar.doku(sahip), bayrak, false)
		draw_rect(bayrak, Color(0.0, 0.0, 0.0, 0.5), false, 1.0)
	x += BAYRAK_BOYUTU.x + 4.0
	draw_texture_rect(Simgeler.doku("gemi"), Rect2(Vector2(x, orta_y - SIMGE_BOYUTU * 0.5), Vector2.ONE * SIMGE_BOYUTU),
			false, YAZI_RENGI)
	x += SIMGE_BOYUTU + 2.0
	draw_string(_yazi_tipi, Vector2(x, orta_y + YAZI_BOYUTU * 0.36), str(liste.size()), HORIZONTAL_ALIGNMENT_LEFT,
			-1.0, YAZI_BOYUTU, YAZI_RENGI)
	var guc: float = 0.0
	for filo: Filo in liste:
		guc += filo.guc
	var oran: float = clampf(guc / maxf(liste.size() * 100.0, 1.0), 0.0, 1.0)
	var cubuk: Rect2 = Rect2(alan.position.x + KART_IC_BOSLUGU, alan.end.y - GUC_SERIDI_YUKSEKLIGI - 5.0,
			alan.size.x - KART_IC_BOSLUGU * 2.0, GUC_SERIDI_YUKSEKLIGI)
	draw_rect(cubuk, GUC_SERIDI_ZEMINI)
	var cubuk_rengi: Color = Color("#4FB985") if oran > 0.66 else (Color("#E6AE48") if oran > 0.33 else Color("#E25B5B"))
	draw_rect(Rect2(cubuk.position, Vector2(cubuk.size.x * oran, cubuk.size.y)), cubuk_rengi)


## Yürüyen filo: deniz yolunda zamanla kayan küçük kart; oyuncununkinin kalan yolu çizgiyle.
func _yuruyeni_ciz(filo: Filo, zaman: float, olcek: float) -> void:
	if filo.yol.size() < 2:
		return
	if filo.sahip != _oyuncu and not _oyun.oyuncu_bolgeyi_goruyor_mu(filo.hedef_bolge_id) \
			and not _oyun.oyuncu_bolgeyi_goruyor_mu(filo.bolge_id):
		return
	var sure: float = maxf(float(filo.varis_saati - filo.cikis_saati), 1.0)
	var oran: float = clampf((zaman - filo.cikis_saati) / sure, 0.0, 1.0)
	var uzunluk: float = 0.0
	for i: int in range(1, filo.yol.size()):
		uzunluk += filo.yol[i - 1].distance_to(filo.yol[i])
	var kalan: float = uzunluk * oran
	var konum: Vector2 = filo.yol[filo.yol.size() - 1]
	var parca: int = filo.yol.size() - 2
	for i: int in range(1, filo.yol.size()):
		var boy: float = filo.yol[i - 1].distance_to(filo.yol[i])
		if kalan <= boy:
			konum = filo.yol[i - 1].lerp(filo.yol[i], kalan / maxf(boy, 0.001))
			parca = i - 1
			break
		kalan -= boy
	if filo.sahip == _oyuncu:
		var kalan_yol: PackedVector2Array = PackedVector2Array([konum])
		for i: int in range(parca + 1, filo.yol.size()):
			kalan_yol.append(filo.yol[i])
		if kalan_yol.size() >= 2:
			draw_polyline(kalan_yol, YOL_RENGI, YOL_KALINLIGI * olcek)
	draw_set_transform(konum, 0.0, Vector2.ONE * olcek)
	_kart_ciz(filo.sahip, [filo], Vector2.ZERO, false)
	_model_ekle(filo.sahip, konum, Vector2.ZERO, ModelKatmani.yon_acisi(filo.yol[parca + 1] - filo.yol[parca]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Oyuncunun ablukadaki kıyıları: kırmızı halka içinde abluka simgesi.
func _ablukalari_ciz(olcek: float) -> void:
	if _oyuncu == "":
		return
	for bolge_id: String in _oyun.donanma.abluka_bolgeleri(_oyun, _oyuncu):
		var bolge: Bolge = _dunya.bolgeler.get(bolge_id)
		if bolge == null or not _gorunen.has_point(bolge.etiket):
			continue
		var merkez: Vector2 = bolge.etiket + Vector2(-ABLUKA_YARICAPI * 2.2, KART_KONUM_PAYI) * olcek
		draw_circle(merkez, (ABLUKA_YARICAPI + 3.0) * olcek, ABLUKA_RENGI)
		draw_circle(merkez, ABLUKA_YARICAPI * olcek, ROZET_RENGI)
		var boyut: float = ABLUKA_YARICAPI * 1.4 * olcek
		draw_texture_rect(Simgeler.doku("ambargo"), Rect2(merkez - Vector2.ONE * boyut * 0.5, Vector2.ONE * boyut),
				false, ABLUKA_RENGI)


func _kutu(renk: Color) -> StyleBoxFlat:
	if _kutular.has(renk):
		return _kutular[renk]
	var kutu: StyleBoxFlat = StyleBoxFlat.new()
	kutu.bg_color = KART_RENGI
	kutu.set_corner_radius_all(KART_KOSESI)
	kutu.set_border_width_all(KART_KENARI)
	kutu.border_color = renk
	kutu.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	kutu.shadow_size = 5
	kutu.shadow_offset = Vector2(0.0, 2.0)
	kutu.anti_aliasing = true
	_kutular[renk] = kutu
	return kutu
