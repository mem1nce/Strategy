class_name InsanGucu
extends RefCounted
## İnsan gücü (TASARIM.md 8f): ülkelerin nüfusa bağlı asker sınırı, kullanılabilir asker havuzu,
## tümen kurarken harcama, takviye ve terhis. Havuzları tutar; işlevler `oyun` alır.
## Sayılar data/balance.json → "insan_gucu".

const DENGE_DOSYASI: String = "res://data/balance.json"

var tumen_insan: float = 10000.0
var asker_orani: float = 0.005
var yabanci_orani: float = 0.25
var asgari_tumen: float = 3.0
var dolma_gun: float = 365.0
var takviye_gucu: float = 5.0

## Ülke id'si -> kullanılabilir asker. Kaydı olmayan ülkenin havuzu ilk sorulduğunda kurulur.
var havuzlar: Dictionary[String, float] = {}


func _init() -> void:
	var ayar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("insan_gucu", {})
	tumen_insan = float(ayar.get("tumen_insan", tumen_insan))
	asker_orani = float(ayar.get("asker_orani", asker_orani))
	yabanci_orani = float(ayar.get("yabanci_orani", yabanci_orani))
	asgari_tumen = float(ayar.get("asgari_tumen", asgari_tumen))
	dolma_gun = float(ayar.get("dolma_gun", dolma_gun))
	takviye_gucu = float(ayar.get("takviye_gucu", takviye_gucu))


## Ülke id'si -> asker sınırı (elindeki bölgelerin nüfusundan).
func sinirlar(oyun: Oyun) -> Dictionary[String, float]:
	var sonuc: Dictionary[String, float] = {}
	for bolge: Bolge in oyun.dunya.bolge_listesi:
		var oran: float = asker_orani if bolge.sahip == bolge.ev_sahibi else asker_orani * yabanci_orani
		sonuc[bolge.sahip] = sonuc.get(bolge.sahip, 0.0) + float(bolge.nufus) * oran
	for ulke_id: String in sonuc:
		sonuc[ulke_id] = maxf(sonuc[ulke_id] * oyun.politikalar.deger(ulke_id, "asker")
				* (1.0 + oyun.ozgun.deger(ulke_id, "insan_gucu")), asgari_tumen * tumen_insan)
	return sonuc


func sinir(oyun: Oyun, ulke_id: String) -> float:
	if oyun.dunya.ulkenin_bolge_sayisi(ulke_id) == 0:
		return 0.0
	return float(sinirlar(oyun).get(ulke_id, 0.0))


## Ülke id'si -> ordunun kullandığı asker (tümen güçleri ve kuyruktaki tümenler).
func kullanilanlar(oyun: Oyun) -> Dictionary[String, float]:
	var sonuc: Dictionary[String, float] = {}
	for birlik: Birlik in oyun.birlikler:
		sonuc[birlik.sahip] = sonuc.get(birlik.sahip, 0.0) + birlik.guc / 100.0 * tumen_insan
	for ulke_id: String in oyun.insa_kuyruklari:
		for is_: InsaIsi in (oyun.insa_kuyruklari[ulke_id] as Array):
			if is_.tur == InsaIsi.Tur.TUMEN:
				sonuc[ulke_id] = sonuc.get(ulke_id, 0.0) + tumen_insan
	return sonuc


## Ülkenin kullanılabilir askeri; havuzu yoksa (oyun başı, eski kayıt) sınır − kullanılan.
func havuz(oyun: Oyun, ulke_id: String) -> float:
	if not havuzlar.has(ulke_id):
		havuzlar[ulke_id] = maxf(0.0, sinir(oyun, ulke_id) - float(kullanilanlar(oyun).get(ulke_id, 0.0)))
	return havuzlar[ulke_id]


func tumen_kurulabilir_mi(oyun: Oyun, ulke_id: String) -> bool:
	return havuz(oyun, ulke_id) >= tumen_insan


## Tümen sıralanınca askeri düşer.
func tumen_icin_harca(oyun: Oyun, ulke_id: String) -> void:
	havuzlar[ulke_id] = maxf(0.0, havuz(oyun, ulke_id) - tumen_insan)


## Terhis edilen tümenlerin askerleri havuza döner (gün başında sınıra göre kırpılır).
func terhis_edildi(oyun: Oyun, liste: Array[Birlik]) -> void:
	for birlik: Birlik in liste:
		havuzlar[birlik.sahip] = havuz(oyun, birlik.sahip) + birlik.guc / 100.0 * tumen_insan


## Her gün başında: takviye (kendi toprağında duran tümenler havuzdan güç alır), sonra
## her havuz yenilenir ve "sınır − kullanılan"la kırpılır.
func gunu_isle(oyun: Oyun) -> void:
	var sinir_tablosu: Dictionary[String, float] = sinirlar(oyun)
	for ulke_id: String in sinir_tablosu:
		havuz(oyun, ulke_id)  # Havuzu olmayan ülkeninki kurulur.
	var asker_basi_guc: float = tumen_insan / 100.0
	for birlik: Birlik in oyun.birlikler:
		if birlik.guc >= 100.0 or birlik.yuruyor_mu():
			continue
		var mevcut: float = havuzlar.get(birlik.sahip, 0.0)
		if mevcut <= 0.0:
			continue
		var bolge: Bolge = oyun.dunya.bolgeler.get(birlik.bolge_id)
		if bolge == null or bolge.sahip != birlik.sahip:
			continue
		var gunluk: float = (takviye_gucu + oyun.ozgun.deger(birlik.sahip, "takviye")) \
				* Ozgun.ozellik_degeri(birlik, "cabuk", 1.0)
		var artis: float = minf(minf(gunluk, 100.0 - birlik.guc), mevcut / asker_basi_guc)
		birlik.tecrube = Tecrube.takviye_sonrasi(birlik.tecrube, birlik.guc, birlik.guc + artis)
		birlik.guc += artis
		havuzlar[birlik.sahip] = mevcut - artis * asker_basi_guc
	var kullanilan: Dictionary[String, float] = kullanilanlar(oyun)
	for ulke_id: String in havuzlar.keys():
		if not sinir_tablosu.has(ulke_id):
			havuzlar.erase(ulke_id)  # Teslim olmuş.
			continue
		var tavan: float = maxf(0.0, sinir_tablosu[ulke_id] - float(kullanilan.get(ulke_id, 0.0)))
		havuzlar[ulke_id] = minf(havuzlar[ulke_id] + sinir_tablosu[ulke_id] / dolma_gun, tavan)


func kayit_verisi() -> Dictionary:
	return havuzlar.duplicate()


func kayittan_yukle(veri: Dictionary) -> void:
	havuzlar = {}
	for ulke_id: String in veri:
		havuzlar[ulke_id] = maxf(0.0, float(veri[ulke_id]))
