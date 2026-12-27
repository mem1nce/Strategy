class_name GooglePlayOdeme
extends Odeme
## Google Play ödemesi (TASARIM.md 10e-2): GodotGooglePlayBilling eklentisi (addons/) üzerinden. Sahipliğin
## asıl kaynağı Google Play'dir: her bağlantıda tazelenir (yeni telefon, iade, sonradan onaylanan ödeme);
## internet yokken cihazdaki son bilinen sahiplik geçerlidir.

const EKLENTI: String = "GodotGooglePlayBilling"
## Eklentideki BillingClient sayıları.
const YANIT_TAMAM: int = 0
const YANIT_IPTAL: int = 1
const YANIT_ZATEN_VAR: int = 7
const TEK_SEFERLIK: int = 0
const ODENDI: int = 1
const BEKLIYOR: int = 2

## BillingClient ya da sınamadaki taklidi.
var _istemci: Object = null
var _fiyatlar: Dictionary[String, String] = {}
var _baglaniyor: bool = false
## Google Play penceresi açık olan ürün.
var _istenen: String = ""
var _geri_yukleniyor: bool = false


func _init(istemci: Object = null) -> void:
	_istemci = istemci if istemci != null else BillingClient.new()
	_istemci.connect("connected", _baglandi)
	_istemci.connect("disconnected", _koptu)
	_istemci.connect("connect_error", func(_kod: int, _ileti: String) -> void: _koptu())
	_istemci.connect("query_product_details_response", _urunler_geldi)
	_istemci.connect("query_purchases_response", _sahiplik_geldi)
	_istemci.connect("on_purchase_updated", _satin_alim_geldi)
	tazele()


## Eklenti bu derlemede var mı? (Yalnızca Gradle ile derlenen Android paketinde olur.)
static func var_mi() -> bool:
	return Engine.has_singleton(EKLENTI)


func hazir_mi() -> bool:
	return bool(_istemci.call("is_ready")) and not _fiyatlar.is_empty()


func fiyat(urun_id: String) -> String:
	return _fiyatlar.get(urun_id, "")


func satin_al(urun_id: String) -> void:
	if not hazir_mi() or fiyat(urun_id) == "" or _istenen != "":
		tazele()
		sonuc.emit(urun_id, Durum.HATA)
		return
	_istenen = urun_id
	var yanit: Dictionary = _istemci.call("purchase", urun_id)
	if int(yanit.get("response_code", -1)) != YANIT_TAMAM:
		_sonuclandir(_durum(int(yanit.get("response_code", -1))))


## Bağlantı yoksa bağlanır; varsa fiyatları ve sahipliği Google Play'den yeniden okur.
func tazele() -> void:
	if bool(_istemci.call("is_ready")):
		_baglandi()
	elif not _baglaniyor:
		_baglaniyor = true
		_istemci.call("start_connection")


func geri_yukle() -> void:
	_geri_yukleniyor = true
	tazele()


func _baglandi() -> void:
	_baglaniyor = false
	if _fiyatlar.is_empty():
		var idler: PackedStringArray = []
		for u: Dictionary in Magaza.urunler():
			idler.append(str(u["id"]))
		_istemci.call("query_product_details", idler, TEK_SEFERLIK)
	_istemci.call("query_purchases", TEK_SEFERLIK)


func _koptu() -> void:
	_baglaniyor = false
	if _istenen != "":
		_sonuclandir(Durum.HATA)
	if _geri_yukleniyor:
		_geri_yukleniyor = false
		geri_yuklenemedi.emit()
	degisti.emit()


func _urunler_geldi(yanit: Dictionary) -> void:
	if int(yanit.get("response_code", -1)) != YANIT_TAMAM:
		return
	for urun: Variant in _liste(yanit, "product_details"):
		var teklifler: Array = _liste(urun, "one_time_purchase_offer_details_list")
		if not teklifler.is_empty():
			_fiyatlar[str(urun["product_id"])] = str(teklifler[0].get("formatted_price", ""))
	degisti.emit()


## Google Play'deki bütün satın alımlar: cihazdaki sahiplik buna eşitlenir (iade edilen ürün düşer).
func _sahiplik_geldi(yanit: Dictionary) -> void:
	var tamam: bool = int(yanit.get("response_code", -1)) == YANIT_TAMAM
	if tamam:
		var idler: Array[String] = []
		for alim: Variant in _liste(yanit, "purchases"):
			if int(alim.get("purchase_state", 0)) == ODENDI:
				idler.append_array(_urun_idleri(alim))
				_onayla(alim)
		Magaza.sahipligi_esitle(idler)
	if _istenen != "" and Magaza.sahip_mi(_istenen):
		_sonuclandir(Durum.TAMAM)
	if _geri_yukleniyor:
		_geri_yukleniyor = false
		if tamam:
			geri_yuklendi.emit(Magaza.sahip_olunanlar.size())
		else:
			geri_yuklenemedi.emit()
	degisti.emit()


func _satin_alim_geldi(yanit: Dictionary) -> void:
	var kod: int = int(yanit.get("response_code", -1))
	if kod == YANIT_ZATEN_VAR:
		# Başka bir cihazda alınmış: sahiplik okununca sonuçlanır.
		_istemci.call("query_purchases", TEK_SEFERLIK)
		return
	if kod != YANIT_TAMAM:
		_sonuclandir(_durum(kod))
		return
	var bekleyen: bool = false
	for alim: Variant in _liste(yanit, "purchases"):
		if int(alim.get("purchase_state", 0)) == ODENDI:
			for id: String in _urun_idleri(alim):
				Magaza.sahiplik_ver(id)
			_onayla(alim)
		elif int(alim.get("purchase_state", 0)) == BEKLIYOR:
			bekleyen = true
	if _istenen != "":
		_sonuclandir(Durum.TAMAM if Magaza.sahip_mi(_istenen) else (Durum.BEKLIYOR if bekleyen else Durum.HATA))
	else:
		degisti.emit()


## Onaylanmayan satın alım üç gün sonra Google tarafından iade edilir. Onay ulaşmazsa bir sonraki
## tazelemede yeniden denenir.
func _onayla(alim: Dictionary) -> void:
	if not bool(alim.get("is_acknowledged", false)):
		_istemci.call("acknowledge_purchase", str(alim.get("purchase_token", "")))


func _sonuclandir(durum: Durum) -> void:
	var urun_id: String = _istenen
	_istenen = ""
	sonuc.emit(urun_id, durum)


static func _durum(kod: int) -> Durum:
	return Durum.IPTAL if kod == YANIT_IPTAL else Durum.HATA


static func _urun_idleri(alim: Dictionary) -> Array[String]:
	var sonuc_: Array[String] = []
	for id: Variant in _liste(alim, "product_ids"):
		sonuc_.append(str(id))
	return sonuc_


## Eklenti boş listeyi null, dolu listeyi Array ya da PackedStringArray olarak verir.
static func _liste(sozluk: Dictionary, anahtar: String) -> Array:
	var deger: Variant = sozluk.get(anahtar)
	return [] if deger == null else Array(deger)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and _istemci is Node and is_instance_valid(_istemci):
		(_istemci as Node).free()
