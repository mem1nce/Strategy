extends SceneTree
## 3B birlik modellerinin görüntülerini alır ve kare süresini 3B açık/kapalı karşılaştırır.
##   Godot --path . --resolution 1600x900 --script res://tests/model_cek.gd -- <klasör>

var _ana: Node = null
var _klasor: String = ""


func _initialize() -> void:
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	Ayarlar.ayar_dosyasi = "user://sinama_ayarlar.json"
	Basarimlar.dosya = "user://sinama_basarimlar.json"
	Magaza.dosya = "user://sinama_satin_alimlar.json"
	_klasor = OS.get_cmdline_user_args()[0]
	_calistir.call_deferred()


func _bekle(kare: int) -> void:
	for i: int in kare:
		await process_frame


func _cek(ad: String) -> void:
	await _bekle(8)
	root.get_texture().get_image().save_jpg(_klasor.path_join("uc_" + ad + ".jpg"), 0.9)


func _odak(merkez: Vector2, boyut: Vector2) -> void:
	_ana.get("_kamera").odaklan(Rect2(merkez - boyut * 0.5, boyut))
	await _bekle(70)


func _ekle(oyun: Oyun, sahip: String, bolge: String, tur: String) -> void:
	var b: Birlik = Birlik.new()
	b.sahip = sahip
	b.bolge_id = bolge
	b.tur = tur
	b.guc = 100.0
	oyun.birlikler.append(b)


func _kare_suresi(ad: String) -> void:
	await _bekle(30)
	var bas: int = Time.get_ticks_usec()
	for i: int in 240:
		await process_frame
	print("%s: %.2f ms/kare" % [ad, (Time.get_ticks_usec() - bas) / 240000.0])


func _calistir() -> void:
	_ana = load("res://scenes/main.tscn").instantiate()
	root.add_child(_ana)
	await _bekle(5)
	Ayarlar.rehber_adimi = -1
	_ana.get("_ana_menu").call("_yeni_oyun_onaylandi")
	var oyun: Oyun = _ana.get("_oyun")
	oyun.savas_sisi = false
	oyun.oyuncuyu_sec("TUR")
	var zaman: Node = root.get_node("Zaman")
	zaman.durdur()
	var sinir: String = ""
	var evde: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("GRC"):
		for k: String in bolge.kara_komsulari:
			if oyun.dunya.bolgeler[k].sahip == "TUR":
				sinir = bolge.id
				evde = k
	for tur: String in BirlikTurleri.SIRA:
		_ekle(oyun, "TUR", "TUR_1", tur)
	_ekle(oyun, "TUR", sinir, "zirhli")
	_ekle(oyun, "GRC", sinir, "piyade")
	_ekle(oyun, "TUR", evde, "zirhli")
	oyun._savasa_gir("TUR", "GRC", 0)
	oyun.hava.kanat_ekle("TUR")
	oyun.hava.gorev_ver(oyun, "TUR", sinir)
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		if oyun.donanma.filolar.is_empty() and oyun.ticaret.kiyi_bolgeleri.has(bolge.id) and bolge.id != evde:
			oyun.donanma.filo_ekle("TUR", bolge.id)
	oyun._dizini_gecersiz_kil()
	# Binalar: üç kale seviyesi, fabrikalar; başkent ve limanlar zaten var.
	var sira: int = 0
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("TUR"):
		bolge.tahkimat = sira % 4
		bolge.fabrika_sanayisi = 2.0 if sira % 2 == 0 else 0.0
		sira += 1
	oyun.filolar_degisti.emit()
	var b: Bolge = oyun.dunya.bolgeler[sinir]
	await _odak(b.etiket + Vector2(50, 10), Vector2(220, 110))
	print("genel yakınlık %.1f" % _ana.get("_kamera").zoom.x)
	await _cek("1_genel")
	zaman.hiz_sec(1)
	if zaman.durdu:
		zaman.durdurmayi_degistir()
	await _odak(b.etiket, Vector2(110, 55))
	await _cek("2_muharebe")
	await _odak(oyun.dunya.bolgeler["TUR_1"].etiket, Vector2(90, 45))
	var yuruyen: Array[Birlik] = []
	for x: Birlik in oyun.bolgedeki_birlikler("TUR_1"):
		if x.sahip == "TUR" and x.tur == "piyade":
			yuruyen = [x]
	oyun.birlikleri_yurut(yuruyen, oyun.dunya.bolgeler["TUR_1"].kara_komsulari[0], zaman.toplam_saat)
	await _bekle(160)
	await _cek("3_yuruyus")
	for yer: Array in [["5_baskent", oyun.dunya.ulkeler["TUR"].baskent_bolgesi], ["6_bina", "TUR_3"]]:
		await _odak(oyun.dunya.bolgeler[yer[1]].etiket, Vector2(130, 65))
		await _cek(yer[0])
	var d: Filo = oyun.donanma.filolar[0]
	await _odak(oyun.dunya.bolgeler[d.bolge_id].etiket, Vector2(90, 45))
	await _cek("4_gemi")
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _odak(b.etiket + Vector2(50, 10), Vector2(190, 95))
	print("ölçüm yakınlığı %.1f" % _ana.get("_kamera").zoom.x)
	for acik: bool in [false, true, false, true]:
		Ayarlar.modeller_3b = acik
		_ana.get("_harita").call("modelleri_uygula")
		await _kare_suresi("3B %s" % ("açık" if acik else "kapalı"))
	quit(0)
