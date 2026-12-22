class_name FiloPaneli
extends AltPanel
## Alt sayfa: haritada oyuncunun filo kartına dokununca açılır (TASARIM.md 8b, STIL.md). Bayraklı
## başlık (kıyı bölgesinin adı, filo sayısı rozeti, ipucu), güç karosu, "Yarısını ayır" ve "Terhis et"
## (onaylı). Kart açıkken bir kıyı bölgesine dokunmak gitme emridir (bkz. main.gd).

signal yarisini_ayir_basildi
signal terhis_onaylandi

var _guc: ProgressBar = null
var _guc_karosu: IstatistikKarosu = null
var _durum: IstatistikKarosu = null
var _terhis_onayi: OnayPenceresi = null
var _gosterilen_sayi: int = 0


func _ready() -> void:
	var karolar: HFlowContainer = karo_akisi()
	bilgi.add_child(karolar)
	_guc_karosu = IstatistikKarosu.new("gemi", "Toplam güç", 260.0)
	karolar.add_child(_guc_karosu)
	_guc = Bilesenler.ilerleme_cubugu(ArayuzTemasi.BASARI, 8.0)
	_guc_karosu.deger.get_parent().add_child(_guc)
	_durum = IstatistikKarosu.new("liman", "Durum", 420.0)
	karolar.add_child(_durum)

	var ayir: EylemDugmesi = EylemDugmesi.new("Yarısını ayır", "ayir")
	ayir.pressed.connect(func() -> void: yarisini_ayir_basildi.emit())
	eylemler.add_child(ayir)
	var terhis: EylemDugmesi = EylemDugmesi.new("Terhis et", "terhis", ArayuzTemasi.TEHLIKE_DUGME)
	terhis.pressed.connect(func() -> void:
		_terhis_onayi.sor(Dil.adet("%d filo terhis edilsin mi?\nBakımları biter, harcanan para geri gelmez.", _gosterilen_sayi)))
	eylemler.add_child(terhis)
	_terhis_onayi = OnayPenceresi.new("Terhis", "Terhis et", true)
	_terhis_onayi.onaylandi.connect(func() -> void: terhis_onaylandi.emit())
	add_child(_terhis_onayi)


## `durum`: kısa bilgi (ör. "Deniz muharebesi sürüyor", "Abluka: Yunanistan"); boşsa filo bekliyordur.
func goster(bolge: Bolge, filolar: Array[Filo], ulke: Ulke, durum: String) -> void:
	basligi_yaz(Bayraklar.dugum(ulke, BAYRAK_YUKSEKLIGI), Dil.m("%s açıkları") % bolge.ad,
			"Gitmek için bir kıyı bölgesine dokun")
	rozetler.add_child(Bilesenler.rozet(Dil.adet("%d filo", filolar.size()), ArayuzTemasi.VURGU))
	_gosterilen_sayi = filolar.size()
	var toplam: float = 0.0
	for filo: Filo in filolar:
		toplam += filo.guc
	_guc.value = clampf(toplam / maxf(filolar.size() * 100.0, 1.0), 0.0, 1.0)
	_guc_karosu.deger_ayarla("%d" % roundi(toplam))
	_durum.deger_ayarla(durum if durum != "" else "Beklemede", ArayuzTemasi.YAZI if durum != "" else ArayuzTemasi.IKINCIL_YAZI)
	Gecis.ac_gizliyse(self, Gecis.Hareket.ALTTAN)
