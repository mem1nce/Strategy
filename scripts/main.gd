extends Node2D
## Ana sahne: dünya verisini yükler, harita görünümünü, kamerayı ve arayüzü kurup
## birbirine bağlar. Sahne ağacı burada script'ten kurulur.

## Haritanın üst ve alt kenarının, arayüzün altından çıkarılabilmesi için ekranın
## içine çekilebileceği pay (piksel). Üst çubuğun ve alt panelin yüksekliğine göre seçildi.
const UST_BOSLUK: float = 180.0
const ALT_BOSLUK: float = 340.0
## Dokunulan noktada bölge yoksa bu yarıçap içindeki en yakın bölge seçilir (ekran pikseli).
const YAKIN_DOKUNMA_YARICAPI: float = 30.0
## Savaş ilanında ve başkent düşünce kamera sarsıntısı (ekran pikseli; bkz. HaritaKamerasi.sars).
const SARSINTI_GUCU: float = 14.0
## Bütçe kalemlerinin simgeleri (art/icons).
const BUTCE_SIMGELERI: Dictionary[String, String] = {
	"sanayi": "sanayi", "ticaret": "ticaret", "ihracat": "gelir", "gecis": "gecit", "tazminat": "baris",
	"bakim": "ordu", "ithalat": "maden", "faiz": "para", "tazminat_odeme": "baris",
	"kukla": "siyasi", "kukla_odeme": "siyasi",
}
## Ticaret panelinde gösterilen en iyi aday ortak sayısı.
const ADAY_SAYISI: int = 6
## Dünyanın çevresi (km); rota uzunluğu harita biriminden yaklaşık km'ye çevrilirken kullanılır.
const DUNYA_CEVRESI_KM: float = 40075.0

## "--ekran-goruntusu <dosya>" komut satırı argümanı; harita yerleşsin diye biraz beklenir,
## sonra ekran PNG olarak kaydedilip oyun kapanır. Çağırmak için (proje klasöründen):
##   Godot --path . -- --ekran-goruntusu /tam/yol/goruntu.png
const EKRAN_GORUNTUSU_BAYRAGI: String = "--ekran-goruntusu"
const EKRAN_GORUNTUSU_BEKLEME_SANIYE: float = 2.0

var _oyun: Oyun = null
var _harita: HaritaGorunumu = null
var _kamera: HaritaKamerasi = null
var _arayuz: Arayuz = null
## Oyun tekrarı (TASARIM 12b): haritanın üstündeki katman, alt çubuk ve oynatıcı.
var _tekrar_katmani: TekrarKatmani = null
var _tekrar_cubugu: TekrarCubugu = null
var _tekrar: TekrarOynatici = null
## Harita düzenleme (TASARIM 5f): açıkken haritaya dokunmak bölgeyi fırçanın ülkesine verir.
var _duzenleyici: DuzenleyiciCubugu = null
var _duzenleniyor: bool = false
var _firca: String = ""
## "Fırça seç"e basıldı: sonraki dokunuş fırçayı seçer.
var _firca_seciliyor: bool = false
var _ana_menu: AnaMenu = null
## Mücadele sonucunun gösterildiği saat; aynı saatteki kaybetme paneli yinelenmez.
var _mucadele_sonucu_saati: int = -1
## Ülke olayı kartı açıkken biten mücadelenin yıldızı; kart kapanınca sonuç gösterilir (yoksa -1).
var _ertelenen_mucadele_yildizi: int = -1
var _ses: SesYoneticisi = null
var _muzik: MuzikYoneticisi = null
## Açılışta bulunan kayıt (varsa); "Devam et" seçilince uygulanır (bkz. _devam_secildi).
var _bekleyen_kayit: Dictionary = {}
## Birlik kartı açıkken, kartta gösterilen (ve bir sonraki hedef seçiminde yürütülecek)
## tümenler; seçim yoksa boştur. "Yarısını ayır" bu listeyi küçültebilir.
var _secili_birlikler: Array[Birlik] = []
## Tümenli bir bölgede alt sayfanın "Bölge" sekmesi mi açık (tümenler seçili değil)?
var _bolge_sekmesi: bool = false
## Alt panelde gösterilen bölgenin id'si; "Tümen kur" / "Fabrika kur" bu bölgeye sıralanır.
var _secili_bolge_id: String = ""
## Oyuncunun ticaret ortakları; değişince (ör. yapay zekâ anlaşmayı bitirince) bildirim çıkar.
var _oyuncu_ortaklari: Array[String] = []
## Alt panelde gösterilen geçidin id'si (Ticaret modunda geçide dokununca); yoksa boş.
var _secili_gecit: String = ""
## Barış panelinde seçili şart: (tazminat yüzdesi, bölge sayısı); bkz. _baris_ozeti.
var _baris_sarti: Vector2i = Vector2i.ZERO
## Filo kartı açıkken kartta gösterilen (ve bir sonraki kıyı seçiminde yürütülecek) oyuncu filoları.
var _secili_filolar: Array[Filo] = []
## Oyun içi rehber (bkz. Rehber); arayüz olayları `_rehber_olayi` ile bildirilir.
var _rehber: Rehber = Rehber.new()
## Rehberin "ilk hedef" adımında önerilen bölge (bkz. HedefOnerisi); adım yoksa boş.
var _rehber_hedefi: String = ""
## İlk hedef iki saniyede bir halkayla parlar.
var _hedef_sayaci: Timer = null
const HEDEF_PARLAMA_ARALIGI: float = 2.0
const HEDEF_KUTU_BUYUTME: float = 1.5


