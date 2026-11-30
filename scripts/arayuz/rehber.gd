class_name Rehber
extends RefCounted
## Oyun içi rehberin akışı (TASARIM.md 10e-1): data/tutorial.json'daki adımlar sırayla gösterilir;
## bir adım "Anladım"la (ilerle) ya da anlattığı iş yapılınca (olay) biter. İlerleme ayar
## dosyasında saklanır (Ayarlar.rehber_adimi; -1 = bitti ya da kapatıldı). Görsel değildir;
## kartı arayüz çizer.

const VERI_DOSYASI: String = "res://data/tutorial.json"

var adimlar: Array[Dictionary] = []


func _init() -> void:
	for adim: Variant in (VeriOkuyucu.sozluk_oku(VERI_DOSYASI).get("adimlar", []) as Array):
		if adim is Dictionary:
			adimlar.append(adim)


func aktif_mi() -> bool:
	return Ayarlar.rehber_adimi >= 0 and Ayarlar.rehber_adimi < adimlar.size()


## Şu anki adım (rehber kapalıysa boş).
func simdiki() -> Dictionary:
	return adimlar[Ayarlar.rehber_adimi] if aktif_mi() else {}


## Bir arayüz olayı oldu (ör. "butce_acildi"): şu anki adımın bitiren olayıysa bir sonraki adıma
## geçer ve true döner.
func olay(ad: String) -> bool:
	if not aktif_mi() or str(simdiki().get("bitis", "")) != ad or ad == "":
		return false
	ilerle()
	return true


## Sonraki adım; son adımdan sonra rehber biter.
func ilerle() -> void:
	if not aktif_mi():
		return
	Ayarlar.rehber_adimi += 1
	if Ayarlar.rehber_adimi >= adimlar.size():
		Ayarlar.rehber_adimi = -1
	Ayarlar.kaydet()


## Rehberi kapatır (bir daha çıkmaz; Ayarlar'dan yeniden açılabilir).
func atla() -> void:
	Ayarlar.rehber_adimi = -1
	Ayarlar.kaydet()


## Rehberi baştan açar.
func baslat() -> void:
	Ayarlar.rehber_adimi = 0
	Ayarlar.kaydet()
