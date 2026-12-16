extends RefCounted
## Kıta seferleri (TASARIM.md 5e).


func _oyun(sefer: String, senaryo: String = "serbest") -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	Sefer.uygula(oyun, sefer)
	Senaryo.uygula(oyun, senaryo)
	return oyun


func sina_veri_dosyasi_gecerli() -> String:
	var dunya: Dunya = Dunya.yukle()
	var tanimlar: Array[Dictionary] = Sefer.tanimlar()
	if tanimlar.size() != 8:
		return "Sekiz sefer olmalı, %d." % tanimlar.size()
	for t: Dictionary in tanimlar:
		for alan: String in ["id", "ad", "aciklama"]:
			if not t.has(alan):
				return "%s: %s yok." % [t.get("id", "?"), alan]
		if t.has("kita") == t.has("ulkeler"):
			return "%s: ya kita ya ulkeler olmalı." % t["id"]
		for ulke_id: Variant in (t.get("ulkeler", []) as Array):
			if not dunya.ulkeler.has(str(ulke_id)):
				return "%s: %s haritada yok." % [t["id"], ulke_id]
		if Sefer.ulke_sayisi(dunya, str(t["id"])) < 10:
			return "%s: kıtada en az 10 ülke olmalı." % t["id"]
		if not Sefer.kutusu(dunya, str(t["id"])).has_area():
			return "%s: kıtanın kutusu boş." % t["id"]
	if Sefer.zafer_orani() <= 0.0 or Sefer.zafer_orani() >= Oyun.ZAFER_ORANI:
		return "Seferin zafer oranı olağan oyundan küçük olmalı."
	return ""


func sina_seferde_yalniz_kitanin_ulkeleri() -> String:
	var dunya_oyunu: Oyun = _oyun("")
	if dunya_oyunu.sefer != "" or not dunya_oyunu.seferde_mi("USA"):
		return "Bütün dünya oyununda her ülke içeride olmalı."
	var oyun: Oyun = _oyun("guney_amerika")
	if not oyun.seferde_mi("BRA") or oyun.seferde_mi("USA") or oyun.seferde_mi("FRA"):
		return "Güney Amerika seferinde yalnızca kıtanın ülkeleri içeride olmalı."
	if oyun.oyuncuyu_sec("USA"):
		return "Sefer dışı ülke seçilememeli."
	if not oyun.oyuncuyu_sec("BRA"):
		return "Kıtadaki ülke seçilebilmeli."
	if not is_equal_approx(oyun.zafer_orani(), Sefer.zafer_orani()):
		return "Seferde zafer oranı seferinki olmalı."
	for satir: Dictionary in oyun.guc_siralamasi():
		if not oyun.seferde_mi(str(satir["ulke_id"])):
			return "Güç sıralamasında sefer dışı ülke olmamalı: %s." % satir["ulke_id"]
	return ""


func sina_sefer_disina_savas_ve_ittifak_yok() -> String:
	var oyun: Oyun = _oyun("kuzey_amerika")
	# ABD ile Meksika kıtada; Birleşik Krallık ve Rusya dışarıda.
	if not oyun.diplomasi.ittifak_kurulabilir_mi(oyun, "USA", "MEX"):
		return "Kıtadaki iki ülke ittifak kurabilmeli."
	if oyun.diplomasi.ittifak_kurulabilir_mi(oyun, "USA", "GBR") or oyun.diplomasi.pakt_yapilabilir_mi(oyun, "USA", "RUS"):
		return "Sefer dışı ülkeyle ittifak ya da pakt olmamalı."
	if oyun.savas_ilan_et("RUS", "USA", 0) or oyun.savas_ilan_et("USA", "RUS", 0):
		return "Sefer dışı ülkeyle savaş ilan edilememeli."
	if not oyun.savas_ilan_et("USA", "MEX", 0):
		return "Kıtadaki komşuya savaş ilan edilebilmeli."
	return ""


func sina_senaryo_savaslari_kitada_kurulur() -> String:
	var oyun: Oyun = _oyun("afrika", "ates_cemberi")
	var savas_var: bool = false
	for a: Ulke in oyun.dunya.ulke_listesi:
		for b: Ulke in oyun.dunya.ulke_listesi:
			if a.id < b.id and oyun.savasta_mi(a.id, b.id):
				savas_var = true
				if not oyun.seferde_mi(a.id) or not oyun.seferde_mi(b.id):
					return "Senaryo savaşı sefer dışına taşmamalı: %s-%s." % [a.id, b.id]
	if not savas_var:
		return "Ateş çemberi seferde de savaşla başlamalı."
	return ""


