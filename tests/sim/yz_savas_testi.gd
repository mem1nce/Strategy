extends RefCounted
## Oyun._savastaki_ulke_dusun() (saldırı eşiği, başkent korunur) ve
## Oyun._savas_ilanini_degerlendir()'i (ayda bir, güç farkı, dokunulmazlık, azami savaş) sınar.


func _kurulu_oyun() -> Oyun:
	var dunya: Dunya = Dunya.yukle()
	var oyun: Oyun = Oyun.new(dunya)
	oyun.oyuncuyu_sec("TUR")
	return oyun


## TUR'un, BAŞKENTİ OLMAYAN bir sınır bölge çiftini (TUR bölgesi, yabancı komşu bölge)
## bulur; başkent saldırmaz, ayrı bir sınamada (sina_baskent_ezici_ustunlukte_bile_saldirmaz)
## kapsanır.
func _sinir_cifti(dunya: Dunya) -> Array:
	var baskent_id: String = dunya.ulkeler["TUR"].baskent_bolgesi
	for bolge: Bolge in dunya.ulkenin_bolgeleri("TUR"):
		if bolge.id == baskent_id:
			continue
		for komsu: Bolge in dunya.bolgenin_komsulari(bolge.id):
			if komsu.sahip != "TUR":
				return [bolge.id, komsu.id, komsu.sahip]
	return ["", "", ""]


func sina_guclu_sinir_bolgesi_saldirir() -> String:
	var oyun: Oyun = _kurulu_oyun()
	var cift: Array = _sinir_cifti(oyun.dunya)
	var kendi_id: String = cift[0]
	var dusman_id: String = cift[1]
	var dusman_sahibi: String = cift[2]
	if kendi_id == "":
		return "TUR'un yabancı bir sınır komşusu yok, sınama kurulamadı."
	oyun.savas_ilan_et("TUR", dusman_sahibi, 0)

	for birlik: Birlik in oyun.bolgedeki_birlikler(kendi_id):
		birlik.guc = 100.0
	for birlik: Birlik in oyun.bolgedeki_birlikler(dusman_id):
		birlik.guc = 10.0  # 100 >= 1.3 * 10, saldırmalı.

	oyun._savastaki_ulke_dusun("TUR", 0)
	# Yığın başka (önce gelen) bir düşman bölgesine de gidebilir; önemli olan saldırması.
	for birlik: Birlik in oyun.bolgedeki_birlikler(kendi_id):
		if not birlik.yuruyor_mu() or oyun.dunya.bolgeler[birlik.hedef_bolge_id].sahip != dusman_sahibi:
			return "Güçlü sınır bölgesi düşman bölgesine saldırmalıydı."
	return ""


func sina_zayif_sinir_bolgesi_saldirmaz() -> String:
	var oyun: Oyun = _kurulu_oyun()
	var cift: Array = _sinir_cifti(oyun.dunya)
	var kendi_id: String = cift[0]
	var dusman_id: String = cift[1]
	var dusman_sahibi: String = cift[2]
	if kendi_id == "":
		return "TUR'un yabancı bir sınır komşusu yok, sınama kurulamadı."
	oyun.savas_ilan_et("TUR", dusman_sahibi, 0)

	# Bütün Türk tümenleri zayıf: komşu bölgeler birleşse de yetmesin.
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR":
			birlik.guc = 10.0
	# Bölgenin bu düşmana ait BÜTÜN komşuları güçlü olmalı; yoksa boş bir komşuya saldırabilir.
	for komsu: Bolge in oyun.dunya.bolgenin_komsulari(kendi_id):
		if komsu.sahip != dusman_sahibi:
			continue
		var dusmanlar: Array[Birlik] = oyun.bolgedeki_birlikler(komsu.id)
		if dusmanlar.is_empty():
			var yeni: Birlik = Birlik.new()
			yeni.sahip = dusman_sahibi
			yeni.bolge_id = komsu.id
			oyun.birlikler.append(yeni)
			dusmanlar.append(yeni)
		for birlik: Birlik in dusmanlar:
			birlik.guc = 100.0  # 10 < 1.3 * 100, saldırmamalı.

	oyun._savastaki_ulke_dusun("TUR", 0)
	for birlik: Birlik in oyun.bolgedeki_birlikler(kendi_id):
		if birlik.yuruyor_mu():
			return "Zayıf sınır bölgesi saldırmamalıydı."
	return ""


