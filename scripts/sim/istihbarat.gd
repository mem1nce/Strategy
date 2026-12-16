class_name Istihbarat
extends RefCounted
## İstihbarat (TASARIM.md 8o): oyuncunun yabancı ülkelere kurduğu casus ağları. Dolan ağ, hedefin
## bütün bölgelerini savaş sisinin içinden görünür yapar. Ayarlar data/balance.json → "istihbarat".
## Çizim ya da girdi yoktur.

## Kuran ülke id -> {hedef ülke id -> doluluk (0-1)}.
var aglar: Dictionary[String, Dictionary] = {}
var kurma_bedeli: float = 100.0
var kurulum_gun: int = 20
var azami_ag: int = 3


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(Oyun.DENGE_DOSYASI).get("istihbarat", {})
	kurma_bedeli = float(ayar.get("kurma_bedeli", kurma_bedeli))
	kurulum_gun = maxi(1, int(ayar.get("kurulum_gun", kurulum_gun)))
	azami_ag = int(ayar.get("azami_ag", azami_ag))


## Ağın doluluğu (0-1); ağ yoksa -1.
func doluluk(sahip: String, hedef: String) -> float:
	return float((aglar.get(sahip, {}) as Dictionary).get(hedef, -1.0))


func ag_sayisi(sahip: String) -> int:
	return (aglar.get(sahip, {}) as Dictionary).size()


## Dolmuş ağların hedefleri.
func gorulen_ulkeler(sahip: String) -> Array[String]:
	var sonuc: Array[String] = []
	var ulkeler: Dictionary = aglar.get(sahip, {})
	for hedef: String in ulkeler:
		if float(ulkeler[hedef]) >= 1.0:
			sonuc.append(hedef)
	return sonuc


## Kurulamıyorsa nedeni, kurulabiliyorsa boş metin.
func engel(oyun: Oyun, sahip: String, hedef: String) -> String:
	if sahip == hedef or not oyun.dunya.ulkeler.has(hedef) or oyun.dunya.ulkenin_bolge_sayisi(hedef) == 0:
		return "Bu ülkeye casus ağı kurulamaz."
	if doluluk(sahip, hedef) >= 0.0:
		return "Bu ülkede zaten casus ağın var."
	if ag_sayisi(sahip) >= azami_ag:
		return Dil.m("En çok %d casus ağın olabilir.") % azami_ag
	if float(oyun.hazineler.get(sahip, 0.0)) < kurma_bedeli:
		return "Hazine yetmiyor."
	return ""


## Ağı kurar ve bedeli hazineden düşer; kurulamazsa false döner.
func kur(oyun: Oyun, sahip: String, hedef: String) -> bool:
	if engel(oyun, sahip, hedef) != "":
		return false
	oyun.hazineler[sahip] = float(oyun.hazineler.get(sahip, 0.0)) - kurma_bedeli
	var ulkeler: Dictionary = aglar.get(sahip, {})
	ulkeler[hedef] = 0.0
	aglar[sahip] = ulkeler
	return true


## Ağı dağıtır (bedel geri verilmez); dolmuş bir ağsa true döner (görünürlük değişir).
func dagit(sahip: String, hedef: String) -> bool:
	var ulkeler: Dictionary = aglar.get(sahip, {})
	var doluydu: bool = float(ulkeler.get(hedef, 0.0)) >= 1.0
	ulkeler.erase(hedef)
	if ulkeler.is_empty():
		aglar.erase(sahip)
	return doluydu


## Gün başında ağları doldurur; bu gün dolan ağların (sahip, hedef) çiftlerini döndürür.
func gunu_isle() -> Array[PackedStringArray]:
	var dolanlar: Array[PackedStringArray] = []
	for sahip: String in aglar:
		var ulkeler: Dictionary = aglar[sahip]
		for hedef: String in ulkeler:
			var once: float = float(ulkeler[hedef])
			if once >= 1.0:
				continue
			ulkeler[hedef] = minf(1.0, once + 1.0 / kurulum_gun)
			if float(ulkeler[hedef]) >= 1.0:
				dolanlar.append(PackedStringArray([sahip, hedef]))
	return dolanlar


## Teslim olan ülkenin kurduğu ve ona kurulan ağları siler.
func ulkeyi_sil(ulke_id: String) -> void:
	aglar.erase(ulke_id)
	for sahip: String in aglar.keys():
		dagit(sahip, ulke_id)


func kayit_verisi() -> Dictionary:
	return aglar.duplicate(true)


func kayittan_yukle(veri: Dictionary) -> void:
	aglar = {}
	for sahip: Variant in veri:
		var ulkeler: Dictionary = {}
		var kayitli: Variant = veri[sahip]
		if not kayitli is Dictionary:
			continue
		for hedef: Variant in (kayitli as Dictionary):
			ulkeler[str(hedef)] = clampf(float((kayitli as Dictionary)[hedef]), 0.0, 1.0)
		if not ulkeler.is_empty():
			aglar[str(sahip)] = ulkeler