func _ready() -> void:
	# Zaman bir autoload'dır ve sahne yeniden yüklenince (geri tuşuyla ana menüye dönüş) eski
	# saatini korur; her açılışta baştan, kilitli ve durmuş başlar (kayıt varsa sonra uygulanır).
	Zaman.durumu_uygula({})
	Ayarlar.yukle()
	Engine.max_fps = Ayarlar.kare_hizi
	Dil.uygula(Ayarlar.dil if Ayarlar.dil != "" else Dil.varsayilan())
	Basarimlar.yukle()
	Mucadele.yukle()
	Magaza.baslat()
	_ses = SesYoneticisi.new()
	_ses.name = "Ses"
	add_child(_ses)
	_muzik = MuzikYoneticisi.new()
	_muzik.name = "Muzik"
	add_child(_muzik)
	_hedef_sayaci = Timer.new()
	_hedef_sayaci.wait_time = HEDEF_PARLAMA_ARALIGI
	_hedef_sayaci.timeout.connect(_rehber_hedefini_parlat)
	add_child(_hedef_sayaci)
	# Bundan sonra eklenen her düğme basılınca tepki verir ve tıklama sesi çıkarır; her panel
	# görünür olunca solarak belirir (bkz. Gecis).
	get_tree().node_added.connect(_dugum_eklendi)

	var dunya: Dunya = Dunya.yukle()
	if dunya == null:
		push_error("Dünya verisi yüklenemedi; oyun başlatılamıyor.")
		return
	_oyun = Oyun.new(dunya)
	KayitYoneticisi.yuvayi_sec(Ayarlar.kayit_yuvasi)
	_bekleyen_kayit = KayitYoneticisi.yukle()
	_oyun.oyuncu_secildi.connect(_oyuncu_secildi)
	_oyun.birlikler_degisti.connect(_birlikler_degisti)
	_oyun.hazine_degisti.connect(_hazine_degisti)
	_oyun.oyun_kazanildi.connect(_oyun_kazanildi)
	_oyun.oyun_kaybedildi.connect(_oyun_kaybedildi)
	_oyun.mucadele_bitti.connect(_mucadele_bitti)
	Zaman.saat_gecti.connect(_oyun.saat_ilerledi)
	Zaman.saat_gecti.connect(func(_saat: int) -> void: _uretimi_guncelle())
	Zaman.saat_gecti.connect(func(_saat: int) -> void: _teknoloji_ilerlemesini_guncelle())
	Zaman.gun_basladi.connect(func(gun: int) -> void: _oyun.gun_basladi(gun * 24))
	Zaman.gun_basladi.connect(func(gun: int) -> void: _harita.isgalleri_yenile(gun * 24))
	# Rotalar gün başında yeniden hesaplanır (bkz. Ticaret.gunu_isle).
	Zaman.gun_basladi.connect(func(_gun: int) -> void:
		_harita.ticareti_yenile()
		if _secili_gecit != "":
			_arayuz.gecidi_goster(_gecit_ozeti(_secili_gecit)))
	Zaman.gun_basladi.connect(func(_gun: int) -> void: _otomatik_kaydet())
	_oyun.insa_kuyrugu_degisti.connect(func(ulke_id: String) -> void:
		if ulke_id == _oyun.oyuncu_ulkesi:
			_uretimi_guncelle())

	_harita = HaritaGorunumu.new()
	_harita.name = "Harita"
	add_child(_harita)
	_harita.kur(dunya, _oyun)
	_oyun.bolge_sahipligi_degisti.connect(_harita.yenile)
	_oyun.bolge_sahipligi_degisti.connect(_kaynaklari_guncelle)
	_oyun.savas_ilan_edildi.connect(func(_a: String, _b: String) -> void:
		_harita.savaslari_yenile()
		_diplomasi_panelini_yenile())
	_oyun.baris_yapildi.connect(func(_a: String, _b: String) -> void:
		_muzigi_guncelle()
		_harita.savaslari_yenile()
		_diplomasi_panelini_yenile()
		_baris_panelini_yenile())
	_oyun.isyan_degisti.connect(_isyan_degisti)
	_oyun.kanatlar_degisti.connect(_kanatlar_degisti)
	_oyun.diplomasi_degisti.connect(func() -> void:
		_harita.diplomasiyi_yenile()
		_diplomasi_panelini_yenile())
	_oyun.tahkimat_degisti.connect(_tahkimat_degisti)
	_oyun.gorunurluk_degisti.connect(_gorunurluk_degisti)
	_oyun.bolge_el_degistirdi.connect(_bolge_el_degistirdi)
	_oyun.muharebe_basladi.connect(_muharebe_basladi)
	_oyun.karar_geldi.connect(_karar_geldi)
	_oyun.insa_tamamlandi.connect(func(ulke_id: String, bolge_id: String, ne: String) -> void:
		if ulke_id == _oyun.oyuncu_ulkesi:
			_ses.cal("uretim")
			_harita.yazi_efekti(bolge_id, "✓ " + ne, ArayuzTemasi.VURGU))
	_oyun.savas_ilan_edildi.connect(func(a: String, b: String) -> void:
		if _oyun.oyuncu_ulkesi in [a, b]:
			_ses.cal("savas_ilani")
			_muzigi_guncelle()
		# Sana savaş açıldı: kamera sarsılır, telefon titrer.
		if b == _oyun.oyuncu_ulkesi and a != _oyun.oyuncu_ulkesi:
			_kamera.sars(SARSINTI_GUCU)
			Titresim.titret(Titresim.UZUN))
	_oyun.isyan_basladi.connect(func(bolge_id: String) -> void:
		if _oyun.dunya.bolgeler[bolge_id].sahip == _oyun.oyuncu_ulkesi:
			_ses.cal("isyan"))
	_oyun.gorev_tamamlandi.connect(func() -> void: _ses.cal("gorev"))
	_oyun.ulke_teslim_oldu.connect(_ulke_teslim_oldu)
	_oyun.savaslar_dustu.connect(func() -> void:
		_muzigi_guncelle()
		_harita.savaslari_yenile()
		_diplomasi_panelini_yenile())
	_oyun.ticaret_degisti.connect(_ticaret_degisti)
	_oyun.ticaret_degisti.connect(_harita.ticareti_yenile)
	_oyun.ticaret_teklifi_geldi.connect(_ticaret_teklifi_geldi)
	_oyun.diplomasi_teklifi_geldi.connect(_diplomasi_teklifi_geldi)
	_oyun.filolar_degisti.connect(_filolar_degisti)
	_oyun.deniz_muharebesi_basladi.connect(_deniz_muharebesi_basladi)

	# Tekrar katmanı haritanın (ve bütün alt katmanlarının) üstüne çizilir.
	_tekrar_katmani = TekrarKatmani.new()
	_tekrar_katmani.name = "TekrarKatmani"
	add_child(_tekrar_katmani)
	_tekrar_katmani.kur(dunya)

	_kamera = HaritaKamerasi.new()
	_kamera.name = "Kamera"
	add_child(_kamera)
	_kamera.gorunum_degisti.connect(_gorunum_degisti)
	_kamera.dokunuldu.connect(_haritaya_dokunuldu)
	_kamera.kur(Rect2(Vector2.ZERO, dunya.boyut), UST_BOSLUK, ALT_BOSLUK)

	_arayuz = Arayuz.new()
	_arayuz.name = "Arayuz"
	add_child(_arayuz)
	_arayuz.kur(dunya)
	_tekrar_cubugu = TekrarCubugu.new()
	_tekrar_cubugu.name = "TekrarCubugu"
	add_child(_tekrar_cubugu)
	_tekrar = TekrarOynatici.new()
	_tekrar.name = "TekrarOynatici"
	add_child(_tekrar)
	_tekrar.kur(_oyun, _tekrar_katmani, _tekrar_cubugu)
	_tekrar.kapandi.connect(_tekrar_kapandi)
	_tekrar.goruntu_kaydedildi.connect(func(yol: String) -> void:
		_tekrar_cubugu.mesaj_goster(Dil.m("Görüntü kaydedildi: %s") % yol if yol != "" else tr("Görüntü kaydedilemedi.")))
	_arayuz.tekrar_istendi.connect(_tekrar_istendi)
	_duzenleyici = DuzenleyiciCubugu.new()
	_duzenleyici.name = "DuzenleyiciCubugu"
	add_child(_duzenleyici)
	_arayuz.duzenle_istendi.connect(_duzenlemeyi_ac)
	_duzenleyici.kendi_ulken_tamam.connect(_kendi_ulken_tanimlandi)
	_duzenleyici.firca_sec_basildi.connect(_firca_sec_basildi)
	_duzenleyici.geri_al_basildi.connect(func() -> void:
		if _oyun.duzen.geri_al(_oyun):
			_duzenleme_degisti())
	_duzenleyici.bitti_basildi.connect(_duzenlemeyi_kapat)
	_arayuz.oyna_istendi.connect(_oyun.oyuncuyu_sec)
	_arayuz.karar_secildi.connect(_karar_secildi)
	_arayuz.komsular_degisti.connect(_harita.komsulari_goster)
	_arayuz.yarisini_ayir_istendi.connect(_yarisini_ayir_istendi)
	_arayuz.terhis_istendi.connect(_terhis_istendi)
	_arayuz.komutan_istendi.connect(_komutan_istendi)
	_arayuz.butce_istendi.connect(func() -> void:
		if _oyun.oyuncu_secildi_mi():
			_arayuz.butceyi_goster(_butce_ozeti())
			_rehber_olayi("butce_acildi"))
	_arayuz.insa_istendi.connect(_insa_istendi)
	_arayuz.secim_kapatildi.connect(func() -> void: _bolgeyi_sec(""))
	_arayuz.alt_sekme_istendi.connect(func(ordu: bool) -> void: _bolgeyi_sec(_secili_bolge_id, not ordu))
	_arayuz.politikalar_istendi.connect(func() -> void:
		if _oyun.oyuncu_secildi_mi():
			_arayuz.politikalari_goster(_politika_ozeti()))
	_arayuz.politika_secildi.connect(_politika_secildi)
	_arayuz.ticaret_istendi.connect(func() -> void:
		if _oyun.oyuncu_secildi_mi():
			_arayuz.ticareti_goster(_ticaret_ozeti())
			_rehber_olayi("ticaret_acildi"))
	_arayuz.ticaret_anlasmasi_istendi.connect(_ticaret_anlasmasi_istendi)
	_arayuz.ticaret_teklifi_yanitlandi.connect(_ticaret_teklifi_yanitlandi)
	_arayuz.ambargo_istendi.connect(_ambargo_istendi)
	_arayuz.diplomasi_istendi.connect(func(ulke_id: String) -> void:
		if _oyun.oyuncu_secildi_mi() and _oyun.dunya.ulkeler.has(ulke_id):
			_arayuz.diplomasiyi_goster(_diplomasi_ozeti(ulke_id))
			_rehber_olayi("diplomasi_acildi"))
	_arayuz.rehber_anladim.connect(func() -> void:
		_rehber.ilerle()
		_rehberi_goster())
	_arayuz.rehber_kapat.connect(func() -> void:
		_rehber.atla()
		_rehberi_goster())
	_arayuz.diplomasi_eylemi.connect(_diplomasi_eylemi)
	_arayuz.filo_ayir_istendi.connect(_filo_ayir_istendi)
	_arayuz.filo_terhis_istendi.connect(_filo_terhis_istendi)
	_arayuz.diplomasi_teklifi_yanitlandi.connect(_diplomasi_teklifi_yanitlandi)
	_arayuz.tumen_istendi.connect(_tumen_istendi)
	InsaDugmeleri.maliyetleri_ayarla(_oyun.fabrika_maliyeti(), _oyun.tahkimat_azami_seviye())
	_arayuz.teknoloji_istendi.connect(_teknolojiyi_goster)
	_arayuz.arastirma_istendi.connect(_arastirma_istendi)
	_oyun.teknoloji_degisti.connect(func(ulke_id: String) -> void:
		if ulke_id == _oyun.oyuncu_ulkesi and _arayuz.teknoloji_acik_mi():
			_teknolojiyi_goster())
	_arayuz.savas_istendi.connect(_savas_istendi)
	_arayuz.baris_istendi.connect(_baris_istendi)
	_arayuz.hava_istendi.connect(_hava_istendi)
	_arayuz.kanat_secenegini_ayarla(_oyun.hava.maliyet, _oyun.hava.sure_saat)
	_arayuz.baris_sarti_degisti.connect(func(ulke_id: String, tazminat: int, bolge: int) -> void:
		_baris_sarti = Vector2i(tazminat, bolge)
		_arayuz.barisi_goster(_baris_ozeti(ulke_id)))
	_arayuz.baris_teklifi_istendi.connect(_baris_teklifi_istendi)
	_arayuz.gorevler_istendi.connect(func() -> void: _arayuz.gorevleri_goster(_gorev_ozeti()))
	Zaman.gun_basladi.connect(func(_gun: int) -> void:
		_basarimlari_denetle()
		if _arayuz.gorevler_acik_mi():
			_arayuz.gorevleri_goster(_gorev_ozeti()))
	_oyun.oyun_kazanildi.connect(_basarimlari_denetle)
	_arayuz.yz_yonetimi_degisti.connect(func(acik: bool) -> void: _oyun.yz_oyuncuyu_yonetsin = acik)
	_arayuz.siralama_istendi.connect(func() -> void:
		_arayuz.siralamayi_goster(_oyun.guc_siralamasi(), _oyun.oyuncu_ulkesi, _oyun.ekonomi.ekonomi_siralamasi(_oyun),
				_oyun_ozeti()))
	_arayuz.haberler_istendi.connect(func() -> void: _arayuz.haberleri_goster(_haber_ozeti()))
	_oyun.haber_eklendi.connect(func(haber: Dictionary) -> void:
		if _oyun.oyuncu_secildi_mi():
			_arayuz.haber_geldi(haber, Haberler.seritte_mi(_oyun, haber)))
	_arayuz.bildirime_dokunuldu.connect(_bildirime_dokunuldu)
	_arayuz.harita_modu_degisti.connect(_harita.modu_ayarla)
	_arayuz.harita_modu_degisti.connect(func(mod: HaritaPaleti.Mod) -> void:
		if mod != HaritaPaleti.Mod.SIYASI:
			_rehber_olayi("mod_degisti"))
	Zaman.durum_degisti.connect(func() -> void:
		if not Zaman.durdu and not Zaman.kilitli:
			_rehber_olayi("zaman_basladi"))
	_arayuz.menuye_donus_istendi.connect(_menuye_don)
	Zaman.durum_degisti.connect(_guc_modunu_guncelle)
	_guc_modunu_guncelle()
	_oyun.bildirim_gonder.connect(_arayuz.bildirim_goster)

	_ana_menu = AnaMenu.new()
	_ana_menu.name = "AnaMenu"
	add_child(_ana_menu)
	_ana_menu.dunya = _oyun.dunya
	_ana_menu.kur()
	_ana_menu.yeni_oyun_istendi.connect(_yeni_oyun_secildi)
	_ana_menu.mucadele_istendi.connect(_mucadele_secildi)
	_ana_menu.devam_istendi.connect(_devam_secildi)
	_ana_menu.yuva_degisti.connect(_yuva_degisti)
	_ana_menu.grafik_degisti.connect(_harita.grafigi_uygula)
	_ana_menu.tema_degisti.connect(_harita.temayi_uygula)
	_ana_menu.ses_paketi_degisti.connect(func() -> void:
		_muzik.paketi_uygula()
		_ses.paketi_uygula())
	_ana_menu.modeller_degisti.connect(_harita.modelleri_uygula)
	_ana_menu.kare_hizi_degisti.connect(func() -> void: Engine.max_fps = Ayarlar.kare_hizi)
	_muzik.cal("menu")
	_ana_menu.goster(Ayarlar.kayit_yuvasi, _yuva_ozeti(Ayarlar.kayit_yuvasi))
	# Menünün arkasında harita yavaşça kayar (animasyonlar azaltılmışsa durur).
	if not Ayarlar.animasyonlar_azaltilmis:
		_kamera.menu_gezintisi()
	# Oyun arayüzü menünün arkasından görünmesin.
	_arayuz.visible = false

	print("Dünya yüklendi: %d ülke, %d bölge, %d çokgen." % [
		dunya.ulke_listesi.size(), dunya.bolge_listesi.size(), dunya.cokgenler.size()])

	_ekran_goruntusu_istendiyse_kaydet()


## Sahneye eklenen her düğmeye sunum katmanının ortak tepkisini bağlar: basılınca hafifçe küçülür
## ve tıklama sesi çıkarır.
func _dugum_eklendi(dugum: Node) -> void:
	if dugum is BaseButton:
		Gecis.dugmeyi_bagla(dugum)
		(dugum as BaseButton).pressed.connect(func() -> void: _ses.cal("tiklama"))


## Bir bölge el değiştirdi: görünüyorsa kısa bir parlama; oyuncu aldıysa ses.
func _bolge_el_degistirdi(bolge_id: String, eski: String, yeni: String) -> void:
	_harita.parlat(bolge_id)
	if not _oyun.oyuncu_secildi_mi():
		return
	var bolge: Bolge = _oyun.dunya.bolgeler[bolge_id]
	if yeni == _oyun.oyuncu_ulkesi:
		_ses.cal("ele_gecirme")
		_harita.yazi_efekti(bolge_id, "+ " + bolge.ad, ArayuzTemasi.BASARI)
		_harita.halka_efekti(bolge_id, ArayuzTemasi.BASARI)
		if _rehber.simdiki().get("bitis", "") == "bolge_alindi":
			_arayuz.serit_goster("İLK ZAFER", ArayuzTemasi.BASARI)
			_ses.cal("basarim")
			_rehber_olayi("bolge_alindi")
	elif eski == _oyun.oyuncu_ulkesi:
		_harita.yazi_efekti(bolge_id, "− " + bolge.ad, ArayuzTemasi.TEHLIKE)
		_harita.halka_efekti(bolge_id, ArayuzTemasi.TEHLIKE)
		Titresim.titret(Titresim.ORTA)
		if bolge_id == _oyun.dunya.ulkeler[eski].baskent_bolgesi:
			_kamera.sars(SARSINTI_GUCU)


## Yeni bir muharebe başladı: oyuncunun bölgesinde ya da oyuncunun tümenleriyle olduysa ses.
func _muharebe_basladi(bolge_id: String) -> void:
	if not _oyun.oyuncu_secildi_mi() or not _oyun.oyuncu_bolgeyi_goruyor_mu(bolge_id):
		return
	var ilgili: bool = _oyun.dunya.bolgeler[bolge_id].sahip == _oyun.oyuncu_ulkesi
	if not ilgili:
		for birlik: Birlik in _oyun.bolgedeki_birlikler(bolge_id):
			if birlik.sahip == _oyun.oyuncu_ulkesi:
				ilgili = true
				break
	if ilgili:
		_ses.cal("muharebe")
		_harita.halka_efekti(bolge_id, ArayuzTemasi.TEHLIKE)
		Titresim.titret(Titresim.KISA)


## Oyuncunun savaştığı bir ülke teslim olunca tam ekran şerit ve ses.
func _ulke_teslim_oldu(ulke_id: String, _galip_id: String) -> void:
	if ulke_id == _oyun.oyuncu_ulkesi or not _oyun.savasta_mi(_oyun.oyuncu_ulkesi, ulke_id):
		return
	_arayuz.serit_goster(Dil.m("%s TESLİM OLDU") % _oyun.dunya.ulkeler[ulke_id].ad.to_upper(), ArayuzTemasi.ETKIN_RENK)
	_ses.cal("teslim")


## Ana menüdeyken menü, oyunda oyuncu savaştaysa savaş, değilse barış parçası çalar.
func _muzigi_guncelle() -> void:
	if _ana_menu != null and _ana_menu.gorunur_mu():
		_muzik.cal("menu")
	elif _oyun.oyuncu_secildi_mi() and _oyun._ulkenin_savasta_mi(_oyun.oyuncu_ulkesi):
		_muzik.cal("savas")
	else:
		_muzik.cal("baris")


## Uygulama arka plana geçtiğinde (telefonda) ya da kapatılmak istendiğinde (bilgisayarda)
## otomatik kaydeder.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		# Telefonda arka plana geçince oyun durur ve kaydedilir.
		Zaman.durdur()
		_otomatik_kaydet()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		# Oyun dışında tamamlanan ya da iade edilen ödeme burada fark edilir.
		if Magaza.odeme != null:
			Magaza.odeme.tazele()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST:
		_otomatik_kaydet()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_geri_istendi()