## Tek başına yetmeyen iki komşu yığın, birlikte yetiyorsa aynı hedefe birlikte yürür.
func sina_komsu_yiginlar_birlikte_saldirir() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun.birlikler.clear()
	var baskent: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	# İki Türk bölgesine komşu bir Yunan bölgesi bul.
	var hedef: String = ""
	var kaynaklar: Array[String] = []
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		var komsular: Array[String] = []
		for komsu: Bolge in oyun.dunya.bolgenin_komsulari(bolge.id):
			if komsu.sahip == "TUR" and komsu.id != baskent:
				komsular.append(komsu.id)
		if komsular.size() >= 2:
			hedef = bolge.id
			kaynaklar = komsular.slice(0, 2)
			break
	if hedef == "":
		return "İki Türk bölgesine komşu Yunan bölgesi yok, sınama kurulamadı."
	oyun._savasa_gir("TUR", "GRC", 0)
	# Bütün Yunan bölgelerinde savunan var (savunmasız bölgeye tek tümen giderdi).
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		_yeni_tumen(oyun, "GRC", bolge.id, 1000.0 if bolge.id != hedef else 100.0)
	var savunma: float = 100.0 * oyun.arazi_savunma_carpani(hedef) * oyun.tahkimat_carpani(oyun.dunya.bolgeler[hedef])
	var a: Birlik = _yeni_tumen(oyun, "TUR", kaynaklar[0], savunma * 1.0)
	var b: Birlik = _yeni_tumen(oyun, "TUR", kaynaklar[1], savunma * 1.0)
	oyun._savastaki_ulke_dusun("TUR", 0)
	if a.hedef_bolge_id != hedef or b.hedef_bolge_id != hedef:
		return "Tek başına yetmeyen iki yığın birlikte saldırmalı (%s, %s)." % [a.hedef_bolge_id, b.hedef_bolge_id]
	return ""


## Savunmasız düşman bölgesine yığının tamamı değil tek bir tümen gider.
func sina_savunmasiz_bolgeye_tek_tumen_gider() -> String:
	var oyun: Oyun = _kurulu_oyun()
	var cift: Array = _sinir_cifti(oyun.dunya)
	if cift[0] == "":
		return "Sınama kurulamadı."
	oyun.birlikler.clear()
	oyun._savasa_gir("TUR", cift[2], 0)
	for i: int in 3:
		_yeni_tumen(oyun, "TUR", cift[0], 100.0)
	oyun._savastaki_ulke_dusun("TUR", 0)
	# Her savunmasız komşuya ayrı ayrı tek tümen gider.
	var komsu_sayisi: int = 0
	for komsu: Bolge in oyun.dunya.bolgenin_komsulari(cift[0]):
		if komsu.sahip == cift[2]:
			komsu_sayisi += 1
	var hedefler: Dictionary = {}
	for birlik: Birlik in oyun.bolgedeki_birlikler(cift[0]):
		if birlik.yuruyor_mu():
			if hedefler.has(birlik.hedef_bolge_id):
				return "Aynı savunmasız bölgeye birden çok tümen gitmemeli."
			hedefler[birlik.hedef_bolge_id] = true
	if hedefler.size() != mini(3, komsu_sayisi):
		return "Her savunmasız komşuya bir tümen gitmeli (%d komşu, %d gitti)." % [komsu_sayisi, hedefler.size()]
	return ""


