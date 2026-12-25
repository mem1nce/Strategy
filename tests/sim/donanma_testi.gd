extends RefCounted
## Deniz kuvvetleri (bkz. Donanma, Filo): filo kurma, deniz yolunda hareket ve geçit kuralı,
## deniz muharebesi, abluka (tümenlerin deniz geçişi ve ticaret rotaları), bakım, teslim, kayıt.


func _oyun() -> Oyun:
	return Oyun.new(Dunya.yukle())


func _savas(oyun: Oyun, a: String, b: String) -> void:
	oyun._savasa_gir(a, b, 0)


## Ülkenin verilen havzaya değen bir kıyı bölgesi.
func _havza_bolgesi(oyun: Oyun, ulke_id: String, havza: String) -> String:
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(ulke_id):
		if (oyun.ticaret.bolge_havzalari.get(bolge.id, []) as Array).has(havza):
			return bolge.id
	return ""


## Filoyu varana kadar saat saat ilerletir.
func _vardir(oyun: Oyun, filo: Filo) -> void:
	var saat: int = filo.varis_saati
	oyun.donanma.saati_isle(oyun, saat)


func sina_filo_yalnizca_limanli_kiyida_kurulur() -> String:
	var oyun: Oyun = _oyun()
	var us: String = oyun.donanma.en_iyi_us(oyun, "TUR")
	if us == "":
		return "Türkiye'nin limanlı kıyı bölgesi olmalı."
	oyun.hazineler["TUR"] = 10000.0
	var ic: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if not oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			ic = bolge.id
			break
	if ic != "" and oyun.filo_sirala("TUR", ic):
		return "İç bölgede filo kurulmamalı."
	if oyun.filo_sirala("TUR", "GRC_1"):
		return "Başkasının bölgesinde filo kurulmamalı."
	if not oyun.filo_sirala("TUR", us):
		return "Limanlı kıyıda filo kurulabilmeli."
	var is_: InsaIsi = oyun.onde_ki_is("TUR")
	is_.kalan_saat = 1
	oyun._insa_islerini_isle()
	if oyun.donanma.ulkenin_filolari("TUR").size() != 1 or oyun.donanma.filolar[0].bolge_id != us:
		return "İş bitince limanda filo doğmalı."
	return ""


func sina_filo_deniz_yolunda_yurur() -> String:
	var oyun: Oyun = _oyun()
	var d: Donanma = oyun.donanma
	var kaynak: String = _havza_bolgesi(oyun, "TUR", "Akdeniz")
	var hedef: String = _havza_bolgesi(oyun, "ITA", "Akdeniz")
	var filo: Filo = d.filo_ekle("TUR", kaynak)
	if not d.filolari_yurut(oyun, [filo], hedef, 0):
		return "Filo Akdeniz'de yürüyebilmeli (%s -> %s)." % [kaynak, hedef]
	if filo.varis_saati <= 0 or filo.yol.size() < 2:
		return "Yürüyen filonun varış saati ve yolu olmalı."
	_vardir(oyun, filo)
	if filo.bolge_id != hedef or filo.yuruyor_mu():
		return "Filo varınca hedefte durmalı."
	var ic: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if not oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			ic = bolge.id
			break
	if ic != "" and d.filolari_yurut(oyun, [filo], ic, 0):
		return "Filo kıyısı olmayan bölgeye gidememeli."
	return ""


## Türkiye ile savaştaki Rusya'nın Karadeniz filosu İstanbul Boğazı'ndan Akdeniz'e geçemez.
func sina_filo_dusmanin_gecidinden_gecemez() -> String:
	var oyun: Oyun = _oyun()
	var d: Donanma = oyun.donanma
	var karadeniz: String = _havza_bolgesi(oyun, "RUS", "Karadeniz")
	var akdeniz: String = _havza_bolgesi(oyun, "ITA", "Akdeniz")
	if karadeniz == "" or akdeniz == "":
		return "Sınama bölgeleri bulunamadı."
	var filo: Filo = d.filo_ekle("RUS", karadeniz)
	if not d.filolari_yurut(oyun, [filo], akdeniz, 0):
		return "Barışta Boğaz'dan geçilebilmeli."
	filo.hedef_bolge_id = ""
	filo.varis_saati = -1
	_savas(oyun, "TUR", "RUS")
	if d.filolari_yurut(oyun, [filo], akdeniz, 0):
		return "Savaşta Türkiye'nin tuttuğu Boğaz'dan Rus filosu geçmemeli."
	return ""


func sina_deniz_muharebesi_ve_cekilme() -> String:
	var oyun: Oyun = _oyun()
	var d: Donanma = oyun.donanma
	var yer: String = _havza_bolgesi(oyun, "GRC", "Akdeniz")
	_savas(oyun, "TUR", "GRC")
	var guclu: Filo = d.filo_ekle("TUR", yer)
	d.filo_ekle("TUR", yer)
	var zayif: Filo = d.filo_ekle("GRC", yer)
	d.saati_isle(oyun, 1)
	if d.muharebe_sayisi != 1 or guclu.guc >= 100.0 or zayif.guc >= 100.0:
		return "Savaştaki ülkelerin filoları aynı kıyıda çarpışmalı."
	for saat: int in range(2, 200):
		d.saati_isle(oyun, saat)
	if d.filolar.has(zayif) and zayif.bolge_id == yer and not zayif.yuruyor_mu():
		return "Zayıf filo çekilmeli ya da batmalı."
	if d.ulkenin_filolari("TUR").is_empty():
		return "Güçlü taraf ayakta kalmalı."
	# Barıştaki ülkelerin filoları çarpışmaz.
	var oyun2: Oyun = _oyun()
	oyun2.donanma.filo_ekle("TUR", yer)
	oyun2.donanma.filo_ekle("GRC", yer)
	oyun2.donanma.saati_isle(oyun2, 1)
	if oyun2.donanma.muharebe_sayisi != 0:
		return "Barıştaki filolar çarpışmamalı."
	return ""


