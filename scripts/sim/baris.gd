class_name Baris
extends RefCounted
## Barış şartları (TASARIM.md 8d): savaş puanı, şartın bedeli ve karşı tarafın kabulü.
## Oyun durumu tutmaz; işlevler `oyun` alır. Barışın uygulanması Oyun.baris_teklif_et'tedir.
## Sayılar data/balance.json → "baris".

const DENGE_DOSYASI: String = "res://data/balance.json"

var bolge_puani: float = 12.0
var guc_puani: float = 40.0
var uzun_savas_gun: int = 180
var uzun_savas_indirimi: float = 30.0
var tazminat_bedeli: float = 1.5
var bolge_bedeli: float = 20.0
var tazminat_adimi: int = 10
var azami_tazminat: int = 30
var azami_bolge: int = 3
var yz_asgari_gun: int = 90
var yz_teklif_esigi: float = 30.0
## Kazanan YZ, karşısının başlangıç bölgelerinin bu oranını alınca barış ister.
var yz_doyma_orani: float = 0.3


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("baris", {})
	bolge_puani = float(ayar.get("bolge_puani", bolge_puani))
	guc_puani = float(ayar.get("guc_puani", guc_puani))
	uzun_savas_gun = int(ayar.get("uzun_savas_gun", uzun_savas_gun))
	uzun_savas_indirimi = float(ayar.get("uzun_savas_indirimi", uzun_savas_indirimi))
	tazminat_bedeli = float(ayar.get("tazminat_bedeli", tazminat_bedeli))
	bolge_bedeli = float(ayar.get("bolge_bedeli", bolge_bedeli))
	tazminat_adimi = int(ayar.get("tazminat_adimi", tazminat_adimi))
	azami_tazminat = int(ayar.get("azami_tazminat", azami_tazminat))
	azami_bolge = int(ayar.get("azami_bolge", azami_bolge))
	yz_asgari_gun = int(ayar.get("yz_asgari_gun", yz_asgari_gun))
	yz_teklif_esigi = float(ayar.get("yz_teklif_esigi", yz_teklif_esigi))
	yz_doyma_orani = float(ayar.get("yz_doyma_orani", yz_doyma_orani))


