class_name Gorevler
extends RefCounted
## Oyuncunun görevleri (TASARIM.md 8g): aynı anda birkaç görev, her gün denetim, ödül ve yenisi.
## Şablonlar data/missions.json'da. Görevleri tutar; işlevler `oyun` alır.

const GOREV_DOSYASI: String = "res://data/missions.json"

var ayni_anda: int = 3
## Şablonlar (data/missions.json → "gorevler"), id -> şablon.
var sablonlar: Dictionary[String, Dictionary] = {}
## Süren görevler: {"id": şablon id'si, "baslangic": float, "hedef": float}.
var aktif: Array[Dictionary] = []
## Bu oyunda tamamlanan görev sayısı.
var tamamlanan: int = 0


func _init() -> void:
	var veri: Dictionary = VeriOkuyucu.sozluk_oku(GOREV_DOSYASI)
	ayni_anda = int(veri.get("ayni_anda", ayni_anda))
	for sablon: Dictionary in (veri.get("gorevler", []) as Array):
		sablonlar[str(sablon["id"])] = sablon


## Bir ülkenin görev ve başarımlarda ölçülen değeri (bkz. TASARIM 8g, 8h).
static func olc(oyun: Oyun, ulke_id: String, olcu: String) -> float:
	match olcu:
		"bolge":
			return float(oyun.dunya.ulkenin_bolge_sayisi(ulke_id))
		"fabrika":
			var sanayi: float = 0.0
			for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
				sanayi += bolge.fabrika_sanayisi
			return floorf(sanayi / oyun._fabrika_sanayi_artisi + 0.001)
		"tumen":
			var sayi: int = 0
			for birlik: Birlik in oyun.birlikler:
				if birlik.sahip == ulke_id:
					sayi += 1
			return float(sayi)
		"ticaret":
			return float(oyun.ticaret.ulkenin_anlasmalari(ulke_id).size())
		"teknoloji":
			var toplam: int = 0
			for dal: String in Teknoloji.DALLAR:
				toplam += oyun.teknoloji_seviyesi(ulke_id, dal)
			return float(toplam)
		"diplomasi":
			var sayi: int = oyun.diplomasi.muttefikleri(ulke_id).size()
			for anahtar: String in oyun.diplomasi.paktlar:
				if anahtar.split("|").has(ulke_id):
					sayi += 1
			return float(sayi)
		"muttefik":
			return float(oyun.diplomasi.muttefikleri(ulke_id).size())
		"hazine":
			return float(oyun.hazineler.get(ulke_id, 0.0))
		"istikrar":
			return oyun.istikrar.deger(ulke_id)
	return 0.0


## Ölçünün ulaşılabilecek en büyük değeri (yoksa sınırsız).
static func _azami(olcu: String) -> float:
	match olcu:
		"teknoloji":
			return float(Teknoloji.DALLAR.size() * Teknoloji.azami_seviye())
		"istikrar":
			return 100.0
	return INF


## Eksik görevleri, aktif olmayan şablonlardan `zar` (0-1 döndüren işlev) ile seçerek doldurur.
## Hedefi şu anki değeri geçmeyen ya da ulaşılamayan şablon ve `haric`teki (az önce biten) şablonlar atlanır.
func doldur(oyun: Oyun, zar: Callable, haric: Array[String] = []) -> void:
	var ulke_id: String = oyun.oyuncu_ulkesi
	if ulke_id == "":
		return
	var adaylar: Array[String] = []
	for id: String in sablonlar:
		var kullaniliyor: bool = false
		for g: Dictionary in aktif:
			if g["id"] == id:
				kullaniliyor = true
		if not kullaniliyor and not haric.has(id):
			adaylar.append(id)
	while aktif.size() < ayni_anda and not adaylar.is_empty():
		var id: String = adaylar[mini(int(float(zar.call()) * adaylar.size()), adaylar.size() - 1)]
		adaylar.erase(id)
		var sablon: Dictionary = sablonlar[id]
		var olcu: String = sablon["olcu"]
		var simdi: float = olc(oyun, ulke_id, olcu)
		var hedef: float = simdi + float(sablon.get("artis", 0))
		if sablon.has("artis_gun"):
			hedef = roundf(simdi + float(sablon["artis_gun"]) * maxf(1.0, oyun.ekonomi.gunluk_gelir(oyun, ulke_id)))
		hedef = minf(hedef, _azami(olcu))
		if hedef <= simdi:
			continue
		aktif.append({"id": id, "baslangic": simdi, "hedef": hedef})


