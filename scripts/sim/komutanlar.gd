class_name Komutanlar
extends RefCounted
## Komutanlar (TASARIM.md 8k): ülkelerin kurgusal komutanları, yetenekleri, yükselmeleri ve tümenlere
## atanmaları. Atama tümende durur (`Birlik.komutan_id`); tümen yok olunca komutan kendiliğinden boşta
## kalır. İşlevler `oyun` alır; çizim ya da girdi yoktur.

const AYAR_DOSYASI: String = "res://data/commanders.json"
const AZAMI_SEVIYE: int = 3

static var _ayar: Dictionary = {}
static var _dil: String = ""

## Komutan id -> {"id", "ulke", "sifat", "isim", "yetenek", "seviye", "zafer"}.
## Ad dil değişince doğru çevrilsin diye sıfat ve isim sırasıyla saklanır.
var liste: Dictionary[int, Dictionary] = {}
var _sonraki_id: int = 1
## Başlangıç komutanları dağıtıldı mı (oyunun ilk gün başında bir kez).
var dagitildi: bool = false


static func ayarlar() -> Dictionary:
	if _ayar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_ayar = VeriOkuyucu.sozluk_oku(AYAR_DOSYASI)
	return _ayar


static func yetenekler() -> Array:
	return ayarlar().get("yetenekler", [])


static func yetenek(yetenek_id: String) -> Dictionary:
	for y: Variant in yetenekler():
		if str((y as Dictionary).get("id", "")) == yetenek_id:
			return y
	return {}


static func tutma_bedeli() -> float:
	return float(ayarlar().get("tutma_bedeli", 120))


## Komutanın adı (ör. "Demir Kartal").
static func ad(kayit: Dictionary) -> String:
	var sifatlar: Array = ayarlar().get("sifatlar", [])
	var isimler: Array = ayarlar().get("isimler", [])
	if sifatlar.is_empty() or isimler.is_empty():
		return "?"
	var s: Dictionary = sifatlar[int(kayit.get("sifat", 0)) % sifatlar.size()]
	var i: Dictionary = isimler[int(kayit.get("isim", 0)) % isimler.size()]
	return "%s %s" % [s.get("ad", ""), i.get("ad", "")]


## Oyun başında her ülkeye tümen sayısının dörtte biri kadar (1-4) komutan verir.
func baslangicta_dagit(oyun: Oyun) -> void:
	dagitildi = true
	var sayilar: Dictionary[String, int] = {}
	for birlik: Birlik in oyun.birlikler:
		sayilar[birlik.sahip] = sayilar.get(birlik.sahip, 0) + 1
	var ulke_idleri: Array = sayilar.keys()
	ulke_idleri.sort()
	var baslangic_azami: int = int(ayarlar().get("baslangic_azami", 4))
	for ulke_id: String in ulke_idleri:
		@warning_ignore("integer_division")
		var adet: int = clampi(sayilar[ulke_id] / int(ayarlar().get("tumen_basina", 4)), 1, baslangic_azami)
		for i: int in adet:
			yeni(oyun, ulke_id)


## Yeni komutan yaratır (ad ve yetenek oyunun tohumlu üreteciyle); id'sini döndürür.
func yeni(oyun: Oyun, ulke_id: String) -> int:
	var sifat_sayisi: int = maxi(1, (ayarlar().get("sifatlar", []) as Array).size())
	var isim_sayisi: int = maxi(1, (ayarlar().get("isimler", []) as Array).size())
	var yetenek_listesi: Array = yetenekler()
	var id: int = _sonraki_id
	_sonraki_id += 1
	liste[id] = {
		"id": id, "ulke": ulke_id,
		"sifat": oyun._rng.randi() % sifat_sayisi, "isim": oyun._rng.randi() % isim_sayisi,
		"yetenek": str((yetenek_listesi[oyun._rng.randi() % yetenek_listesi.size()] as Dictionary).get("id", "")) if not yetenek_listesi.is_empty() else "",
		"seviye": 1, "zafer": 0,
	}
	return id


func komutan(id: int) -> Dictionary:
	return liste.get(id, {})


## Ülkenin komutanları (id sırasıyla).
func ulkenin(ulke_id: String) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for id: int in liste:
		if liste[id]["ulke"] == ulke_id:
			sonuc.append(liste[id])
	return sonuc


## Ülkenin komutan sınırı: tümen sayısının dörtte biri (1-6).
func sinir(oyun: Oyun, ulke_id: String) -> int:
	var tumen: int = 0
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == ulke_id:
			tumen += 1
	@warning_ignore("integer_division")
	return clampi(tumen / int(ayarlar().get("tumen_basina", 4)), 1, int(ayarlar().get("azami", 6)))


## Atanmış komutan id'leri (bir tümende duranlar).
func _atananlar(oyun: Oyun) -> Dictionary:
	var sonuc: Dictionary = {}
	for birlik: Birlik in oyun.birlikler:
		if birlik.komutan_id > 0:
			sonuc[birlik.komutan_id] = birlik
	return sonuc