## Android geri tuşu: önce açık pencere/paneli kapatır, sonra seçimi kaldırır; ikisi de yoksa
## "Ana menüye dönülsün mü?" diye sorar. Ana menüdeyken (alt paneli yoksa) uygulamadan çıkar.
func _geri_istendi() -> void:
	if _tekrar.suruyor:
		_tekrar.kapat()
		return
	if _duzenleniyor:
		if _duzenleyici.panel_acik_mi():
			_duzenleyici.paneli_kapat()
		else:
			_duzenlemeyi_kapat()
		return
	if _ana_menu.gorunur_mu():
		if not _ana_menu.geri_basildi():
			get_tree().quit()
		return
	if _arayuz.acik_paneli_kapat():
		return
	if _secili_bolge_id != "" or not _secili_birlikler.is_empty() or _secili_gecit != "" or not _secili_filolar.is_empty():
		_bolgeyi_sec("")
		return
	_arayuz.menuye_donus_sor()


## Onaylanınca oyun kaydedilir ve sahne baştan yüklenir: ana menü "Devam et" etkin açılır.
func _menuye_don() -> void:
	_otomatik_kaydet()
	Zaman.durdur()
	get_tree().reload_current_scene()


## Oyun durmuşken (ya da ülke seçilmeden) işlemci az kullanılır ve ekran kapanabilir; zaman
## akarken ekran kapanmaz.
func _guc_modunu_guncelle() -> void:
	var akiyor: bool = not Zaman.durdu and not Zaman.kilitli
	OS.low_processor_usage_mode = not akiyor
	DisplayServer.screen_set_keep_on(akiyor)


## Politika panelinin verisi (bkz. PolitikaPaneli.goster).
func _politika_ozeti() -> Dictionary:
	var p: Politikalar = _oyun.politikalar
	var ben: String = _oyun.oyuncu_ulkesi
	var gruplar: Array = []
	for g: Variant in Politikalar.gruplar():
		var grup: Dictionary = g
		var grup_id: String = str(grup["id"])
		gruplar.append({"id": grup_id, "ad": grup["ad"], "secenekler": grup["secenekler"],
			"secili": p.secili(ben, grup_id), "kalan_gun": p.kalan_gun(ben, grup_id, Zaman.toplam_saat)})
	return {"bedel": roundi(Politikalar.bedel()), "bekleme": Politikalar.bekleme_gun(), "gruplar": gruplar}


## Politika panelinde bir seçenek onaylandı (TASARIM 8m).
func _politika_secildi(grup_id: String, secenek_id: String) -> void:
	var p: Politikalar = _oyun.politikalar
	var ben: String = _oyun.oyuncu_ulkesi
	var engel: String = p.engel(_oyun, ben, grup_id, secenek_id, Zaman.toplam_saat)
	if engel != "" or not p.degistir(_oyun, ben, grup_id, secenek_id, Zaman.toplam_saat):
		_ses.cal("hata")
		_arayuz.ileti_goster(engel)
	else:
		_ses.cal("onay")
		_arayuz.ileti_goster(Dil.m("Yeni politika: %s.") % str(Politikalar.secenek(grup_id, secenek_id).get("ad", "")))
		_kaynaklari_guncelle()
		_fiyatlari_guncelle()
	_arayuz.politikalari_goster(_politika_ozeti())


## Ana menüde kayıt yuvası değişti (TASARIM 11): seçim kaydedilir, yuvanın kaydı okunur.
func _yuva_degisti(yuva: int) -> void:
	Ayarlar.kayit_yuvasi = yuva
	Ayarlar.kaydet()
	KayitYoneticisi.yuvayi_sec(yuva)
	_bekleyen_kayit = KayitYoneticisi.yukle()
	_ana_menu.goster(yuva, _yuva_ozeti(yuva))


## Ana menüdeki kayıt kartının verisi (bkz. AnaMenu.goster): ülkenin adı ve bayrağı, oyundaki tarih.
func _yuva_ozeti(yuva: int) -> Dictionary:
	var ozet: Dictionary = KayitYoneticisi.yuva_ozeti(yuva)
	var sonuc: Dictionary = {"bos": ozet["bos"], "eski": ozet["eski"], "bayrak": null,
		"ad": tr("Boş kayıt"), "tarih": tr("Yeni oyun burada saklanır.")}
	if bool(ozet["bos"]):
		return sonuc
	var ulke: Ulke = _oyun.dunya.ulkeler.get(str(ozet["ulke"]))
	var kendi: Dictionary = ozet["kendi_ulke"]
	if ulke != null:
		sonuc["ad"] = ulke.ad
		sonuc["bayrak"] = Bayraklar.doku(ulke)
	elif str(ozet["ulke"]) == HaritaDuzeni.ID and not kendi.is_empty():
		sonuc["ad"] = str(kendi.get("ad", ""))
		sonuc["bayrak"] = Bayraklar.ozel(kendi.get("bayrak", {}))
	else:
		sonuc["ad"] = tr("Kayıtlı oyun")
	sonuc["tarih"] = tr("Eski sürüm; bu kayıt açılamaz.") if bool(ozet["eski"]) else Zaman.gun_metni(int(ozet["saat"]))
	return sonuc


## Oyuncu henüz ülkesini seçmediyse kaydedecek bir ilerleme yoktur.
func _otomatik_kaydet() -> void:
	if _oyun != null and _oyun.oyuncu_secildi_mi():
		KayitYoneticisi.kaydet(_oyun, Zaman.durumu_al())


## Ana menüde "Yeni oyun" onaylandı (AnaMenu eski kaydı zaten sildi). _oyun ve dünya hiç
## kayıt uygulanmadan taze kurulmuştu; yalnızca seçilen savaş sisi tercihi uygulanır, oyuncu
## normal "Ülkeni seç" akışıyla karşılaşır.
func _yeni_oyun_secildi(savas_sisi: bool, senaryo: String = Senaryo.VARSAYILAN,
		zorluk: String = Zorluk.VARSAYILAN, kurallar: Dictionary = {}, sefer: String = "") -> void:
	_oyun.savas_sisi = savas_sisi
	_oyun.zorluk = zorluk
	# Sefer senaryodan önce: senaryonun savaşları ve ittifakları yalnızca kıtada kurulsun (TASARIM 5e).
	Sefer.uygula(_oyun, sefer)
	Senaryo.uygula(_oyun, senaryo)
	OzelKurallar.uygula(_oyun, kurallar)
	_harita.savaslari_yenile()
	_harita.diplomasiyi_yenile()
	_harita.birlikleri_yenile()
	_muzigi_guncelle()
	_arayuz.visible = true
	_harita.yenile()
	if _oyun.sefer != "":
		_kamera.odaklan(Sefer.kutusu(_oyun.dunya, _oyun.sefer))
	else:
		_kamera.dunyayi_goster()


## Ana menüde bir mücadele başlatıldı (AnaMenu eski kaydı zaten sildi): mücadele taze oyuna
## uygulanır; ülke seçme adımı yoktur (bkz. Mucadele.baslat).
func _mucadele_secildi(mucadele_id: String) -> void:
	_arayuz.visible = true
	if not _oyun.mucadele.baslat(_oyun, mucadele_id, Zaman.toplam_saat):
		push_error("Mücadele başlatılamadı: %s" % mucadele_id)
		_yeni_oyun_secildi(true)
		return
	_harita.savaslari_yenile()
	_harita.diplomasiyi_yenile()
	_harita.birlikleri_yenile()
	_muzigi_guncelle()


## Mücadele bitti (TASARIM 5c): oyun durur, yıldızlar ve özet gösterilir. Aynı gün bir ülke olayı
## çıktıysa sonuç, oyuncu kararını seçince gösterilir (iki kart üst üste binmesin).
func _mucadele_bitti(yildiz: int) -> void:
	_mucadele_sonucu_saati = Zaman.toplam_saat
	Zaman.durdur()
	if _oyun.kararlar.bekleyen != "":
		_ertelenen_mucadele_yildizi = yildiz
		return
	_mucadele_sonucunu_goster(yildiz)


func _mucadele_sonucunu_goster(yildiz: int) -> void:
	_ertelenen_mucadele_yildizi = -1
	var teslim: bool = _oyun.dunya.ulkenin_bolge_sayisi(_oyun.oyuncu_ulkesi) == 0
	_arayuz.mucadele_sonucunu_goster(yildiz, str(Mucadele.tanim(_oyun.mucadele.id).get("ad", "")), teslim,
			_oyun_ozeti())
	_mucadeleyi_guncelle()
	_ses.cal("zafer" if yildiz > 0 else "kaybetme")
	if yildiz > 0:
		Titresim.titret(Titresim.KISA)


func _mucadeleyi_guncelle() -> void:
	_arayuz.mucadeleyi_goster(_oyun.mucadele.ozet(_oyun, Zaman.toplam_saat))


## Ana menüde "Devam et" seçildi: açılışta okunan kaydı şimdi uygular.
func _devam_secildi() -> void:
	_arayuz.visible = true
	_oyun.kayittan_yukle(_bekleyen_kayit["oyun_verisi"])
	Zaman.durumu_uygula(_bekleyen_kayit["zaman_durumu"])
	_oyuncu_secildi(_oyun.oyuncu_ulkesi)
	_arayuz.yz_yonetimini_goster(_oyun.yz_oyuncuyu_yonetsin)
	_muzigi_guncelle()
	# Kayıtta yanıtlanmamış bir ülke olayı kaldıysa yeniden sorulur.
	if _oyun.kararlar.bekleyen != "":
		_karar_geldi()


## Bir bildirim kartına dokunulunca kamerayı ilgili bölgeye odaklar (bölge id'si boşsa
## ya da artık yoksa bir şey yapmaz — bildirim kartı zaten BildirimKutusu'nda kapanmıştı).
func _bildirime_dokunuldu(bolge_id: String) -> void:
	var bolge: Bolge = _oyun.dunya.bolgeler.get(bolge_id)
	if bolge != null:
		_kamera.odaklan(bolge.sinir_kutusu())


## Kamera her kaydığında ya da yakınlaştığında haritaya yeni görünümü bildirir.
func _gorunum_degisti() -> void:
	_harita.gorunumu_ayarla(_kamera.position, _kamera.zoom.x, get_viewport_rect().size)


## Dokunulan bölgeyi seçer. Tam o noktada bölge yoksa yakındaki en yakın bölgeye bakılır
## (küçük bölgeler ve adalar için). O da yoksa seçim kalkar.
func _haritaya_dokunuldu(dunya_konumu: Vector2) -> void:
	# Tekrar izlenirken haritaya dokunmak bir şey seçmez (kaydırma ve yakınlaştırma çalışır).
	if _tekrar.suruyor:
		return
	# Ortada bir panel açıkken haritaya ilk dokunuş yalnızca onu kapatır.
	if _arayuz.orta_panel_acik_mi():
		_arayuz.orta_panelleri_kapat()
		return
	if _duzenleniyor:
		var bolge_cokgeni: Cokgen = _oyun.dunya.noktadaki_cokgen(dunya_konumu)
		if bolge_cokgeni == null:
			bolge_cokgeni = _oyun.dunya.en_yakin_cokgen(dunya_konumu, YAKIN_DOKUNMA_YARICAPI / _kamera.zoom.x)
		if bolge_cokgeni != null:
			_duzenlenen_bolgeye_dokunuldu(bolge_cokgeni.bolge_id)
		return
	# Oyuncunun filo kartına dokunmak filo kartını açar (birlik kartı açıkken değil).
	if _oyun.oyuncu_secildi_mi() and _secili_birlikler.is_empty():
		var filo_bolgesi: String = _harita.filo_bul(dunya_konumu)
		if filo_bolgesi != "":
			_filoyu_sec(filo_bolgesi)
			return
	# Filo kartı açıkken bir kıyı bölgesine dokunmak gitme emridir.
	if not _secili_filolar.is_empty():
		var hedef_cokgen: Cokgen = _oyun.dunya.noktadaki_cokgen(dunya_konumu)
		if hedef_cokgen == null:
			hedef_cokgen = _oyun.dunya.en_yakin_cokgen(dunya_konumu, YAKIN_DOKUNMA_YARICAPI / _kamera.zoom.x)
		if hedef_cokgen != null and _filolari_yurut(hedef_cokgen.bolge_id):
			return
	# Ticaret modunda geçide dokunmak geçit panelini açar (birlik kartı açıkken değil: o zaman
	# dokunuş yürüyüş emridir).
	var gecit: String = _harita.gecit_bul(dunya_konumu)
	if gecit != "" and _secili_birlikler.is_empty():
		_bolgeyi_sec("")
		_secili_gecit = gecit
		_arayuz.gecidi_goster(_gecit_ozeti(gecit))
		return
	var cokgen: Cokgen = _oyun.dunya.noktadaki_cokgen(dunya_konumu)
	if cokgen == null:
		cokgen = _oyun.dunya.en_yakin_cokgen(dunya_konumu, YAKIN_DOKUNMA_YARICAPI / _kamera.zoom.x)
	_bolgeyi_sec(cokgen.bolge_id if cokgen != null else "")


