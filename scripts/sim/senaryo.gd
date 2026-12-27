class_name Senaryo
extends RefCounted
## Başlangıç senaryoları (TASARIM.md 5a). Tanımlar data/scenarios.json'da; senaryo yeni oyun
## kurulurken, oyuncu ülkesini seçmeden önce uygulanır. Durum tutmaz.

const SENARYO_DOSYASI: String = "res://data/scenarios.json"
const VARSAYILAN: String = "serbest"

static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(SENARYO_DOSYASI).get("senaryolar", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


static func tanim(id: String) -> Dictionary:
	for t: Dictionary in tanimlar():
		if t["id"] == id:
			return t
	return {}


## Senaryoyu taze kurulmuş oyuna uygular; bilinmeyen id hiçbir şey yapmaz.
static func uygula(oyun: Oyun, id: String) -> void:
	var t: Dictionary = tanim(id)
	if t.is_empty():
		return
	oyun.senaryo = id
	if t.has("hazine_carpani"):
		var carpan: float = float(t["hazine_carpani"])
		for ulke_id: String in oyun.hazineler:
			oyun.hazineler[ulke_id] *= carpan
	if t.has("ordu_carpani"):
		_ordulari_buyut(oyun, float(t["ordu_carpani"]))
	if t.has("istikrar"):
		for ulke: Ulke in oyun.dunya.ulke_listesi:
			oyun.istikrar.degerler[ulke.id] = clampf(float(t["istikrar"]), 0.0, 100.0)
	if t.has("olay"):
		oyun.ekonomi.olaylar.baslat(oyun, str(t["olay"]), 0)
	if t.has("rastgele_savas"):
		_rastgele_savaslar(oyun, int(t["rastgele_savas"]))
	if bool(t.get("otomatik_ittifak", false)):
		_otomatik_ittifaklar(oyun)
	if t.has("buyuk_gucler"):
		_guc_dilimi(oyun, t["buyuk_gucler"], false)
	if t.has("kucuk_gucler"):
		_guc_dilimi(oyun, t["kucuk_gucler"], true)
	oyun._dizini_gecersiz_kil()


## Her ülkeye, başlangıç tümen sayısının (carpan − 1) katı kadar ek tümen (başkentinde, en
## yaygın türünden; özgün tümen piyade sayılır). `yalniz` boş değilse yalnızca oradaki ülkelere.
static func _ordulari_buyut(oyun: Oyun, carpan: float, yalniz: Dictionary = {}) -> void:
	var sayilar: Dictionary[String, Dictionary] = {}
	for birlik: Birlik in oyun.birlikler:
		if not yalniz.is_empty() and not yalniz.has(birlik.sahip):
			continue
		var turler: Dictionary = sayilar.get_or_add(birlik.sahip, {})
		var sayilan: String = BirlikTurleri.VARSAYILAN if birlik.ozgun else birlik.tur
		turler[sayilan] = int(turler.get(sayilan, 0)) + 1
	for ulke_id: String in sayilar:
		var turler: Dictionary = sayilar[ulke_id]
		var toplam: int = 0
		var en_yaygin: String = BirlikTurleri.VARSAYILAN
		for tur: String in turler:
			toplam += int(turler[tur])
			if int(turler[tur]) > int(turler.get(en_yaygin, 0)):
				en_yaygin = tur
		var ulke: Ulke = oyun.dunya.ulkeler.get(ulke_id)
		if ulke == null:
			continue
		for i: int in roundi(toplam * (carpan - 1.0)):
			var birlik: Birlik = Birlik.new()
			birlik.sahip = ulke_id
			birlik.tur = en_yaygin
			birlik.bolge_id = ulke.baskent_bolgesi
			birlik.guc = oyun._baslangic_gucu
			oyun.birlikler.append(birlik)


## Kara komşusu ülke çiftlerinden `sayi` tanesi (oyunun tohumlu üreteciyle) savaşta başlar; her
## ülke en çok bir savaşta.
static func _rastgele_savaslar(oyun: Oyun, sayi: int) -> void:
	var ciftler: Dictionary[String, bool] = {}
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		for komsu_id: String in bolge.kara_komsulari:
			var diger: String = oyun.dunya.bolgeler[komsu_id].sahip
			if diger != bolge.sahip and oyun.seferde_mi(diger) and oyun.seferde_mi(bolge.sahip):
				ciftler[Diplomasi.anahtar(bolge.sahip, diger)] = true
	var liste: Array = ciftler.keys()
	liste.sort()
	var savasta: Dictionary[String, bool] = {}
	var kalan: int = sayi
	while kalan > 0 and not liste.is_empty():
		var anahtar: String = liste.pop_at(oyun._rng.randi() % liste.size())
		var taraflar: PackedStringArray = anahtar.split("|")
		if savasta.has(taraflar[0]) or savasta.has(taraflar[1]):
			continue
		oyun._savasa_gir(taraflar[0], taraflar[1], 0)
		oyun.haberler.ekle(oyun, Haberler.SAVAS, Dil.m("%s ile %s savaşta.") % [oyun.dunya.ulkeler[taraflar[0]].ad,
				oyun.dunya.ulkeler[taraflar[1]].ad], oyun.dunya.ulkeler[taraflar[0]].baskent_bolgesi,
				[taraflar[0], taraflar[1]], 0)
		savasta[taraflar[0]] = true
		savasta[taraflar[1]] = true
		kalan -= 1


## Güç sıralamasının ilk (`sondan` ise son) `ayar.sayi` ülkesine ordu ve hazine çarpanı (TASARIM 5a).
static func _guc_dilimi(oyun: Oyun, ayar: Dictionary, sondan: bool) -> void:
	var secilen: Dictionary = {}
	var siralama: Array = oyun.guc_siralamasi()
	if sondan:
		siralama.reverse()
	for satir: Dictionary in siralama.slice(0, int(ayar.get("sayi", 0))):
		secilen[str(satir["ulke_id"])] = true
	if secilen.is_empty():
		return
	var hazine_carpani: float = float(ayar.get("hazine_carpani", 1.0))
	for ulke_id: Variant in secilen:
		oyun.hazineler[ulke_id] = float(oyun.hazineler.get(ulke_id, 0.0)) * hazine_carpani
	_ordulari_buyut(oyun, float(ayar.get("ordu_carpani", 1.0)), secilen)


## Ülkeler güçlüden zayıfa: her biri, ittifak sınırı elverdikçe en güçlü kara komşusuyla ittifak kurar.
static func _otomatik_ittifaklar(oyun: Oyun) -> void:
	var ulkeler: Array[Ulke] = oyun.dunya.ulke_listesi.duplicate()
	ulkeler.sort_custom(func(a: Ulke, b: Ulke) -> bool:
		return oyun.diplomasi.guc(oyun, a.id) > oyun.diplomasi.guc(oyun, b.id))
	for ulke: Ulke in ulkeler:
		var en_guclu: String = ""
		var en_guc: float = -1.0
		for komsu: String in oyun.ticaret._kara_komsulari(oyun, ulke.id):
			if not oyun.diplomasi.ittifak_kurulabilir_mi(oyun, ulke.id, komsu):
				continue
			var guc: float = oyun.diplomasi.guc(oyun, komsu)
			if guc > en_guc:
				en_guc = guc
				en_guclu = komsu
		if en_guclu != "":
			oyun.diplomasi.ittifak_kur(oyun, ulke.id, en_guclu)