## Düşman filosunun üstün olduğu kıyı ablukadadır: oradan deniz yoluyla tümen geçemez.
func sina_abluka_deniz_gecisini_keser() -> String:
	var oyun: Oyun = _oyun()
	var d: Donanma = oyun.donanma
	_savas(oyun, "TUR", "GRC")
	# Deniz geçişi olan bir Yunan kıyısı.
	var kiyi: Bolge = null
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		if not bolge.deniz_gecisleri.is_empty() and oyun.ticaret.kiyi_bolgeleri.has(bolge.id):
			kiyi = bolge
			break
	if kiyi == null:
		return "Deniz geçişli Yunan kıyısı bulunamadı."
	var karsi: String = kiyi.deniz_gecisleri[0]
	var yol_once: Array[String] = oyun._gecitleri_gozeterek_yol("GRC", kiyi.id, karsi, _hepsi(oyun), [])
	if yol_once.size() != 2:
		return "Abluka yokken deniz geçişi doğrudan olmalı (%s)." % str(yol_once)
	d.filo_ekle("TUR", kiyi.id)
	if not d.abluka_bolgeleri(oyun, "GRC").has(kiyi.id):
		return "Üstün düşman filosu kıyıyı ablukaya almalı."
	var yol_sonra: Array[String] = oyun._gecitleri_gozeterek_yol("GRC", kiyi.id, karsi, _hepsi(oyun), [])
	if yol_sonra.size() == 2:
		return "Ablukadaki kıyıdan deniz yoluyla doğrudan geçilmemeli."
	d.filo_ekle("GRC", kiyi.id, 200.0)
	if d.abluka_bolgeleri(oyun, "GRC").has(kiyi.id):
		return "Kendi filosu daha güçlüyse abluka olmamalı."
	return ""


## Ablukadaki limandan ticaret rotası denize açılamaz: gün başında rota yeniden hesaplanır.
func sina_abluka_ticaret_rotasini_degistirir() -> String:
	var oyun: Oyun = _oyun()
	var t: Ticaret = oyun.ticaret
	var liman: String = t.en_iyi_liman(oyun, "TUR")
	var anlasma: Dictionary = {}
	for a: Dictionary in t.ulkenin_anlasmalari("TUR"):
		if not (a["rota"] as Dictionary).is_empty():
			anlasma = a
			break
	if anlasma.is_empty():
		return "Türkiye'nin rotası olan bir anlaşması olmalı."
	var once: Dictionary = anlasma["rota"]
	var ortak: String = anlasma["b"] if anlasma["a"] == "TUR" else anlasma["a"]
	var dusman: String = "GRC" if ortak != "GRC" else "BGR"
	_savas(oyun, "TUR", dusman)
	oyun.donanma.filo_ekle(dusman, liman)
	oyun.gun_basladi(24)
	if not (oyun.donanma.ablukalar.get("TUR", {}) as Dictionary).has(liman):
		return "Gün başında abluka görüntüsü alınmalı."
	anlasma = t.anlasma("TUR", ortak)
	if anlasma.is_empty():
		return ""
	var sonra: Dictionary = anlasma["rota"]
	if not sonra.is_empty() and is_equal_approx(float(sonra["uzunluk"]), float(once["uzunluk"])) \
			and (sonra.get("kara_bolgeleri", []) as Array).size() <= (once.get("kara_bolgeleri", []) as Array).size():
		return "Ablukadaki limandan çıkan rota değişmeli ya da kesilmeli."
	return ""


func sina_filo_bakimi_teslim_ve_kayit() -> String:
	var oyun: Oyun = _oyun()
	var d: Donanma = oyun.donanma
	var once: float = oyun.ekonomi.ulke_bakimi(oyun, "TUR")
	var us: String = d.en_iyi_us(oyun, "TUR")
	d.filo_ekle("TUR", us)
	var fark: float = oyun.ekonomi.ulke_bakimi(oyun, "TUR") - once
	if fark <= 0.0:
		return "Filo bakımı ülke bakımına eklenmeli."
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = _oyun()
	yeni.kayittan_yukle(veri)
	if yeni.donanma.ulkenin_filolari("TUR").size() != 1 or yeni.donanma.filolar[0].bolge_id != us:
		return "Filolar kayıtta korunmalı."
	d.ulke_yok_oldu(oyun, "TUR")
	if not d.ulkenin_filolari("TUR").is_empty():
		return "Teslim olan ülkenin filoları silinmeli."
	return ""

## Her ülkenin toprağından geçilebilir sayılır; yalnızca geçit ve abluka denenir.
func _hepsi(oyun: Oyun) -> Dictionary[String, bool]:
	var sonuc: Dictionary[String, bool] = {}
	for ulke_id: String in oyun.dunya.ulkeler:
		sonuc[ulke_id] = true
	return sonuc