## Bölgeyi haritada vurgular ve alt panelde gösterir. Boş id seçimi kaldırır.
##
## Birlik kartı açıkken (bkz. _secili_birlikler) başka bir bölgeye dokunmak, karttaki
## tümenleri dokunulan bölgeye yürütme emri olarak yorumlanır; emir kabul edilmezse
## (ör. düşman toprağı) dokunulan bölge normal şekilde gösterilir. Aksi hâlde, oyuncunun
## kendi tümenlerinin olduğu bir bölgeyse bölge paneli yerine birlik paneli açılır; `bolge_sekmesi`
## true ise (alt sayfada "Bölge" sekmesi) tümenler seçilmez, bölgenin bilgileri gösterilir.
func _bolgeyi_sec(bolge_id: String, bolge_sekmesi: bool = false) -> void:
	if not _secili_birlikler.is_empty() and bolge_id != "" and bolge_id != _secili_birlikler[0].bolge_id:
		if _oyun.birlikleri_yurut(_secili_birlikler, bolge_id, Zaman.toplam_saat):
			_ses.cal("emir")
			_rehber_olayi("birlik_yurudu")
			_secili_birlikler = []
			_secili_bolge_id = ""
			_harita.secimi_ayarla("")
			_harita.birlik_secimini_ayarla("")
			_arayuz.bolgeyi_goster(null, false)
			return
		var engel: String = _oyun.yurume_engeli(_secili_birlikler[0].sahip, bolge_id)
		if engel != "":
			_arayuz.bildirim_goster(engel, bolge_id)

	var bolge: Bolge = _oyun.dunya.bolgeler.get(bolge_id)
	_secili_bolge_id = bolge_id if bolge != null else ""
	_secili_gecit = ""
	_secili_filolar = []
	_harita.filo_secimini_ayarla("")
	_harita.secimi_ayarla(bolge_id)
	_tahkimat_dugmesini_guncelle()
	var kendi_bolgen: bool = bolge != null and _oyun.oyuncu_secildi_mi() and bolge.sahip == _oyun.oyuncu_ulkesi
	_bolge_sekmesi = bolge_sekmesi
	var ordulu: bool = false
	if kendi_bolgen:
		var birlikler: Array[Birlik] = _oyun.bolgedeki_birlikler(bolge_id)
		ordulu = not birlikler.is_empty()
		if ordulu and not bolge_sekmesi:
			_arayuz.birligi_goster(bolge, birlikler, _oyun.dunya.ulkeler[_oyun.oyuncu_ulkesi],
					_oyun.komutan_durumu(birlikler))
			_secili_birlikler = birlikler
			_harita.birlik_secimini_ayarla(bolge_id)
			return
	_secili_birlikler = []
	_harita.birlik_secimini_ayarla("")
	var yabanci_bolge: bool = bolge != null and _oyun.oyuncu_secildi_mi() and bolge.sahip != _oyun.oyuncu_ulkesi
	var savasta: bool = yabanci_bolge and _oyun.savasta_mi(_oyun.oyuncu_ulkesi, bolge.sahip)
	var sefer_disi: bool = bolge != null and not _oyun.seferde_mi(bolge.sahip)
	var savas_dugmesi_gorunur: bool = yabanci_bolge and not savasta and not sefer_disi \
			and _oyun.dunya.ulkeler_komsu_mu(_oyun.oyuncu_ulkesi, bolge.sahip) \
			and _oyun.diplomasi.savas_ilan_edilebilir_mi(_oyun.oyuncu_ulkesi, bolge.sahip, Zaman.toplam_saat)
	var ozet: Dictionary = {}
	if bolge != null and not _oyun.oyuncu_secildi_mi():
		ozet = _ulke_ozeti(bolge.sahip)
	_arayuz.bolgeyi_goster(bolge, not _oyun.oyuncu_secildi_mi() and not sefer_disi, savas_dugmesi_gorunur, savasta,
			kendi_bolgen, ozet, sefer_disi, ordulu)
	_bolge_havasini_yaz(bolge)
	if bolge != null:
		_arayuz.bolge_birliklerini_yaz(_birlik_bilgisi(bolge), _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id))


## Ülke seçim kartı için ülkenin nüfusu, günlük sanayisi ve tümen sayısı ile bunların dünyadaki
## en büyüğe oranları (karekök ölçekli: küçük ülkelerin çubuğu da görünsün) ve özgün binasının yeri.
func _ulke_ozeti(ulke_id: String) -> Dictionary:
	var saat: int = Zaman.toplam_saat
	var tumenler: Dictionary[String, int] = {}
	for birlik: Birlik in _oyun.birlikler:
		tumenler[birlik.sahip] = tumenler.get(birlik.sahip, 0) + 1
	var en_nufus: float = 1.0
	var en_sanayi: float = 0.001
	var en_tumen: int = 1
	for ulke: Ulke in _oyun.dunya.ulke_listesi:
		en_nufus = maxf(en_nufus, float(ulke.nufus))
		en_sanayi = maxf(en_sanayi, _oyun.ulkenin_geliri(ulke.id, saat))
		en_tumen = maxi(en_tumen, tumenler.get(ulke.id, 0))
	var ulke: Ulke = _oyun.dunya.ulkeler[ulke_id]
	var sanayi: float = _oyun.ulkenin_geliri(ulke_id, saat)
	var tumen: int = tumenler.get(ulke_id, 0)
	var ozet: Dictionary = {"sanayi": sanayi, "tumen": tumen, "nufus_orani": sqrt(float(ulke.nufus) / en_nufus),
		"sanayi_orani": sqrt(sanayi / en_sanayi), "ordu_orani": sqrt(float(tumen) / en_tumen)}
	# Elindeki özgün bina: varsa kendisininki (düzenlenmiş haritada başkasınınki de olabilir).
	for yer: Bolge in _oyun.ozgun.elindekiler(ulke_id):
		if not ozet.has("bina") or yer.ozgun_bina == ulke_id:
			ozet["bina"] = yer.ozgun_bina
			ozet["bina_yeri"] = yer.ad
	return ozet


## Bölge panelindeki birlik satırı. Savaş sisi altında görünmeyen bölge için "bilinmiyor".
func _birlik_bilgisi(bolge: Bolge) -> String:
	if not _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id):
		return Dil.m("bilinmiyor")
	var birlikler: Array[Birlik] = _oyun.bolgedeki_birlikler(bolge.id)
	if birlikler.is_empty():
		return Dil.m("yok")
	var guc: float = 0.0
	var ikmalsiz: bool = false
	for birlik: Birlik in birlikler:
		guc += birlik.guc
		if birlik.sahip == _oyun.oyuncu_ulkesi and not birlik.yuruyor_mu() and not _oyun.ikmalli_mi(birlik):
			ikmalsiz = true
	var metin: String = Dil.m("%d · güç %d") % [birlikler.size(), roundi(guc)]
	return metin + Dil.m(" · senin tümenlerin ikmalsiz") if ikmalsiz else metin


## Oyuncunun gördüğü bölgeler değişti: harita karartmasını ve açık bölge panelini yeniler.
func _gorunurluk_degisti() -> void:
	_harita.sisi_yenile()
	if _secili_bolge_id != "" and _secili_birlikler.is_empty():
		var bolge: Bolge = _oyun.dunya.bolgeler[_secili_bolge_id]
		_arayuz.bolge_birliklerini_yaz(_birlik_bilgisi(bolge), _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id))


## Bölge ya da birlik panelinde "Fabrika kur" / "Tahkimat kur"a basıldı: seçili (kendi)
## bölgede iş sıralanır. Kabul edilmezse nedeni bildirim olarak gösterilir.
func _insa_istendi(tur: String) -> void:
	if _secili_bolge_id == "" or not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	if tur == "liman":
		var liman: int = _oyun.sonraki_liman_seviyesi(ulke_id, _secili_bolge_id)
		_siralama_sonucunu_bildir(_oyun.liman_sirala(ulke_id, _secili_bolge_id), "Liman",
				_oyun.ticaret.liman_maliyeti(liman))
		_tahkimat_dugmesini_guncelle()
	elif tur == "yol":
		var yol: int = _oyun.sonraki_altyapi_seviyesi(ulke_id, _secili_bolge_id)
		_siralama_sonucunu_bildir(_oyun.altyapi_sirala(ulke_id, _secili_bolge_id), "Yol", _oyun.altyapi_maliyeti(yol))
		_tahkimat_dugmesini_guncelle()
	elif tur == "tahkimat":
		var seviye: int = _oyun.sonraki_tahkimat_seviyesi(ulke_id, _secili_bolge_id)
		_siralama_sonucunu_bildir(_oyun.tahkimat_sirala(ulke_id, _secili_bolge_id), "Tahkimat",
				_oyun.tahkimat_maliyeti(seviye))
		_tahkimat_dugmesini_guncelle()
	elif tur == "ozgun_bina":
		var bina: int = _oyun.sonraki_ozgun_bina_seviyesi(ulke_id, _secili_bolge_id)
		_siralama_sonucunu_bildir(_oyun.ozgun_bina_sirala(ulke_id, _secili_bolge_id),
				Ozgun.bina_adi(_oyun.dunya.bolgeler[_secili_bolge_id].ozgun_bina),
				Ozgun.gelistirme_bedeli(_oyun, ulke_id, bina))
		_tahkimat_dugmesini_guncelle()
	else:
		_siralama_sonucunu_bildir(_oyun.fabrika_sirala(ulke_id, _secili_bolge_id), "Fabrika",
				_oyun.fabrika_maliyeti(ulke_id))


## Tür seçim panelinde bir tümen türü seçildi: seçili (kendi) bölgede o türde tümen sıralanır.
func _tumen_istendi(birlik_turu: String) -> void:
	if _secili_bolge_id == "" or not _oyun.oyuncu_secildi_mi():
		return
	if birlik_turu == TumenSecimPaneli.KANAT:
		_siralama_sonucunu_bildir(_oyun.kanat_sirala(_oyun.oyuncu_ulkesi, _secili_bolge_id), "Hava kanadı",
				_oyun.hava.maliyet)
		return
	if birlik_turu == TumenSecimPaneli.FILO:
		_siralama_sonucunu_bildir(_oyun.filo_sirala(_oyun.oyuncu_ulkesi, _secili_bolge_id), "Filo",
				_oyun.filo_maliyeti(_oyun.oyuncu_ulkesi))
		return
	var ig: InsanGucu = _oyun.insan_gucu
	if not ig.tumen_kurulabilir_mi(_oyun, _oyun.oyuncu_ulkesi):
		_ses.cal("hata")
		_arayuz.ileti_goster(Dil.m("İnsan gücü yetmiyor (tümen başına %s asker, elinde %s).") % [
				Bicim.kisa(ig.tumen_insan), Bicim.kisa(ig.havuz(_oyun, _oyun.oyuncu_ulkesi))])
		return
	if birlik_turu == Ozgun.SECIM and not Ozgun.kurulabilir_mi(_oyun, _oyun.oyuncu_ulkesi):
		_ses.cal("hata")
		_arayuz.ileti_goster(Dil.m("Özgün tümen sınırı dolu (%d). Toprağın büyüdükçe artar.")
				% Ozgun.sinir(_oyun, _oyun.oyuncu_ulkesi))
		return
	_siralama_sonucunu_bildir(_oyun.tumen_sirala(_oyun.oyuncu_ulkesi, _secili_bolge_id, birlik_turu),
			Ozgun.birim_adi(_oyun.oyuncu_ulkesi) if birlik_turu == Ozgun.SECIM
			else Dil.m("%s tümen") % BirlikTurleri.ad(birlik_turu),
			_oyun.tumen_maliyeti(birlik_turu, _oyun.oyuncu_ulkesi))
	_kaynaklari_guncelle()
	_fiyatlari_guncelle()


func _siralama_sonucunu_bildir(kabul: bool, ad: String, maliyet: float) -> void:
	_ses.cal("onay" if kabul else "hata")
	if kabul:
		_arayuz.ileti_goster(Dil.m("%s sıraya alındı: %s.") % [ad, _oyun.dunya.bolgeler[_secili_bolge_id].ad])
		_rehber_olayi("insa_siralandi")
	elif _oyun.kuyruktaki_is_sayisi(_oyun.oyuncu_ulkesi) >= Oyun.AZAMI_KUYRUK_UZUNLUGU:
		_arayuz.ileti_goster(Dil.m("İnşa kuyruğu dolu (en çok %d iş).") % Oyun.AZAMI_KUYRUK_UZUNLUGU)
	else:
		_arayuz.ileti_goster(Dil.m("Hazine yetmiyor (%s: %d).") % [ad, roundi(maliyet)])