## a'nın b'ye karşı savaş puanı (−100…+100) ve gerekçeleri: {"puan": float, "gerekceler":
## [[metin, puan], …]}. Savaş uzun sürdüyse yorgunluk payı a'nın puanına eklenir (teklif eden a).
func puan_ayrintisi(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> Dictionary:
	var gerekceler: Array = []
	var a_kaybi: int = int(oyun.savas_kayiplari.get("%s>%s" % [a, b], 0))
	var b_kaybi: int = int(oyun.savas_kayiplari.get("%s>%s" % [b, a], 0))
	var bolge: float = bolge_puani * float(b_kaybi - a_kaybi)
	if b_kaybi != a_kaybi:
		gerekceler.append([Dil.m("Ele geçirilen bölgeler (%d / %d)") % [b_kaybi, a_kaybi], bolge])
	var guc_a: float = oyun._ulkenin_toplam_gucu(a)
	var guc_b: float = oyun._ulkenin_toplam_gucu(b)
	var guc: float = guc_puani * (guc_a - guc_b) / maxf(1.0, maxf(guc_a, guc_b))
	if absf(guc) >= 0.5:
		gerekceler.append([Dil.m("Ordu gücü (%d / %d)") % [roundi(guc_a), roundi(guc_b)], guc])
	var puan: float = bolge + guc
	var ilan_saati: int = oyun.savas_ilan_saati(a, b)
	if ilan_saati >= 0 and su_anki_saat - ilan_saati >= uzun_savas_gun * 24:
		puan += uzun_savas_indirimi
		gerekceler.append([Dil.m("Savaş yorgunluğu (%d günü geçti)") % uzun_savas_gun, uzun_savas_indirimi])
	return {"puan": clampf(puan, -100.0, 100.0), "gerekceler": gerekceler}


func savas_puani(oyun: Oyun, a: String, b: String, su_anki_saat: int) -> float:
	return float(puan_ayrintisi(oyun, a, b, su_anki_saat)["puan"])


## Şartın bedeli: tazminat yüzdesi ve bölge sayısı artıysa karşıdan istenen, eksiyse verilen.
func bedel(tazminat: int, bolge_sayisi: int) -> float:
	return tazminat_bedeli * float(tazminat) + bolge_bedeli * float(bolge_sayisi)


## `veren`in `alan`ın toprağına kara komşusu olan, başkenti olmayan bölgelerinden en çok sanayili
## `sayi` tanesi (veren en az bir bölgesini tutar).
func devredilecek_bolgeler(oyun: Oyun, veren: String, alan: String, sayi: int, su_anki_saat: int) -> Array[String]:
	var sonuc: Array[String] = []
	var ulke: Ulke = oyun.dunya.ulkeler.get(veren)
	if ulke == null or sayi <= 0:
		return sonuc
	var bolgeleri: Array[Bolge] = oyun.dunya.ulkenin_bolgeleri(veren)
	var adaylar: Array[Bolge] = []
	for bolge: Bolge in bolgeleri:
		if bolge.id == ulke.baskent_bolgesi:
			continue
		for komsu_id: String in bolge.kara_komsulari:
			if oyun.dunya.bolgeler[komsu_id].sahip == alan:
				adaylar.append(bolge)
				break
	adaylar.sort_custom(func(x: Bolge, y: Bolge) -> bool:
		var sx: float = oyun.bolge_sanayisi(x, su_anki_saat)
		var sy: float = oyun.bolge_sanayisi(y, su_anki_saat)
		return sx > sy if not is_equal_approx(sx, sy) else x.id < y.id)
	for bolge: Bolge in adaylar:
		if sonuc.size() >= mini(sayi, bolgeleri.size() - 1):
			break
		sonuc.append(bolge.id)
	return sonuc


## `teklif_eden`in `hedef`e önerdiği şartın özeti: {"tazminat": int (−30…+30), "bolge": int
## (gerçekten devredilebilen, işaretli), "kukla": bool (hedef teklif edenin kuklası olur; TASARIM 8l;
## tazminat sıfırlanır), "bolgeler": Array[String], "bedel": float, "puan": float,
## "gerekceler": Array, "engel": String (boş değilse şart ne olursa olsun reddedilir), "kabul": bool}.
## Bölge artıysa hedeften teklif edene, eksiyse teklif edenden hedefe geçer.
func sart_ozeti(oyun: Oyun, teklif_eden: String, hedef: String, tazminat: int, bolge_sayisi: int,
		su_anki_saat: int, kukla: bool = false) -> Dictionary:
	tazminat = 0 if kukla else clampi(tazminat, -azami_tazminat, azami_tazminat)
	bolge_sayisi = clampi(bolge_sayisi, -azami_bolge, azami_bolge)
	var bolgeler: Array[String] = []
	if bolge_sayisi > 0:
		bolgeler = devredilecek_bolgeler(oyun, hedef, teklif_eden, bolge_sayisi, su_anki_saat)
	elif bolge_sayisi < 0:
		bolgeler = devredilecek_bolgeler(oyun, teklif_eden, hedef, -bolge_sayisi, su_anki_saat)
	var gercek: int = bolgeler.size() * signi(bolge_sayisi)
	var ayrinti: Dictionary = puan_ayrintisi(oyun, teklif_eden, hedef, su_anki_saat)
	var puan: float = float(ayrinti["puan"])
	var tutar: float = bedel(tazminat, gercek) + (oyun.diplomasi.kukla_bedeli if kukla else 0.0)
	# "Barış: Yok" kuralında ve mücadelenin barışsız günlerinde hiçbir şart kabul edilmez (TASARIM 5c, 5d).
	var engel: String = ""
	if oyun.kural_degeri("baris") <= 0.0:
		engel = Dil.m("Özel kural: barış yapılamaz.")
	elif oyun.mucadele.baris_yasak_mi(oyun, teklif_eden, hedef, su_anki_saat):
		engel = Dil.m("Mücadele: ilk %d gün barış yapılamaz.") % int(Mucadele.tanim(oyun.mucadele.id).get("barissiz_gun", 0))
	elif kukla and not oyun.diplomasi.kukla_yapilabilir_mi(teklif_eden, hedef):
		engel = Dil.m("Kukla devlet yapılamaz: taraflardan biri zaten kukla ya da kukla sahibi.")
	return {"tazminat": tazminat, "kukla": kukla, "bolge": gercek, "bolgeler": bolgeler, "bedel": tutar, "puan": puan,
			"gerekceler": ayrinti["gerekceler"], "engel": engel, "kabul": engel == "" and puan >= tutar - 0.001}


## Yapay zekâ (kaybeden) için: karşının kabul edeceği en hafif şart (önce az tazminat, sonra
## bölge); hiçbiri kabul edilmezse boş sözlük.
func yz_teklifi(oyun: Oyun, teklif_eden: String, hedef: String, su_anki_saat: int) -> Dictionary:
	var puan: float = savas_puani(oyun, teklif_eden, hedef, su_anki_saat)
	for bolge_sayisi: int in range(0, -azami_bolge - 1, -1):
		var tazminat: int = 0
		while tazminat >= -azami_tazminat:
			if puan >= bedel(tazminat, bolge_sayisi) - 0.001:
				var ozet: Dictionary = sart_ozeti(oyun, teklif_eden, hedef, tazminat, bolge_sayisi, su_anki_saat)
				if bool(ozet["kabul"]):
					return ozet
			tazminat -= tazminat_adimi
	return {}


## Yapay zekâ (kazanan) için: karşının kabul edeceği en ağır şart (önce çok bölge, sonra çok
## tazminat); hiçbiri yoksa beyaz barış (puan artıdayken hep kabul edilir).
func yz_kazanan_teklifi(oyun: Oyun, teklif_eden: String, hedef: String, su_anki_saat: int) -> Dictionary:
	for bolge_sayisi: int in range(azami_bolge, -1, -1):
		var tazminat: int = azami_tazminat
		while tazminat >= 0:
			var ozet: Dictionary = sart_ozeti(oyun, teklif_eden, hedef, tazminat, bolge_sayisi, su_anki_saat)
			if bool(ozet["kabul"]) and int(ozet["bolge"]) == bolge_sayisi:
				return ozet
			tazminat -= tazminat_adimi
	return sart_ozeti(oyun, teklif_eden, hedef, 0, 0, su_anki_saat)
