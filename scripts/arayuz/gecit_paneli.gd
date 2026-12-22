class_name GecitPaneli
extends AltPanel
## Alt sayfa: Ticaret modunda haritadaki bir geçide dokununca açılır (STIL.md). Başlıkta geçidin adı ve
## durumu (açık / kapalı), kontrol eden ülkelerin bayrakları; altında kontrol edenler, bağladığı
## denizler, geçen rota sayısı ve günlük geçiş ücreti. Yalnızca gösterir; veriyi main.gd hazırlar.

const KUCUK_BAYRAK: float = 36.0

var _kontrol: IstatistikKarosu = null
var _rotalar: IstatistikKarosu = null
var _gelir: IstatistikKarosu = null
var _havzalar: IstatistikKarosu = null


func _ready() -> void:
	var karolar: HFlowContainer = karo_akisi()
	bilgi.add_child(karolar)
	_kontrol = IstatistikKarosu.new("diplomasi", "Kontrol eden", 320.0)
	_havzalar = IstatistikKarosu.new("gecit", "Bağladığı denizler", 340.0)
	_rotalar = IstatistikKarosu.new("ticaret", "Geçen ticaret rotası", 260.0)
	_gelir = IstatistikKarosu.new("para", "Günlük geçiş ücreti", 260.0)
	for karo: IstatistikKarosu in [_kontrol, _havzalar, _rotalar, _gelir]:
		karolar.add_child(karo)
	eylemler.hide()


## `ozet`: {"ad": String, "sahipler": Array[Ulke], "havzalar": Array[String], "rota": int,
## "gelir": float, "kapali_gun": int (olayla kapalıysa kalan gün, değilse 0)}. Boş verilirse gizlenir.
func goster(ozet: Dictionary) -> void:
	if ozet.is_empty():
		Gecis.kapat(self)
		return
	basligi_yaz(Bilesenler.simge_karosu("gecit", TicaretKatmani.GECIT_RENGI), str(ozet.get("ad", "")), "")
	var kapali_gun: int = int(ozet.get("kapali_gun", 0))
	if kapali_gun > 0:
		rozetler.add_child(Bilesenler.rozet(Dil.adet("Kapalı: %d gün", kapali_gun), ArayuzTemasi.TEHLIKE))
	else:
		rozetler.add_child(Bilesenler.rozet("Açık", ArayuzTemasi.BASARI))
	var adlar: PackedStringArray = PackedStringArray()
	for ulke: Ulke in (ozet.get("sahipler", []) as Array):
		rozetler.add_child(Bayraklar.dugum(ulke, KUCUK_BAYRAK))
		adlar.append(tr(ulke.ad))
	_kontrol.deger_ayarla(", ".join(adlar) if not adlar.is_empty() else Dil.m("yok"))
	_havzalar.deger_ayarla(" – ".join(PackedStringArray((ozet.get("havzalar", []) as Array).map(
			func(havza: Variant) -> String: return Dil.m(str(havza))))))
	_rotalar.deger_ayarla(str(int(ozet.get("rota", 0))))
	var gelir: float = float(ozet.get("gelir", 0.0))
	_gelir.deger_ayarla(Dil.m("+%s/gün") % Bicim.tutar(gelir), ArayuzTemasi.BASARI if gelir > 0.0 else ArayuzTemasi.SOLUK_YAZI)
	Gecis.ac_gizliyse(self, Gecis.Hareket.ALTTAN)
