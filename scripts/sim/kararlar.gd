class_name Kararlar
extends RefCounted
## Ülke olayları ve kararlar (TASARIM.md 8i): ara sıra oyuncuya iki seçenekli bir olay çıkar;
## seçilen seçeneğin etkileri uygulanır. Olaylar data/decisions.json'dadır. Yalnızca oyuncuya
## çıkar. Oyun durumunu (bekleyen olay, süreli etkiler) tutar; işlevler `oyun` alır.

const VERI_DOSYASI: String = "res://data/decisions.json"

var asgari_aralik_gun: int = 45
var gunluk_olasilik: float = 0.025
var tekrar_yasagi: int = 4
## Olay tanımları, id -> tanım.
var tanimlar: Dictionary[String, Dictionary] = {}
## Oyuncunun yanıtını bekleyen olayın id'si; yoksa boş.
var bekleyen: String = ""
## Son olayın çıktığı gün (oyun başında -asgari_aralik_gun: ilk olay da aralığı bekler).
var son_gun: int = 0
## Son çıkan olaylar (eskiden yeniye), tekrar etmesin diye.
var gecmis: Array[String] = []
## Süren gelir etkileri: {"gelir": oran, "bitis_saati": int}.
var etkiler: Array[Dictionary] = []


func _init() -> void:
	var veri: Dictionary = VeriOkuyucu.sozluk_oku(VERI_DOSYASI)
	asgari_aralik_gun = int(veri.get("asgari_aralik_gun", asgari_aralik_gun))
	gunluk_olasilik = float(veri.get("gunluk_olasilik", gunluk_olasilik))
	tekrar_yasagi = int(veri.get("tekrar_yasagi", tekrar_yasagi))
	for tanim: Dictionary in (veri.get("olaylar", []) as Array):
		tanimlar[str(tanim["id"])] = tanim


## Gün başında: süresi biten etkiler düşer; olay yoksa ve aralık dolduysa `zar` (0-1 döndüren
## işlev) ile yeni bir olay çıkabilir. Yeni olay çıktıysa id'sini, yoksa boş metin döndürür.
func gunu_isle(oyun: Oyun, su_anki_saat: int, zar: Callable) -> String:
	for etki: Dictionary in etkiler.duplicate():
		if int(etki["bitis_saati"]) <= su_anki_saat:
			etkiler.erase(etki)
	var ulke_id: String = oyun.oyuncu_ulkesi
	if ulke_id == "" or bekleyen != "" or oyun.dunya.ulkenin_bolge_sayisi(ulke_id) == 0:
		return ""
	@warning_ignore("integer_division")
	var gun: int = su_anki_saat / 24
	if gun - son_gun < asgari_aralik_gun or float(zar.call()) >= gunluk_olasilik:
		return ""
	var adaylar: Array[String] = []
	for id: String in tanimlar:
		if not gecmis.has(id) and kosul_tutuyor_mu(oyun, ulke_id, tanimlar[id].get("kosul", {})):
			adaylar.append(id)
	if adaylar.is_empty():
		return ""
	var secilen: String = adaylar[mini(int(float(zar.call()) * adaylar.size()), adaylar.size() - 1)]
	baslat(secilen, gun)
	return secilen


## Olayı bekleyen yapar (sınamalar ve gunu_isle için).
func baslat(olay_id: String, gun: int) -> void:
	bekleyen = olay_id
	son_gun = gun
	gecmis.append(olay_id)
	while gecmis.size() > tekrar_yasagi:
		gecmis.remove_at(0)


static func kosul_tutuyor_mu(oyun: Oyun, ulke_id: String, kosul: Dictionary) -> bool:
	var savasta: bool = oyun._ulkenin_savasta_mi(ulke_id)
	if kosul.has("savasta") and bool(kosul["savasta"]) != savasta:
		return false
	if kosul.has("barista") and bool(kosul["barista"]) == savasta:
		return false
	if kosul.has("borclu") and bool(kosul["borclu"]) != (float(oyun.hazineler.get(ulke_id, 0.0)) < 0.0):
		return false
	var bolgeler: Array[Bolge] = oyun.dunya.ulkenin_bolgeleri(ulke_id)
	if kosul.has("asgari_bolge") and bolgeler.size() < int(kosul["asgari_bolge"]):
		return false
	if bool(kosul.get("kiyi", false)) and not bolgeler.any(func(b: Bolge) -> bool: return b.kiyi):
		return false
	if bool(kosul.get("isyan", false)) and not bolgeler.any(func(b: Bolge) -> bool: return b.isyan > 0.0):
		return false
	return true


## Bekleyen olayın seçeneğini uygular; olay kapanır. Uygulanan etkilerin metnini döndürür
## (olay yoksa ya da sıra geçersizse boş).
func sec(oyun: Oyun, sira: int) -> String:
	var tanim: Dictionary = tanimlar.get(bekleyen, {})
	var secenekler: Array = tanim.get("secenekler", [])
	if tanim.is_empty() or sira < 0 or sira >= secenekler.size():
		return ""
	bekleyen = ""
	var etki: Dictionary = (secenekler[sira] as Dictionary).get("etki", {})
	var metin: String = etki_metni(oyun, etki)
	_uygula(oyun, oyun.oyuncu_ulkesi, etki)
	return metin