## Cephe gerisindeki yığın cepheye yürür; başkentteki kalır.
func sina_cephe_gerisi_cepheye_toplanir() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun.birlikler.clear()
	var dusman: String = "GRC"
	oyun._savasa_gir("TUR", dusman, 0)
	var baskent: String = oyun.dunya.ulkeler["TUR"].baskent_bolgesi
	var geri: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if bolge.id == baskent:
			continue
		var cephede: bool = false
		for komsu: Bolge in oyun.dunya.bolgenin_komsulari(bolge.id):
			if komsu.sahip == dusman:
				cephede = true
		if not cephede:
			geri = bolge.id
			break
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(dusman):
		_yeni_tumen(oyun, dusman, bolge.id, 100000.0)  # Saldırı olmasın.
	var yedek: Birlik = _yeni_tumen(oyun, "TUR", geri, 100.0)
	var muhafiz: Birlik = _yeni_tumen(oyun, "TUR", baskent, 100.0)
	oyun._savastaki_ulke_dusun("TUR", 0)
	if not yedek.yuruyor_mu():
		return "Cephe gerisindeki yığın cepheye yürümeli."
	var hedef_cephede: bool = false
	for komsu: Bolge in oyun.dunya.bolgenin_komsulari(yedek.hedef_bolge_id):
		if komsu.sahip == dusman:
			hedef_cephede = true
	if not hedef_cephede or oyun.dunya.bolgeler[yedek.hedef_bolge_id].sahip != "TUR":
		return "Toplanma hedefi düşmana komşu kendi bölgemiz olmalı (%s)." % yedek.hedef_bolge_id
	if muhafiz.yuruyor_mu():
		return "Başkentteki tümen yerinde kalmalı."
	return ""


func _yeni_tumen(oyun: Oyun, sahip: String, bolge_id: String, guc: float) -> Birlik:
	var birlik: Birlik = Birlik.new()
	birlik.sahip = sahip
	birlik.bolge_id = bolge_id
	birlik.guc = guc
	oyun.birlikler.append(birlik)
	oyun._dizini_gecersiz_kil()
	return birlik


func sina_baskent_ezici_ustunlukte_bile_saldirmaz() -> String:
	var oyun: Oyun = _kurulu_oyun()
	var ulke: Ulke = oyun.dunya.ulkeler["TUR"]
	var baskent: Bolge = oyun.dunya.bolgeler[ulke.baskent_bolgesi]
	var dusman_id: String = ""
	var dusman_sahibi: String = ""
	for komsu: Bolge in oyun.dunya.bolgenin_komsulari(baskent.id):
		if komsu.sahip != "TUR":
			dusman_id = komsu.id
			dusman_sahibi = komsu.sahip
			break
	if dusman_id == "":
		return "Başkentin yabancı bir komşusu yok, sınama kurulamadı."
	oyun.savas_ilan_et("TUR", dusman_sahibi, 0)

	for birlik: Birlik in oyun.bolgedeki_birlikler(baskent.id):
		birlik.guc = 100000.0
	for birlik: Birlik in oyun.bolgedeki_birlikler(dusman_id):
		birlik.guc = 1.0

	oyun._savastaki_ulke_dusun("TUR", 0)
	for birlik: Birlik in oyun.bolgedeki_birlikler(baskent.id):
		if birlik.yuruyor_mu():
			return "Başkentteki tümenler, ezici üstünlükte olsa bile saldırıya katılmamalı."
	return ""


func sina_gun_uyumsuzsa_ilan_degerlendirilmez() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun._yz_savas_ilani_olasiligi = 1.0
	# 24 saat = 1. gün; gün_araligi (30) ile bölünmüyor, değerlendirilmemeli.
	oyun._savas_ilanini_degerlendir("TUR", 24)
	if oyun._ulkenin_savas_sayisi("TUR") != 0:
		return "Ayın uygun günü değilken savaş ilanı değerlendirilmemeli."
	return ""


func sina_zar_tutmazsa_ilan_edilmez() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun._yz_savas_ilani_olasiligi = 0.0
	oyun._savas_ilanini_degerlendir("TUR", 0)
	if oyun._ulkenin_savas_sayisi("TUR") != 0:
		return "Olasılık 0 iken ilan edilmemeli."
	return ""


func sina_komsu_olmayana_ilan_edilmez() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun._yz_savas_ilani_olasiligi = 1.0
	var uzak: String = ""
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if ulke.id != "TUR" and not oyun.dunya.ulkeler_komsu_mu("TUR", ulke.id):
			uzak = ulke.id
			break
	if uzak == "":
		return "Komşu olmayan bir ülke bulunamadı, sınama kurulamadı."
	oyun._savas_ilanini_degerlendir("TUR", 0)
	if oyun.savasta_mi("TUR", uzak):
		return "Komşu olmayan bir ülkeye ilan edilmemeliydi."
	return ""


