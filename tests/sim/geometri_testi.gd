extends RefCounted
## Haritanın ayrıntılı geometrisini (data/geometry.json, TASARIM.md 2) sınar: bölgelerin toprağı ve
## etiketi, ağların tutarlılığı, komşu bölgelerin ortak sınırı.


## Her bölgenin toprağı var ve etiketine dokununca o bölge seçiliyor.
func sina_etiket_kendi_bolgesinde() -> String:
	var dunya: Dunya = Dunya.yukle()
	for i: int in dunya.bolge_listesi.size():
		var bolge: Bolge = dunya.bolge_listesi[i]
		if dunya.geometri.bolge_cokgenleri[i].is_empty():
			return "%s bölgesinin haritada toprağı yok." % bolge.id
		var cokgen: Cokgen = dunya.noktadaki_cokgen(bolge.etiket)
		if cokgen == null or cokgen.bolge_id != bolge.id:
			return "%s bölgesinin etiketi (%s) kendi toprağında değil." % [bolge.id, bolge.etiket]
	return ""


## Dolgu üçgenleri var olan köşelere bakar; her köşenin dört bilgi baytı vardır.
func sina_aglar_tutarli() -> String:
	var g: Geometri = Dunya.yukle().geometri
	for duzey: Dictionary in [g.yakin, g.uzak, g.goller]:
		for katman: String in duzey:
			for parca: Dictionary in (duzey[katman] as Array):
				var kose: PackedVector2Array = parca["kose"]
				if (parca["bilgi"] as PackedByteArray).size() != kose.size() * 4:
					return "%s ağında köşe ve bilgi sayısı uyuşmuyor." % katman
				if parca.has("yon") and (parca["yon"] as PackedVector2Array).size() != kose.size():
					return "%s ağında köşe ve yön sayısı uyuşmuyor." % katman
				if not parca.has("indis"):
					continue
				var indis: PackedInt32Array = parca["indis"]
				if indis.size() % 3 != 0:
					return "%s ağının üçgenleri eksik." % katman
				for sira: int in indis:
					if sira < 0 or sira >= kose.size():
						return "%s ağında olmayan bir köşe kullanılıyor." % katman
	return ""


## Sınır kayıtları çizgi ağının içindedir ve iki farklı bölgeyi ayırır.
func sina_sinir_kayitlari_dogru() -> String:
	var g: Geometri = Dunya.yukle().geometri
	for sinir: Sinir in g.sinirlar:
		var liste: Array = g.yakin["kiyi" if sinir.kiyi_mi() else "kara_siniri"]
		if sinir.parca < 0 or sinir.parca >= liste.size():
			return "%s – %s sınırının ağı yok." % [sinir.a, sinir.b]
		if sinir.ilk < 0 or sinir.adet < 2 or sinir.ilk + sinir.adet > (liste[sinir.parca]["kose"] as PackedVector2Array).size():
			return "%s – %s sınırı ağın dışına taşıyor." % [sinir.a, sinir.b]
		if sinir.a == sinir.b:
			return "%s bölgesi kendisiyle sınır komşusu olamaz." % sinir.a
	return ""


## Kurallardaki kara komşularının neredeyse hepsi haritada da yan yanadır. (Kurallar kaba haritadan
## gelir; bir iki uçta ayrıntılı kıyı araya girebilir.)
func sina_kara_komsulari_haritada_bitisik() -> String:
	var dunya: Dunya = Dunya.yukle()
	var bitisik: Dictionary[String, bool] = {}
	for sinir: Sinir in dunya.geometri.sinirlar:
		if not sinir.kiyi_mi():
			bitisik["%s|%s" % [sinir.a, sinir.b]] = true
			bitisik["%s|%s" % [sinir.b, sinir.a]] = true
	var toplam: int = 0
	var eksik: PackedStringArray = []
	for bolge: Bolge in dunya.bolge_listesi:
		for komsu: Bolge in dunya.bolgenin_kara_komsulari(bolge.id):
			if bolge.id < komsu.id:
				toplam += 1
				if not bitisik.has("%s|%s" % [bolge.id, komsu.id]):
					eksik.append("%s–%s" % [bolge.id, komsu.id])
	if eksik.size() > toplam * 0.02:
		return "%d kara komşusunun %d tanesi haritada bitişik değil: %s" % [toplam, eksik.size(), ", ".join(eksik.slice(0, 12))]
	return ""