## Her gün başında: hedefe ulaşan görevler tamamlanır (ödül, bildirim), yerlerine yenileri gelir.
func gunu_isle(oyun: Oyun, zar: Callable) -> void:
	var ulke_id: String = oyun.oyuncu_ulkesi
	if ulke_id == "" or oyun.dunya.ulkenin_bolge_sayisi(ulke_id) == 0:
		return
	var bitenler: Array[String] = []
	for g: Dictionary in aktif.duplicate():
		var sablon: Dictionary = sablonlar.get(g["id"], {})
		if sablon.is_empty():
			aktif.erase(g)
			continue
		if olc(oyun, ulke_id, sablon["olcu"]) < float(g["hedef"]):
			continue
		aktif.erase(g)
		bitenler.append(str(g["id"]))
		tamamlanan += 1
		var odul: String = _odulu_ver(oyun, ulke_id, sablon.get("odul", {}))
		oyun.bildirim_gonder.emit(Dil.m("Görev tamamlandı: %s. Ödül: %s.") % [sablon["ad"], odul], "")
		oyun.gorev_tamamlandi.emit()
	doldur(oyun, zar, bitenler)


## Ödülü verir ve metnini döndürür.
func _odulu_ver(oyun: Oyun, ulke_id: String, odul: Dictionary) -> String:
	var metinler: Array[String] = []
	if odul.has("hazine_gun"):
		var tutar: float = float(odul["hazine_gun"]) * maxf(1.0, oyun.ekonomi.gunluk_gelir(oyun, ulke_id))
		oyun.hazineler[ulke_id] = float(oyun.hazineler.get(ulke_id, 0.0)) + tutar
		metinler.append(Dil.m("%d hazine") % roundi(tutar))
		oyun.hazine_degisti.emit()
	if odul.has("insan_gucu"):
		var ig: InsanGucu = oyun.insan_gucu
		ig.havuzlar[ulke_id] = ig.havuz(oyun, ulke_id) + float(odul["insan_gucu"]) * ig.tumen_insan
		metinler.append(Dil.m("%d tümenlik asker") % int(odul["insan_gucu"]))
	if odul.has("istikrar"):
		var ist: Istikrar = oyun.istikrar
		ist.degerler[ulke_id] = minf(100.0, ist.deger(ulke_id) + float(odul["istikrar"]))
		metinler.append(Dil.m("+%d istikrar") % int(odul["istikrar"]))
	return ", ".join(metinler)


## Arayüz için ödülün kısa metni (ör. "20 günlük gelir").
func odul_metni(sablon: Dictionary) -> String:
	var odul: Dictionary = sablon.get("odul", {})
	var metinler: Array[String] = []
	if odul.has("hazine_gun"):
		metinler.append(Dil.m("%d günlük gelir") % int(odul["hazine_gun"]))
	if odul.has("insan_gucu"):
		metinler.append(Dil.m("%d tümenlik asker") % int(odul["insan_gucu"]))
	if odul.has("istikrar"):
		metinler.append(Dil.m("+%d istikrar") % int(odul["istikrar"]))
	return ", ".join(metinler)


func kayit_verisi() -> Dictionary:
	return {"aktif": aktif, "tamamlanan": tamamlanan}


func kayittan_yukle(veri: Dictionary) -> void:
	aktif = []
	for g: Dictionary in (veri.get("aktif", []) as Array):
		if sablonlar.has(str(g.get("id", ""))):
			aktif.append({"id": str(g["id"]), "baslangic": float(g.get("baslangic", 0.0)), "hedef": float(g.get("hedef", 1.0))})
	tamamlanan = int(veri.get("tamamlanan", 0))
