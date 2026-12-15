class_name TekrarOynatici
extends Node
## Oyun tekrarını oynatır (TASARIM.md 12b): Tekrar'daki el değiştirmeleri zaman sırasıyla
## TekrarKatmani'na uygular, TekrarCubugu'nu günceller, görüntü kaydeder. Oyun durumuna dokunmaz.

## Tekrar kapandı (harita ve arayüz eski hâline dönsün).
signal kapandi
## Görüntü kaydedildi ya da kaydedilemedi (`yol` boşsa kaydedilemedi).
signal goruntu_kaydedildi(yol: String)

## Bütün oyun, 1× hızda yaklaşık bu kadar saniyede oynar (kısa oyunlar en az GUN_SANIYE hızında).
const HEDEF_SURE_SANIYE: float = 30.0
const EN_AZ_GUN_SANIYE: float = 20.0
const HIZLAR: Array[int] = [1, 2, 4]
const GORUNTU_KLASORU: String = "user://goruntuler"

var suruyor: bool = false
## Boş değilse görüntüler yalnızca bu klasöre kaydedilir (görsel sınama Resimler'e yazmasın diye).
var klasor: String = ""
var _oyun: Oyun = null
var _katman: TekrarKatmani = null
var _cubuk: TekrarCubugu = null
var _baslik: String = ""
var _saat: float = 0.0
var _ilk_saat: int = 0
var _son_saat: int = 0
## Sıradaki uygulanmamış el değiştirmenin indisi.
var _sira: int = 0
var _oynuyor: bool = false
var _hiz_sirasi: int = 0
var _gun_saniye: float = EN_AZ_GUN_SANIYE


func kur(oyun: Oyun, katman: TekrarKatmani, cubuk: TekrarCubugu) -> void:
	_oyun = oyun
	_katman = katman
	_cubuk = cubuk
	_cubuk.bastan_basildi.connect(bastan)
	_cubuk.oynat_basildi.connect(func() -> void:
		if _saat >= _son_saat:
			bastan()
		else:
			_oynuyor = not _oynuyor
			_cubugu_guncelle())
	_cubuk.hiz_basildi.connect(func() -> void:
		_hiz_sirasi = (_hiz_sirasi + 1) % HIZLAR.size()
		_cubugu_guncelle())
	_cubuk.kaydet_basildi.connect(goruntuyu_kaydet)
	_cubuk.kapat_basildi.connect(kapat)


## Tekrarı oyunun başından (`son_saat`e kadar) oynatmaya başlar. Tekrar yoksa false döner.
func baslat(son_saat: int) -> bool:
	if not _oyun.tekrar.var_mi():
		return false
	_ilk_saat = _oyun.tekrar.baslangic_saati
	_son_saat = maxi(son_saat, _ilk_saat + 24)
	var gun: float = (_son_saat - _ilk_saat) / 24.0
	_gun_saniye = maxf(EN_AZ_GUN_SANIYE, gun / HEDEF_SURE_SANIYE)
	var ulke: Ulke = _oyun.dunya.ulkeler.get(_oyun.oyuncu_ulkesi)
	_baslik = Dil.m("%s · Tekrar") % ulke.ad if ulke != null else tr("Tekrar")
	suruyor = true
	_hiz_sirasi = 0
	_katman.show()
	_cubuk.show()
	bastan()
	return true


func bastan() -> void:
	_katman.sahipleri_ayarla(_oyun.tekrar.ilk_sahipler(_oyun.dunya))
	_sira = 0
	_saat = _ilk_saat
	_oynuyor = true
	_cubugu_guncelle()


func kapat() -> void:
	if not suruyor:
		return
	suruyor = false
	_oynuyor = false
	_katman.hide()
	_cubuk.hide()
	kapandi.emit()


func _process(delta: float) -> void:
	if not suruyor or not _oynuyor:
		return
	_saat = minf(_saat + delta * _gun_saniye * 24.0 * HIZLAR[_hiz_sirasi], _son_saat)
	var tekrar: Tekrar = _oyun.tekrar
	var degisti: bool = false
	while _sira < tekrar.degisim_sayisi() and tekrar.saatler[_sira] <= _saat:
		_katman.bolgeyi_boya(tekrar.bolgeler[_sira], tekrar.sahipler[_sira], false)
		_sira += 1
		degisti = true
	if degisti:
		_katman.degisiklikleri_uygula()
	if _saat >= _son_saat:
		_oynuyor = false
	_cubugu_guncelle()


func _cubugu_guncelle() -> void:
	var oran: float = (_saat - _ilk_saat) / maxf(1.0, float(_son_saat - _ilk_saat))
	_cubuk.guncelle(_baslik, Zaman.gun_metni(int(_saat)), oran, _oynuyor, HIZLAR[_hiz_sirasi])


## Ekranın görüntüsünü (düğmeler gizli, başlık ve tarih görünür) PNG olarak kaydeder: önce
## Resimler klasörüne, olmazsa oyunun kendi klasörüne.
func goruntuyu_kaydet() -> void:
	var oynuyordu: bool = _oynuyor
	_oynuyor = false
	_cubuk.goruntu_modu(true)
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var resim: Image = get_viewport().get_texture().get_image()
	_cubuk.goruntu_modu(false)
	_oynuyor = oynuyordu
	var ad: String = "Yerkure_%s.png" % Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var yol: String = ""
	var resimler: String = klasor if klasor != "" else OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
	if resimler != "" and DirAccess.dir_exists_absolute(resimler) \
			and resim.save_png(resimler.path_join(ad)) == OK:
		yol = resimler.path_join(ad)
	else:
		DirAccess.make_dir_recursive_absolute(GORUNTU_KLASORU)
		if resim.save_png(GORUNTU_KLASORU.path_join(ad)) == OK:
			yol = ProjectSettings.globalize_path(GORUNTU_KLASORU.path_join(ad))
	goruntu_kaydedildi.emit(yol)