## Ülkenin boştaki komutanları, seviyesi yüksek olan önce.
func bostakiler(oyun: Oyun, ulke_id: String) -> Array[Dictionary]:
	var atanan: Dictionary = _atananlar(oyun)
	var sonuc: Array[Dictionary] = []
	for k: Dictionary in ulkenin(ulke_id):
		if not atanan.has(k["id"]):
			sonuc.append(k)
	sonuc.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["seviye"]) > int(b["seviye"]) or (int(a["seviye"]) == int(b["seviye"]) and int(a["id"]) < int(b["id"])))
	return sonuc


## Bölgedeki, ülkeye ait tümenlere atanmış komutanlar.
func bolgedekiler(oyun: Oyun, ulke_id: String, bolge_id: String) -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for birlik: Birlik in oyun.birlikler:
		if birlik.komutan_id > 0 and birlik.sahip == ulke_id and birlik.bolge_id == bolge_id and liste.has(birlik.komutan_id):
			sonuc.append(liste[birlik.komutan_id])
	return sonuc


## Boştaki en iyi komutanı bölgedeki ülkenin komutansız ilk tümenine atar. Atanırsa id, yoksa 0.
func ata(oyun: Oyun, ulke_id: String, bolge_id: String) -> int:
	var bos: Array[Dictionary] = bostakiler(oyun, ulke_id)
	if bos.is_empty():
		return 0
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == ulke_id and birlik.bolge_id == bolge_id and birlik.komutan_id <= 0:
			birlik.komutan_id = int(bos[0]["id"])
			return birlik.komutan_id
	return 0


## Sınırın altındaysa hazineden ödeyip komutan tutar; tutulursa id, yoksa 0.
func tut(oyun: Oyun, ulke_id: String) -> int:
	if ulkenin(ulke_id).size() >= sinir(oyun, ulke_id) or float(oyun.hazineler.get(ulke_id, 0.0)) < tutma_bedeli() \
			or oyun.ekonomi.iflasta_mi(ulke_id):
		return 0
	oyun.hazineler[ulke_id] = float(oyun.hazineler.get(ulke_id, 0.0)) - tutma_bedeli()
	return yeni(oyun, ulke_id)


## Muharebede tarafın hasar çarpanı: bölgedeki komutanlardan en yükseği (toplanmaz).
func hasar_carpani(oyun: Oyun, taraf: Array[Birlik], saldiriyor: bool, bolge_id: String) -> float:
	var en_iyi: float = 1.0
	var arazi: String = oyun.dunya.arazi_turu(bolge_id)
	for birlik: Birlik in taraf:
		if birlik.komutan_id <= 0 or not liste.has(birlik.komutan_id):
			continue
		var k: Dictionary = liste[birlik.komutan_id]
		var etki: float = float(yetenek(str(k["yetenek"])).get("etki", 0.0)) * int(k["seviye"])
		var uygun: bool = false
		match str(k["yetenek"]):
			"saldirgan":
				uygun = saldiriyor
			"savunmaci":
				uygun = not saldiriyor
			"arazi":
				uygun = arazi == "dag" or arazi == "col"
		if uygun:
			en_iyi = maxf(en_iyi, 1.0 + etki)
	return en_iyi


## Lojistikçi komutanların ikmalsiz kayba çarpanları: "ülke|bölge" -> çarpan (yoksa 1). Günde bir kez,
## tümenler üzerinden tek geçişle kurulur.
func ikmal_carpanlari(oyun: Oyun) -> Dictionary:
	var sonuc: Dictionary = {}
	var etki: float = float(yetenek("lojistik").get("etki", 0.25))
	for birlik: Birlik in oyun.birlikler:
		if birlik.komutan_id <= 0 or not liste.has(birlik.komutan_id):
			continue
		var k: Dictionary = liste[birlik.komutan_id]
		if str(k["yetenek"]) != "lojistik":
			continue
		var anahtar: String = "%s|%s" % [birlik.sahip, birlik.bolge_id]
		sonuc[anahtar] = minf(float(sonuc.get(anahtar, 1.0)), maxf(0.0, 1.0 - etki * int(k["seviye"])))
	return sonuc


## Muharebeyi kazanan taraftaki komutanlar bir zafer kazanır; eşikte seviye atlar. Seviye atlayanların
## id'lerini döndürür.
func zafer_kazandi(taraf: Array[Birlik]) -> Array[int]:
	var atlayanlar: Array[int] = []
	var gorulen: Dictionary = {}
	var esikler: Array = ayarlar().get("zafer_esikleri", [3, 8])
	for birlik: Birlik in taraf:
		if birlik.komutan_id <= 0 or gorulen.has(birlik.komutan_id) or not liste.has(birlik.komutan_id):
			continue
		gorulen[birlik.komutan_id] = true
		var k: Dictionary = liste[birlik.komutan_id]
		k["zafer"] = int(k["zafer"]) + 1
		var seviye: int = 1
		for esik: Variant in esikler:
			if int(k["zafer"]) >= int(esik):
				seviye += 1
		seviye = mini(seviye, AZAMI_SEVIYE)
		if seviye > int(k["seviye"]):
			k["seviye"] = seviye
			atlayanlar.append(int(k["id"]))
	return atlayanlar


