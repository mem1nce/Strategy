extends RefCounted
## Ülke olayları ve kararlar (TASARIM.md 8i).


func _oyun(oyuncu: String = "TUR") -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	if oyuncu != "":
		oyun.oyuncuyu_sec(oyuncu)
	return oyun


func sina_veri_dosyasi_gecerli() -> String:
	var kararlar: Kararlar = Kararlar.new()
	if kararlar.tanimlar.size() < 10:
		return "En az 10 olay olmalı, %d var." % kararlar.tanimlar.size()
	var gecerli_etkiler: Array[String] = ["hazine_gun", "istikrar", "insan_gucu", "tumen_gucu", "gelir", "sure_gun", "isyan"]
	for id: String in kararlar.tanimlar:
		var tanim: Dictionary = kararlar.tanimlar[id]
		if str(tanim.get("baslik", "")) == "" or str(tanim.get("metin", "")) == "":
			return "%s: başlık ve metin olmalı." % id
		if not FileAccess.file_exists("res://art/icons/%s.svg" % str(tanim.get("simge", ""))):
			return "%s: simge bulunamadı (%s)." % [id, tanim.get("simge", "")]
		var secenekler: Array = tanim.get("secenekler", [])
		if secenekler.size() != 2:
			return "%s: iki seçenek olmalı." % id
		for secenek: Dictionary in secenekler:
			for anahtar: String in (secenek.get("etki", {}) as Dictionary):
				if not gecerli_etkiler.has(anahtar):
					return "%s: bilinmeyen etki %s." % [id, anahtar]
	return ""


func sina_aralik_dolmadan_olay_cikmaz() -> String:
	var oyun: Oyun = _oyun()
	var k: Kararlar = oyun.kararlar
	var sifir: Callable = func() -> float: return 0.0
	if k.gunu_isle(oyun, (k.asgari_aralik_gun - 1) * 24, sifir) != "":
		return "Asgari aralık dolmadan olay çıkmamalı."
	var id: String = k.gunu_isle(oyun, k.asgari_aralik_gun * 24, sifir)
	if id == "" or k.bekleyen != id:
		return "Aralık dolunca ve zar tutunca olay çıkmalı."
	if k.gunu_isle(oyun, (k.asgari_aralik_gun * 3) * 24, sifir) != "":
		return "Yanıt beklenirken yeni olay çıkmamalı."
	var bir: Callable = func() -> float: return 0.99
	k.bekleyen = ""
	if k.gunu_isle(oyun, (k.asgari_aralik_gun * 3) * 24, bir) != "":
		return "Zar tutmazsa olay çıkmamalı."
	return ""


func sina_oyuncu_yoksa_zar_atilmaz() -> String:
	var oyun: Oyun = _oyun("")
	var sayac: Array[int] = [0]
	var zar: Callable = func() -> float:
		sayac[0] += 1
		return 0.0
	if oyun.kararlar.gunu_isle(oyun, 1000 * 24, zar) != "" or sayac[0] != 0:
		return "Oyuncu yokken olay çıkmamalı ve zar atılmamalı (yapay zekâ oyunları değişmesin)."
	return ""


func sina_kosullar_tutar() -> String:
	var oyun: Oyun = _oyun()
	if not Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"barista": true}):
		return "Barışta 'barista' koşulu tutmalı."
	if Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"savasta": true}):
		return "Barışta 'savasta' koşulu tutmamalı."
	oyun._savasa_gir("TUR", "GRC", 0)
	if not Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"savasta": true}):
		return "Savaşta 'savasta' koşulu tutmalı."
	oyun.hazineler["TUR"] = -10.0
	if not Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"borclu": true}):
		return "Borçluyken 'borclu' koşulu tutmalı."
	if Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"isyan": true}):
		return "İsyan yokken 'isyan' koşulu tutmamalı."
	if Kararlar.kosul_tutuyor_mu(oyun, "TUR", {"asgari_bolge": 100000}):
		return "Bölge sayısı yetmezken 'asgari_bolge' tutmamalı."
	return ""


