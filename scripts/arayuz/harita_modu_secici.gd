class_name HaritaModuSecici
extends HBoxContainer
## Haritanın sol kenarındaki mod düğmeleri (Siyasi / Diplomasi / Ekonomi / Ticaret), altında Haberler
## düğmesi ve sağında, siyasi dışındaki modlarda renklerin anlamını yazan küçük açıklama kartı. Modu
## yalnızca bildirir; haritayı main.gd boyar (HaritaGorunumu.modu_ayarla).

signal mod_secildi(mod: HaritaPaleti.Mod)

const DUGME_BOYUTU: Vector2 = Vector2(92.0, 96.0)
const RENK_KUTUSU_BOYUTU: Vector2 = Vector2(22.0, 22.0)
const MERDIVEN_BOYUTU: Vector2 = Vector2(150.0, 16.0)

var _sutun: VBoxContainer = null
var _sekmeler: SekmeGrubu = null
var _aciklama: PanelContainer = null
var _aciklama_icerigi: VBoxContainer = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", ArayuzTemasi.BOSLUK_1 + 4)
	_sutun = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1 + 4)
	_sutun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sutun)
	_sekmeler = SekmeGrubu.new(true)
	_sekmeler.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_sutun.add_child(_sekmeler)
	for simge: String in ["siyasi", "diplomasi", "ekonomi", "ticaret"]:
		_sekmeler.ekle("", simge, DUGME_BOYUTU)
	_sekmeler.secildi.connect(_secildi)

	_aciklama = PanelContainer.new()
	_aciklama.add_theme_stylebox_override("panel", ArayuzTemasi.panel_kutusu(ArayuzTemasi.BOSLUK_2, ArayuzTemasi.KOSE))
	_aciklama.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_aciklama.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Gecis.belirmeyi_bagla(_aciklama, Gecis.Hareket.SOLDAN)
	_aciklama.hide()
	add_child(_aciklama)
	_aciklama_icerigi = Bilesenler.yigin(ArayuzTemasi.BOSLUK_1)
	_aciklama.add_child(_aciklama_icerigi)


## Mod düğmelerinin altına bir düğüm koyar (Haberler düğmesi).
func alta_ekle(dugum: Control) -> void:
	_sutun.add_child(dugum)


func _secildi(sira: int) -> void:
	var mod: HaritaPaleti.Mod = sira as HaritaPaleti.Mod
	_aciklamayi_kur(mod)
	mod_secildi.emit(mod)


## Siyasi modda açıklama gizlidir (renkler ülkelerindir); öbür modlarda renklerin anlamı yazılır.
func _aciklamayi_kur(mod: HaritaPaleti.Mod) -> void:
	Bilesenler.bosalt(_aciklama_icerigi)
	_aciklama.visible = mod != HaritaPaleti.Mod.SIYASI
	match mod:
		HaritaPaleti.Mod.DIPLOMASI:
			_aciklama_icerigi.add_child(Bilesenler.bolum_basligi("Diplomasi"))
			_renk_satiri_ekle(HaritaPaleti.BEN_RENGI, "Sen")
			_renk_satiri_ekle(HaritaPaleti.MUTTEFIK_RENGI, "Müttefik")
			_renk_satiri_ekle(HaritaPaleti.PAKT_RENGI, "Saldırmazlık paktı")
			_renk_satiri_ekle(HaritaPaleti.DUSMAN_RENGI, "Savaştığın")
			_renk_satiri_ekle(HaritaPaleti.TARAFSIZ_RENGI, "Tarafsız")
		HaritaPaleti.Mod.EKONOMI:
			_aciklama_icerigi.add_child(Bilesenler.bolum_basligi("Sanayi"))
			var merdiven: TextureRect = TextureRect.new()
			merdiven.texture = _merdiven_dokusu()
			merdiven.custom_minimum_size = MERDIVEN_BOYUTU
			merdiven.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			merdiven.stretch_mode = TextureRect.STRETCH_SCALE
			_aciklama_icerigi.add_child(merdiven)
			var uclar: HBoxContainer = Bilesenler.sira()
			var az: Label = Bilesenler.ikincil_yazi("Az")
			az.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			uclar.add_child(az)
			uclar.add_child(Bilesenler.ikincil_yazi("Çok"))
			_aciklama_icerigi.add_child(uclar)
		HaritaPaleti.Mod.TICARET:
			_aciklama_icerigi.add_child(Bilesenler.bolum_basligi("Ticaret"))
			_renk_satiri_ekle(TicaretKatmani.OYUNCU_ROTA_RENGI, "Senin rotaların")
			_renk_satiri_ekle(Color(TicaretKatmani.DIGER_ROTA_RENGI, 0.6), "Diğer rotalar")
			_simge_satiri_ekle("liman", TicaretKatmani.LIMAN_RENGI, "Liman (seviye)")
			_simge_satiri_ekle("gecit", TicaretKatmani.GECIT_RENGI, "Geçit (dokun)")
			_simge_satiri_ekle("petrol", TicaretKatmani.PETROL_RENGI, "Petrol")
			_simge_satiri_ekle("maden", TicaretKatmani.MADEN_RENGI, "Maden")


func _renk_satiri_ekle(renk: Color, metin: String) -> void:
	var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	var kutu: PanelContainer = PanelContainer.new()
	kutu.custom_minimum_size = RENK_KUTUSU_BOYUTU
	kutu.add_theme_stylebox_override("panel", ArayuzTemasi.kutu(renk, 6, 0))
	kutu.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	satir.add_child(kutu)
	satir.add_child(Bilesenler.ikincil_yazi(metin))
	_aciklama_icerigi.add_child(satir)


func _simge_satiri_ekle(simge: String, renk: Color, metin: String) -> void:
	var satir: HBoxContainer = Bilesenler.sira(ArayuzTemasi.BOSLUK_1)
	satir.add_child(Simgeler.dugum(simge, RENK_KUTUSU_BOYUTU.x + 4.0, renk))
	satir.add_child(Bilesenler.ikincil_yazi(metin))
	_aciklama_icerigi.add_child(satir)


static func _merdiven_dokusu() -> GradientTexture1D:
	var gecis: Gradient = Gradient.new()
	var renkler: PackedColorArray = PackedColorArray(HaritaPaleti.EKONOMI_MERDIVENI)
	var konumlar: PackedFloat32Array = PackedFloat32Array()
	for i: int in renkler.size():
		konumlar.append(float(i) / (renkler.size() - 1))
	gecis.colors = renkler
	gecis.offsets = konumlar
	var doku: GradientTexture1D = GradientTexture1D.new()
	doku.gradient = gecis
	return doku