## İnşa düğmelerine seçili bölgenin seviyelerini ve bir sonraki seviyelerin fiyatını yazar.
func _tahkimat_dugmesini_guncelle() -> void:
	if _secili_bolge_id == "" or not _oyun.oyuncu_secildi_mi():
		return
	var seviye: int = _oyun.sonraki_tahkimat_seviyesi(_oyun.oyuncu_ulkesi, _secili_bolge_id)
	var bolge: Bolge = _oyun.dunya.bolgeler[_secili_bolge_id]
	InsaDugmeleri.tahkimat_durumunu_ayarla(bolge.tahkimat, _oyun.tahkimat_maliyeti(seviye) if seviye > 0 else 0.0)
	var liman: int = _oyun.sonraki_liman_seviyesi(_oyun.oyuncu_ulkesi, _secili_bolge_id)
	InsaDugmeleri.liman_durumunu_ayarla(_oyun.ticaret.kiyi_bolgeleri.has(_secili_bolge_id), bolge.liman,
			_oyun.ticaret.liman_maliyeti(liman) if liman > 0 else 0.0)
	var yol: int = _oyun.sonraki_altyapi_seviyesi(_oyun.oyuncu_ulkesi, _secili_bolge_id)
	InsaDugmeleri.yol_durumunu_ayarla(bolge.altyapi, _oyun.altyapi_maliyeti(yol) if yol > 0 else 0.0,
			_oyun.altyapi_azami_seviye())
	var bina: int = _oyun.sonraki_ozgun_bina_seviyesi(_oyun.oyuncu_ulkesi, _secili_bolge_id)
	InsaDugmeleri.ozgun_bina_durumunu_ayarla(bolge.ozgun_seviye,
			Ozgun.gelistirme_bedeli(_oyun, _oyun.oyuncu_ulkesi, bina) if bina > 0 else 0.0)
	_fiyatlari_guncelle()
	_arayuz.filo_secenegini_ayarla(_oyun.donanma.filo_kurulabilir_mi(_oyun, _oyun.oyuncu_ulkesi, _secili_bolge_id),
			_oyun.filo_maliyeti(_oyun.oyuncu_ulkesi), _oyun.donanma.sure_saat)


## Bir bölgenin tahkimatı, yolu ya da özgün binası yükseldi: harita işaretini ve (o bölge gösteriliyorsa)
## paneli yeniler.
func _tahkimat_degisti(bolge_id: String) -> void:
	_harita.birlikleri_yenile()
	if bolge_id != _secili_bolge_id:
		return
	if _secili_birlikler.is_empty():
		_bolgeyi_sec(bolge_id, _bolge_sekmesi)
	else:
		# Birlik kartı açık: seçimi ("Yarısını ayır" ile küçülmüş olabilir) bozmadan yenile.
		_arayuz.birligi_goster(_oyun.dunya.bolgeler[bolge_id], _secili_birlikler,
				_oyun.dunya.ulkeler[_oyun.oyuncu_ulkesi], _oyun.komutan_durumu(_secili_birlikler))


## Teknoloji panelini oyuncunun güncel seviyeleri ve süren araştırmasıyla açar/yeniler.
func _teknolojiyi_goster() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	_fiyatlari_guncelle()
	_arayuz.teknolojiyi_goster(_oyun.teknolojiler.get(ulke_id, {}), _oyun.suren_arastirma(ulke_id))


func _teknoloji_ilerlemesini_guncelle() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	_arayuz.teknoloji_ilerlemesini_goster(_oyun.teknolojiler.get(ulke_id, {}), _oyun.suren_arastirma(ulke_id))


## Teknoloji panelinde bir kutuya dokunuldu: araştırma başlar ya da nedeni bildirilir.
func _arastirma_istendi(dal: String) -> void:
	var ulke_id: String = _oyun.oyuncu_ulkesi
	if _oyun.arastirma_baslat(ulke_id, dal):
		_ses.cal("onay")
		return
	_ses.cal("hata")
	if not _oyun.suren_arastirma(ulke_id).is_empty():
		_arayuz.ileti_goster("Aynı anda tek araştırma yapılabilir.")
	else:
		var seviye: int = _oyun.teknoloji_seviyesi(ulke_id, dal) + 1
		_arayuz.ileti_goster(Dil.m("Hazine yetmiyor (Araştırma: %d).") % roundi(Teknoloji.maliyet(seviye)))


## Bir tümen yürümeye başlayınca ya da vardığında haritayı (kutular ve yol çizgileri) ve
## üst çubuktaki tümen sayısını günceller.
func _birlikler_degisti() -> void:
	_harita.birlikleri_yenile()
	_kaynaklari_guncelle()


## Her oyun günü başında (bir ülkenin hazinesi değiştiğinde) oyuncunun kaynaklarını üst
## çubuğa yazar.
func _hazine_degisti() -> void:
	_kaynaklari_guncelle()
	_baris_panelini_yenile()


## Üst çubuktaki kaynaklar: hazine, günlük gelir, tümen ve bölge sayısı. Oyuncu henüz
## seçilmediyse bir şey yapmaz.
func _kaynaklari_guncelle() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	var tumen: int = 0
	for birlik: Birlik in _oyun.birlikler:
		if birlik.sahip == ulke_id:
			tumen += 1
	_arayuz.kaynaklari_goster(_oyun.hazineler.get(ulke_id, 0.0), _oyun.ekonomi.net(_oyun, ulke_id),
			tumen, _oyun.dunya.ulkenin_bolge_sayisi(ulke_id))
	var piyasa: Piyasa = _oyun.ekonomi.piyasa
	_arayuz.kaynak_dengesini_goster(piyasa.denge(ulke_id, "petrol"), piyasa.denge(ulke_id, "maden"))
	# Taban istikrarda gelir değişmez: tabanın üstü iyi, yarısının altı kötü.
	var ist: Istikrar = _oyun.istikrar
	_arayuz.istikrari_goster(ist.deger(ulke_id), ist.taban, ist.taban * 0.5)
	_arayuz.insan_gucunu_goster(_oyun.insan_gucu.havuz(_oyun, ulke_id), _oyun.insan_gucu.tumen_insan)
	if _arayuz.butce_acik_mi():
		_arayuz.butceyi_goster(_butce_ozeti())
	_mucadeleyi_guncelle()


## Bütçe panelinin verisi: kalemler (simge, ad, değer), net, borç, limit, iflas ve oyuncunun
## son 90 günlük hazinesi (bkz. ButcePaneli.goster).
func _butce_ozeti() -> Dictionary:
	var ulke_id: String = _oyun.oyuncu_ulkesi
	var ekonomi: Ekonomi = _oyun.ekonomi
	var kalemler: Dictionary = ekonomi.kalem_tahmini(_oyun, ulke_id)
	var gelirler: Array = []
	for kalem: String in Ekonomi.GELIR_KALEMLERI:
		gelirler.append([BUTCE_SIMGELERI.get(kalem, "para"), Ekonomi.KALEM_ADLARI.get(kalem, kalem), kalemler.get(kalem, 0.0)])
	var giderler: Array = []
	for kalem: String in Ekonomi.GIDER_KALEMLERI:
		giderler.append([BUTCE_SIMGELERI.get(kalem, "para"), Ekonomi.KALEM_ADLARI.get(kalem, kalem), kalemler.get(kalem, 0.0)])
	return {
		"gelirler": gelirler, "giderler": giderler, "net": ekonomi.net(_oyun, ulke_id),
		"hazine": _oyun.hazineler.get(ulke_id, 0.0), "borc": ekonomi.borc(_oyun, ulke_id),
		"limit": ekonomi.borc_limiti(_oyun, ulke_id), "iflas": ekonomi.iflasta_mi(ulke_id),
		"gecmis": ekonomi.gecmis.get(ulke_id, PackedFloat32Array()),
		"kaynaklar": _kaynak_ozeti(ulke_id),
	}


## Bütçe panelindeki kaynak satırları: [simge, ad, üretim, tüketim, fiyat, önceki fiyat, açık].
func _kaynak_ozeti(ulke_id: String) -> Array:
	var piyasa: Piyasa = _oyun.ekonomi.piyasa
	var satirlar: Array = []
	for kaynak: String in Piyasa.KAYNAKLAR:
		var k: Dictionary = (piyasa.durum.get(ulke_id, {}) as Dictionary).get(kaynak, {})
		satirlar.append([kaynak, Piyasa.KAYNAK_ADLARI[kaynak], float(k.get("uretim", 0.0)), float(k.get("talep", 0.0)),
				piyasa.fiyatlar.get(kaynak, 1.0), piyasa.onceki_fiyatlar.get(kaynak, 1.0), float(k.get("acik", 0.0))])
	return satirlar


## Ticaret panelinin verisi (bkz. TicaretPaneli.goster): oyuncunun anlaşmaları, kapasitesi,
## kabul etmesi olası en iyi aday ortaklar, gelen teklifler ve ambargolar.
func _ticaret_ozeti() -> Dictionary:
	var ulke_id: String = _oyun.oyuncu_ulkesi
	var ticaret: Ticaret = _oyun.ticaret
	var sanayiler: Dictionary = ticaret.gunluk_sanayiler(_oyun)
	var km_carpani: float = DUNYA_CEVRESI_KM / maxf(_oyun.dunya.boyut.x, 1.0)
	var anlasmalar: Array = []
	for a: Dictionary in ticaret.ulkenin_anlasmalari(ulke_id):
		var ortak: String = a["b"] if a["a"] == ulke_id else a["a"]
		var rota: Dictionary = a["rota"]
		var gecitler: Array[String] = []
		for gecit_id: String in (rota.get("gecitler", []) as Array):
			gecitler.append(str((ticaret.gecit_sozlugu.get(gecit_id, {}) as Dictionary).get("ad", gecit_id)))
		anlasmalar.append({"ulke": ortak, "deger": float(a["deger"]),
			"km": float(rota.get("uzunluk", 0.0)) * km_carpani, "gecitler": gecitler})
	anlasmalar.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["deger"] > y["deger"])

	var adaylar: Array = []
	for diger: Ulke in _oyun.dunya.ulke_listesi:
		if diger.id == ulke_id or _oyun.dunya.ulkenin_bolge_sayisi(diger.id) == 0 \
				or not ticaret.anlasma(ulke_id, diger.id).is_empty() or ticaret.ambargoda_mi(_oyun, ulke_id, diger.id):
			continue
		var deger: float = ticaret.deger_tahmini(_oyun, ulke_id, diger.id, sanayiler)
		if deger <= 0.0:
			continue
		# Kapasitesi dolu ülke ancak en zayıf anlaşmasından değerli teklifi kabul eder.
		if ticaret.anlasma_sayisi(diger.id) >= ticaret.kapasite(_oyun, diger.id):
			var zayif: Dictionary = ticaret.en_zayif_anlasma(diger.id)
			if zayif.is_empty() or deger <= float(zayif["deger"]):
				continue
		adaylar.append({"ulke": diger.id, "deger": deger})
	adaylar.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x["deger"] > y["deger"])

	var teklifler: Array = []
	for t: Dictionary in ticaret.teklifler:
		if t["kime"] == ulke_id:
			teklifler.append({"ulke": t["kimden"], "deger": ticaret.deger_tahmini(_oyun, ulke_id, t["kimden"], sanayiler),
				"kalan_gun": maxi(1, ceili((int(t["bitis_saati"]) - Zaman.toplam_saat) / 24.0))})
	var ambargolar: Array = []
	for anahtar: String in ticaret.ambargolar:
		var taraflar: PackedStringArray = anahtar.split(">")
		if taraflar.size() != 2:
			continue
		if taraflar[0] == ulke_id:
			ambargolar.append({"ulke": taraflar[1], "uygulayan_sen": true})
		elif taraflar[1] == ulke_id:
			ambargolar.append({"ulke": taraflar[0], "uygulayan_sen": false})
	return {"kapasite": ticaret.kapasite(_oyun, ulke_id), "sayi": ticaret.anlasma_sayisi(ulke_id),
		"anlasmalar": anlasmalar, "adaylar": adaylar.slice(0, ADAY_SAYISI), "teklifler": teklifler,
		"ambargolar": ambargolar}


## Geçit panelinin verisi (bkz. GecitPaneli.goster): kontrol edenler, bağladığı denizler, son
## gün geçen rota sayısı ve toplam geçiş ücreti, olayla kapalıysa kalan gün.
func _gecit_ozeti(gecit_id: String) -> Dictionary:
	var ticaret: Ticaret = _oyun.ticaret
	var gecit: Dictionary = ticaret.gecit_sozlugu.get(gecit_id, {})
	if gecit.is_empty():
		return {}
	var sahipler: Array[Ulke] = []
	for sahip: String in ticaret.gecit_sahipleri(_oyun, gecit_id):
		if _oyun.dunya.ulkeler.has(sahip):
			sahipler.append(_oyun.dunya.ulkeler[sahip])
	var kapali_gun: int = 0
	if ticaret.kapali_gecitler.has(gecit_id):
		kapali_gun = maxi(1, ceili((int(ticaret.kapali_gecitler[gecit_id]) - Zaman.toplam_saat) / 24.0))
	return {"ad": gecit["ad"], "sahipler": sahipler, "havzalar": gecit.get("havzalar", []),
		"rota": int(ticaret.gecit_rota_sayisi.get(gecit_id, 0)), "gelir": float(ticaret.gecit_geliri.get(gecit_id, 0.0)),
		"kapali_gun": kapali_gun}


