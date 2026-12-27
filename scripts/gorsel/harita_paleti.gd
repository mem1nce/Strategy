class_name HaritaPaleti
extends RefCounted
## Ülke renkleri. Haritadan bağımsız tutulur ki bayraklar, arayüz ve sınama betikleri
## haritayı (ve onun bağlı olduğu Zaman autoload'unu) yüklemeden ülke rengini bulabilsin.

## Ülkelerin renk indeksine (1-9; Natural Earth MAPCOLOR9, komşular farklı indeks alır)
## karşılık gelen dokuz renk. Hangi iki indeks komşu olursa olsun ayırt edilsinler diye ton
## çemberine yayılır ve ton olarak yakın olanların açıklığı farklıdır (ör. koyu yeşim ile açık
## gök mavisi). Kabartma çarpılınca koyulaşacakları için orta-açık tutuldular; koyu lacivert
## denizden ve altın vurgudan ayrışırlar. Renkler seçili temadan gelir (data/map_themes.json).
const TEMA_DOSYASI: String = "res://data/map_themes.json"
const VARSAYILAN_TEMA: String = "standart"

## Mağaza ve ayar kartlarındaki örnek modellerin ülke rengi.
const VITRIN_RENGI: Color = Color("#5B7FB5")

static var _temalar: Array[Dictionary] = []
static var _dil: String = ""
## Seçili temanın ülke renkleri; temayi_uygula() doldurur.
static var _palet: Array[Color] = []
static var _tema: Dictionary = {}
static var _ulke_numaralari: Dictionary[String, int] = {}


static func temalar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _temalar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_temalar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(TEMA_DOSYASI).get("temalar", []) as Array):
			_temalar.append(t)
	return _temalar


## Ayarlar.harita_temasi'ndaki temayı seçer; tema yoksa ya da kilitliyse standart kalır.
static func temayi_uygula() -> void:
	_tema = temalar()[0]
	for t: Dictionary in temalar():
		if t["id"] == Ayarlar.harita_temasi and Magaza.acik_mi("tema", str(t["id"])):
			_tema = t
	_palet = []
	for renk: Variant in (_tema["ulkeler"] as Array):
		_palet.append(Color(str(renk)))


## Temanın önizleme renkleri: ülke renkleri, sonda denizin kıyı rengi.
static func tema_renkleri(t: Dictionary) -> Array[Color]:
	var sonuc: Array[Color] = []
	for renk: Variant in (t["ulkeler"] as Array):
		sonuc.append(Color(str(renk)))
	sonuc.append(Color(str((t["deniz"] as Dictionary)["orta"])))
	return sonuc


static func tema() -> Dictionary:
	if _tema.is_empty():
		temayi_uygula()
	return _tema


## Harita modları (haritanın sol kenarındaki düğmeler): siyasi (ülke renkleri), diplomasi
## (oyuncuya göre: kendisi / savaştığı / tarafsız), ekonomi (bölgelerin sanayisi) ve ticaret
## (soluk ülke renkleri üstünde rotalar, limanlar, geçitler, kaynaklar; bkz. TicaretKatmani).
enum Mod { SIYASI, DIPLOMASI, EKONOMI, TICARET }

## Diplomasi modu renkleri.
const BEN_RENGI: Color = Color("#4FB985")
const MUTTEFIK_RENGI: Color = Color("#5B8DEF")
const PAKT_RENGI: Color = Color("#9CC3E6")
const DUSMAN_RENGI: Color = Color("#E25B5B")
const TARAFSIZ_RENGI: Color = Color("#8A93A6")
## Ekonomi modu: sanayisi azdan çoğa giden renk merdiveni.
const EKONOMI_MERDIVENI: Array[Color] = [
	Color("#2A3546"), Color("#2F6F7C"), Color("#8DBA5A"), Color("#E6AE48"), Color("#FFE6A6"),
]


## Ticaret modunda ülke renkleri bu oranda griye çekilip koyulaşır (rotalar öne çıksın).
const TICARET_SOLUKLUGU: float = 0.6
const TICARET_KOYULUGU: float = 0.35
## Kıta seferinin dışındaki bölgeler (TASARIM 5e): tarafsız griye çekilip koyulaştırılır.
const SEFER_DISI_SOLUKLUGU: float = 0.8
const SEFER_DISI_KOYULUGU: float = 0.45


## Ülkenin haritadaki rengi.
static func ulke_rengi(ulke: Ulke) -> Color:
	if ulke.ozel_renk.a > 0.0:
		return ulke.ozel_renk
	if _palet.is_empty():
		temayi_uygula()
	return _palet[posmod(ulke.renk_indeksi - 1, _palet.size())]


## Ülkeye ilk sorulduğunda verilen, oyun boyunca değişmeyen numara. Haritanın durum dokusunda sahibi
## gösterir (bkz. HaritaZemini): numaraları farklı iki komşu bölgenin arası ülke sınırıdır.
static func ulke_numarasi(ulke_id: String) -> int:
	if not _ulke_numaralari.has(ulke_id):
		_ulke_numaralari[ulke_id] = _ulke_numaralari.size()
	return _ulke_numaralari[ulke_id]


## Ekonomi modunda 0 (sanayisiz) ile 1 (en sanayili bölge) arasındaki değerin rengi.
static func ekonomi_rengi(oran: float) -> Color:
	var t: float = clampf(oran, 0.0, 1.0) * (EKONOMI_MERDIVENI.size() - 1)
	var i: int = mini(int(t), EKONOMI_MERDIVENI.size() - 2)
	return EKONOMI_MERDIVENI[i].lerp(EKONOMI_MERDIVENI[i + 1], t - i)
