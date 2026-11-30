extends RefCounted
## Oyun içi rehberin akışı (bkz. Rehber): adımlar, bitiren olaylar, atlama, ayara yazılma.


func sina_adimlar_yuklenir() -> String:
	var rehber: Rehber = Rehber.new()
	if rehber.adimlar.size() < 5:
		return "data/tutorial.json'dan adımlar yüklenmeli (%d)." % rehber.adimlar.size()
	for adim: Dictionary in rehber.adimlar:
		if str(adim.get("baslik", "")) == "" or str(adim.get("metin", "")) == "":
			return "Her adımın başlığı ve metni olmalı: %s" % str(adim)
		if not ResourceLoader.exists("res://art/icons/%s.svg" % str(adim.get("simge", ""))):
			return "Adımın simgesi art/icons altında olmalı: %s" % str(adim.get("simge", ""))
	return ""


func sina_olay_yalnizca_kendi_adimini_bitirir() -> String:
	var rehber: Rehber = Rehber.new()
	rehber.baslat()
	var ilk: String = str(rehber.simdiki().get("bitis", ""))
	if rehber.olay("yanlis_olay") or Ayarlar.rehber_adimi != 0:
		return "Başka bir olay adımı bitirmemeli."
	if not rehber.olay(ilk) or Ayarlar.rehber_adimi != 1:
		return "Adımın kendi olayı onu bitirmeli (%s)." % ilk
	return ""


func sina_son_adimdan_sonra_ve_atlayinca_biter() -> String:
	var rehber: Rehber = Rehber.new()
	rehber.baslat()
	for i: int in rehber.adimlar.size():
		rehber.ilerle()
	if rehber.aktif_mi() or Ayarlar.rehber_adimi != -1 or not rehber.simdiki().is_empty():
		return "Son adımdan sonra rehber bitmeli."
	rehber.baslat()
	rehber.atla()
	if rehber.aktif_mi():
		return "Atlanınca rehber kapanmalı."
	Ayarlar.yukle()
	if Ayarlar.rehber_adimi != -1:
		return "Rehberin durumu ayar dosyasına yazılmalı."
	return ""