## Teslim olan ülkenin komutanları silinir.
func ulkeyi_sil(ulke_id: String) -> void:
	for id: int in liste.keys():
		if liste[id]["ulke"] == ulke_id:
			liste.erase(id)


## Yapay zekâ (günde bir, bütün yapay zekâ ülkeleri için tek geçişte): hazinesi elverirse komutan tutar,
## boştaki komutanlarını en çok tümeni olan ve komutanı olmayan bölgelerindeki tümenlere atar.
## `yonetilenler`: ülke id -> true (yapay zekânın yönettiği ülkeler).
func yz_gunu_isle(oyun: Oyun, yonetilenler: Dictionary) -> void:
	var tumen_sayilari: Dictionary = {}
	var bolge_sayilari: Dictionary = {}  # ülke -> {bölge -> duran tümen sayısı}
	var komutanli_bolgeler: Dictionary = {}  # "ülke|bölge" -> true
	var atanan: Dictionary = {}
	for birlik: Birlik in oyun.birlikler:
		if not yonetilenler.has(birlik.sahip):
			continue
		tumen_sayilari[birlik.sahip] = int(tumen_sayilari.get(birlik.sahip, 0)) + 1
		if birlik.komutan_id > 0:
			atanan[birlik.komutan_id] = true
			komutanli_bolgeler["%s|%s" % [birlik.sahip, birlik.bolge_id]] = true
		if not birlik.yuruyor_mu():
			if not bolge_sayilari.has(birlik.sahip):
				bolge_sayilari[birlik.sahip] = {}
			var d: Dictionary = bolge_sayilari[birlik.sahip]
			d[birlik.bolge_id] = int(d.get(birlik.bolge_id, 0)) + 1
	var komutan_sayilari: Dictionary = {}
	var bos_var: Dictionary = {}
	for id: int in liste:
		var ulke_id: String = liste[id]["ulke"]
		komutan_sayilari[ulke_id] = int(komutan_sayilari.get(ulke_id, 0)) + 1
		if not atanan.has(id):
			bos_var[ulke_id] = true
	var ulkeler: Array = tumen_sayilari.keys()
	ulkeler.sort()
	var tumen_basina: int = int(ayarlar().get("tumen_basina", 4))
	var azami: int = int(ayarlar().get("azami", 6))
	for ulke_id: String in ulkeler:
		@warning_ignore("integer_division")
		var sinir_: int = clampi(int(tumen_sayilari[ulke_id]) / tumen_basina, 1, azami)
		if int(komutan_sayilari.get(ulke_id, 0)) < sinir_ and float(oyun.hazineler.get(ulke_id, 0.0)) > tutma_bedeli() * 4.0 \
				and tut(oyun, ulke_id) > 0:
			bos_var[ulke_id] = true
		if not bos_var.has(ulke_id) or not bolge_sayilari.has(ulke_id):
			continue
		var sayilar: Dictionary = bolge_sayilari[ulke_id]
		var bolgeler: Array = sayilar.keys()
		bolgeler.sort_custom(func(x: String, y: String) -> bool:
			return int(sayilar[x]) > int(sayilar[y]) or (int(sayilar[x]) == int(sayilar[y]) and x < y))
		var bos: int = bostakiler(oyun, ulke_id).size()
		for bolge_id: String in bolgeler:
			if bos == 0:
				break
			if not komutanli_bolgeler.has("%s|%s" % [ulke_id, bolge_id]) and ata(oyun, ulke_id, bolge_id) > 0:
				bos -= 1


func kayit_verisi() -> Dictionary:
	var dizi: Array = []
	for id: int in liste:
		dizi.append(liste[id].duplicate())
	return {"liste": dizi, "sonraki": _sonraki_id, "dagitildi": dagitildi}


func kayittan_yukle(veri: Dictionary) -> void:
	liste.clear()
	dagitildi = bool(veri.get("dagitildi", false))
	for k: Variant in (veri.get("liste", []) as Array):
		var d: Dictionary = k
		var id: int = int(d.get("id", 0))
		if id <= 0:
			continue
		liste[id] = {"id": id, "ulke": str(d.get("ulke", "")), "sifat": int(d.get("sifat", 0)), "isim": int(d.get("isim", 0)),
			"yetenek": str(d.get("yetenek", "")), "seviye": clampi(int(d.get("seviye", 1)), 1, AZAMI_SEVIYE), "zafer": int(d.get("zafer", 0))}
	_sonraki_id = maxi(int(veri.get("sonraki", 1)), (liste.keys().max() if not liste.is_empty() else 0) + 1)
