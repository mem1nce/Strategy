extends RefCounted
## Google Play ödemesi (TASARIM.md 10e-2): satın alım, onay, iptal, bekleyen ödeme, iade ve geri yükleme.
## Gerçek eklenti yerine aynı sinyalleri veren bir taklit kullanılır.


class Taklit:
	extends RefCounted
	signal connected
	signal disconnected
	signal connect_error(kod: int, ileti: String)
	signal query_product_details_response(yanit: Dictionary)
	signal query_purchases_response(yanit: Dictionary)
	signal on_purchase_updated(yanit: Dictionary)
	var bagli: bool = false
	var internet: bool = true
	## Google hesabındaki satın alımlar.
	var alimlar: Array = []
	var onaylananlar: Array[String] = []
	## purchase() çağrısının sonucu: "tamam", "iptal", "bekliyor", "zaten".
	var senaryo: String = "tamam"

	func is_ready() -> bool:
		return bagli

	func start_connection() -> void:
		bagli = internet
		if internet:
			connected.emit()
		else:
			connect_error.emit(2, "bağlantı yok")

	func query_product_details(idler: PackedStringArray, _tur: int) -> void:
		var liste: Array = []
		for id: String in idler:
			liste.append({"product_id": id, "one_time_purchase_offer_details_list": [{"formatted_price": "₺49,99"}]})
		query_product_details_response.emit({"response_code": 0, "product_details": liste})

	func query_purchases(_tur: int) -> void:
		query_purchases_response.emit({"response_code": 0 if internet else 2, "purchases": alimlar.duplicate(true)})

	func alim(id: String, durum: int = 1) -> Dictionary:
		return {"product_ids": PackedStringArray([id]), "purchase_state": durum, "is_acknowledged": false, "purchase_token": "t_" + id}

	func purchase(id: String) -> Dictionary:
		match senaryo:
			"iptal":
				on_purchase_updated.emit({"response_code": 1})
			"zaten":
				on_purchase_updated.emit({"response_code": 7})
			"bekliyor":
				on_purchase_updated.emit({"response_code": 0, "purchases": [alim(id, 2)]})
			"tamam":
				alimlar.append(alim(id))
				on_purchase_updated.emit({"response_code": 0, "purchases": [alim(id)]})
		return {"response_code": 0}

	func acknowledge_purchase(anahtar: String) -> void:
		onaylananlar.append(anahtar)
		for a: Dictionary in alimlar:
			if a["purchase_token"] == anahtar:
				a["is_acknowledged"] = true


var _taklit: Taklit = null
var _sonuclar: Array[int] = []


func _kur(internet: bool = true) -> GooglePlayOdeme:
	Magaza.sahip_olunanlar = {}
	Magaza.kaydet()
	_sonuclar = []
	_taklit = Taklit.new()
	_taklit.internet = internet
	var odeme: GooglePlayOdeme = GooglePlayOdeme.new(_taklit)
	odeme.sonuc.connect(func(_id: String, durum: Odeme.Durum) -> void: _sonuclar.append(durum))
	return odeme


func _birak(hata: String) -> String:
	Magaza.sahip_olunanlar = {}
	Magaza.kaydet()
	return hata


func sina_satin_alim_verilir_ve_onaylanir() -> String:
	var odeme: GooglePlayOdeme = _kur()
	if not odeme.hazir_mi() or odeme.fiyat("tam_surum") != "₺49,99":
		return _birak("Bağlanınca fiyatlar Google Play'den gelmeli.")
	odeme.satin_al("tam_surum")
	if not Magaza.premium_mu() or _sonuclar != [Odeme.Durum.TAMAM]:
		return _birak("Ödenen ürün verilmeli: %s" % str(_sonuclar))
	if _taklit.onaylananlar != ["t_tam_surum"]:
		return _birak("Satın alım bir kez onaylanmalı (yoksa Google iade eder): %s" % str(_taklit.onaylananlar))
	odeme.tazele()
	return _birak("" if _taklit.onaylananlar.size() == 1 and Magaza.premium_mu() else "Onaylanan alım yeniden onaylanmamalı.")


func sina_iptal_ve_bekleyen_odeme_urun_vermez() -> String:
	var odeme: GooglePlayOdeme = _kur()
	_taklit.senaryo = "iptal"
	odeme.satin_al("tema_paketi")
	_taklit.senaryo = "bekliyor"
	odeme.satin_al("tema_paketi")
	if _sonuclar != [Odeme.Durum.IPTAL, Odeme.Durum.BEKLIYOR] or Magaza.sahip_mi("tema_paketi") or not _taklit.onaylananlar.is_empty():
		return _birak("İptal ya da bekleyen ödeme ürün vermemeli: %s" % str(_sonuclar))
	# Ödeme sonradan tamamlanır: oyun ön plana dönünce açılır.
	_taklit.alimlar.append(_taklit.alim("tema_paketi"))
	odeme.tazele()
	return _birak("" if Magaza.sahip_mi("tema_paketi") and _taklit.onaylananlar.size() == 1 else "Tamamlanan ödeme tazelemede açılmalı.")


func sina_iade_edilen_urun_duser() -> String:
	var odeme: GooglePlayOdeme = _kur()
	odeme.satin_al("ordu_gorunumleri")
	_taklit.alimlar.clear()
	odeme.tazele()
	return _birak("İade edilen ürün düşmeli." if Magaza.sahip_mi("ordu_gorunumleri") else "")


func sina_internetsiz_sahiplik_korunur() -> String:
	var odeme: GooglePlayOdeme = _kur(false)
	Magaza.sahiplik_ver("tam_surum")
	var geri_yuklenemedi: Array[bool] = [false]
	odeme.geri_yuklenemedi.connect(func() -> void: geri_yuklenemedi[0] = true)
	odeme.geri_yukle()
	odeme.satin_al("tema_paketi")
	if odeme.hazir_mi() or not Magaza.premium_mu() or not geri_yuklenemedi[0] or _sonuclar != [Odeme.Durum.HATA]:
		return _birak("İnternetsiz sahiplik korunmalı, satın alma ve geri yükleme hata vermeli.")
	return _birak("")


func sina_zaten_alinmis_urun_geri_gelir() -> String:
	var odeme: GooglePlayOdeme = _kur()
	_taklit.alimlar.append(_taklit.alim("tam_surum"))
	_taklit.senaryo = "zaten"
	odeme.satin_al("tam_surum")
	return _birak("" if Magaza.premium_mu() and _sonuclar == [Odeme.Durum.TAMAM] else "Başka cihazda alınan ürün geri gelmeli: %s" % str(_sonuclar))


func sina_geri_yukleme_sayiyi_bildirir() -> String:
	var odeme: GooglePlayOdeme = _kur()
	_taklit.alimlar = [_taklit.alim("tema_paketi"), _taklit.alim("serbest_mod"), _taklit.alim("bilinmeyen_urun")]
	var sayi: Array[int] = [-1]
	odeme.geri_yuklendi.connect(func(n: int) -> void: sayi[0] = n)
	odeme.geri_yukle()
	return _birak("" if sayi[0] == 2 else "İki bilinen ürün geri yüklenmeli: %d" % sayi[0])