func sina_sefer_disi_ulkeler_donar() -> String:
	var oyun: Oyun = _oyun("guney_amerika")
	oyun._yz_savas_ilani_olasiligi = 1.0
	oyun.oyuncuyu_sec("BRA")
	var disarida: Dictionary[String, int] = {}
	for birlik: Birlik in oyun.birlikler:
		if not oyun.seferde_mi(birlik.sahip):
			disarida[birlik.sahip] = int(disarida.get(birlik.sahip, 0)) + 1
	for saat: int in range(1, 24 * 20 + 1):
		if saat % 24 == 0:
			oyun.gun_basladi(saat)
		oyun.saat_ilerledi(saat)
	var sonra: Dictionary[String, int] = {}
	for birlik: Birlik in oyun.birlikler:
		if not oyun.seferde_mi(birlik.sahip):
			sonra[birlik.sahip] = int(sonra.get(birlik.sahip, 0)) + 1
	if sonra != disarida:
		return "Sefer dışı ülkelerin tümenleri değişmemeli."
	for a: Ulke in oyun.dunya.ulke_listesi:
		if oyun.seferde_mi(a.id):
			continue
		for b: Ulke in oyun.dunya.ulke_listesi:
			if oyun.savasta_mi(a.id, b.id):
				return "Sefer dışı ülke savaşmamalı: %s-%s." % [a.id, b.id]
		if oyun.kuyruktaki_is_sayisi(a.id) > 0:
			return "Sefer dışı ülke üretim yapmamalı: %s." % a.id
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun("avrupa")
	oyun.oyuncuyu_sec("DEU")
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if yeni.sefer != "avrupa" or yeni.seferde_mi("USA") or not yeni.seferde_mi("FRA"):
		return "Sefer kayıttan gelmeli."
	veri["sefer"] = "yok_boyle"
	var bozuk: Oyun = Oyun.new(Dunya.yukle())
	bozuk.kayittan_yukle(veri)
	if bozuk.sefer != "" or not bozuk.seferde_mi("USA"):
		return "Bilinmeyen sefer yok sayılmalı."
	return ""


func sina_kilit() -> String:
	if not Magaza.acik_mi("sefer", "guney_amerika"):
		return "Güney Amerika ücretsiz olmalı."
	for id: String in ["avrupa", "asya", "afrika", "kuzey_amerika"]:
		if str(Magaza.paketi("sefer", id).get("id", "")) != "kita_seferleri":
			return "%s, Kıta seferleri ürünüyle açılmalı." % id
	for id: String in ["akdeniz", "ipek_yolu", "pasifik"]:
		if str(Magaza.paketi("sefer", id).get("id", "")) != "kita_seferleri_2":
			return "%s, Kıta seferleri 2 ürünüyle açılmalı." % id
	return ""


## Bölgesel sefer (TASARIM 5e): ülkeler kıtadan değil listeden; zafer seferdeki bölgelerle sayılır.
func sina_bolgesel_sefer() -> String:
	var oyun: Oyun = _oyun("akdeniz")
	if not oyun.seferde_mi("TUR") or not oyun.seferde_mi("EGY") or not oyun.seferde_mi("ESP"):
		return "Akdeniz'de üç kıtanın kıyı ülkeleri içeride olmalı."
	if oyun.seferde_mi("DEU") or oyun.seferde_mi("SAU"):
		return "Akdeniz'de kıyısı olmayan ülkeler dışarıda olmalı."
	if not oyun.oyuncuyu_sec("ITA"):
		return "Seferdeki ülke seçilebilmeli."
	var zafer: Array[bool] = [false]
	oyun.oyun_kazanildi.connect(func() -> void: zafer[0] = true)
	var seferdeki: Array[Bolge] = []
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		if oyun.seferde_mi(bolge.ev_sahibi):
			seferdeki.append(bolge)
	# Seferdeki bölgelerin yarısından biri eksik: zafer yok; yarısı: zafer.
	var gereken: int = ceili(seferdeki.size() * Sefer.zafer_orani())
	var verilen: int = 0
	for bolge: Bolge in seferdeki:
		if bolge.sahip == "ITA":
			verilen += 1
	for bolge: Bolge in seferdeki:
		if verilen >= gereken - 1:
			break
		if bolge.sahip != "ITA":
			bolge.sahip = "ITA"
			verilen += 1
	oyun._zaferi_kontrol_et()
	if zafer[0]:
		return "Gereken bölgeden biri eksikken zafer gelmemeli."
	for bolge: Bolge in seferdeki:
		if bolge.sahip != "ITA":
			bolge.sahip = "ITA"
			break
	oyun._zaferi_kontrol_et()
	if not zafer[0]:
		return "Seferdeki bölgelerin yarısı alınınca zafer gelmeli (%d bölge)." % seferdeki.size()
	return ""