func _uygula(oyun: Oyun, ulke_id: String, etki: Dictionary) -> void:
	if etki.has("hazine_gun"):
		oyun.hazineler[ulke_id] = float(oyun.hazineler.get(ulke_id, 0.0)) + _hazine_tutari(oyun, ulke_id, etki)
		oyun.hazine_degisti.emit()
	if etki.has("istikrar"):
		var ist: Istikrar = oyun.istikrar
		ist.degerler[ulke_id] = clampf(ist.deger(ulke_id) + float(etki["istikrar"]), 0.0, 100.0)
	if etki.has("insan_gucu"):
		var ig: InsanGucu = oyun.insan_gucu
		ig.havuzlar[ulke_id] = maxf(0.0, ig.havuz(oyun, ulke_id) + float(etki["insan_gucu"]) * ig.tumen_insan)
	if etki.has("tumen_gucu"):
		for birlik: Birlik in oyun.birlikler:
			if birlik.sahip == ulke_id:
				birlik.guc = clampf(birlik.guc + float(etki["tumen_gucu"]), Oyun.ASGARI_GUC, 100.0)
		oyun.birlikler_degisti.emit()
	if etki.has("gelir"):
		etkiler.append({"gelir": float(etki["gelir"]),
				"bitis_saati": oyun.simdiki_saat + int(etki.get("sure_gun", 90)) * 24})
	if etki.has("isyan"):
		for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
			if bolge.isyan > 0.0:
				bolge.isyan = maxf(0.0, bolge.isyan - float(etki["isyan"]))
		oyun.isyan_degisti.emit()


static func _hazine_tutari(oyun: Oyun, ulke_id: String, etki: Dictionary) -> float:
	return float(etki.get("hazine_gun", 0.0)) * maxf(1.0, oyun.ekonomi.gunluk_gelir(oyun, ulke_id))


## Süren karar etkilerinin gelir çarpanı (yalnızca oyuncu için; bkz. Oyun._gelir_carpani).
func gelir_carpani() -> float:
	var carpan: float = 1.0
	for etki: Dictionary in etkiler:
		carpan += float(etki["gelir"])
	return maxf(0.1, carpan)


## Bir seçeneğin etkilerinin kısa metni, oyuncunun bugünkü geliriyle ("+180 hazine · +10 istikrar").
func etki_metni(oyun: Oyun, etki: Dictionary) -> String:
	var ulke_id: String = oyun.oyuncu_ulkesi
	var parcalar: Array[String] = []
	if etki.has("hazine_gun"):
		parcalar.append(Dil.m("%s hazine") % _isaretli(roundi(_hazine_tutari(oyun, ulke_id, etki))))
	if etki.has("istikrar"):
		parcalar.append(Dil.m("%s istikrar") % _isaretli(int(etki["istikrar"])))
	if etki.has("insan_gucu"):
		parcalar.append(Dil.m("%s tümenlik asker") % _isaretli(int(etki["insan_gucu"])))
	if etki.has("tumen_gucu"):
		parcalar.append(Dil.m("tümenlere %s güç") % _isaretli(int(etki["tumen_gucu"])))
	if etki.has("gelir"):
		parcalar.append(Dil.m("gelir %s%%%d (%d gün)") % ["+" if float(etki["gelir"]) >= 0.0 else "−",
				roundi(absf(float(etki["gelir"])) * 100.0), int(etki.get("sure_gun", 90))])
	if etki.has("isyan"):
		parcalar.append(Dil.m("isyan −%d") % int(etki["isyan"]))
	return " · ".join(parcalar)


static func _isaretli(deger: int) -> String:
	return "+%d" % deger if deger >= 0 else "−%d" % absi(deger)


## Bekleyen olayın arayüz özeti: {"baslik", "metin", "simge", "secenekler": [{"ad", "etki"}]};
## olay yoksa boş.
func ozet(oyun: Oyun) -> Dictionary:
	var tanim: Dictionary = tanimlar.get(bekleyen, {})
	if tanim.is_empty():
		return {}
	var secenekler: Array = []
	for secenek: Dictionary in (tanim.get("secenekler", []) as Array):
		secenekler.append({"ad": str(secenek["ad"]), "etki": etki_metni(oyun, secenek.get("etki", {}))})
	return {"baslik": str(tanim["baslik"]), "metin": str(tanim["metin"]), "simge": str(tanim.get("simge", "bilgi")),
		"secenekler": secenekler}


func kayit_verisi() -> Dictionary:
	return {"bekleyen": bekleyen, "son_gun": son_gun, "gecmis": gecmis, "etkiler": etkiler}


func kayittan_yukle(veri: Dictionary) -> void:
	bekleyen = str(veri.get("bekleyen", ""))
	if not tanimlar.has(bekleyen):
		bekleyen = ""
	son_gun = int(veri.get("son_gun", 0))
	gecmis = []
	for id: Variant in (veri.get("gecmis", []) as Array):
		gecmis.append(str(id))
	etkiler = []
	for etki: Dictionary in (veri.get("etkiler", []) as Array):
		etkiler.append({"gelir": float(etki.get("gelir", 0.0)), "bitis_saati": int(etki.get("bitis_saati", 0))})
