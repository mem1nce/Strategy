extends SceneTree
## Premium aşamalarının görüntüleri (TASARIM.md 14a). gorsel_cek.gd gibi çalıştırılır (headless OLMADAN):
##   Godot --path . --resolution 1600x900 --script res://tests/gorsel_premium.gd -- <klasör> <önek> <tr|en> <aşama>
## Aşamalar: kurallar. Oyuncunun gerçek kaydına, ayarlarına ve satın alımlarına dokunmaz.

var _klasor: String = ""
var _onek: String = ""
var _asama: String = ""


func _initialize() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	_klasor = argumanlar[0] if argumanlar.size() > 0 else "docs/gorsel"
	_onek = argumanlar[1] if argumanlar.size() > 1 else ""
	_asama = argumanlar[3] if argumanlar.size() > 3 else "kurallar"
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
	await _bekle(30)
	Magaza.sahip_olunanlar = {}
	match _asama:
		"kurallar":
			await _kurallar(menu)
	Magaza.sahip_olunanlar = {}
	quit(0)


func _kurallar(menu: AnaMenu) -> void:
	menu.call("_sahiplik_degisti")
	menu.call("_yeni_oyun_basildi")
	await _cek("k1_yeni_oyun")
	(menu.get("_kurallar_dugmesi") as Button).pressed.emit()
	await _cek("k2_kurallar_kilitli")
	Magaza.sahip_olunanlar = {"ozel_kurallar": true}
	menu.call("_sahiplik_degisti")
	var panel: KurallarPaneli = menu.get("_kurallar")
	panel.secimler = {"ekonomi_hizi": "hizli", "baris": "yok"}
	panel.yenile()
	panel.degisti.emit()
	await _cek("k3_kurallar_secili")
	panel.kapat_basildi.emit()
	await _cek("k4_yeni_oyun_secili")
