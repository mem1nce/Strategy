class_name Tekrar
extends RefCounted
## Oyun tekrarı (TASARIM.md 12b): oyun başındaki sahiplik ve her el değiştirme (saat, bölge, yeni
## sahip). Tekrar ekranı bunlardan herhangi bir andaki haritayı kurar; oyun durumuna dokunmaz.

## Oyun başında sahibi ev sahibinden farklı olan bölgeler (bölge id'si -> sahip); kayıt şişmesin
## diye değişmemiş bölgeler yazılmaz.
var baslangic: Dictionary[String, String] = {}
## Kaydın başladığı saat; -1 ise bu oyunun tekrarı yok (ör. eski kayıt).
var baslangic_saati: int = -1
## Eskiden yeniye el değiştirmeler: saatler[i] saatinde bolgeler[i] bölgesi sahipler[i]'ye geçti.
var saatler: PackedInt32Array = PackedInt32Array()
var bolgeler: PackedStringArray = PackedStringArray()
var sahipler: PackedStringArray = PackedStringArray()


## Oyun başlarken (oyuncu ülkesini seçince) o anki sahipliği yazar ve kaydı başlatır.
func baslat(dunya: Dunya, su_anki_saat: int) -> void:
	baslangic = {}
	for bolge: Bolge in dunya.bolge_listesi:
		if bolge.sahip != bolge.ev_sahibi:
			baslangic[bolge.id] = bolge.sahip
	baslangic_saati = su_anki_saat
	saatler = PackedInt32Array()
	bolgeler = PackedStringArray()
	sahipler = PackedStringArray()


func var_mi() -> bool:
	return baslangic_saati >= 0


## Bir el değiştirmeyi yazar (Oyun.bolge_el_degistirdi'ye bağlıdır). Kayıt başlamadıysa yazmaz.
func kaydet(su_anki_saat: int, bolge_id: String, yeni_sahip: String) -> void:
	if not var_mi():
		return
	saatler.append(maxi(su_anki_saat, baslangic_saati))
	bolgeler.append(bolge_id)
	sahipler.append(yeni_sahip)


func degisim_sayisi() -> int:
	return saatler.size()


## Oyun başındaki sahiplik: her bölge için (bölge id'si -> sahip).
func ilk_sahipler(dunya: Dunya) -> Dictionary[String, String]:
	var sonuc: Dictionary[String, String] = {}
	for bolge: Bolge in dunya.bolge_listesi:
		sonuc[bolge.id] = baslangic.get(bolge.id, bolge.ev_sahibi)
	return sonuc


## Verilen saatteki sahiplik (o saate kadarki bütün el değiştirmeler uygulanmış).
func sahipler_saatte(dunya: Dunya, saat: int) -> Dictionary[String, String]:
	var sonuc: Dictionary[String, String] = ilk_sahipler(dunya)
	for i: int in saatler.size():
		if saatler[i] > saat:
			break
		sonuc[bolgeler[i]] = sahipler[i]
	return sonuc


func kayit_verisi() -> Dictionary:
	return {"baslangic": baslangic, "baslangic_saati": baslangic_saati, "saatler": Array(saatler),
		"bolgeler": Array(bolgeler), "sahipler": Array(sahipler)}


## Eksik ya da bozuk veride tekrar yok sayılır.
func kayittan_yukle(veri: Dictionary) -> void:
	baslangic = {}
	var ilk: Dictionary = veri.get("baslangic", {})
	for bolge_id: Variant in ilk:
		baslangic[str(bolge_id)] = str(ilk[bolge_id])
	baslangic_saati = int(veri.get("baslangic_saati", -1))
	var s: Array = veri.get("saatler", [])
	var b: Array = veri.get("bolgeler", [])
	var h: Array = veri.get("sahipler", [])
	saatler = PackedInt32Array()
	bolgeler = PackedStringArray()
	sahipler = PackedStringArray()
	if s.size() != b.size() or s.size() != h.size():
		baslangic_saati = -1
		return
	for i: int in s.size():
		saatler.append(int(s[i]))
		bolgeler.append(str(b[i]))
		sahipler.append(str(h[i]))