## Ticaret durumu değişti: açık paneli ve seçili bölgenin düğmelerini yeniler; oyuncunun
## ortakları değiştiyse bildirir.
func _ticaret_degisti() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	var ortaklar: Array[String] = []
	for a: Dictionary in _oyun.ticaret.ulkenin_anlasmalari(ulke_id):
		ortaklar.append(a["b"] if a["a"] == ulke_id else a["a"])
	for ortak: String in ortaklar:
		if not _oyuncu_ortaklari.has(ortak) and _oyun.dunya.ulkeler.has(ortak):
			_arayuz.bildirim_goster(Dil.m("%s ile ticaret anlaşması yapıldı.") % _oyun.dunya.ulkeler[ortak].ad,
					_oyun.dunya.ulkeler[ortak].baskent_bolgesi)
	for eski: String in _oyuncu_ortaklari:
		if not ortaklar.has(eski) and _oyun.dunya.ulkeler.has(eski):
			_arayuz.bildirim_goster(Dil.m("%s ile ticaret anlaşması bitti.") % _oyun.dunya.ulkeler[eski].ad,
					_oyun.dunya.ulkeler[eski].baskent_bolgesi)
	_oyuncu_ortaklari = ortaklar
	if _arayuz.ticaret_acik_mi():
		_arayuz.ticareti_goster(_ticaret_ozeti())
	_diplomasi_panelini_yenile()
	_kaynaklari_guncelle()


## Yapay zekâ oyuncuya ticaret anlaşması önerdi: Kabul / Reddet düğmeli bildirim kartı.
func _ticaret_teklifi_geldi(kimden: String) -> void:
	var ulke: Ulke = _oyun.dunya.ulkeler.get(kimden)
	if ulke == null:
		return
	var deger: float = _oyun.ticaret.deger_tahmini(_oyun, _oyun.oyuncu_ulkesi, kimden, _oyun.ticaret.gunluk_sanayiler(_oyun))
	_arayuz.ticaret_teklifi_goster(Dil.m("Ticaret +%s/gün") % Bicim.tutar(deger), kimden)
	_ses.cal("onay")
	if _arayuz.ticaret_acik_mi():
		_arayuz.ticareti_goster(_ticaret_ozeti())


## Oyuncu gelen teklifi yanıtladı (bildirim kartından ya da Ticaret panelinden).
func _ticaret_teklifi_yanitlandi(kimden: String, kabul: bool) -> void:
	_arayuz.ticaret_teklifini_kaldir(kimden)
	var yapildi: bool = _oyun.ticaret.teklifi_yanitla(_oyun, kimden, kabul)
	if kabul and not yapildi:
		_ses.cal("hata")
		_arayuz.ileti_goster("Anlaşma yapılamadı (ticaret yolu yok ya da teklif düştü).")
	elif kabul:
		_ses.cal("onay")
	_ticaret_degisti()


## Ülke paneli ya da Ticaret panelinden: anlaşma teklif et ya da anlaşmayı bitir.
func _ticaret_anlasmasi_istendi(ulke_id: String, teklif: bool) -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke: Ulke = _oyun.dunya.ulkeler.get(ulke_id)
	if ulke == null:
		return
	if not teklif:
		_oyun.ticaret.anlasmayi_bitir(_oyun, _oyun.oyuncu_ulkesi, ulke_id)
		_ses.cal("onay")
		return
	var sonuc: String = _oyun.ticaret.teklif_et(_oyun, _oyun.oyuncu_ulkesi, ulke_id, Zaman.toplam_saat)
	if sonuc == "kabul":
		_ses.cal("onay")
	else:
		_ses.cal("hata")
		_arayuz.ileti_goster(Dil.m("%s ticaret teklifini reddetti.") % ulke.ad)


## Ülke paneli ya da Ticaret panelinden: ambargo uygula ya da kaldır.
func _ambargo_istendi(ulke_id: String, uygula: bool) -> void:
	if not _oyun.oyuncu_secildi_mi() or not _oyun.dunya.ulkeler.has(ulke_id):
		return
	var ad: String = _oyun.dunya.ulkeler[ulke_id].ad
	if uygula and _oyun.ticaret.ambargo_uygula(_oyun, _oyun.oyuncu_ulkesi, ulke_id):
		_arayuz.ileti_goster(Dil.m("%s'a ambargo uygulandı: anlaşmalar bitti, geçitlerin ona kapalı.") % ad)
	elif not uygula and _oyun.ticaret.ambargo_kaldir(_oyun, _oyun.oyuncu_ulkesi, ulke_id):
		_arayuz.ileti_goster(Dil.m("%s'a uygulanan ambargo kaldırıldı.") % ad)
	_ses.cal("onay")


## Oyuncunun bir kıyıdaki filolarını seçer: filo kartı açılır, kart haritada halkayla çizilir.
func _filoyu_sec(bolge_id: String) -> void:
	_bolgeyi_sec("")
	var filolar: Array[Filo] = []
	for filo: Filo in _oyun.donanma.bolgedeki_filolar(bolge_id):
		if filo.sahip == _oyun.oyuncu_ulkesi:
			filolar.append(filo)
	if filolar.is_empty():
		return
	_secili_filolar = filolar
	_harita.filo_secimini_ayarla(bolge_id)
	_filo_kartini_goster()


func _filo_kartini_goster() -> void:
	if _secili_filolar.is_empty():
		return
	var bolge: Bolge = _oyun.dunya.bolgeler[_secili_filolar[0].bolge_id]
	var durum: String = ""
	if _oyun.donanma.muharebeler.has(bolge.id):
		durum = "Deniz muharebesi sürüyor."
	elif _oyun.donanma.abluka_bolgeleri(_oyun, bolge.sahip).has(bolge.id) and bolge.sahip != _oyun.oyuncu_ulkesi:
		durum = Dil.m("%s kıyısı senin ablukanda.") % _oyun.dunya.ulkeler[bolge.sahip].ad
	_arayuz.filoyu_goster(bolge, _secili_filolar, _oyun.dunya.ulkeler[_oyun.oyuncu_ulkesi], durum)


## Seçili filoları verilen kıyı bölgesine yürütür; olmazsa (kıyı değil, yol yok) nedeni bildirilir.
func _filolari_yurut(bolge_id: String) -> bool:
	if bolge_id == _secili_filolar[0].bolge_id:
		return false
	if not _oyun.ticaret.kiyi_bolgeleri.has(bolge_id):
		_ses.cal("hata")
		_arayuz.ileti_goster("Filolar yalnızca kıyı bölgelerine gidebilir.")
		return true
	if not _oyun.donanma.filolari_yurut(_oyun, _secili_filolar, bolge_id, Zaman.toplam_saat):
		_ses.cal("hata")
		_arayuz.ileti_goster("Deniz yolu yok: savaştığın bir ülkenin geçidi kapalı olabilir.")
		return true
	_ses.cal("emir")
	_bolgeyi_sec("")
	return true


func _filolar_degisti() -> void:
	_harita.filolari_yenile()
	if _secili_filolar.is_empty():
		return
	# Seçili filolar battıysa ya da yürüdüyse kart kapanır; değilse yenilenir.
	var kalanlar: Array[Filo] = []
	for filo: Filo in _secili_filolar:
		if _oyun.donanma.filolar.has(filo) and not filo.yuruyor_mu():
			kalanlar.append(filo)
	if kalanlar.is_empty():
		_bolgeyi_sec("")
		return
	_secili_filolar = kalanlar
	_filo_kartini_goster()


## Yeni bir deniz muharebesi: oyuncunun filosu oradaysa ya da kıyı oyuncununsa bildirim ve ses.
func _deniz_muharebesi_basladi(bolge_id: String) -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ilgili: bool = _oyun.dunya.bolgeler[bolge_id].sahip == _oyun.oyuncu_ulkesi
	for filo: Filo in _oyun.donanma.bolgedeki_filolar(bolge_id):
		if filo.sahip == _oyun.oyuncu_ulkesi:
			ilgili = true
	if ilgili:
		_ses.cal("deniz_muharebesi")
		_arayuz.bildirim_goster(Dil.m("%s açıklarında deniz muharebesi başladı.") % _oyun.dunya.bolgeler[bolge_id].ad, bolge_id)


func _filo_ayir_istendi() -> void:
	if _secili_filolar.is_empty():
		return
	var ayrilan: Array[Filo] = _oyun.donanma.yariya_ayir(_secili_filolar)
	if ayrilan.is_empty():
		return
	_secili_filolar = ayrilan
	_harita.filolari_yenile()
	_filo_kartini_goster()


func _filo_terhis_istendi() -> void:
	if _secili_filolar.is_empty():
		return
	var sayi: int = _oyun.donanma.terhis_et(_oyun, _secili_filolar)
	_ses.cal("onay")
	_arayuz.ileti_goster(Dil.adet("%d filo terhis edildi.", sayi))
	_bolgeyi_sec("")
	_kaynaklari_guncelle()


## Rehber kartını şu anki adımla gösterir (rehber kapalıysa ya da bittiyse gizler).
func _rehberi_goster() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var adim: Dictionary = _rehber.simdiki()
	var hedef: String = ""
	if bool(adim.get("hedef", false)):
		hedef = HedefOnerisi.bolge(_oyun, _oyun.oyuncu_ulkesi, _oyun.simdiki_saat)
		# Önerilecek bölge yoksa (komşu yok ya da hepsiyle pakt) adım atlanır.
		if hedef == "":
			_rehber.ilerle()
			_rehberi_goster()
			return
	_arayuz.rehberi_goster(adim, Ayarlar.rehber_adimi + 1, _rehber.adimlar.size())
	if hedef != _rehber_hedefi:
		_rehber_hedefi = hedef
		if hedef != "":
			# Bölge çevresiyle birlikte görünsün diye kutu genişletilir.
			var kutu: Rect2 = _oyun.dunya.bolgeler[hedef].sinir_kutusu()
			_kamera.odaklan(kutu.grow(maxf(kutu.size.x, kutu.size.y) * HEDEF_KUTU_BUYUTME))
			_rehber_hedefini_parlat()
			_hedef_sayaci.start()
		else:
			_hedef_sayaci.stop()


## İlk hedefi halkayla gösterir; bölge bu arada başkasına geçtiyse yeni hedef seçilir.
func _rehber_hedefini_parlat() -> void:
	if _rehber_hedefi == "":
		_hedef_sayaci.stop()
		return
	var bolge: Bolge = _oyun.dunya.bolgeler.get(_rehber_hedefi)
	if bolge == null or bolge.sahip == _oyun.oyuncu_ulkesi:
		_rehberi_goster()
		return
	_harita.parlat(_rehber_hedefi)
	_harita.halka_efekti(_rehber_hedefi, ArayuzTemasi.VURGU)


## Bir arayüz olayı: rehberin şu anki adımını bitiriyorsa kart bir sonraki adıma geçer.
func _rehber_olayi(ad: String) -> void:
	if _rehber.olay(ad):
		_rehberi_goster()


## Diplomasi panelinin verisi (bkz. DiplomasiPaneli.goster).
func _diplomasi_ozeti(ulke_id: String) -> Dictionary:
	var ben: String = _oyun.oyuncu_ulkesi
	var d: Diplomasi = _oyun.diplomasi
	var saat: int = Zaman.toplam_saat
	var muttefik_adlari: Array[String] = []
	for m: Variant in d.muttefikleri(ulke_id):
		if _oyun.dunya.ulkeler.has(str(m)):
			muttefik_adlari.append(_oyun.dunya.ulkeler[str(m)].ad)
	return {
		"ulke": _oyun.dunya.ulkeler[ulke_id],
		"yakinlik": d.yakinlik(_oyun, ulke_id, ben, saat),
		"gerekceler": d.yakinlik_gerekceleri(_oyun, ulke_id, ben, saat),
		"ittifak_esigi": d.ittifak_esigi,
		"muttefik": d.muttefik_mi(ben, ulke_id),
		"pakt_gun": d.pakt_kalan_gun(ben, ulke_id, saat),
		"ateskes_gun": d.ateskes_kalan_gun(ben, ulke_id, saat),
		"ticaret": not _oyun.ticaret.anlasma(ben, ulke_id).is_empty(),
		"ambargo_sen": _oyun.ticaret.ambargo_uyguluyor_mu(ben, ulke_id),
		"ambargo_ona": _oyun.ticaret.ambargo_uyguluyor_mu(ulke_id, ben),
		"savasta": _oyun.savasta_mi(ben, ulke_id),
		"muttefikleri": muttefik_adlari,
		"ittifak_dolu": d.ittifak_sayisi(ben) >= d.azami_muttefik or d.ittifak_sayisi(ulke_id) >= d.azami_muttefik,
		"kukla_bagimsizlik": roundi(d.bagimsizlik(ulke_id)) if d.efendisi(ulke_id) == ben else -1,
		"efendi": _oyun.dunya.ulkeler[d.efendisi(ulke_id)].ad if d.kukla_mi(ulke_id) and d.efendisi(ulke_id) != ben else "",
		"casus": _oyun.istihbarat.doluluk(ben, ulke_id),
		"casus_bedeli": roundi(_oyun.istihbarat.kurma_bedeli),
	}


