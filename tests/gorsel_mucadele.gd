extends SceneTree
## Mücadele ekranlarının görüntüleri (TASARIM.md 5c): liste, oyun içi hedef göstergesi, barış
## yasağı ve sonuç ekranı. gorsel_cek.gd gibi çalıştırılır (headless OLMADAN):
##   Godot --path . --resolution 1600x900 --script res://tests/gorsel_mucadele.gd -- <klasör> <önek> [en]
## Oyuncunun gerçek kaydına, ayarlarına ve yıldızlarına dokunmaz.

var _klasor: String = ""
var _onek: String = ""


func _initialize() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	_klasor = argumanlar[0] if argumanlar.size() > 0 else "docs/gorsel"
	_onek = argumanlar[1] if argumanlar.size() > 1 else ""
	if not _klasor.is_absolute_path():
		_klasor = ProjectSettings.globalize_path("res://").path_join(_klasor)
	DirAccess.make_dir_recursive_absolute(_klasor)
	KayitYoneticisi.kayit_dosyasi = "user://sinama_kayit.json"
	Ayarlar.ayar_dosyasi = "user://sinama_ayarlar.json"
	Basarimlar.dosya = "user://sinama_basarimlar.json"
	Magaza.dosya = "user://sinama_satin_alimlar.json"
	Mucadele.dosya = "user://sinama_mucadeleler.json"
	Ayarlar.yukle()
	Ayarlar.dil = argumanlar[2] if argumanlar.size() > 2 else "tr"
	Ayarlar.rehber_adimi = -1
	Ayarlar.kaydet()
	_calistir.call_deferred()


func _bekle(kare: int) -> void:
	for i: int in kare:
		await process_frame


func _cek(ad: String, bekleme: int = 40) -> void:
	await _bekle(bekleme)
	var yol: String = _klasor.path_join(_onek + ad + ".jpg")
	root.get_texture().get_image().save_jpg(yol, 0.88)
	print("goruntu: ", yol)


func _calistir() -> void:
	var ana: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(ana)
	var menu: AnaMenu = ana.get("_ana_menu")
	await _cek("m1_ana_menu", 60)
	# Listede biri iki yıldızlı görünsün (yalnızca bellekte).
	Mucadele.en_iyiler = {"kucuk_ulke": 2}
	menu.get("_mucadele_listesi").yenile()
	menu.call("_alt_paneli_ac", menu.get("_mucadele_paneli"))
	await _cek("m2_mucadeleler")
	Mucadele.en_iyiler = {}
	# Önceki çekimden kalan sınama kaydı onay penceresi açtırmasın: onay doğrudan verilir.
	menu.set("_bekleyen_mucadele", "dayan")
	menu.call("_yeni_oyun_onaylandi")
	var oyun: Oyun = ana.get("_oyun")
	var zaman: Node = root.get_node("Zaman")
	zaman.durdur()
	# Rastgele ülke olayları görüntüleri kapatmasın; sonda bir olay elle çıkarılır.
	oyun.kararlar.gunluk_olasilik = 0.0
	var tanim: Dictionary = Mucadele.tanim("dayan")
	var dusman: String = str((tanim["savas"] as Array)[0])
	# Hazırlık: gösterge savaşa kalan günü yazar.
	for saat: int in range(1, 24 * 20 + 1):
		zaman.bir_saat_ilerle()
	await _cek("m3_hazirlik", 60)
	# Savaş başladıktan birkaç gün sonra; bir bölge düşmana geçmiş gibi gösterilir.
	for saat: int in range(24 * 20 + 1, 24 * (int(tanim.get("savas_gun", 0)) + 5) + 1):
		zaman.bir_saat_ilerle()
	var kayip: Bolge = oyun.dunya.bolgeler[oyun.mucadele.baslangic_bolgeleri[1]]
	kayip.sahip = dusman
	oyun.bolge_sahipligi_degisti.emit()
	oyun.hazine_degisti.emit()
	await _cek("m3_oyun_ici", 60)
	ana.call("_baris_istendi", dusman)
	await _cek("m4_baris_yasagi")
	ana.get("_arayuz").call("baris_panelini_kapat")
	# Aynı gün bir ülke olayı da çıktı: önce yalnızca olay kartı görünmeli, karar seçilince sonuç.
	oyun.kararlar.baslat("hasat", int(oyun.simdiki_saat / 24.0))
	ana.call("_karar_geldi")
	oyun.mucadele_bitti.emit(oyun.mucadele.bitir(2))
	await _cek("m5_olay_karti")
	# Oyuncunun yaptığı gibi kartın ilk seçeneğine basılır (kart kendini kapatır).
	var kart: Control = ana.get("_arayuz").get("_karar_paneli")
	(kart.get("_secenekler").get_child(0) as Button).pressed.emit()
	await _cek("m6_sonuc")
	quit(0)