func sina_secenek_etkileri_uygulanir() -> String:
	var oyun: Oyun = _oyun()
	var k: Kararlar = oyun.kararlar
	k.tanimlar["_sinama"] = {"id": "_sinama", "baslik": "S", "metin": "M", "secenekler": [
		{"ad": "A", "etki": {"hazine_gun": 10, "istikrar": 15, "tumen_gucu": -20}},
		{"ad": "B", "etki": {"insan_gucu": 2}}]}
	k.baslat("_sinama", 0)
	var hazine: float = float(oyun.hazineler.get("TUR", 0.0))
	var gelir: float = maxf(1.0, oyun.ekonomi.gunluk_gelir(oyun, "TUR"))
	var istikrar: float = oyun.istikrar.deger("TUR")
	var birlik: Birlik = null
	for b: Birlik in oyun.birlikler:
		if b.sahip == "TUR":
			birlik = b
			break
	if birlik == null:
		return "TUR'un tümeni olmalı."
	birlik.guc = 100.0
	var metin: String = k.sec(oyun, 0)
	if metin == "" or k.bekleyen != "":
		return "Seçim etki metni döndürmeli ve olayı kapatmalı."
	if not is_equal_approx(float(oyun.hazineler["TUR"]), hazine + 10.0 * gelir):
		return "Hazine 10 günlük gelir kadar artmalı."
	if not is_equal_approx(oyun.istikrar.deger("TUR"), minf(100.0, istikrar + 15.0)):
		return "İstikrar 15 artmalı."
	if not is_equal_approx(birlik.guc, 80.0):
		return "Tümen gücü 20 düşmeli: %.1f" % birlik.guc
	if k.sec(oyun, 1) != "":
		return "Bekleyen olay yokken seçim bir şey yapmamalı."
	return ""


func sina_gelir_etkisi_suresi_dolunca_biter() -> String:
	var oyun: Oyun = _oyun()
	var k: Kararlar = oyun.kararlar
	k.tanimlar["_sinama"] = {"id": "_sinama", "baslik": "S", "metin": "M", "secenekler": [
		{"ad": "A", "etki": {"gelir": 0.2, "sure_gun": 10}}, {"ad": "B", "etki": {}}]}
	var once: float = oyun._gelir_carpani("TUR")
	k.baslat("_sinama", 0)
	k.sec(oyun, 0)
	if not is_equal_approx(oyun._gelir_carpani("TUR"), once * 1.2):
		return "Gelir %%20 artmalı: %.3f -> %.3f" % [once, oyun._gelir_carpani("TUR")]
	if k.gelir_carpani() <= 1.0:
		return "Etki sürmeli."
	k.gunu_isle(oyun, oyun.simdiki_saat + 10 * 24, func() -> float: return 0.99)
	if not is_equal_approx(k.gelir_carpani(), 1.0):
		return "Süre dolunca gelir etkisi bitmeli."
	return ""


func sina_ayni_olay_hemen_tekrar_etmez() -> String:
	var oyun: Oyun = _oyun()
	var k: Kararlar = oyun.kararlar
	var gun: int = 0
	var gorulen: Array[String] = []
	for i: int in k.tekrar_yasagi + 1:
		gun += k.asgari_aralik_gun
		var id: String = k.gunu_isle(oyun, gun * 24, func() -> float: return 0.0)
		if id == "":
			return "Olay çıkmalıydı."
		if gorulen.has(id):
			return "%s tekrar yasağı içinde yeniden çıktı." % id
		gorulen.append(id)
		k.sec(oyun, 1)
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	var k: Kararlar = oyun.kararlar
	k.baslat("hasat", 50)
	k.etkiler.append({"gelir": 0.1, "bitis_saati": 9999})
	var yeni: Kararlar = Kararlar.new()
	yeni.kayittan_yukle(JSON.parse_string(JSON.stringify(k.kayit_verisi())))
	if yeni.bekleyen != "hasat" or yeni.son_gun != 50 or yeni.gecmis != k.gecmis:
		return "Bekleyen olay, son gün ve geçmiş kayıttan geri gelmeli."
	if not is_equal_approx(yeni.gelir_carpani(), 1.1):
		return "Süren etkiler kayıttan geri gelmeli."
	return ""