## Diplomasi paneli açıksa güncel durumla yeniler.
func _diplomasi_panelini_yenile() -> void:
	var ulke_id: String = _arayuz.diplomasi_ulkesi()
	if ulke_id == "" or not _oyun.oyuncu_secildi_mi():
		return
	if _oyun.dunya.ulkenin_bolge_sayisi(ulke_id) == 0:
		_arayuz.acik_paneli_kapat()
		return
	_arayuz.diplomasiyi_goster(_diplomasi_ozeti(ulke_id))


## Diplomasi panelindeki düğmeler: ittifak / pakt teklifi, ittifaktan çıkış; ticaret ve ambargo
## ticaret işleyicilerine gider.
func _diplomasi_eylemi(ulke_id: String, eylem: String) -> void:
	if not _oyun.oyuncu_secildi_mi() or not _oyun.dunya.ulkeler.has(ulke_id):
		return
	var ben: String = _oyun.oyuncu_ulkesi
	var ulke: Ulke = _oyun.dunya.ulkeler[ulke_id]
	var d: Diplomasi = _oyun.diplomasi
	match eylem:
		"ittifak", "pakt":
			var tur: String = Diplomasi.ITTIFAK if eylem == "ittifak" else Diplomasi.PAKT
			var ad: String = "İttifak" if eylem == "ittifak" else "Saldırmazlık paktı"
			if d.teklif_et(_oyun, ben, ulke_id, tur, Zaman.toplam_saat) == "kabul":
				_ses.cal("onay")
				_arayuz.ileti_goster(Dil.m("%s teklifini %s kabul etti.") % [Dil.m(ad), ulke.ad])
			else:
				_ses.cal("hata")
				_arayuz.ileti_goster(Dil.m("%s, %s teklifini reddetti (yakınlık %+d).") % [ulke.ad, Dil.m(ad.to_lower()),
						roundi(d.yakinlik(_oyun, ulke_id, ben, Zaman.toplam_saat))])
		"ittifak_cik":
			var kuklam: bool = d.efendisi(ulke_id) == ben
			if d.ittifaktan_cik(_oyun, ben, ulke_id):
				_ses.cal("onay")
				_arayuz.ileti_goster((Dil.m("%s artık bağımsız.") if kuklam else Dil.m("%s ile ittifaktan çıktın.")) % ulke.ad)
		"ticaret", "ticaret_bitir":
			_ticaret_anlasmasi_istendi(ulke_id, eylem == "ticaret")
		"ambargo", "ambargo_kaldir":
			_ambargo_istendi(ulke_id, eylem == "ambargo")
		"casus":
			var vardi: bool = _oyun.istihbarat.doluluk(ben, ulke_id) >= 0.0
			var neden: String = _oyun.casus_agi_degistir(ulke_id)
			if neden != "":
				_ses.cal("hata")
				_arayuz.ileti_goster(Dil.m(neden))
			else:
				_ses.cal("onay")
				_arayuz.ileti_goster((Dil.m("%s içindeki casus ağını dağıttın.") if vardi
						else Dil.m("%s içinde casus ağı kuruluyor (%d gün).")) % ([ulke.ad] if vardi
						else [ulke.ad, _oyun.istihbarat.kurulum_gun]))
	_diplomasi_panelini_yenile()


## Yapay zekâ oyuncuya pakt ya da ittifak önerdi: Kabul / Reddet düğmeli bildirim kartı.
func _diplomasi_teklifi_geldi(kimden: String, tur: String) -> void:
	var ulke: Ulke = _oyun.dunya.ulkeler.get(kimden)
	if ulke == null:
		return
	_arayuz.diplomasi_teklifi_goster("İttifak" if tur == Diplomasi.ITTIFAK else "Saldırmazlık paktı", kimden, tur)
	_ses.cal("onay")


func _diplomasi_teklifi_yanitlandi(kimden: String, tur: String, kabul: bool) -> void:
	_arayuz.diplomasi_teklifini_kaldir(kimden, tur)
	if _oyun.diplomasi.teklifi_yanitla(_oyun, kimden, tur, kabul, Zaman.toplam_saat):
		_ses.cal("onay")
		var ulke: Ulke = _oyun.dunya.ulkeler[kimden]
		_arayuz.ileti_goster(Dil.m("%s ile %s kuruldu.") % [ulke.ad, Dil.m("ittifak") if tur == Diplomasi.ITTIFAK else Dil.m("saldırmazlık paktı")])
	elif kabul:
		_ses.cal("hata")
		_arayuz.ileti_goster("Anlaşma yapılamadı (koşullar değişti).")


## Birlik kartında "Terhis et" onaylandı: kartta gösterilen tümenler dağıtılır.
## Birlik panelinde "Komutan ata" / "Komutan tut" (TASARIM 8k): tutulan komutan hemen atanır.
func _komutan_istendi(eylem: String) -> void:
	if _secili_birlikler.is_empty():
		return
	var bolge_id: String = _secili_birlikler[0].bolge_id
	if eylem == "tut" and _oyun.komutanlar.tut(_oyun, _oyun.oyuncu_ulkesi) <= 0:
		_ses.cal("hata")
		_arayuz.ileti_goster(Dil.m("Komutan tutmak için %d hazine gerekir.") % roundi(Komutanlar.tutma_bedeli()))
		return
	if _oyun.komutanlar.ata(_oyun, _oyun.oyuncu_ulkesi, bolge_id) > 0:
		_ses.cal("onay")
	_kaynaklari_guncelle()
	_bolgeyi_sec(bolge_id)


func _terhis_istendi() -> void:
	if _secili_birlikler.is_empty():
		return
	var sayi: int = _oyun.terhis_et(_secili_birlikler)
	_ses.cal("onay")
	_arayuz.ileti_goster(Dil.adet("%d tümen terhis edildi.", sayi))
	_bolgeyi_sec("")
	_kaynaklari_guncelle()


## Oyuncu zafer kazanınca (kıtasının %60'ı kendisinin olunca) çağrılır. Önemli bir olay
## olduğu için oyun durur; oyuncu "Kapat"tan sonra "Devam"a basarak sürdürebilir.
func _oyun_kazanildi() -> void:
	_arayuz.zaferi_goster(_oyun_ozeti(), _oyun.zafer_orani(), _oyun.sefer != "")
	_ses.cal("zafer")
	Zaman.durdur()


## Oyuncuya bir ülke olayı geldi (bkz. Kararlar): oyun durur, kart gösterilir. Oyuncu ülkesini
## yapay zekâ yönetiyorsa ilk seçenek kendiliğinden seçilir.
func _karar_geldi() -> void:
	if _oyun.yz_oyuncuyu_yonetsin:
		_karar_secildi(0)
		return
	Zaman.durdur()
	_ses.cal("gorev")
	Titresim.titret(Titresim.KISA)
	_arayuz.karari_goster(_oyun.kararlar.ozet(_oyun))


func _karar_secildi(sira: int) -> void:
	var ozet: Dictionary = _oyun.kararlar.ozet(_oyun)
	if ozet.is_empty():
		return
	var ad: String = str((ozet["secenekler"] as Array)[sira]["ad"])
	var etki: String = _oyun.kararlar.sec(_oyun, sira)
	_ses.cal("onay")
	_arayuz.ileti_goster(Dil.m("Karar: %s%s") % [ad, " — " + etki if etki != "" else ""])
	_kaynaklari_guncelle()
	if _ertelenen_mucadele_yildizi >= 0:
		_mucadele_sonucunu_goster(_ertelenen_mucadele_yildizi)


## Özetteki "Tekrarı izle" (TASARIM 12b): oyun durur, arayüz ve haritanın üst katmanları gizlenir,
## dünya görünür ve tekrar baştan oynar. Oyun durumuna dokunulmaz.
func _tekrar_istendi() -> void:
	Zaman.durdur()
	_arayuz.siralamayi_kapat()
	_bolgeyi_sec("")
	if not _tekrar.baslat(Zaman.toplam_saat):
		_arayuz.ileti_goster(tr("Bu kayıtta tekrar yok."))
		return
	_arayuz.visible = false
	_harita.tekrar_modu(true)
	_kamera.dunyayi_goster()
	OS.low_processor_usage_mode = false


## Ülke seçiminde "Haritayı düzenle" (TASARIM 5f): arayüz gizlenir, düzenleme çubuğu açılır.
func _duzenlemeyi_ac() -> void:
	if _oyun.oyuncu_secildi_mi():
		return
	_bolgeyi_sec("")
	_duzenleniyor = true
	_firca_seciliyor = false
	if _firca == "" and _oyun.dunya.ulkeler.has(HaritaDuzeni.ID):
		_firca = HaritaDuzeni.ID
	_arayuz.visible = false
	_duzenleyici.paneli_doldur(_oyun.duzen.ozel)
	_duzenleyici.show()
	_duzenleyici_cubugunu_guncelle()


func _duzenlemeyi_kapat() -> void:
	_duzenleniyor = false
	_firca_seciliyor = false
	_oyun.duzen.bitir(_oyun)
	if not _oyun.dunya.ulkeler.has(_firca):
		_firca = ""
	_duzenleyici.hide()
	_arayuz.visible = true
	_harita.yenile()
	_harita.birlikleri_yenile()


func _serbest_mod_acik() -> bool:
	return Magaza.acik_mi("ozellik", "serbest_mod")


func _kendi_ulken_tanimlandi(ad: String, renk: Color, bayrak: Dictionary) -> void:
	_oyun.duzen.ozel_ulkeyi_tanimla(_oyun, ad, renk, bayrak)
	Bayraklar.unut(HaritaDuzeni.ID)
	_firca = HaritaDuzeni.ID
	_firca_seciliyor = false
	_duzenleme_degisti()


func _firca_sec_basildi() -> void:
	if not _serbest_mod_acik():
		_duzenleyici.mesaj_goster(tr("Başka ülkelerin sınırlarını değiştirmek serbest modla açılır (Ana menü → Mağaza)."))
		return
	_firca_seciliyor = true
	_duzenleyici.firca_seciliyor()


func _duzenlenen_bolgeye_dokunuldu(bolge_id: String) -> void:
	if _firca_seciliyor:
		_firca = _oyun.dunya.bolgeler[bolge_id].sahip
		_firca_seciliyor = false
		_duzenleyici_cubugunu_guncelle()
		return
	var neden: String = _oyun.duzen.boya(_oyun, bolge_id, _firca, _serbest_mod_acik())
	if neden != "":
		_duzenleyici.mesaj_goster(tr(neden))
		return
	_ses.cal("emir")
	_duzenleme_degisti()


func _duzenleme_degisti() -> void:
	_harita.yenile()
	_harita.birlikleri_yenile()
	_duzenleyici_cubugunu_guncelle()


func _duzenleyici_cubugunu_guncelle() -> void:
	var ulke: Ulke = _oyun.dunya.ulkeler.get(_firca)
	_duzenleyici.firca_goster(ulke, _oyun.dunya.ulkenin_bolge_sayisi(_firca) if ulke != null else 0)
	_duzenleyici.dugmeleri_ayarla(_serbest_mod_acik(), _oyun.duzen.geri_alinabilir_mi())


func _tekrar_kapandi() -> void:
	_harita.tekrar_modu(false)
	_arayuz.visible = true
	_guc_modunu_guncelle()


## Özet ekranının verisi (bkz. Tarihce.ozet, OzetGorunumu.goster).
func _oyun_ozeti() -> Dictionary:
	var ozet: Dictionary = _oyun.tarihce.ozet(_oyun, Zaman.toplam_saat)
	ozet["tekrar_var"] = _oyun.tekrar.var_mi()
	ozet["ulke"] = _oyun.dunya.ulkeler[_oyun.oyuncu_ulkesi].ad if _oyun.oyuncu_secildi_mi() else ""
	ozet["ilk_tarih"] = Zaman.gun_metni(int(ozet["ilk"]["saat"]))
	ozet["son_tarih"] = Zaman.gun_metni(int(ozet["son"]["saat"]))
	return ozet


## Haber panelinin listesi: tarihi yazılmış, oyuncunun çevresinden olup olmadığı işaretli.
func _haber_ozeti() -> Array:
	var cevre: Dictionary[String, bool] = Haberler.cevre_ulkeleri(_oyun)
	var sonuc: Array = []
	for haber: Dictionary in _oyun.haberler.liste:
		var yakin: bool = (haber["ulkeler"] as Array).is_empty()
		for ulke_id: Variant in (haber["ulkeler"] as Array):
			yakin = yakin or cevre.has(str(ulke_id))
		sonuc.append({"tur": haber["tur"], "metin": haber["metin"], "bolge": haber["bolge"],
			"tarih": Zaman.gun_metni(int(haber["saat"])), "yakin": yakin})
	return sonuc


