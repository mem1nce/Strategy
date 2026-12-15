class_name HedefOnerisi
extends RefCounted
## Rehberin "ilk hedef" adımı için önerilen bölge (TASARIM.md 10e-1). Oyun durumunu yalnızca okur.


## Kara komşusu olan, savaş ilan edilebilen (ya da zaten savaşta olunan) ülkelerden ordusu
## müttefikleriyle birlikte en zayıf olanın, oyuncuya kara komşusu bölgelerinden içinde en az asker
## olanı (başkent olmayan önce). Uygun bölge yoksa boş metin.
static func bolge(oyun: Oyun, ulke_id: String, su_anki_saat: int) -> String:
	var komsu_bolgeler: Dictionary[String, Array] = {}
	for bolge_: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		for komsu_id: String in bolge_.kara_komsulari:
			var komsu: Bolge = oyun.dunya.bolgeler[komsu_id]
			if komsu.sahip == ulke_id or komsu.sahip == "":
				continue
			if not komsu_bolgeler.has(komsu.sahip):
				komsu_bolgeler[komsu.sahip] = []
			if not komsu_bolgeler[komsu.sahip].has(komsu):
				komsu_bolgeler[komsu.sahip].append(komsu)
	var guc: Dictionary[String, float] = {}
	for birlik: Birlik in oyun.birlikler:
		guc[birlik.sahip] = guc.get(birlik.sahip, 0.0) + birlik.guc
	var en_iyi_ulke: String = ""
	var en_dusuk: float = INF
	var adaylar: Array = komsu_bolgeler.keys()
	adaylar.sort()
	for hedef: String in adaylar:
		if not oyun.savasta_mi(ulke_id, hedef) \
				and not oyun.diplomasi.savas_ilan_edilebilir_mi(ulke_id, hedef, su_anki_saat):
			continue
		var toplam: float = guc.get(hedef, 0.0)
		for muttefik: String in oyun.diplomasi.muttefikleri(hedef):
			if muttefik != ulke_id:
				toplam += guc.get(muttefik, 0.0)
		if toplam < en_dusuk:
			en_dusuk = toplam
			en_iyi_ulke = hedef
	if en_iyi_ulke == "":
		return ""
	var baskent: String = oyun.dunya.ulkeler[en_iyi_ulke].baskent_bolgesi
	var secilen: String = ""
	var secilen_puan: float = INF
	var bolgeler: Array = komsu_bolgeler[en_iyi_ulke]
	bolgeler.sort_custom(func(a: Bolge, b: Bolge) -> bool: return a.id < b.id)
	for aday: Bolge in bolgeler:
		var puan: float = 0.0
		for birlik: Birlik in oyun.bolgedeki_birlikler(aday.id):
			if birlik.sahip != ulke_id:
				puan += birlik.guc
		if aday.id == baskent:
			puan += 1.0e6
		if puan < secilen_puan:
			secilen_puan = puan
			secilen = aday.id
	return secilen
