extends RefCounted
## Casus ağlarını sınar: kurma bedeli ve sınırı, dolma, sis içinden görme, dağıtma, teslim ve kayıt
## (TASARIM 8o).


func _oyun() -> Oyun:
	var oyun: Oyun = Oyun.new(Dunya.yukle())
	oyun.ekonomi.olaylar.yillik_olay_sayisi = 0.0
	oyun.oyuncuyu_sec("TUR")
	oyun.savas_sisi = true
	return oyun


func _uzak_bolge(oyun: Oyun, hedef: String) -> String:
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri(hedef):
		if not oyun.oyuncu_bolgeyi_goruyor_mu(bolge.id):
			return bolge.id
	return ""


func sina_kurma_bedeli_ve_sinir() -> String:
	var oyun: Oyun = _oyun()
	var ist: Istihbarat = oyun.istihbarat
	oyun.hazineler["TUR"] = 10.0
	if oyun.casus_agi_degistir("BRA") == "":
		return "Hazine yetmezken ağ kurulmamalı."
	oyun.hazineler["TUR"] = 10000.0
	if oyun.casus_agi_degistir("TUR") == "":
		return "Kendine ağ kurulmamalı."
	var hedefler: Array[String] = ["BRA", "JPN", "USA", "AUS"]
	for i: int in ist.azami_ag:
		if oyun.casus_agi_degistir(hedefler[i]) != "":
			return "%d. ağ kurulabilmeli." % (i + 1)
	if not is_equal_approx(oyun.hazineler["TUR"], 10000.0 - ist.kurma_bedeli * ist.azami_ag):
		return "Her ağın bedeli hazineden düşmeli."
	if oyun.casus_agi_degistir(hedefler[ist.azami_ag]) == "":
		return "Sınırdan fazla ağ kurulmamalı."
	return ""


func sina_dolan_ag_sisin_icini_gosterir() -> String:
	var oyun: Oyun = _oyun()
	oyun.hazineler["TUR"] = 1000.0
	var uzak: String = _uzak_bolge(oyun, "BRA")
	if uzak == "":
		return "Sis içinde Brezilya bölgesi bulunamadı."
	oyun.casus_agi_degistir("BRA")
	for gun: int in oyun.istihbarat.kurulum_gun - 1:
		oyun._casus_aglarini_isle()
	if oyun.oyuncu_bolgeyi_goruyor_mu(uzak):
		return "Ağ dolmadan bölge görünmemeli."
	oyun._casus_aglarini_isle()
	if not oyun.oyuncu_bolgeyi_goruyor_mu(uzak):
		return "Dolan ağ hedefin bölgelerini göstermeli."
	oyun.casus_agi_degistir("BRA")
	if oyun.oyuncu_bolgeyi_goruyor_mu(uzak) or oyun.istihbarat.ag_sayisi("TUR") != 0:
		return "Dağıtılan ağın görüşü kalkmalı."
	return ""


func sina_teslimde_ag_silinir() -> String:
	var oyun: Oyun = _oyun()
	var ist: Istihbarat = oyun.istihbarat
	oyun.hazineler["TUR"] = 1000.0
	ist.kur(oyun, "TUR", "BRA")
	ist.kur(oyun, "TUR", "JPN")
	ist.ulkeyi_sil("BRA")
	if ist.doluluk("TUR", "BRA") >= 0.0 or ist.doluluk("TUR", "JPN") < 0.0:
		return "Yalnızca teslim olana kurulan ağ silinmeli."
	ist.ulkeyi_sil("TUR")
	if ist.ag_sayisi("TUR") != 0:
		return "Teslim olanın ağları silinmeli."
	return ""


func sina_kayit_ve_yukleme() -> String:
	var oyun: Oyun = _oyun()
	oyun.hazineler["TUR"] = 1000.0
	oyun.casus_agi_degistir("BRA")
	oyun.istihbarat.aglar["TUR"]["BRA"] = 1.0
	oyun._oyuncu_gorunurlugunu_guncelle()
	var uzak: String = ""
	for bolge: Bolge in oyun.dunya.ulkenin_bolgeleri("BRA"):
		uzak = bolge.id
	var veri: Dictionary = JSON.parse_string(JSON.stringify(oyun.kaydet_icin_veri()))
	var yeni: Oyun = Oyun.new(Dunya.yukle())
	yeni.kayittan_yukle(veri)
	if not is_equal_approx(yeni.istihbarat.doluluk("TUR", "BRA"), 1.0):
		return "Ağ kayıttan geri gelmeli."
	if not yeni.oyuncu_bolgeyi_goruyor_mu(uzak):
		return "Yüklenen oyunda ağın görüşü sürmeli."
	return ""