## Oyuncunun ülkesi teslim olunca çağrılır.
func _oyun_kaybedildi() -> void:
	# Mücadele teslimle az önce bittiyse sonucu zaten gösterildi.
	if _mucadele_sonucu_saati == Zaman.toplam_saat:
		return
	_arayuz.kaybi_goster(_oyun_ozeti())
	_ses.cal("kaybetme")
	Zaman.durdur()


## Bölge panelinde "Savaş ilan et" onaylandığında çağrılır. Kabul edilirse seçim kaldırılır.
func _savas_istendi(hedef_ulke_id: String) -> void:
	if _oyun.savas_ilan_et(_oyun.oyuncu_ulkesi, hedef_ulke_id, Zaman.toplam_saat):
		_bolgeyi_sec("")


## Bölge panelinde "Barış teklif et" düğmesine basıldığında barış panelini açar (şart "Yok").
func _baris_istendi(hedef_ulke_id: String) -> void:
	if not _oyun.savasta_mi(_oyun.oyuncu_ulkesi, hedef_ulke_id):
		return
	_baris_sarti = Vector2i.ZERO
	_arayuz.barisi_goster(_baris_ozeti(hedef_ulke_id))


## Görev panelinin verisi (bkz. GorevPaneli.goster).
func _gorev_ozeti() -> Dictionary:
	var g: Gorevler = _oyun.gorevler
	var ulke_id: String = _oyun.oyuncu_ulkesi
	var liste: Array = []
	for gorev: Dictionary in g.aktif:
		var sablon: Dictionary = g.sablonlar[gorev["id"]]
		var olcu: String = sablon["olcu"]
		var simdi: float = Gorevler.olc(_oyun, ulke_id, olcu)
		var baslangic: float = float(gorev["baslangic"])
		var hedef: float = float(gorev["hedef"])
		var hedef_metni: String = Bicim.tutar(hedef) if olcu == "hazine" else str(roundi(hedef))
		liste.append({
			"ad": sablon["ad"], "aciklama": str(sablon["aciklama"]) % hedef_metni,
			"simdi": Bicim.tutar(simdi) if olcu == "hazine" else str(roundi(simdi)), "hedef": hedef_metni,
			"oran": (simdi - baslangic) / maxf(0.001, hedef - baslangic), "odul": g.odul_metni(sablon),
		})
	return {"gorevler": liste, "tamamlanan": g.tamamlanan}


## Yeni açılan başarımları bildirir (her gün başında ve zaferde).
func _basarimlari_denetle() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	for t: Dictionary in Basarimlar.denetle(_oyun):
		_ses.cal("basarim")
		_arayuz.ileti_goster(Dil.m("Başarım açıldı: %s — %s") % [t["ad"], t["aciklama"]])


## Barış panelinin verisi (bkz. BarisPaneli.goster); şart `_baris_sarti`'ndan.
func _baris_ozeti(ulke_id: String) -> Dictionary:
	var b: Baris = _oyun.baris
	var kukla: bool = _baris_sarti.x == BarisPaneli.KUKLA_TAZMINATI
	var sart: Dictionary = b.sart_ozeti(_oyun, _oyun.oyuncu_ulkesi, ulke_id, 0 if kukla else _baris_sarti.x, _baris_sarti.y,
			Zaman.toplam_saat, kukla)
	# Panel, oyuncunun seçtiği (gerçekte devredilebilenden büyük olabilen) bölge sayısını gösterir.
	sart["bolge"] = _baris_sarti.y
	var adlar: Array[String] = []
	for bolge_id: String in (sart["bolgeler"] as Array):
		adlar.append(_oyun.dunya.bolgeler[bolge_id].ad)
	return {"ulke": _oyun.dunya.ulkeler[ulke_id], "sart": sart, "bolge_adlari": adlar,
			"tazminat_adimi": b.tazminat_adimi, "azami_tazminat": b.azami_tazminat, "azami_bolge": b.azami_bolge,
			"kukla_payi": _oyun.diplomasi.kukla_gelir_payi}


## Barış paneli açıksa güncel puanla yeniler; savaş bittiyse kapatır.
func _baris_panelini_yenile() -> void:
	var ulke_id: String = _arayuz.baris_ulkesi()
	if ulke_id == "" or not _oyun.oyuncu_secildi_mi():
		return
	if not _oyun.savasta_mi(_oyun.oyuncu_ulkesi, ulke_id):
		_arayuz.baris_panelini_kapat()
		return
	_arayuz.barisi_goster(_baris_ozeti(ulke_id))


## Barış panelinde "Teklif et": kabul edilirse panel kapanır ve seçim kaldırılır.
func _baris_teklifi_istendi(ulke_id: String, tazminat: int, bolge: int) -> void:
	var kukla: bool = tazminat == BarisPaneli.KUKLA_TAZMINATI
	if _oyun.baris_teklif_et(_oyun.oyuncu_ulkesi, ulke_id, Zaman.toplam_saat, 0 if kukla else tazminat, bolge, kukla):
		_ses.cal("baris")
		_arayuz.ileti_goster(Dil.m("%s barışı kabul etti.") % _oyun.dunya.ulkeler[ulke_id].ad)
		_arayuz.baris_panelini_kapat()
		_bolgeyi_sec("")
	else:
		_ses.cal("hata")
		_arayuz.ileti_goster(Dil.m("%s bu şartları reddetti.") % _oyun.dunya.ulkeler[ulke_id].ad)


## Bölge panelindeki hava satırı ve düğmesi (TASARIM 8f-1): orada görevli kanatlar; müttefik ya da
## savaşılan ülkenin bölgesinde "Hava görevi" / "Kanatları geri çağır".
func _bolge_havasini_yaz(bolge: Bolge) -> void:
	if bolge == null or not _oyun.oyuncu_secildi_mi():
		_arayuz.bolge_havasini_ayarla("", "", false, false)
		return
	var ben: String = _oyun.oyuncu_ulkesi
	var benim: int = 0
	var yabanci: int = 0
	if _oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id):
		for k: Kanat in _oyun.hava.kanatlar:
			if k.gorev_bolge_id == bolge.id:
				if k.sahip == ben:
					benim += 1
				else:
					yabanci += 1
	var satir: String = ""
	if benim + yabanci > 0:
		satir = Dil.m("Senin %d · başka %d") % [benim, yabanci]
	var hava: HavaKuvvetleri = _oyun.hava
	var hedef_uygun: bool = bolge.sahip != ben and (_oyun.savasta_mi(ben, bolge.sahip)
			or _oyun.diplomasi.muttefik_mi(ben, bolge.sahip))
	var bostaki: int = hava.bostaki_kanatlar(ben).size()
	if benim > 0:
		_arayuz.bolge_havasini_ayarla(satir, "Kanatları\ngeri çağır", true, true)
	elif hedef_uygun and bostaki > 0:
		var menzilde: bool = hava.menzilde_mi(_oyun, ben, bolge.id)
		_arayuz.bolge_havasini_ayarla(satir, Dil.m("Hava görevi\n(%d boşta)") % bostaki if menzilde else "Menzil\ndışında",
				menzilde, false)
	else:
		_arayuz.bolge_havasini_ayarla(satir, "", false, false)


## "Hava görevi" ya da "Kanatları geri çağır" basıldı.
func _hava_istendi(geri: bool) -> void:
	if _secili_bolge_id == "":
		return
	var ben: String = _oyun.oyuncu_ulkesi
	if geri:
		_oyun.hava.geri_cagir(_oyun, ben, _secili_bolge_id)
		_ses.cal("onay")
	elif _oyun.hava.gorev_ver(_oyun, ben, _secili_bolge_id):
		_ses.cal("emir")
	else:
		_ses.cal("hata")
	_bolge_havasini_yaz(_oyun.dunya.bolgeler.get(_secili_bolge_id))


## Kanatlar değişti: haritadaki uçak işaretleri ve açık bölge panelinin hava kısmı yenilenir.
func _kanatlar_degisti() -> void:
	_harita.isyanlari_yenile()
	if _secili_bolge_id != "" and _secili_birlikler.is_empty():
		_bolge_havasini_yaz(_oyun.dunya.bolgeler.get(_secili_bolge_id))


## İsyan çıktı, bastırıldı ya da bölge koptu: haritadaki işaretler yenilenir.
func _isyan_degisti() -> void:
	_harita.isyanlari_yenile()


## Birlik kartındaki "Yarısını ayır" düğmesine basıldığında çağrılır. Ayrılan yarı sonraki
## hedef seçiminde yürütülür; panel yeni (küçülmüş) seçimi gösterir.
func _yarisini_ayir_istendi() -> void:
	if _secili_birlikler.is_empty():
		return
	var bolge_id: String = _secili_birlikler[0].bolge_id
	var ayrilan: Array[Birlik] = _oyun.yariya_ayir(_secili_birlikler)
	if ayrilan.is_empty():
		return
	_secili_birlikler = ayrilan
	var bolge: Bolge = _oyun.dunya.bolgeler[bolge_id]
	_arayuz.birligi_goster(bolge, _secili_birlikler, _oyun.dunya.ulkeler[_oyun.oyuncu_ulkesi],
			_oyun.komutan_durumu(_secili_birlikler))


## Oyuncu ülkesini seçti: ülke işaretlenir, kamera oraya kayar, zaman düğmeleri açılır.
func _oyuncu_secildi(ulke_id: String) -> void:
	_fiyatlari_guncelle()
	var ulke: Ulke = _oyun.dunya.ulkeler[ulke_id]
	_bolgeyi_sec("")
	_harita.oyuncuyu_ayarla(ulke_id)
	_arayuz.oyuncuyu_goster(ulke)
	_rehberi_goster()
	_oyuncu_ortaklari = []
	for a: Dictionary in _oyun.ticaret.ulkenin_anlasmalari(ulke_id):
		_oyuncu_ortaklari.append(a["b"] if a["a"] == ulke_id else a["a"])
	for t: Dictionary in _oyun.ticaret.teklifler:
		if t["kime"] == ulke_id:
			_ticaret_teklifi_geldi(t["kimden"])
	for t: Dictionary in _oyun.diplomasi.teklifler:
		if t["kime"] == ulke_id:
			_diplomasi_teklifi_geldi(t["kimden"], t["tur"])
	_kaynaklari_guncelle()
	_uretimi_guncelle()
	_harita.isgalleri_yenile(Zaman.toplam_saat)
	_kamera.odaklan(ulke.anakara_kutusu)
	Zaman.kilidi_ac()


## Fabrika, tümen ve araştırma fiyat ve sürelerini yeniden yazar: ülke bonusu, politika ve özgün binalar
## değiştirebilir. Bölge seçilince, tümen sıralanınca, politika değişince ve teknoloji paneli açılınca çağrılır.
func _fiyatlari_guncelle() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	var ulke_id: String = _oyun.oyuncu_ulkesi
	InsaDugmeleri.maliyetleri_ayarla(_oyun.fabrika_maliyeti(ulke_id), _oyun.tahkimat_azami_seviye())
	var tumenler: Dictionary = {}
	for tur: String in BirlikTurleri.SIRA + [Ozgun.SECIM]:
		tumenler[tur] = {"fiyat": _oyun.tumen_maliyeti(tur, ulke_id), "sure": _oyun.tumen_suresi(tur, ulke_id)}
	tumenler[Ozgun.SECIM]["sayi"] = Ozgun.sayi(_oyun, ulke_id)
	tumenler[Ozgun.SECIM]["sinir"] = Ozgun.sinir(_oyun, ulke_id)
	_arayuz.oyuncu_fiyatlarini_ayarla(tumenler, _oyun.arastirma_sure_carpani(ulke_id))


## Üst çubuktaki üretim göstergesini oyuncunun inşa kuyruğunun önündeki işle günceller
## (her saat ve kuyruk her değiştiğinde çağrılır; bkz. _ready()'deki bağlamalar).
func _uretimi_guncelle() -> void:
	if not _oyun.oyuncu_secildi_mi():
		return
	_arayuz.uretimi_goster(_oyun.onde_ki_is(_oyun.oyuncu_ulkesi),
			_oyun.kuyruktaki_is_sayisi(_oyun.oyuncu_ulkesi))


## Komut satırında "--ekran-goruntusu <dosya>" verildiyse harita yerleştikten sonra
## ekranı PNG olarak kaydeder ve oyunu kapatır. Görsel değişikliklerden sonra sınamak içindir.
func _ekran_goruntusu_istendiyse_kaydet() -> void:
	var argumanlar: PackedStringArray = OS.get_cmdline_user_args()
	var sira: int = argumanlar.find(EKRAN_GORUNTUSU_BAYRAGI)
	if sira == -1:
		return
	var yol: String = argumanlar[sira + 1] if sira + 1 < argumanlar.size() else "user://ekran_goruntusu.png"
	await get_tree().create_timer(EKRAN_GORUNTUSU_BEKLEME_SANIYE).timeout
	var goruntu: Image = get_viewport().get_texture().get_image()
	var hata: Error = goruntu.save_png(yol)
	if hata == OK:
		print("Ekran görüntüsü kaydedildi: %s" % yol)
	else:
		push_error("Ekran görüntüsü kaydedilemedi (hata %d): %s" % [hata, yol])
	get_tree().quit()
