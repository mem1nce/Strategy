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


func sina_ilk_hedef_en_zayif_komsunun_sinirinda() -> String:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.oyuncuyu_sec("TUR")
	var hedef: String = HedefOnerisi.bolge(oyun, "TUR", 0)
	if hedef == "":
		return "Türkiye için bir ilk hedef önerilmeli."
	var bolge: Bolge = oyun.dunya.bolgeler[hedef]
	if bolge.sahip == "TUR":
		return "Önerilen bölge yabancı olmalı."
	var sinirda: bool = false
	for komsu_id: String in bolge.kara_komsulari:
		if oyun.dunya.bolgeler[komsu_id].sahip == "TUR":
			sinirda = true
	if not sinirda:
		return "Önerilen bölge Türkiye'ye kara komşusu olmalı."
	if hedef == oyun.dunya.ulkeler[bolge.sahip].baskent_bolgesi and oyun.dunya.ulkenin_bolge_sayisi(bolge.sahip) > 1:
		return "Başka seçenek varken başkent önerilmemeli."
	# Önerilen ülkeyle pakt yapılınca öneri başka ülkeye kaymalı.
	var eski_sahip: String = bolge.sahip
	oyun.diplomasi.pakt_yap(oyun, "TUR", eski_sahip, 0)
	var yeni: String = HedefOnerisi.bolge(oyun, "TUR", 0)
	if yeni != "" and oyun.dunya.bolgeler[yeni].sahip == eski_sahip:
		return "Paktlı ülkenin bölgesi önerilmemeli."
	return ""


func sina_ilk_hedef_adimi_bolge_alininca_biter() -> String:
	var rehber: Rehber = Rehber.new()
	rehber.baslat()
	var sira: int = -1
	for i: int in rehber.adimlar.size():
		if bool(rehber.adimlar[i].get("hedef", false)):
			sira = i
	if sira < 0 or sira > 3:
		return "İlk hedef adımı rehberin ilk dört adımında olmalı."
	Ayarlar.rehber_adimi = sira
	if not rehber.olay("bolge_alindi") or Ayarlar.rehber_adimi != sira + 1:
		return "İlk hedef adımı bölge alınınca bitmeli."
	rehber.atla()
	return ""
