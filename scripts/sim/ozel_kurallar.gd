class_name OzelKurallar
extends RefCounted
## Özel kurallar (TASARIM.md 5d): yeni oyunda seçilen, oyun boyunca değişmeyen kurallar. Tanımlar
## data/custom_rules.json'da; seçimler `Oyun.kurallar`da (yalnızca varsayılandan farklı olanlar).
## Durum tutmaz.

const TANIM_DOSYASI: String = "res://data/custom_rules.json"

static var _veri: Dictionary = {}
static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		_veri = VeriOkuyucu.sozluk_oku(TANIM_DOSYASI)
		for t: Dictionary in (_veri.get("kurallar", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


static func tanim(kural_id: String) -> Dictionary:
	for t: Dictionary in tanimlar():
		if t["id"] == kural_id:
			return t
	return {}


## Kuralın bir seçeneği; seçenek bilinmiyorsa varsayılanı.
static func secenek(kural_id: String, secenek_id: String) -> Dictionary:
	var t: Dictionary = tanim(kural_id)
	var varsayilan: Dictionary = {}
	for s: Dictionary in (t.get("secenekler", []) as Array):
		if s["id"] == secenek_id:
			return s
		if s["id"] == t["varsayilan"]:
			varsayilan = s
	return varsayilan


## Seçimlerden yalnızca geçerli ve varsayılandan farklı olanları bırakır.
static func temizle(secimler: Dictionary) -> Dictionary[String, String]:
	var sonuc: Dictionary[String, String] = {}
	for kural_id: Variant in secimler:
		var t: Dictionary = tanim(str(kural_id))
		if t.is_empty():
			continue
		var s: Dictionary = secenek(str(kural_id), str(secimler[kural_id]))
		if str(s.get("id", "")) != str(t["varsayilan"]):
			sonuc[str(kural_id)] = str(s["id"])
	return sonuc


## Seçilen kuralları taze kurulmuş oyuna uygular (senaryodan sonra çağrılır).
static func uygula(oyun: Oyun, secimler: Dictionary) -> void:
	oyun.kurallar = temizle(secimler)
	if oyun.kural_degeri("esit_baslangic") > 0.0:
		_esit_baslat(oyun)


## Her ülke `esit_tumen` piyade tümeniyle (başkentinde) ve dünyanın ortanca hazinesiyle başlar;
## filo ve hava kanadı kimsede olmaz.
static func _esit_baslat(oyun: Oyun) -> void:
	tanimlar()
	var tumen: int = int(_veri.get("esit_tumen", 3))
	var hazineler: Array[float] = []
	for ulke_id: String in oyun.hazineler:
		hazineler.append(float(oyun.hazineler[ulke_id]))
	hazineler.sort()
	var ortanca: float = hazineler[floori(hazineler.size() / 2.0)] if not hazineler.is_empty() else 0.0
	for ulke_id: String in oyun.hazineler:
		oyun.hazineler[ulke_id] = ortanca
	oyun.birlikler.clear()
	oyun.donanma.filolar.clear()
	oyun.hava.kanatlar.clear()
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if ulke.baskent_bolgesi == "" or oyun.dunya.ulkenin_bolge_sayisi(ulke.id) == 0:
			continue
		for i: int in tumen:
			var birlik: Birlik = Birlik.new()
			birlik.sahip = ulke.id
			birlik.tur = BirlikTurleri.VARSAYILAN
			birlik.bolge_id = ulke.baskent_bolgesi
			birlik.guc = oyun._baslangic_gucu
			oyun.birlikler.append(birlik)
	oyun._dizini_gecersiz_kil()
