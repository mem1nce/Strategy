class_name OrduGorunumleri
extends RefCounted
## Ordu görünümleri (TASARIM.md 10e-4): oyuncunun kendi tümen, filo ve uçak modellerinin boyası. Tanımlar
## data/army_skins.json'da; seçim Ayarlar.ordu_gorunumu'nde. Kilitli ya da bilinmeyen görünüm seçiliyse ülke
## rengi kullanılır. Oyun gücünü etkilemez; başka ülkelerin ve özgün tümenlerin modelleri değişmez.

const TANIM_DOSYASI: String = "res://data/army_skins.json"
const VARSAYILAN: String = "standart"
## model.gdshader'daki `desen` değerleri.
const DESENLER: Array[String] = ["yok", "kamuflaj", "kare", "metal"]

static var _tanimlar: Array[Dictionary] = []
static var _dil: String = ""


static func tanimlar() -> Array[Dictionary]:
	# Dil değişince metinleri yeniden (çevrilmiş) okunur.
	if _tanimlar.is_empty() or _dil != Dil.kod:
		_dil = Dil.kod
		_tanimlar.clear()
		for t: Dictionary in (VeriOkuyucu.sozluk_oku(TANIM_DOSYASI).get("gorunumler", []) as Array):
			_tanimlar.append(t)
	return _tanimlar


static func tanim(id: String) -> Dictionary:
	for t: Dictionary in tanimlar():
		if t["id"] == id:
			return t
	return tanimlar()[0]


## Şu an kullanılan görünüm (seçili ve açıksa o, değilse ülke rengi).
static func secili() -> Dictionary:
	return tanim(Ayarlar.ordu_gorunumu if Magaza.acik_mi("ordu", Ayarlar.ordu_gorunumu) else VARSAYILAN)


## Görünümü model malzemesine yazar (bkz. model.gdshader).
static func malzemeye_yaz(malzeme: ShaderMaterial, t: Dictionary) -> void:
	malzeme.set_shader_parameter("desen", maxi(0, DESENLER.find(str(t["desen"]))))
	malzeme.set_shader_parameter("olcek", float(t["olcek"]))
	var renkler: Array = t["renkler"]
	for i: int in renkler.size():
		malzeme.set_shader_parameter("renk_%d" % (i + 1), Color(str(renkler[i])))


## Bu görünümle çizilecek örneğin rengi: gölgelendirici oyuncunun örneklerini saydamlık değerinden tanır.
static func oyuncu_rengi(renk: Color) -> Color:
	return Color(renk, 0.0)