func sina_yetersiz_guc_farkinda_ilan_edilmez() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun._yz_savas_ilani_olasiligi = 1.0
	var komsu: String = ""
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if ulke.id != "TUR" and oyun.dunya.ulkeler_komsu_mu("TUR", ulke.id):
			komsu = ulke.id
			break
	if komsu == "":
		return "TUR'un komşusu bulunamadı, sınama kurulamadı."
	# Güçleri (yaklaşık) eşitle: komşu, 2 kat eşiğinin altında kalsın.
	var komsu_guc: float = 0.0
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == komsu:
			komsu_guc += birlik.guc
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR":
			birlik.guc = 0.0
	var ilk_tur_birligi: Birlik = oyun.bolgedeki_birlikler(oyun.dunya.ulkeler["TUR"].baskent_bolgesi)[0]
	ilk_tur_birligi.guc = komsu_guc * 1.5  # 2 katından az.

	oyun._savas_ilanini_degerlendir("TUR", 0)
	if oyun.savasta_mi("TUR", komsu):
		return "Hedef 2 kat güçsüz değilken ilan edilmemeliydi."
	return ""


func sina_azami_savas_sayisina_ulasinca_ilan_etmez() -> String:
	var oyun: Oyun = _kurulu_oyun()
	oyun._yz_savas_ilani_olasiligi = 1.0
	var komsular: Array[String] = []
	for ulke: Ulke in oyun.dunya.ulke_listesi:
		if ulke.id != "TUR" and oyun.dunya.ulkeler_komsu_mu("TUR", ulke.id):
			komsular.append(ulke.id)
		if komsular.size() >= oyun._yz_azami_eszamanli_savas:
			break
	if komsular.size() < oyun._yz_azami_eszamanli_savas:
		return "TUR'un yeterli komşusu yok, sınama kurulamadı."
	for komsu_id: String in komsular:
		oyun.savas_ilan_et("TUR", komsu_id, 0)

	var savas_sayisi_once: int = oyun._ulkenin_savas_sayisi("TUR")
	oyun._savas_ilanini_degerlendir("TUR", 0)
	if oyun._ulkenin_savas_sayisi("TUR") != savas_sayisi_once:
		return "Azami eşzamanlı savaş sayısına ulaşmışken yeni ilan edilmemeliydi."
	return ""


func sina_ilk_90_gun_oyuncuya_ilan_edilmez() -> String:
	var dunya: Dunya = Dunya.yukle()
	var oyun: Oyun = Oyun.new(dunya)
	oyun.oyuncuyu_sec("TUR")
	oyun._yz_savas_ilani_olasiligi = 1.0
	var komsu: String = ""
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.id != "TUR" and dunya.ulkeler_komsu_mu("TUR", ulke.id):
			komsu = ulke.id
			break
	if komsu == "":
		return "TUR'un komşusu bulunamadı, sınama kurulamadı."
	# "İlan eden" (komsu) güçlü, hedef (TUR) zayıf olmalı ki tek engel dokunulmazlık olsun.
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR":
			birlik.guc = 1.0

	# 60. gün: hem "ayda bir" aralığına (30'un katı) uyar hem dokunulmazlık (90 gün) içinde.
	oyun._savas_ilanini_degerlendir(komsu, 60 * 24)
	if oyun.savasta_mi(komsu, "TUR"):
		return "İlk 90 gün içinde oyuncuya savaş ilan edilmemeliydi."
	return ""


func sina_90_gunden_sonra_oyuncuya_ilan_edilebilir() -> String:
	var dunya: Dunya = Dunya.yukle()
	var oyun: Oyun = Oyun.new(dunya)
	oyun.oyuncuyu_sec("TUR")
	oyun._yz_savas_ilani_olasiligi = 1.0
	var komsu: String = ""
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.id != "TUR" and dunya.ulkeler_komsu_mu("TUR", ulke.id):
			komsu = ulke.id
			break
	if komsu == "":
		return "TUR'un komşusu bulunamadı, sınama kurulamadı."
	for birlik: Birlik in oyun.birlikler:
		if birlik.sahip == "TUR":
			birlik.guc = 1.0

	# 120. gün: 30'un katı ve dokunulmazlık (90 gün) bitmiş.
	oyun._savas_ilanini_degerlendir(komsu, 120 * 24)
	if not oyun.savasta_mi(komsu, "TUR"):
		return "90 günden sonra, yeterince güçlüyse oyuncuya savaş ilan edebilmeliydi."
	return ""
