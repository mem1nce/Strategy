class_name Tarihce
extends RefCounted
## Oyuncunun ülkesinin zaman içindeki büyümesi (TASARIM.md 12): düzenli aralıklarla bölge sayısı,
## günlük gelir, askeri güç ve güç sırası. Oyun özetindeki grafik ve "başta → şimdi" satırları
## bundan çizilir.

## Nokta sayısı bunu aşınca her ikinci nokta silinir ve aralık iki katına çıkar (kayıt şişmesin).
const AZAMI_NOKTA: int = 72
const ILK_ARALIK_GUN: int = 15

## Eskiden yeniye: {"saat": int, "bolge": int, "gelir": float, "guc": float, "sira": int}.
var noktalar: Array[Dictionary] = []
var aralik_gun: int = ILK_ARALIK_GUN


func gunu_isle(oyun: Oyun, su_anki_saat: int) -> void:
	if oyun.oyuncu_ulkesi == "":
		return
	@warning_ignore("integer_division")
	if (su_anki_saat / 24) % aralik_gun == 0:
		kaydet(oyun, su_anki_saat)


func kaydet(oyun: Oyun, su_anki_saat: int) -> void:
	noktalar.append(durum(oyun, su_anki_saat))
	if noktalar.size() <= AZAMI_NOKTA:
		return
	var kalan: Array[Dictionary] = []
	for i: int in range(0, noktalar.size(), 2):
		kalan.append(noktalar[i])
	noktalar = kalan
	aralik_gun *= 2


## Oyuncunun ülkesinin şu anki durumu (bir grafik noktası). Teslim olduysa hepsi 0'dır.
static func durum(oyun: Oyun, su_anki_saat: int) -> Dictionary:
	var ben: String = oyun.oyuncu_ulkesi
	var sonuc: Dictionary = {"saat": su_anki_saat, "bolge": oyun.dunya.ulkenin_bolge_sayisi(ben),
		"gelir": 0.0, "guc": 0.0, "sira": 0}
	if sonuc["bolge"] == 0:
		return sonuc
	sonuc["gelir"] = oyun.ekonomi.gunluk_gelir(oyun, ben)
	var siralama: Array[Dictionary] = oyun.guc_siralamasi()
	for i: int in siralama.size():
		if siralama[i]["ulke_id"] == ben:
			sonuc["guc"] = siralama[i]["guc"]
			sonuc["sira"] = i + 1
	return sonuc


## Özet ekranının verisi: {"ilk", "son" (durum), "noktalar", "sayaclar", "zorluk"}.
func ozet(oyun: Oyun, su_anki_saat: int) -> Dictionary:
	var son: Dictionary = durum(oyun, su_anki_saat)
	var hepsi: Array[Dictionary] = noktalar.duplicate()
	if hepsi.is_empty() or int(hepsi[-1]["saat"]) < su_anki_saat:
		hepsi.append(son)
	return {"ilk": hepsi[0], "son": son, "noktalar": hepsi, "sayaclar": oyun.sayaclar.duplicate(),
		"zorluk": Zorluk.ad(oyun.zorluk)}


func kayit_verisi() -> Dictionary:
	return {"noktalar": noktalar, "aralik_gun": aralik_gun}


func kayittan_yukle(veri: Dictionary) -> void:
	aralik_gun = maxi(1, int(veri.get("aralik_gun", ILK_ARALIK_GUN)))
	noktalar = []
	for n: Dictionary in (veri.get("noktalar", []) as Array):
		noktalar.append({"saat": int(n.get("saat", 0)), "bolge": int(n.get("bolge", 0)),
			"gelir": float(n.get("gelir", 0.0)), "guc": float(n.get("guc", 0.0)), "sira": int(n.get("sira", 0))})
