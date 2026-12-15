class_name MuzikYoneticisi
extends Node
## Arka plan müziği (TASARIM.md 10d): menü, barış ve savaş parçaları (tools/muzik_uret.py ile
## sentezlenir, music/ klasöründedir; içe aktarmada döngülüdür). Parça değişince iki çalar
## arasında GECIS_SN saniyede yumuşak geçiş yapılır. Düzey her karede ayarlardan okunur:
## müzik kapalıysa ya da "Sessiz" açıksa susar.

## Parça -> dosya adı; klasörü seçili ses paketinden gelir (bkz. SesPaketleri).
const PARCALAR: Dictionary[String, String] = {
	"menu": "menu.wav",
	"baris": "baris.wav",
	"savas": "savas.wav",
}
## Müzik düzeyi, ses düzeyinin bu katıdır (efektlerin altında kalsın).
const MUZIK_ORANI: float = 0.5
const GECIS_SN: float = 2.0
## Bu düzeyin altı sessiz sayılır (linear_to_db(0) eksi sonsuzdur).
const EN_KUCUK_DUZEY: float = 0.0001

var _calarlar: Array[AudioStreamPlayer] = []
## Şu an duyulan (ya da duyulmaya başlayan) çaların sırası.
var _etkin: int = 0
var _parca: String = ""
## 0'dan 1'e: yeni parçanın girişi, eskisinin çıkışı.
var _gecis: float = 1.0


func _ready() -> void:
	for i: int in 2:
		var calar: AudioStreamPlayer = AudioStreamPlayer.new()
		calar.volume_db = linear_to_db(EN_KUCUK_DUZEY)
		add_child(calar)
		_calarlar.append(calar)


## Uygulama kapanırken ya da sahne yenilenirken çalan parça durur (ses kaynağı açıkta kalmasın).
func _exit_tree() -> void:
	for calar: AudioStreamPlayer in _calarlar:
		calar.stop()
		calar.stream = null


## Verilen parçaya geçer (zaten çalıyorsa bir şey yapmaz).
func cal(ad: String) -> void:
	if ad == _parca or not PARCALAR.has(ad):
		return
	var akis: AudioStream = load(SesPaketleri.yol("muzik", PARCALAR[ad]))
	if akis == null:
		return
	_parca = ad
	_etkin = 1 - _etkin
	var yeni: AudioStreamPlayer = _calarlar[_etkin]
	yeni.stream = akis
	yeni.volume_db = linear_to_db(EN_KUCUK_DUZEY)
	yeni.play()
	# Animasyonlar azaltılmışsa geçiş anında olur.
	_gecis = 1.0 if Ayarlar.animasyonlar_azaltilmis else 0.0


## Ses paketi değişti: çalan parça yeni paketten (yumuşak geçişle) sürer.
func paketi_uygula() -> void:
	var parca: String = _parca
	_parca = ""
	if parca != "":
		cal(parca)


func calan_parca() -> String:
	return _parca


func _process(delta: float) -> void:
	if _calarlar.is_empty():
		return
	_gecis = minf(1.0, _gecis + delta / GECIS_SN)
	var duzey: float = 0.0 if Ayarlar.sessiz or not Ayarlar.muzik_acik else Ayarlar.ses_duzeyi * MUZIK_ORANI
	var yeni: AudioStreamPlayer = _calarlar[_etkin]
	var eski: AudioStreamPlayer = _calarlar[1 - _etkin]
	yeni.volume_db = linear_to_db(maxf(EN_KUCUK_DUZEY, duzey * _gecis))
	if eski.playing:
		if _gecis >= 1.0:
			eski.stop()
		else:
			eski.volume_db = linear_to_db(maxf(EN_KUCUK_DUZEY, duzey * (1.0 - _gecis)))
