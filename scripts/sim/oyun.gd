class_name Oyun
extends RefCounted
## Oyunun durumu: dünya ve oyuncunun seçtiği ülke.
##
## Birlik, savaş ve ekonomi eklendikçe onların durumu da buraya bağlanacak.

## Oyuncu ülkesini seçtiğinde bir kez yayılır.
signal oyuncu_secildi(ulke_id: String)
## Bir tümen yürümeye başladığında ya da vardığında yayılır.
signal birlikler_degisti
## İki ülke arasında savaş ilan edildiğinde yayılır.
signal savas_ilan_edildi(ulke_a: String, ulke_b: String)
## Bir bölgenin sahibi değiştiğinde (ör. boş düşman bölgesi ele geçirilince) yayılır.
signal bolge_sahipligi_degisti
## Bir ülke teslim olduğunda yayılır (başkent düşer ve bölgelerinin yarısından fazlasını
## kaybedince): kalan bölgeleri galibe geçer, birlikleri silinir.
signal ulke_teslim_oldu(ulke_id: String, galip_id: String)
## İki ülke barış yaptığında yayılır.
signal baris_yapildi(ulke_a: String, ulke_b: String)
## Bir bölgede isyan çıktı, bastırıldı ya da isyan bölgeyi kopardı (harita ve paneller yenilenir).
@warning_ignore("unused_signal")
signal isyan_degisti
## Bir bölgede yeni isyan çıktı (ses için; bkz. Istikrar).
@warning_ignore("unused_signal")
signal isyan_basladi(bolge_id: String)
## Oyuncunun bir görevi tamamlandı (ses için; bkz. Gorevler).
@warning_ignore("unused_signal")
signal gorev_tamamlandi
## Oyuncuya yeni bir karar olayı çıktı (bkz. Kararlar.bekleyen).
signal karar_geldi
## Hava kanatları kuruldu, görevlendirildi, çarpıştı ya da düştü (bkz. HavaKuvvetleri).
signal kanatlar_degisti
## Bir ülkenin hazinesi değiştiğinde (her oyun günü başında gelir eklenince) yayılır.
signal hazine_degisti
## Bir ülkenin inşa kuyruğuna iş eklendiğinde ya da bir iş tamamlandığında yayılır.
signal insa_kuyrugu_degisti(ulke_id: String)
## Bir ülkenin araştırması başladığında ya da bittiğinde yayılır.
signal teknoloji_degisti(ulke_id: String)
## Bir bölgenin tahkimatı inşa bitince yükseldiğinde yayılır (el değiştirirken düşmesi
## bolge_sahipligi_degisti ile birlikte gelir).
signal tahkimat_degisti(bolge_id: String)
## Oyuncu teslim olunca bir kez yayılır (kaybetme).
signal oyun_kaybedildi
## Oyuncunun kıtasındaki bölgelerin ZAFER_ORANI (×0,6) kadarı kendisinin olunca bir kez
## yayılır (zafer); sonrasında oynamaya devam edilebilir, oyun kilitlenmez.
signal oyun_kazanildi
## Mücadele bittiğinde bir kez yayılır (bkz. Mucadele; teslimde 0 yıldız, oyun_kaybedildi'den önce).
signal mucadele_bitti(yildiz: int)
## Oyuncuyla ilgili önemli bir olay olduğunda (sana savaş ilanı, bölge kaybı/kazancı,
## üretim bitti) kısa bir bildirim metni ve -varsa, kamerayı odaklamak için- ilgili
## bölge id'siyle yayılır. Bölge id'si yoksa (ör. gelecekte eklenebilecek bölgesiz bir
## olay) boş metindir.
signal bildirim_gonder(metin: String, bolge_id: String)
## Bir bölgede yeni bir muharebe başladığında (önceki saatte çekişmeli değilken) yayılır.
signal muharebe_basladi(bolge_id: String)
## Bir bölge (işgal, muharebe ya da teslimle) el değiştirdiğinde yayılır.
signal bolge_el_degistirdi(bolge_id: String, eski_sahip: String, yeni_sahip: String)
## Bir inşa işi (tümen, fabrika, tahkimat) tamamlandığında yayılır.
## `ne`: biten işin adı ("Piyade tümen", "Fabrika"…).
signal insa_tamamlandi(ulke_id: String, bolge_id: String, ne: String)
## Savaş sisi açıkken oyuncunun gördüğü bölgeler değiştiğinde yayılır (bkz. oyuncu_bolgeyi_goruyor_mu).
signal gorunurluk_degisti
## Ticaret anlaşmaları ya da ambargolar değişince yayılır (bkz. Ticaret).
signal ticaret_degisti
## Bir yapay zekâ ülkesi oyuncuya ticaret anlaşması teklif edince yayılır.
@warning_ignore("unused_signal")
signal ticaret_teklifi_geldi(kimden: String)
## Pakt ya da ittifak kuruldu, bozuldu ya da süresi doldu (bkz. Diplomasi).
@warning_ignore("unused_signal")
signal diplomasi_degisti
## Filolar kuruldu, yürüdü, vardı, çarpıştı ya da battı (bkz. Donanma).
signal filolar_degisti
## Bir kıyının açığında yeni bir deniz muharebesi başladı.
@warning_ignore("unused_signal")
signal deniz_muharebesi_basladi(bolge_id: String)
## Yapay zekâ oyuncuya pakt ya da ittifak teklif etti (`tur`: Diplomasi.PAKT / ITTIFAK).
@warning_ignore("unused_signal")
signal diplomasi_teklifi_geldi(kimden: String, tur: String)
## Dünya haberlerine yeni bir haber eklendi (bkz. Haberler).
@warning_ignore("unused_signal")
signal haber_eklendi(haber: Dictionary)
## Teslim olan bir ülkenin savaşları düştü (barış yapılmadan biten savaşlar).
signal savaslar_dustu

const DENGE_DOSYASI: String = "res://data/balance.json"
## Tümenin güç altına düştüğünde yok sayıldığı eşik.
const ASGARI_GUC: float = 1.0
## İnşa kuyruğunda aynı anda en fazla bu kadar iş bekleyebilir.
const AZAMI_KUYRUK_UZUNLUGU: int = 5
## Zafer için, oyuncunun kıtasındaki bölgelerin gereken sahiplik oranı.
const ZAFER_ORANI: float = 0.6

var dunya: Dunya = null
## Oyuncunun yönettiği ülkenin id'si. Seçim yapılmadıysa boştur.
var oyuncu_ulkesi: String = ""
## Dünyadaki bütün tümenler.
var birlikler: Array[Birlik] = []
## Savaştaki ülke çiftleri. Anahtar iki ülke id'sinin sıralı birleşimi (bkz. _savas_anahtari),
## değer savaşın ilan edildiği saat (Zaman.toplam_saat) — barış teklifinde süreyi ölçmek için.
var _savaslar: Dictionary[String, int] = {}
## Süren savaşlarda kaybedilen bölge sayıları: "A>B" -> A'nın B'ye kaybettiği (barışta tazminat
## için; bkz. Ekonomi.tazminat_baslat).
var savas_kayiplari: Dictionary[String, int] = {}
## Ülke id'si -> {savaştığı ülke id'si: true}. _savaslar ile birlikte güncellenir (bkz.
## _savas_dizinini_kur); savasta_mi() gibi saatte binlerce kez yapılan sorgular metin anahtarı
## kurmadan buradan yanıtlanır.
var _ulke_savaslari: Dictionary[String, Dictionary] = {}

# Muharebe sabitleri (data/balance.json -> "savas"); varsayılanlar dosya okunamazsa kullanılır.
var _savunan_avantaji: float = 1.25
var _deniz_cezasi: float = 0.70
## Arazi (bkz. TASARIM 8c): dağda savunan çarpanı, nehirli sınırı geçen saldırganın çarpanı.
var _dag_savunma: float = 1.3
var _nehir_cezasi: float = 0.8
## İkmal: ikmalsiz tümenin günlük güç kaybı ve çölde çarpanı.
var _ikmal_kaybi: float = 0.03
var _ikmal_col_carpani: float = 2.0
## Oyuncunun ikmalsiz tümen sayısı (bildirim yalnızca sıfırdan çıkınca gelir).
var _oyuncu_ikmalsiz: int = 0
var _saatlik_kayip_orani: float = 0.05
var _cekilme_esigi: float = 0.25

# Ekonomi sabitleri (data/balance.json -> "ekonomi").
var _sanayi_gsyh_bolen: float = 5000.0
var _isgal_cezasi_gun: int = 60
var _isgal_cezasi_orani: float = 0.5
## Türü belirtilmeyen (piyade) tümenin maliyeti ve süresi; sınamalar ve eski çağrılar için
## (türlerin asıl değerleri BirlikTurleri'nde).
var _tumen_maliyeti: float = 40.0
var _tumen_suresi_saat: int = 96
var _fabrika_maliyeti: float = 500.0
var _fabrika_suresi_saat: int = 720
var _fabrika_sanayi_artisi: float = 2.0

# Tahkimat sabitleri (data/balance.json -> "tahkimat").
var _tahkimat_azami: int = 3
var _tahkimat_avantaji: float = 0.15
var _tahkimat_taban_maliyet: float = 80.0
var _tahkimat_suresi_saat: int = 240
## Altyapı (TASARIM 8n).
var _altyapi_azami: int = 2
var _altyapi_taban_maliyet: float = 150.0
var _altyapi_suresi_saat: int = 240
var _altyapi_hiz_payi: float = 0.15
var _yz_altyapi_olasiligi: float = 0.03
## Yeni kurulan tümenin başlangıç gücü (OrduKurucu'nun kullandığı değerle aynı; bkz.
## data/balance.json -> "ordu").
var _baslangic_gucu: float = 100.0
## Yapay zekânın, kurabileceği bir tümen yerine fabrika kurmayı seçme olasılığı.
var _yz_fabrika_olasiligi: float = 0.2
## Savaştaki yapay zekâ, bir sınır bölgesindeki gücü karşı bölgedekinin bu katıysa saldırır.
var _yz_saldiri_esigi: float = 2.0
## Savaş ilanını kaç günde bir değerlendireceği (yaklaşık "ayda bir").
var _yz_savas_ilani_gun_araligi: int = 30
## Savaş ilan edebilmesi için hedeften en az bu kat güçlü olması gerekir.
var _yz_savas_ilani_esigi: float = 2.0
## Ticaret ortağına savaş ilanı için güç üstünlüğü eşiği bu kadar katlanır (savaş anlaşmayı bitirir).
var _yz_ticaret_ortagi_savas_carpani: float = 2.0
## Savaş açmak için hazinede en az bu kadar günlük gelir bulunmalı ("savaş sandığı").
var _yz_savas_sandigi_gun: float = 30.0
## Birbirine ulaşamayan ülkeler arasındaki savaş bu kadar gün sonra barışla biter (YZ).
var _yz_uzak_savas_baris_gun: int = 60
## Ticaret, diplomasi ve donanma kararları her ülke için bu kadar günde bir verilir (olasılıkları
## aynı oranda büyütülür; toplam karar sayısı değişmez, hesap azalır).
var _yz_seyrek_karar_araligi: int = 3
## Barışta ordusu en güçlü (müttefik olmayan) kara komşusunun bu katına ulaşan ülke tümen kurmaz.
var _yz_baris_ordu_carpani: float = 1.0
## Koşullar sağlansa bile savaş ilan etme olasılığı ("küçük bir olasılıkla").
var _yz_savas_ilani_olasiligi: float = 0.025
var _yz_azami_eszamanli_savas: int = 2
## Oyun başından bu kadar gün geçmeden yapay zekâ oyuncuya savaş ilan etmez.
var _yz_oyuncuya_dokunulmazlik_gun: int = 90
## Barıştaki yapay zekânın tümen türü seçerken kullandığı taban ağırlıklar.
var _yz_tur_agirliklari: Dictionary = {"piyade": 0.45, "zirhli": 0.3, "topcu": 0.25}
## Komşularının en çok kullandığı türe üstün gelen türün ağırlığına eklenen pay.
var _yz_karsi_tur_bonusu: float = 0.6
var _yz_arastirma_olasiligi: float = 0.3
var _yz_tahkimat_olasiligi: float = 0.08
## Yapay zekâ tümen kurarken, yeni tümenin bakımı düşüldükten sonra günlük netinin en az
## gelirinin bu kadarı kalmasını ister (bütçesini açığa düşürmesin).
var _yz_uretim_net_payi: float = 0.1
## Borç, limitin bu oranını geçince yapay zekâ tümen terhis eder (günde en çok bu kadar).
var _yz_terhis_borc_orani: float = 0.5
var _yz_gunluk_azami_terhis: int = 3
## Toplanmada uzaklığın ihtiyacı ne kadar azalttığı (harita birimi; bkz. _cepheye_topla).
var _yz_toplanma_mesafe_olcegi: float = 200.0
## Bundan (harita birimi) uzak düşman kıyısına çıkarma için filo gerekir (bkz. cikarma_yapilabilir_mi).
var _cikarma_menzili: float = 100.0
## Net açıksa ve bu kadar gün içinde borç limitine ulaşacaksa da terhis eder.
var _yz_terhis_ongoru_gun: int = 60
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Ülke id'si -> günde bir kez düşündüğü saat (bkz. _ulkenin_dusunme_saati).
var _dusunme_saatleri: Dictionary[String, int] = {}
## Ülke id'si -> {tümenlerinin bulunduğu bölge id'si: true}; her oyun günü başında bir kez
## hesaplanır. Yapay zekânın savaş sisi altında neyi gördüğünü bulmak için (bkz.
## _yz_gorunur_bolgeler).
var _ulke_birlik_bolgeleri: Dictionary[String, Dictionary] = {}
## Ülke id'si -> yapay zekânın kurmaya karar verdiği ama henüz parası yetmeyen tümen türü.
## Para birikene kadar karar değişmez; yoksa ucuz piyade hep önce alınır, pahalı türler
## neredeyse hiç kurulmazdı. Kaydedilmez (yüklenince yeniden seçilir).
var _yz_bekleyen_tur: Dictionary[String, String] = {}
## Bölge id'si -> o bölgedeki tümenler; her saat muharebede kurulur, muharebeden ve inşadan
## sonra yamalanır ve aynı saatin yapay zekâ kararlarında kullanılır. Bir ülke teslim olunca
## ya da tümen bölününce geçersiz sayılır (_saat_dizini_saati -1 olur) ve gerekirse yeniden kurulur.
var _saat_dizini: Dictionary[String, Array] = {}
var _saat_dizini_saati: int = -1
## Her dizin kuruluşunda artar (bkz. Bolge.dizin_damgasi).
var _dizin_damgasi: int = 0
## Saatlik tarama (bkz. saat_ilerledi) yalnızca bir şey değişmiş olabilecekken yapılır:
## önceki saatte muharebe sürdüyse ya da bir teslim/yükleme olduysa (_tarama_gerekli), tümen
## sayısı son taramadan beri değiştiyse, bir tümenin varış vakti geldiyse (_en_yakin_varis,
## yürüyen yoksa -1) ya da son tam taramanın üstünden 24 saat geçtiyse.
var _tarama_gerekli: bool = true
var _son_tarama_tumen_sayisi: int = -1
var _en_yakin_varis: int = -1
var _son_tarama_saati: int = -1
## Son taramada muharebe olan bölgeler (muharebe_basladi yalnızca yenilerde yayılsın diye).
var _onceki_cekismeliler: Dictionary[String, bool] = {}

## Ülke id'si -> {dal: seviye} (bkz. Teknoloji). Kaydı olmayan dal 0. seviyededir.
var teknolojiler: Dictionary[String, Dictionary] = {}
## Ülke id'si -> süren araştırma: {"dal": String, "kalan_saat": int, "toplam_saat": int}.
## Her ülkenin aynı anda en fazla bir araştırması olur.
var arastirmalar: Dictionary[String, Dictionary] = {}

## Ülke id'si -> birikmiş üretim. Her oyun günü başında gelir eklenir (bkz. gun_basladi).
var hazineler: Dictionary[String, float] = {}
## Günlük bütçe, borç ve iflas (bkz. Ekonomi).
var ekonomi: Ekonomi = Ekonomi.new()
## Limanlar, ticaret anlaşmaları, rotalar, geçitler ve ambargolar (bkz. Ticaret).
var ticaret: Ticaret = Ticaret.new()
## Paktlar, ittifaklar ve diplomasi teklifleri (bkz. Diplomasi).
var diplomasi: Diplomasi = Diplomasi.new()
## Filolar, deniz muharebesi ve abluka (bkz. Donanma).
var donanma: Donanma = Donanma.new()
## Hava kanatları, destek, bombardıman ve hava muharebesi (bkz. HavaKuvvetleri).
var hava: HavaKuvvetleri = HavaKuvvetleri.new()
## Barış şartları ve savaş puanı (bkz. Baris).
var baris: Baris = Baris.new()
## Ülke istikrarı ve isyan (bkz. Istikrar).
var istikrar: Istikrar = Istikrar.new()
## Asker sınırı, havuz ve takviye (bkz. InsanGucu).
var insan_gucu: InsanGucu = InsanGucu.new()
## Oyuncunun görevleri (bkz. Gorevler).
var gorevler: Gorevler = Gorevler.new()
## Oyuncunun olayları ve kararları (TASARIM 8i).
var kararlar: Kararlar = Kararlar.new()
## Oyun bir mücadeleyse durumu (TASARIM 5c); değilse id'si boştur.
var mucadele: Mucadele = Mucadele.new()
## Oyunun başladığı senaryo (bkz. Senaryo; yalnızca bilgi, etkileri oyun durumundadır).
var senaryo: String = "serbest"
## Dünya haberleri (bkz. Haberler) ve oyuncunun büyüme grafiği (bkz. Tarihce).
var haberler: Haberler = Haberler.new()
var tarihce: Tarihce = Tarihce.new()
## Sınırların zaman içindeki değişimi (bkz. Tekrar).
var tekrar: Tekrar = Tekrar.new()
## Serbest mod ve kendi ülken (bkz. HaritaDuzeni, TASARIM 5f).
var duzen: HaritaDuzeni = HaritaDuzeni.new()
## Komutanlar (TASARIM 8k).
var komutanlar: Komutanlar = Komutanlar.new()
## Ülke politikaları (TASARIM 8m).
var politikalar: Politikalar = Politikalar.new()
## Casus ağları (TASARIM 8o).
var istihbarat: Istihbarat = Istihbarat.new()
## Özgün birimler ve binalar (TASARIM 8p).
var ozgun: Ozgun = Ozgun.new()
## Son işlenen oyun saati; saati parametre almayan işlevlerin haberleri için.
var simdiki_saat: int = 0
## Zorluk seviyesinin id'si (bkz. Zorluk); yalnızca oyuncunun ülkesini etkiler.
var zorluk: String = Zorluk.VARSAYILAN:
	set(deger):
		_zorluk_tanimi = Zorluk.tanim(deger)
		zorluk = deger if not _zorluk_tanimi.is_empty() else Zorluk.VARSAYILAN
var _zorluk_tanimi: Dictionary = {}
## Özel kurallar (bkz. OzelKurallar): kural id'si -> seçenek id'si; yalnızca varsayılandan farklılar.
var kurallar: Dictionary[String, String] = {}:
	set(deger):
		kurallar = deger
		_ekonomi_hizi = kural_degeri("ekonomi_hizi")
## "Ekonomi hızı" kuralının çarpanı; gelir çok sık hesaplandığı için saklanır.
var _ekonomi_hizi: float = 1.0
## Kıta seferi (bkz. Sefer, TASARIM 5e): sefer id'si; boşsa bütün dünya.
var sefer: String = "":
	set(deger):
		sefer = deger
		_sefer_ulkeleri = Sefer.ulkeleri(dunya, deger) if deger != "" else {}
## Seferin ülkeleri (id -> true; boşsa bütün dünya); ülke başına çok sık sorulduğu için saklanır.
var _sefer_ulkeleri: Dictionary = {}
## Oyuncunun bu oyundaki sayaçları (başarımlar için; bkz. Basarimlar.SAYAC_OLCULERI).
var sayaclar: Dictionary[String, int] = {}
## Savaş ilanında hedefin müttefiklerinin gücünün bu payı hedefe eklenir (YZ).
var _yz_muttefik_gucu_payi: float = 0.5
## Ülke id'si -> o ülkenin inşa kuyruğu (Array[InsaIsi], en fazla AZAMI_KUYRUK_UZUNLUGU).
## Yalnızca kuyruğun önündeki iş ilerler (tek kuyruk).
var insa_kuyruklari: Dictionary[String, Array] = {}
## oyun_kazanildi tekrar tekrar yayılmasın diye.
var _zafer_kazanildi: bool = false
## Açıksa, oyuncunun ülkesi de (barışta kurma, savaşta saldırma, savaş ilanı) aynı yapay
## zekâ tarafından yönetilir.
var yz_oyuncuyu_yonetsin: bool = false
## Savaş sisi: açıksa oyuncu yalnızca gördüğü bölgelerdeki yabancı tümenleri bilir (bkz.
## Gorunurluk). Yeni oyunda seçilir, kayıtta saklanır.
var savas_sisi: bool = true:
	set(deger):
		savas_sisi = deger
		_oyuncu_gorunurlugunu_guncelle()
## Oyuncunun o an gördüğü bölgeler; yalnızca tümenler ya da sahiplikler değişince yeniden
## hesaplanır (bkz. _oyuncu_gorunurlugunu_guncelle), her karede değil.
var _oyuncu_gorunenleri: Dictionary[String, bool] = {}


func _init(yeni_dunya: Dunya) -> void:
	dunya = yeni_dunya
	ozgun.kur(dunya)
	birlikler = OrduKurucu.baslangic_birliklerini_olustur(dunya)

	var ayarlar: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("savas", {})
	_savunan_avantaji = float(ayarlar.get("savunan_avantaji", _savunan_avantaji))
	_deniz_cezasi = float(ayarlar.get("deniz_cezasi", _deniz_cezasi))
	var arazi_ayari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("arazi", {})
	_dag_savunma = float(arazi_ayari.get("dag_savunma", _dag_savunma))
	_nehir_cezasi = float(arazi_ayari.get("nehir_saldiri_cezasi", _nehir_cezasi))
	var ikmal_ayari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("ikmal", {})
	_ikmal_kaybi = float(ikmal_ayari.get("gunluk_kayip", _ikmal_kaybi))
	_ikmal_col_carpani = float(ikmal_ayari.get("col_carpani", _ikmal_col_carpani))
	_saatlik_kayip_orani = float(ayarlar.get("saatlik_kayip_orani", _saatlik_kayip_orani))
	_cekilme_esigi = float(ayarlar.get("cekilme_esigi", _cekilme_esigi))

	var ekonomi_ayarlari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("ekonomi", {})
	_sanayi_gsyh_bolen = float(ekonomi_ayarlari.get("sanayi_gsyh_bolen", _sanayi_gsyh_bolen))
	_isgal_cezasi_gun = int(ekonomi_ayarlari.get("isgal_cezasi_gun", _isgal_cezasi_gun))
	_isgal_cezasi_orani = float(ekonomi_ayarlari.get("isgal_cezasi_orani", _isgal_cezasi_orani))
	_tumen_maliyeti = BirlikTurleri.maliyet(BirlikTurleri.VARSAYILAN)
	_tumen_suresi_saat = BirlikTurleri.sure_saat(BirlikTurleri.VARSAYILAN)
	_fabrika_maliyeti = float(ekonomi_ayarlari.get("fabrika_maliyeti", _fabrika_maliyeti))
	_fabrika_suresi_saat = int(ekonomi_ayarlari.get("fabrika_suresi_saat", _fabrika_suresi_saat))
	_fabrika_sanayi_artisi = float(ekonomi_ayarlari.get("fabrika_sanayi_artisi", _fabrika_sanayi_artisi))

	var tahkimat_ayarlari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("tahkimat", {})
	_tahkimat_azami = int(tahkimat_ayarlari.get("azami_seviye", _tahkimat_azami))
	_tahkimat_avantaji = float(tahkimat_ayarlari.get("seviye_avantaji", _tahkimat_avantaji))
	_tahkimat_taban_maliyet = float(tahkimat_ayarlari.get("taban_maliyet", _tahkimat_taban_maliyet))
	_tahkimat_suresi_saat = int(tahkimat_ayarlari.get("sure_saat", _tahkimat_suresi_saat))
	var altyapi_ayarlari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("altyapi", {})
	_altyapi_azami = int(altyapi_ayarlari.get("azami_seviye", _altyapi_azami))
	_altyapi_taban_maliyet = float(altyapi_ayarlari.get("taban_maliyet", _altyapi_taban_maliyet))
	_altyapi_suresi_saat = int(altyapi_ayarlari.get("sure_saat", _altyapi_suresi_saat))
	_altyapi_hiz_payi = float(altyapi_ayarlari.get("hiz_payi", _altyapi_hiz_payi))
	_yz_altyapi_olasiligi = float(altyapi_ayarlari.get("yz_olasilik", _yz_altyapi_olasiligi))
	birlikler_degisti.connect(_oyuncu_gorunurlugunu_guncelle)
	bolge_sahipligi_degisti.connect(_oyuncu_gorunurlugunu_guncelle)
	# Lambda değil yöntem bağlanır: kendine bağlı bir lambda Oyun'u kendi sinyalinde tutup
	# hiç serbest bırakılmamasına (sızıntı) yol açıyordu.
	oyuncu_secildi.connect(_oyuncu_secilince)

	var ordu_ayarlari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("ordu", {})
	_baslangic_gucu = float(ordu_ayarlari.get("baslangic_gucu", _baslangic_gucu))

	var yz_ayarlari: Dictionary = VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("yapay_zeka", {})
	_yz_fabrika_olasiligi = float(yz_ayarlari.get("fabrika_olasiligi", _yz_fabrika_olasiligi))
	_yz_saldiri_esigi = float(yz_ayarlari.get("saldiri_esigi", _yz_saldiri_esigi))
	_yz_savas_ilani_gun_araligi = int(yz_ayarlari.get("savas_ilani_gun_araligi", _yz_savas_ilani_gun_araligi))
	_yz_savas_ilani_esigi = float(yz_ayarlari.get("savas_ilani_esigi", _yz_savas_ilani_esigi))
	_yz_ticaret_ortagi_savas_carpani = float(yz_ayarlari.get("ticaret_ortagi_savas_carpani",
			_yz_ticaret_ortagi_savas_carpani))
	_yz_savas_sandigi_gun = float(yz_ayarlari.get("savas_sandigi_gun", _yz_savas_sandigi_gun))
	_yz_uzak_savas_baris_gun = int(yz_ayarlari.get("uzak_savas_baris_gun", _yz_uzak_savas_baris_gun))
	_yz_seyrek_karar_araligi = maxi(1, int(yz_ayarlari.get("seyrek_karar_araligi_gun", _yz_seyrek_karar_araligi)))
	_yz_baris_ordu_carpani = float(yz_ayarlari.get("baris_ordu_carpani", _yz_baris_ordu_carpani))
	_yz_savas_ilani_olasiligi = float(yz_ayarlari.get("savas_ilani_olasiligi", _yz_savas_ilani_olasiligi))
	_yz_azami_eszamanli_savas = int(yz_ayarlari.get("azami_eszamanli_savas", _yz_azami_eszamanli_savas))
	_yz_oyuncuya_dokunulmazlik_gun = int(yz_ayarlari.get("oyuncuya_dokunulmazlik_gun", _yz_oyuncuya_dokunulmazlik_gun))
	_yz_tur_agirliklari = yz_ayarlari.get("tur_agirliklari", _yz_tur_agirliklari)
	_yz_karsi_tur_bonusu = float(yz_ayarlari.get("karsi_tur_bonusu", _yz_karsi_tur_bonusu))
	_yz_arastirma_olasiligi = float(yz_ayarlari.get("arastirma_olasiligi", _yz_arastirma_olasiligi))
	_yz_tahkimat_olasiligi = float(yz_ayarlari.get("tahkimat_olasiligi", _yz_tahkimat_olasiligi))
	_yz_uretim_net_payi = float(yz_ayarlari.get("uretim_net_payi", _yz_uretim_net_payi))
	_yz_terhis_borc_orani = float(yz_ayarlari.get("terhis_borc_orani", _yz_terhis_borc_orani))
	_yz_gunluk_azami_terhis = int(yz_ayarlari.get("gunluk_azami_terhis", _yz_gunluk_azami_terhis))
	_cikarma_menzili = float((VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("hareket", {}) as Dictionary)
			.get("cikarma_menzili", _cikarma_menzili))
	_yz_toplanma_mesafe_olcegi = float(yz_ayarlari.get("toplanma_mesafe_olcegi", _yz_toplanma_mesafe_olcegi))
	_yz_terhis_ongoru_gun = int(yz_ayarlari.get("terhis_ongoru_gun", _yz_terhis_ongoru_gun))
	_ulke_birlik_bolgelerini_hesapla()
	ekonomi.baslangic_hazinelerini_kur(self)
	ekonomi.piyasa.kur(self)
	ticaret.kur(self)
	_yz_muttefik_gucu_payi = float((VeriOkuyucu.sozluk_oku(DENGE_DOSYASI).get("diplomasi", {}) as Dictionary)
			.get("muttefik_gucu_payi", _yz_muttefik_gucu_payi))


## Verilen bölgedeki tümenler.
func bolgedeki_birlikler(bolge_id: String) -> Array[Birlik]:
	var sonuc: Array[Birlik] = []
	for birlik: Birlik in birlikler:
		if birlik.bolge_id == bolge_id:
			sonuc.append(birlik)
	return sonuc


## Verilen tümenleri (hepsi aynı bölgede olmalı) hedef bölgeye yürütür. Süre, YolBulucu'dan
## (kara komşuluğu mesafeyle orantılı, deniz yolu daha yavaş) gelir. Hedef kendi toprağın değilse,
## yalnızca hedefin sahibiyle savaştaysan kabul edilir. Tümen yalnızca kendi ve müttefik toprağından
## geçer; cepheyi atlayıp düşmanın gerisine inemez (bkz. _asker_yolu). `su_anki_saat`, Zaman.toplam_saat
## değeridir; Oyun'un Zaman autoload'ına bağlı olmadan sınanabilmesi için parametre olarak
## alınır. `tasinacaklar` boşsa ya da yürütme kabul edilmezse false döner.
func birlikleri_yurut(tasinacaklar: Array[Birlik], hedef_bolge_id: String, su_anki_saat: int) -> bool:
	if tasinacaklar.is_empty():
		return false
	var kaynak_bolge_id: String = tasinacaklar[0].bolge_id
	# Emri veren, bastığı toprağın değil tümenin sahibidir (düşman toprağından da eve dönülebilir).
	var sahip: String = tasinacaklar[0].sahip
	var hedef_sahibi: Ulke = dunya.bolgenin_sahibi(hedef_bolge_id)
	if not dunya.bolgeler.has(kaynak_bolge_id) or hedef_sahibi == null:
		return false
	if sahip != hedef_sahibi.id and not savasta_mi(sahip, hedef_sahibi.id):
		return false
	var yol: Array[String] = _asker_yolu(sahip, kaynak_bolge_id, hedef_bolge_id)
	if yol.size() < 2:
		return false
	_yola_cikar(tasinacaklar, yol, su_anki_saat)
	return true


## Tümenleri verilen yola çıkarır: varış saati en yavaş tümene, Lojistik teknolojisine, hareket
## bonusuna ve özgün binaya göre hesaplanır.
func _yola_cikar(tasinacaklar: Array[Birlik], yol: Array[String], su_anki_saat: int) -> void:
	var sahip: String = tasinacaklar[0].sahip
	var hedef_bolge_id: String = yol[yol.size() - 1]
	var sure: float = 0.0
	for i: int in yol.size() - 1:
		sure += dunya.yol_bulucu.adim_suresi(yol[i], yol[i + 1]) * altyapi_hiz_carpani(yol[i], yol[i + 1])
	# Yığın en yavaş tümeninin hızıyla yürür; Lojistik teknolojisi süreyi kısaltır.
	var carpan: float = 0.0
	for birlik: Birlik in tasinacaklar:
		carpan = maxf(carpan, BirlikTurleri.hareket_carpani(birlik.tur)
				/ (1.0 + Ozgun.ozellik_degeri(birlik, "hizli", 0.0)))
	sure *= carpan / (Teknoloji.hiz_carpani(teknoloji_seviyesi(sahip, "lojistik"))
			* (1.0 + UlkeBonuslari.deger(sahip, "hareket_hizi")) * (1.0 + ozgun.deger(sahip, "hiz")))
	# Son adım deniz yoluysa, muharebede saldırgan deniz cezası alır (bkz. _muharebeyi_coz).
	var onceki_bolge_id: String = yol[yol.size() - 2]
	var denizden: bool = dunya.bolgeler[onceki_bolge_id].deniz_gecisleri.has(hedef_bolge_id)
	var nehirden: bool = dunya.nehirli_mi(onceki_bolge_id, hedef_bolge_id)

	var varis: int = su_anki_saat + maxi(1, roundi(sure))
	for birlik: Birlik in tasinacaklar:
		birlik.hedef_bolge_id = hedef_bolge_id
		birlik.varis_saati = varis
		birlik.cikis_saati = su_anki_saat
		birlik.son_adim_deniz_mi = denizden
		birlik.son_adim_nehir_mi = nehirden
	_en_yakin_varis = varis if _en_yakin_varis < 0 else mini(_en_yakin_varis, varis)
	birlikler_degisti.emit()


## Gün başında yabancı topraktaki tümenler (TASARIM 8, "Eve dönüş"): savaşta olmadığı bir ülkenin
## toprağında duran tümen kendi en yakın bölgesine döner; savaştığı ülkenin savunmasız bölgesinde
## duran tümen orayı ele geçirir.
func _yabanci_topraktakileri_isle(su_anki_saat: int) -> void:
	var donecekler: Dictionary[String, Array] = {}  # "sahip|bölge" -> tümenler
	var dusmandakiler: Array[Birlik] = []
	for birlik: Birlik in birlikler:
		if birlik.hedef_bolge_id != "":
			continue
		var bolge: Bolge = dunya.bolgeler.get(birlik.bolge_id)
		if bolge == null or bolge.sahip == birlik.sahip:
			continue
		if savasta_mi(birlik.sahip, bolge.sahip):
			dusmandakiler.append(birlik)
		else:
			(donecekler.get_or_add("%s|%s" % [birlik.sahip, bolge.id], []) as Array).append(birlik)
	var oyuncununkiler: int = 0
	var son_bolge: String = ""
	for anahtar: String in donecekler:
		var tumenler: Array[Birlik] = []
		tumenler.assign(donecekler[anahtar])
		var hedef: String = _en_yakin_kendi_bolgesi(tumenler[0].sahip, tumenler[0].bolge_id)
		if hedef == "":
			continue
		if tumenler[0].sahip == oyuncu_ulkesi:
			oyuncununkiler += tumenler.size()
			son_bolge = tumenler[0].bolge_id
		var yol: Array[String] = dunya.yol_bulucu.en_kisa_yol(tumenler[0].bolge_id, hedef)
		if yol.size() >= 2:
			_yola_cikar(tumenler, yol, su_anki_saat)
		else:
			for birlik: Birlik in tumenler:
				birlik.bolge_id = hedef
			_dizini_gecersiz_kil()
	if oyuncununkiler > 0:
		bildirim_gonder.emit(Dil.m("%d tümenin yabancı topraktan eve dönüyor.") % oyuncununkiler, son_bolge)
	if not dusmandakiler.is_empty():
		if _saat_dizini_saati < 0:
			_dizini_kur(su_anki_saat)
		_bos_dusman_bolgelerini_isgal_et(dusmandakiler, su_anki_saat)


func _en_yakin_kendi_bolgesi(ulke_id: String, bolge_id: String) -> String:
	var konum: Vector2 = dunya.bolgeler[bolge_id].konum
	var secilen: String = ""
	var en_yakin: float = INF
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		var uzaklik: float = konum.distance_squared_to(bolge.konum)
		if uzaklik < en_yakin:
			en_yakin = uzaklik
			secilen = bolge.id
	return secilen


## Bir tümen `kaynak`tan komşusu olan düşman bölgesi `hedef`e girebilir mi? Kara komşusuna her zaman;
## denizden `_cikarma_menzili` içindeyse ya da iki kıyıdan birinde kendi filosu duruyorsa.
func cikarma_yapilabilir_mi(ulke_id: String, kaynak: Bolge, hedef: Bolge) -> bool:
	if kaynak.kara_komsulari.has(hedef.id) or kaynak.konum.distance_to(hedef.konum) <= _cikarma_menzili:
		return true
	for filo: Filo in donanma.filolar:
		if filo.sahip == ulke_id and not filo.yuruyor_mu() and (filo.bolge_id == kaynak.id or filo.bolge_id == hedef.id):
			return true
	return false


## Emir kabul edilmediyse nedeni (oyuncuya gösterilir); hedef zaten gidilecek bir yer değilse boş.
func yurume_engeli(sahip: String, hedef_bolge_id: String) -> String:
	var hedef: Bolge = dunya.bolgeler.get(hedef_bolge_id)
	if hedef == null:
		return ""
	if hedef.sahip == sahip:
		return Dil.m("Yol yok: yalnızca kendi ve müttefik toprağından geçilir.")
	if not savasta_mi(sahip, hedef.sahip):
		return ""
	for komsu: Bolge in dunya.bolgenin_deniz_gecisleri(hedef_bolge_id):
		if komsu.sahip == sahip and not cikarma_yapilabilir_mi(sahip, komsu, hedef):
			return Dil.m("Kıyı çok uzak: çıkarma için filo götür.")
	return Dil.m("Ulaşılamıyor: önce sınırdaki bölgeyi al.")


## Askerin yolu: yalnızca kendi ve müttefik toprağından geçer; hedef düşman bölgesiyse yolun son adımı
## sınırdan ya da menzil içindeki denizden olur. Kendi toprağının iki kopuk parçası arasında (ör.
## Alaska) kıyıdan kıyıya deniz nakliyesi yapılır.
func _asker_yolu(ulke_id: String, kaynak_id: String, hedef_id: String) -> Array[String]:
	var gecilebilir: Dictionary[String, bool] = {ulke_id: true}
	for muttefik: Variant in diplomasi.muttefikleri(ulke_id):
		gecilebilir[str(muttefik)] = true
	var hedef: Bolge = dunya.bolgeler[hedef_id]
	var kapali: Array[Vector2i] = []
	if hedef.sahip != ulke_id:
		for komsu: Bolge in dunya.bolgenin_deniz_gecisleri(hedef_id):
			if gecilebilir.has(komsu.sahip) and not cikarma_yapilabilir_mi(ulke_id, komsu, hedef):
				kapali.append(dunya.yol_bulucu.bolge_cifti(komsu.id, hedef_id))
	var yol: Array[String] = _gecitleri_gozeterek_yol(ulke_id, kaynak_id, hedef_id, gecilebilir, kapali)
	if yol.is_empty() and hedef.sahip == ulke_id and dunya.bolgeler[kaynak_id].kiyi and hedef.kiyi:
		var abluka: Dictionary[String, bool] = donanma.abluka_bolgeleri(self, ulke_id)
		if not abluka.has(kaynak_id) and not abluka.has(hedef_id):
			yol = [kaynak_id, hedef_id]
	return yol


## Askeri hareket yolu: savaştığı bir ülkenin tuttuğu geçitten (bkz. Ticaret) geçemez. Böyle
## geçitlerin kontrol bölgeleri (yolun başı ya da sonu değilse) ve geçitten geçen deniz kenarları
## bu arama için kapatılır; yol daha uzun yoldan dolaşır ya da bulunamaz. `gecilebilir`: toprağından
## geçilebilen ülkeler; `ciftler`: ayrıca kapatılacak bölge çiftleri.
func _gecitleri_gozeterek_yol(ulke_id: String, kaynak_bolge_id: String, hedef_bolge_id: String,
		gecilebilir: Dictionary[String, bool], ciftler: Array[Vector2i]) -> Array[String]:
	var bolgeler: Array[String] = []
	for gecit: Dictionary in ticaret.gecitler:
		var dusman: bool = false
		for sahip: String in ticaret.gecit_sahipleri(self, gecit["id"]):
			if sahip != ulke_id and savasta_mi(ulke_id, sahip):
				dusman = true
				break
		if not dusman:
			continue
		for bolge_id: String in gecit["kontrol"]:
			if bolge_id != kaynak_bolge_id and bolge_id != hedef_bolge_id:
				bolgeler.append(bolge_id)
		for kenar: Array in (ticaret.gecit_kenarlari.get(gecit["id"], []) as Array):
			ciftler.append(dunya.yol_bulucu.bolge_cifti(kenar[0], kenar[1]))
	# Deniz hakimiyeti: düşman filosunun üstün olduğu kıyıdan ya da kıyıya denizden geçilemez.
	for bolge_id: String in donanma.abluka_bolgeleri(self, ulke_id):
		for komsu_id: String in dunya.bolgeler[bolge_id].deniz_gecisleri:
			ciftler.append(dunya.yol_bulucu.bolge_cifti(bolge_id, komsu_id))
	if bolgeler.is_empty() and ciftler.is_empty():
		return dunya.yol_bulucu.izinli_yol(kaynak_bolge_id, hedef_bolge_id, gecilebilir)
	var kayit: Dictionary = dunya.yol_bulucu.gecici_kapat(bolgeler, ciftler)
	var yol: Array[String] = dunya.yol_bulucu.izinli_yol(kaynak_bolge_id, hedef_bolge_id, gecilebilir)
	dunya.yol_bulucu.geri_ac(kayit)
	return yol


## Verilen tümenleri yarıya ayırır ve ayrılan yarıyı döndürür; kalan yarı `stok`ta, aynı
## bölgede kalır. Tek tümen varsa gücü ikiye bölünüp yeni bir tümen oluşturulur (güç 2'den
## azsa bölünemeyecek kadar küçüktür, boş dizi döner). Birden çok tümen varsa sayıca yarısı
## ayrılır (3 tümende 1'i ayrılır, 2'si kalır). Bölünen özgün tümenin yeni yarısı, ülkenin özgün
## tümen sınırı dolmadıysa özgün olur.
func yariya_ayir(stok: Array[Birlik]) -> Array[Birlik]:
	if stok.is_empty():
		return []
	if stok.size() == 1:
		var tek: Birlik = stok[0]
		if tek.guc < 2.0:
			return []
		var yeni: Birlik = Birlik.new()
		yeni.sahip = tek.sahip
		yeni.tur = tek.tur
		yeni.ozgun = tek.ozgun and Ozgun.kurulabilir_mi(self, tek.sahip)
		yeni.bolge_id = tek.bolge_id
		yeni.guc = tek.guc / 2.0
		tek.guc -= yeni.guc
		birlikler.append(yeni)
		_saat_dizini_saati = -1
		birlikler_degisti.emit()
		return [yeni]
	@warning_ignore("integer_division")
	return stok.slice(0, stok.size() / 2)


## Zaman ilerledikçe çağrılır; varış saatine ulaşan tümenleri hedeflerine taşır. Boş bir
## düşman bölgesine varan tümen orayı ele geçirir. Ardından bütün muharebeler bir saat ilerler.
##
## Bu işlev her oyun saatinde bütün tümenleri gezer; varışlar, bölge dizini ve çekişmeli
## bölgeler tek geçişte bulunur (bkz. _dizini_kur).
func saat_ilerledi(su_anki_saat: int) -> void:
	simdiki_saat = su_anki_saat
	# Tam tarama: dizin geçersizse (terhis, iflas, teslim, yükleme), tümen sayısı dizine işlenmeden
	# değiştiyse, tümen varıyorsa ya da 24 saat geçtiyse. Yeni kurulan tümen ve muharebe kayıpları
	# dizine işlenir ve sayaç güncellenir; onlar tarama gerektirmez.
	var tam_tara: bool = _saat_dizini_saati != su_anki_saat - 1 or birlikler.size() != _son_tarama_tumen_sayisi \
			or (_en_yakin_varis >= 0 and su_anki_saat >= _en_yakin_varis) \
			or su_anki_saat - _son_tarama_saati >= 24 or su_anki_saat < _son_tarama_saati
	if _tarama_gerekli and not tam_tara:
		# Yalnızca süren muharebeler: önceki saatin (muharebeden sonra yamalanmış) dizini doğru;
		# bütün tümenleri yeniden taramak yerine yalnızca çekişmeli bölgeler yeniden çözülür.
		_saat_dizini_saati = su_anki_saat
		_tarama_gerekli = _muharebeleri_coz(_cekismeli_bolgeleri_yenile(), su_anki_saat)
		_son_tarama_tumen_sayisi = birlikler.size()
	elif _tarama_gerekli or tam_tara:
		var varanlar: Array[Birlik] = []
		var dolu_bolgeler: Array[Bolge] = _dizini_kur(su_anki_saat, varanlar)
		if not varanlar.is_empty():
			birlikler_degisti.emit()
			_bos_dusman_bolgelerini_isgal_et(varanlar, su_anki_saat)
			if _saat_dizini_saati != su_anki_saat:
				# Bir ülke teslim olup tümenleri silindi; dizin baştan kurulur.
				dolu_bolgeler = _dizini_kur(su_anki_saat)
		_tarama_gerekli = _muharebeleri_coz(dolu_bolgeler, su_anki_saat)
		_son_tarama_tumen_sayisi = birlikler.size()
		_son_tarama_saati = su_anki_saat
	else:
		# Hiçbir şey değişmedi: önceki saatin (yamalanmış) dizini hâlâ doğru.
		_saat_dizini_saati = su_anki_saat
	_insa_islerini_isle()
	_arastirmalari_isle()
	donanma.saati_isle(self, su_anki_saat)
	hava.saati_isle(self, su_anki_saat)
	_yapay_zekayi_isle(su_anki_saat)


## Bu saat varan tümenlerden, savaşta olduğu ve içinde savunan (bölgenin o anki sahibine ait)
## tümen kalmamış bir düşman bölgesine girenler orayı ele geçirir. Savunan varsa (muharebe
## sürüyorsa) işgal gerçekleşmez. Bölgelerdeki tümenler bu saatin dizininden okunur.
func _bos_dusman_bolgelerini_isgal_et(varanlar: Array[Birlik], su_anki_saat: int) -> void:
	var dizin: Dictionary[String, Array] = _saat_dizini
	for gelen: Birlik in varanlar:
		var bolge: Bolge = dunya.bolgeler.get(gelen.bolge_id)
		if bolge == null or bolge.sahip == gelen.sahip or not savasta_mi(bolge.sahip, gelen.sahip):
			continue
		var savunan_var: bool = false
		for digeri: Birlik in (dizin.get(bolge.id, []) as Array):
			if digeri.sahip == bolge.sahip:
				savunan_var = true
				break
		if not savunan_var:
			_bolgeyi_devret(bolge, gelen.sahip, su_anki_saat)


## Önceki saat çekişmeli olan bölgelerin çekişmesini (birden çok ülkenin duran tümeni var mı)
## yamalanmış dizinden yeniden belirler; hâlâ çekişmeli olanları döndürür.
func _cekismeli_bolgeleri_yenile() -> Array[Bolge]:
	var sonuc: Array[Bolge] = []
	for bolge_id: String in _onceki_cekismeliler:
		var bolge: Bolge = dunya.bolgeler.get(bolge_id)
		if bolge == null:
			continue
		var ilk: String = ""
		var cekismeli: bool = false
		for birlik: Birlik in (_saat_dizini.get(bolge_id, []) as Array):
			if birlik.hedef_bolge_id != "" or birlik.guc < ASGARI_GUC:
				continue
			if ilk == "":
				ilk = birlik.sahip
			elif ilk != birlik.sahip:
				cekismeli = true
				break
		bolge.dizin_cekismeli = cekismeli
		if cekismeli:
			sonuc.append(bolge)
	return sonuc


## Birden çok ülkenin tümeni bulunan (dolayısıyla savaşan) her bölgede muharebeyi bir saat
## ilerletir (sınamalar ve saat_ilerledi dışından çağrılmak için; dizini kendisi kurar).
func _muharebeleri_isle(su_anki_saat: int) -> void:
	_muharebeleri_coz(_dizini_kur(su_anki_saat), su_anki_saat)


## Bütün tümenleri tek geçişte gezer: `varanlar` verilirse varış saati gelenleri hedeflerine
## taşıyıp oraya ekler; her tümeni bölgesinin listesine koyar (yürüyenler dahil) ve yürümeyen
## tümenleri birden çok ülkeye ait bölgeleri çekişmeli işaretler. Listeler sözlük yerine
## bölge nesnelerinin üstünde toplanır (bkz. Bolge.dizin_damgasi); sonuç _saat_dizini'ne
## yazılır ve aynı saat yapay zekâya verilir. Tümeni olan bölgeleri, ilk tümenlerinin
## listede göründüğü sırayla döndürür.
func _dizini_kur(su_anki_saat: int, varanlar: Variant = null) -> Array[Bolge]:
	var varislari_uygula: bool = varanlar != null
	_dizin_damgasi += 1
	_en_yakin_varis = -1
	var dolu_bolgeler: Array[Bolge] = []
	for birlik: Birlik in birlikler:
		# Önce tamsayı karşılaştırılır (yürümeyen tümende varis_saati -1'dir).
		if varislari_uygula and birlik.varis_saati >= 0 and su_anki_saat >= birlik.varis_saati \
				and birlik.hedef_bolge_id != "":
			birlik.bolge_id = birlik.hedef_bolge_id
			birlik.hedef_bolge_id = ""
			birlik.varis_saati = -1
			(varanlar as Array[Birlik]).append(birlik)
		var bolge: Bolge = dunya.bolgeler.get(birlik.bolge_id)
		if bolge == null:
			continue
		if bolge.dizin_damgasi != _dizin_damgasi:
			bolge.dizin_damgasi = _dizin_damgasi
			bolge.dizin_birlikleri = [birlik]
			bolge.dizin_ilk_sahip = ""
			bolge.dizin_cekismeli = false
			dolu_bolgeler.append(bolge)
		else:
			bolge.dizin_birlikleri.append(birlik)
		if birlik.hedef_bolge_id != "":
			if _en_yakin_varis < 0 or birlik.varis_saati < _en_yakin_varis:
				_en_yakin_varis = birlik.varis_saati
			continue  # Yürüyor.
		if bolge.dizin_ilk_sahip == "":
			bolge.dizin_ilk_sahip = birlik.sahip
		elif bolge.dizin_ilk_sahip != birlik.sahip:
			bolge.dizin_cekismeli = true
	var dizin: Dictionary[String, Array] = {}
	for bolge: Bolge in dolu_bolgeler:
		dizin[bolge.id] = bolge.dizin_birlikleri
	_saat_dizini = dizin
	_saat_dizini_saati = su_anki_saat
	return dolu_bolgeler


## _dizini_kur()'un çekişmeli işaretlediği bölgelerde muharebeleri çözer ve dizini yamalar.
## En az bir muharebe olduysa true döner.
func _muharebeleri_coz(dolu_bolgeler: Array[Bolge], su_anki_saat: int) -> bool:
	var muharebe_oldu: bool = false
	var dizin: Dictionary[String, Array] = _saat_dizini
	var cekismeliler: Dictionary[String, bool] = {}
	for bolge: Bolge in dolu_bolgeler:
		if not bolge.dizin_cekismeli or not _muharebe_var_mi(bolge):
			continue
		muharebe_oldu = true
		cekismeliler[bolge.id] = true
		if not _onceki_cekismeliler.has(bolge.id):
			muharebe_basladi.emit(bolge.id)
		var bolge_id: String = bolge.id
		var katilanlar: Array[Birlik] = []
		for birlik: Birlik in (dizin[bolge_id] as Array):
			if birlik.hedef_bolge_id == "":
				katilanlar.append(birlik)
		_muharebeyi_coz(bolge, katilanlar, su_anki_saat)
		# Dizini yamala: ölenler (ya da geri çekilecek yeri olmadığı için yok olanlar) çıkar,
		# geri çekilenler yeni bölgelerine geçer.
		var kalanlar: Array = []
		for birlik: Birlik in (dizin[bolge_id] as Array):
			if birlik.guc < ASGARI_GUC:
				continue
			if birlik.bolge_id == bolge_id:
				kalanlar.append(birlik)
			else:
				var yeni_liste: Array = dizin.get(birlik.bolge_id, [])
				yeni_liste.append(birlik)
				dizin[birlik.bolge_id] = yeni_liste
		dizin[bolge_id] = kalanlar
	_onceki_cekismeliler = cekismeliler
	return muharebe_oldu


## Bölgede hem sahibinin hem de onunla savaşan bir ülkenin duran tümeni var mı (dizinden)?
func _muharebe_var_mi(bolge: Bolge) -> bool:
	var savunan: bool = false
	var saldiran: bool = false
	for birlik: Birlik in (_saat_dizini.get(bolge.id, []) as Array):
		if birlik.hedef_bolge_id != "":
			continue
		if birlik.sahip == bolge.sahip:
			savunan = true
		elif savasta_mi(birlik.sahip, bolge.sahip):
			saldiran = true
		if savunan and saldiran:
			return true
	return false


## Bir bölgedeki muharebeyi bir saat ilerletir: her iki taraf, karşı tarafın verdiği hasarla
## orantılı kayıp alır (bkz. _verilen_hasar: tür, üstünlük üçgeni, teknoloji, savunan
## avantajı, tahkimat ve deniz cezası orada hesaplanır). Aynı bölgedeki karışık yığın tek bir
## muharebedir. Güç ASGARI_GUC altına düşen tümen yok sayılır. Bir taraf tükenirse ya da belirgin biçimde geride kalırsa (CEKILME_ESIGI)
## geri çekilir: en yakın dost komşu bölgeye taşınır, yoksa yok olur. Savunan tükenir ya da
## çekilirse (ikisinde de bölgede artık savunan kalmaz) bölge hemen saldırganın olur.
func _muharebeyi_coz(bolge: Bolge, katilanlar: Array[Birlik], su_anki_saat: int) -> void:
	var savunanlar: Array[Birlik] = []
	var saldiranlar: Array[Birlik] = []
	for birlik: Birlik in katilanlar:
		if birlik.sahip == bolge.sahip:
			savunanlar.append(birlik)
		elif savasta_mi(birlik.sahip, bolge.sahip):
			saldiranlar.append(birlik)
	if savunanlar.is_empty() or saldiranlar.is_empty():
		return

	var savunanin_hasari: float = _verilen_hasar(savunanlar, saldiranlar, false, bolge)
	var saldiranin_hasari: float = _verilen_hasar(saldiranlar, savunanlar, true, bolge)
	_hasar_uygula(savunanlar, saldiranin_hasari * _saatlik_kayip_orani)
	_hasar_uygula(saldiranlar, savunanin_hasari * _saatlik_kayip_orani)
	_olenleri_temizle(savunanlar)
	_olenleri_temizle(saldiranlar)
	for birlik: Birlik in savunanlar + saldiranlar:
		_tecrube_ekle(birlik, Tecrube.saatlik())
	birlikler_degisti.emit()

	if saldiranlar.is_empty():
		_komutan_zaferi(savunanlar)
		return  # Saldırgan tükendi; savunan (varsa) bölgede kalır.
	if savunanlar.is_empty():
		_zafer_tecrubesi(saldiranlar)
		_bolgeyi_devret(bolge, saldiranlar[0].sahip, su_anki_saat)
		return

	# Taraflardan biri belirgin şekilde geride kaldıysa geri çekilir. Savunan çekilirse
	# bölgeyi fiilen terk etmiş olur; bölge hemen saldırganın olur (boş bölge gibi).
	var yeni_savunan_guc: float = _toplam_guc(savunanlar)
	var yeni_saldiran_guc: float = _toplam_guc(saldiranlar)
	if yeni_savunan_guc < _cekilme_esigi * yeni_saldiran_guc:
		_geri_cek(savunanlar, bolge.id)
		_zafer_tecrubesi(saldiranlar)
		_bolgeyi_devret(bolge, saldiranlar[0].sahip, su_anki_saat)
	elif yeni_saldiran_guc < _cekilme_esigi * yeni_savunan_guc:
		_geri_cek(saldiranlar, bolge.id)
		_komutan_zaferi(savunanlar)


## Tümene tecrübe ekler (TASARIM 8j); oyuncunun tümeni Usta ya da Seçkin olunca bildirim gelir.
func _tecrube_ekle(birlik: Birlik, miktar: float) -> void:
	var onceki: int = Tecrube.seviye(birlik.tecrube)
	birlik.tecrube = minf(Tecrube.AZAMI, birlik.tecrube + miktar)
	var yeni: int = Tecrube.seviye(birlik.tecrube)
	if yeni > onceki and yeni >= 2 and birlik.sahip == oyuncu_ulkesi:
		var bolge: Bolge = dunya.bolgeler.get(birlik.bolge_id)
		bildirim_gonder.emit(Dil.m("%s tümenin %s oldu: %s.") % [Ozgun.tumen_adi(birlik), Tecrube.ad(yeni),
				bolge.ad if bolge != null else ""], birlik.bolge_id)


func _zafer_tecrubesi(saldiranlar: Array[Birlik]) -> void:
	for birlik: Birlik in saldiranlar:
		_tecrube_ekle(birlik, Tecrube.zafer())
	_komutan_zaferi(saldiranlar)


## Muharebeyi kazanan taraftaki komutanlar zafer kazanır (TASARIM 8k); oyuncunun komutanı
## yükselince bildirim gelir.
func _komutan_zaferi(kazananlar: Array[Birlik]) -> void:
	if kazananlar.is_empty():
		return
	for id: int in komutanlar.zafer_kazandi(kazananlar):
		var k: Dictionary = komutanlar.komutan(id)
		if str(k.get("ulke", "")) == oyuncu_ulkesi:
			var konum: String = kazananlar[0].bolge_id
			bildirim_gonder.emit(Dil.m("Komutanın %s yükseldi: %d. seviye.") % [Komutanlar.ad(k), int(k["seviye"])], konum)


## Bir tarafın karşı tarafa bir saatte verdiği hasar (kayıp oranı uygulanmadan önce).
##
## Her tümen gücü × türünün saldırı (saldırıyorsa) ya da savunma (savunuyorsa) çarpanı kadar
## hasar verir. Üstünlük üçgeni: karşı tarafta, bu tümenin üstün geldiği türün güç payı
## kadar `ustunluk_bonusu` (%50) eklenir; karşı taraf tamamen o türdense hasar 1,5 katıdır.
## Silah teknolojisi hasarı artırır; denizden gelen saldırgan deniz cezası alır (Lojistik
## bunu hafifletir). Savunan taraf ayrıca savunan avantajı ve bölgenin tahkimatı kadar güçlüdür.
## Özgün tümenler kendi çarpanlarını, özgün bina ev sahibi savunana katkısını ekler (bkz. Ozgun).
func _verilen_hasar(verenler: Array[Birlik], alanlar: Array[Birlik], saldiriyor: bool, bolge: Bolge) -> float:
	var alan_toplam: float = _toplam_guc(alanlar)
	var paylar: Dictionary[String, float] = {}
	if alan_toplam > 0.0:
		for birlik: Birlik in alanlar:
			paylar[birlik.tur] = paylar.get(birlik.tur, 0.0) + birlik.guc / alan_toplam
	var bonus: float = BirlikTurleri.ustunluk_bonusu()

	var toplam: float = 0.0
	for birlik: Birlik in verenler:
		var carpan: float = BirlikTurleri.saldiri(birlik.tur) if saldiriyor else BirlikTurleri.savunma(birlik.tur)
		var ustunluk: float = bonus
		var cezasiz: bool = false
		if birlik.ozgun:
			ustunluk += Ozgun.ozellik_degeri(birlik, "avci", 0.0)
			cezasiz = Ozgun.ozelligi_mi(birlik, "kiyi")
			carpan *= Ozgun.hasar_carpani(dunya, birlik, saldiriyor, bolge)
		carpan *= 1.0 + ustunluk * paylar.get(BirlikTurleri.yener(birlik.tur), 0.0)
		carpan *= Teknoloji.saldiri_carpani(teknoloji_seviyesi(birlik.sahip, "silah"))
		if birlik.tur == "zirhli":
			carpan *= ekonomi.piyasa.zirhli_carpani(birlik.sahip)  # Petrol açığı zırhlıyı yavaşlatır.
		if birlik.sahip == oyuncu_ulkesi:
			carpan *= zorluk_carpani("hasar")
		if saldiriyor and birlik.son_adim_deniz_mi and not cezasiz:
			carpan *= minf(1.0, _deniz_cezasi + Teknoloji.deniz_cezasi_azalisi(teknoloji_seviyesi(birlik.sahip, "lojistik"))
					+ UlkeBonuslari.deger(birlik.sahip, "deniz_saldirisi"))
		if saldiriyor and birlik.son_adim_nehir_mi and not cezasiz:
			carpan *= _nehir_cezasi
		carpan *= hava.destek_carpani(self, birlik.sahip, bolge)
		carpan *= Tecrube.carpan(birlik.tecrube)
		toplam += birlik.guc * carpan
	toplam *= komutanlar.hasar_carpani(self, verenler, saldiriyor, bolge.id)
	if not saldiriyor:
		toplam *= _savunan_avantaji * tahkimat_carpani(bolge) * arazi_savunma_carpani(bolge.id)
		# Ülke bonusu ve özgün bina: ev sahibi olduğu (kendi asıl toprağındaki) bölgeyi savunurken.
		if bolge.ev_sahibi == bolge.sahip:
			toplam *= (1.0 + UlkeBonuslari.deger(bolge.sahip, "kendi_toprak_savunmasi")) \
					* (1.0 + ozgun.deger(bolge.sahip, "savunma"))
	return toplam


## Bir sınırı geçerken adım süresinin çarpanı: iki bölgenin altyapısından küçüğü kadar seviye başına
## `_altyapi_hiz_payi` kısalır (TASARIM 8n).
func altyapi_hiz_carpani(bolge_a: String, bolge_b: String) -> float:
	var a: Bolge = dunya.bolgeler.get(bolge_a)
	var b: Bolge = dunya.bolgeler.get(bolge_b)
	if a == null or b == null:
		return 1.0
	return 1.0 - _altyapi_hiz_payi * mini(a.altyapi, b.altyapi)


## Bölgede savunanın araziden aldığı çarpan (dağda ×1,3).
func arazi_savunma_carpani(bolge_id: String) -> float:
	return _dag_savunma if dunya.arazi_turu(bolge_id) == "dag" else 1.0


## İkmal (TASARIM 8c): duran tümen, bölgesi kendisinin ya da müttefikinin ise, böyle bir bölgeye
## kara komşusuysa, o kıyıda kendi filosu duruyorsa ya da iki adım ötede yollu (altyapı ≥ 1) böyle bir
## bölge varsa ikmallidir.
func ikmalli_mi(birlik: Birlik) -> bool:
	var bolge: Bolge = dunya.bolgeler.get(birlik.bolge_id)
	if bolge == null:
		return true
	if _dost_mu(birlik.sahip, bolge.sahip):
		return true
	for komsu_id: String in bolge.kara_komsulari:
		if _dost_mu(birlik.sahip, dunya.bolgeler[komsu_id].sahip):
			return true
	for filo: Filo in donanma.bolgedeki_filolar(bolge.id):
		if filo.sahip == birlik.sahip:
			return true
	# Yol ikmali bir bölge öteye taşır (TASARIM 8n).
	for komsu_id: String in bolge.kara_komsulari:
		for ote_id: String in dunya.bolgeler[komsu_id].kara_komsulari:
			var ote: Bolge = dunya.bolgeler[ote_id]
			if ote.altyapi >= 1 and _dost_mu(birlik.sahip, ote.sahip):
				return true
	return false


func _dost_mu(ulke_id: String, sahip: String) -> bool:
	return sahip == ulke_id or diplomasi.muttefik_mi(ulke_id, sahip)


## Gün başında ikmalsiz tümenler güç kaybeder (çölde fazla); güç ASGARI_GUC altına düşen silinir.
## Oyuncunun ikmalsiz tümeni ilk kez olunca bildirim gelir.
func _ikmali_isle() -> void:
	var oyuncununkiler: int = 0
	var olen: bool = false
	var lojistik: Dictionary = komutanlar.ikmal_carpanlari(self)
	for birlik: Birlik in birlikler:
		if birlik.yuruyor_mu() or Ozgun.ozelligi_mi(birlik, "kendine_yeter") or ikmalli_mi(birlik):
			continue
		var kayip: float = _ikmal_kaybi * (_ikmal_col_carpani if dunya.arazi_turu(birlik.bolge_id) == "col" else 1.0)
		kayip *= float(lojistik.get("%s|%s" % [birlik.sahip, birlik.bolge_id], 1.0))
		birlik.guc -= birlik.guc * kayip
		if birlik.guc < ASGARI_GUC:
			olen = true
		if birlik.sahip == oyuncu_ulkesi:
			oyuncununkiler += 1
	if olen:
		var kalanlar: Array[Birlik] = []
		for birlik: Birlik in birlikler:
			if birlik.guc >= ASGARI_GUC:
				kalanlar.append(birlik)
		birlikler = kalanlar
		_dizini_gecersiz_kil()
	if oyuncu_ulkesi != "" and oyuncununkiler > 0 and _oyuncu_ikmalsiz == 0:
		bildirim_gonder.emit(Dil.m("%d tümenin ikmalsiz: kendi toprağından uzakta günde güç kaybediyor.") % oyuncununkiler, "")
	_oyuncu_ikmalsiz = oyuncununkiler


## Bölgede savunanın tahkimattan aldığı çarpan (seviye başına +%15).
func tahkimat_carpani(bolge: Bolge) -> float:
	return 1.0 + _tahkimat_avantaji * bolge.tahkimat


## Muharebe hasarını tümenlere güçleriyle orantılı dağıtır; her tümenin payı, sahibinin
## Savunma teknolojisi çarpanına bölünür (Savunma araştırmış ülke daha az kayıp verir).
func _hasar_uygula(liste: Array[Birlik], toplam_kayip: float) -> void:
	var toplam_guc: float = _toplam_guc(liste)
	if toplam_guc <= 0.0:
		return
	var oran: float = toplam_kayip / toplam_guc
	for birlik: Birlik in liste:
		var kayip: float = birlik.guc * oran / Teknoloji.savunma_carpani(teknoloji_seviyesi(birlik.sahip, "savunma"))
		if birlik.ozgun:
			kayip *= 1.0 - Ozgun.ozellik_degeri(birlik, "dayanikli", 0.0)
		birlik.guc -= minf(birlik.guc, kayip)


## Bir bölgenin sahibini değiştirir, tahkimatını ve özgün binasını bir seviye düşürür, ele geçirilme
## saatini (ekonomide işgal cezası için) kaydeder, haritanın güncellenmesi için sinyal yayar ve eski
## sahibinin teslim olup olmadığını denetler.
func _bolgeyi_devret(bolge: Bolge, yeni_sahip: String, su_anki_saat: int) -> void:
	# Teslim olmuş (bölgesi kalmamış) ülke bölge alamaz: aynı saatin birlik dizininde kalan eski
	# tümenleri bir muharebeyi "kazanıp" onu diriltmesin.
	if dunya.ulkenin_bolge_sayisi(yeni_sahip) == 0:
		return
	var eski_sahip: String = bolge.sahip
	if eski_sahip != yeni_sahip:
		bolge.tahkimat = maxi(0, bolge.tahkimat - 1)
		_ozgun_binayi_dusur(bolge)
	bolge.sahip = yeni_sahip
	bolge.isgal_saati = su_anki_saat
	if eski_sahip != yeni_sahip:
		ticaret.bolge_degisti(self, bolge.id, eski_sahip, yeni_sahip)
		# Barışta tazminatı kimin ödeyeceği için savaşta kaybedilen bölgeler sayılır.
		if savasta_mi(eski_sahip, yeni_sahip):
			var kayip_anahtari: String = "%s>%s" % [eski_sahip, yeni_sahip]
			savas_kayiplari[kayip_anahtari] = int(savas_kayiplari.get(kayip_anahtari, 0)) + 1
	bolge_sahipligi_degisti.emit()
	if eski_sahip != yeni_sahip:
		tekrar.kaydet(su_anki_saat, bolge.id, yeni_sahip)
		bolge_el_degistirdi.emit(bolge.id, eski_sahip, yeni_sahip)
	if oyuncu_ulkesi != "" and eski_sahip != yeni_sahip:
		if yeni_sahip == oyuncu_ulkesi:
			sayac_artir("ele_gecirilen")
			bildirim_gonder.emit(Dil.m("%s bölgesini ele geçirdin.") % bolge.ad, bolge.id)
			if bolge.ozgun_bina != "":
				bildirim_gonder.emit(Dil.m("%s artık senin: %s.") % [Ozgun.bina_adi(bolge.ozgun_bina),
						Ozgun.etki_metni(Ozgun.bina_etkisi(bolge.ozgun_bina), bolge.ozgun_seviye)], bolge.id)
		elif eski_sahip == oyuncu_ulkesi:
			sayac_artir("kaybedilen")
			bildirim_gonder.emit(Dil.m("%s bölgesini kaybettin.") % bolge.ad, bolge.id)
	# Son bölgesi olan ülkenin başkenti düşünce yalnızca teslim haberi yazılır.
	if eski_sahip != yeni_sahip and dunya.ulkeler.has(eski_sahip) and dunya.ulkeler[eski_sahip].baskent_bolgesi == bolge.id \
			and dunya.ulkenin_bolge_sayisi(eski_sahip) > 0:
		haberler.ekle(self, Haberler.BASKENT, Dil.m("%s düştü: %s başkentini %s ele geçirdi.") % [bolge.ad,
				dunya.ulkeler[eski_sahip].ad, dunya.ulkeler[yeni_sahip].ad], bolge.id, [eski_sahip, yeni_sahip], su_anki_saat)
	_teslimi_kontrol_et(eski_sahip, su_anki_saat)
	_zaferi_kontrol_et()


## El değiştiren bölgedeki özgün bina bir seviye düşer; bina yıkılmaz (en az 1. seviye).
func _ozgun_binayi_dusur(bolge: Bolge) -> void:
	if bolge.ozgun_seviye > 1:
		bolge.ozgun_seviye -= 1
		ozgun.seviye_degisti()


## Başkenti düşmüş ve oyun başındaki bölgelerinin yarısından fazlasını kaybetmiş bir ülke
## teslim olur: kalan bölgeleri başkentini alan ülkeye geçer, bütün tümenleri silinir.
func _teslimi_kontrol_et(ulke_id: String, su_anki_saat: int) -> void:
	var ulke: Ulke = dunya.ulkeler.get(ulke_id)
	if ulke == null:
		return
	# Son bölgesini (ör. tek bölgeli ülkenin başkentini) yeni kaybeden ülke de teslim olur; bu
	# işlev yalnızca bir bölge el değiştirince çağrıldığı için ülke bir kez teslim olur.
	var su_anki_bolgeler: Array[Bolge] = dunya.ulkenin_bolgeleri(ulke_id)
	var baskent_sahibi: Ulke = dunya.bolgenin_sahibi(ulke.baskent_bolgesi)
	if baskent_sahibi == null or baskent_sahibi.id == ulke_id:
		return
	@warning_ignore("integer_division")
	if su_anki_bolgeler.size() > ulke.baslangic_bolgeleri.size() / 2:
		return

	var galip_id: String = baskent_sahibi.id
	for bolge: Bolge in su_anki_bolgeler:
		bolge.sahip = galip_id
		ticaret.bolge_degisti(self, bolge.id, ulke_id, galip_id)
		tekrar.kaydet(su_anki_saat, bolge.id, galip_id)
		bolge_el_degistirdi.emit(bolge.id, ulke_id, galip_id)
		bolge.isgal_saati = su_anki_saat
		bolge.tahkimat = maxi(0, bolge.tahkimat - 1)
		_ozgun_binayi_dusur(bolge)
	var kalanlar: Array[Birlik] = []
	for birlik: Birlik in birlikler:
		if birlik.sahip != ulke_id:
			kalanlar.append(birlik)
	birlikler = kalanlar
	_saat_dizini_saati = -1
	_tarama_gerekli = true
	# Kuyruktaki işler de silinir: yoksa biten tümen işi başkasının bölgesinde yeni bir tümen
	# doğurup teslim olmuş ülkeyi "diriltiyordu".
	insa_kuyruklari.erase(ulke_id)
	insa_kuyrugu_degisti.emit(ulke_id)

	ticaret.ulke_yok_oldu(self, ulke_id)
	diplomasi.ulke_yok_oldu(self, ulke_id)
	donanma.ulke_yok_oldu(self, ulke_id)
	hava.ulke_yok_oldu(self, ulke_id)
	komutanlar.ulkeyi_sil(ulke_id)
	politikalar.ulkeyi_sil(ulke_id)
	istihbarat.ulkeyi_sil(ulke_id)
	# Teslim olanın artı hazinesi başkentini alana geçer (borcu silinir).
	var kalan_hazine: float = float(hazineler.get(ulke_id, 0.0))
	if kalan_hazine > 0.0:
		hazineler[galip_id] = float(hazineler.get(galip_id, 0.0)) + kalan_hazine
		if galip_id == oyuncu_ulkesi:
			bildirim_gonder.emit(Dil.m("%s teslim oldu: hazinesi (%d) sana geçti.") % [ulke.ad, roundi(kalan_hazine)],
					ulke.baskent_bolgesi)
	hazineler[ulke_id] = 0.0
	if galip_id == oyuncu_ulkesi:
		sayac_artir("teslim_alinan")
	if savasta_mi(oyuncu_ulkesi, ulke_id):
		sayac_artir("savas_kazanilan")
	elif ulke_id == oyuncu_ulkesi:
		sayac_artir("savas_kaybedilen", _ulkenin_savas_sayisi(ulke_id))
	haberler.ekle(self, Haberler.TESLIM, Dil.m("%s, %s karşısında teslim oldu.") % [ulke.ad, dunya.ulkeler[galip_id].ad],
			ulke.baskent_bolgesi, [ulke_id, galip_id], su_anki_saat)
	bolge_sahipligi_degisti.emit()
	birlikler_degisti.emit()
	ulke_teslim_oldu.emit(ulke_id, galip_id)
	_savaslarini_dusur(ulke_id)
	if ulke_id == oyuncu_ulkesi:
		if mucadele.suruyor_mu():
			mucadele_bitti.emit(mucadele.bitir(0))
		oyun_kaybedildi.emit()
	_zaferi_kontrol_et()


## Teslim olan ülkenin bütün savaşları biter: galipler savaş bakımı ödemeyi ve yeni savaş
## sınırına takılmayı sürdürmesin.
func _savaslarini_dusur(ulke_id: String) -> void:
	for dusman: Variant in (_ulke_savaslari.get(ulke_id, {}) as Dictionary).keys():
		_savaslar.erase(_savas_anahtari(ulke_id, str(dusman)))
		savas_kayiplari.erase("%s>%s" % [ulke_id, dusman])
		savas_kayiplari.erase("%s>%s" % [dusman, ulke_id])
	_savas_dizinini_kur()
	savaslar_dustu.emit()


## Oyuncunun kıtasındaki (seferde: seferdeki) bölgelerin zafer_orani() kadarı kendisinin olunca bir
## kez oyun_kazanildi yayar. Bir bölgenin kıtası, "ev sahibi" ülkesinin (bkz. _bolge_ev_sahibi)
## kıtasıdır; kimin elinde olduğundan bağımsızdır.
func _zaferi_kontrol_et() -> void:
	# Mücadelede kıta zaferi denetlenmez; hedefi mücadele belirler.
	if oyuncu_ulkesi == "" or _zafer_kazanildi or mucadele.var_mi():
		return
	var oyuncu: Ulke = dunya.ulkeler.get(oyuncu_ulkesi)
	if oyuncu == null:
		return
	var toplam: int = 0
	var sahip_olunan: int = 0
	for bolge: Bolge in dunya.bolge_listesi:
		var ev_ulke: Ulke = _bolge_ev_sahibi(bolge)
		if ev_ulke == null:
			continue
		if (sefer == "" and ev_ulke.kita != oyuncu.kita) or (sefer != "" and not seferde_mi(ev_ulke.id)):
			continue
		toplam += 1
		if bolge.sahip == oyuncu_ulkesi:
			sahip_olunan += 1
	if toplam > 0 and float(sahip_olunan) / float(toplam) >= zafer_orani():
		_zafer_kazanildi = true
		sayaclar["zafer"] = 1
		oyun_kazanildi.emit()


func _toplam_guc(liste: Array[Birlik]) -> float:
	var toplam: float = 0.0
	for birlik: Birlik in liste:
		toplam += birlik.guc
	return toplam


## Verilen toplam kaybı listedeki tümenlere, güçleriyle orantılı dağıtır.
func _guc_azalt(liste: Array[Birlik], toplam_kayip: float) -> void:
	var toplam_guc: float = _toplam_guc(liste)
	if toplam_guc <= 0.0:
		return
	var oran: float = minf(1.0, toplam_kayip / toplam_guc)
	for birlik: Birlik in liste:
		birlik.guc -= birlik.guc * oran


## Güç altına düşen tümenleri hem verilen listeden hem de Oyun.birlikler'den siler.
func _olenleri_temizle(liste: Array[Birlik]) -> void:
	var i: int = liste.size() - 1
	while i >= 0:
		if liste[i].guc < ASGARI_GUC:
			birlikler.erase(liste[i])
			liste.remove_at(i)
		i -= 1


## Listedeki her tümeni kendi ülkesine ait en yakın komşu bölgeye çeker (önce karadan, yoksa
## denizden); öyle bir komşu yoksa tümen yok olur.
func _geri_cek(liste: Array[Birlik], bolge_id: String) -> void:
	for birlik: Birlik in liste.duplicate():
		var hedef: Bolge = null
		for adaylar: Array[Bolge] in [dunya.bolgenin_kara_komsulari(bolge_id), dunya.bolgenin_deniz_gecisleri(bolge_id)]:
			var en_yakin: float = INF
			for komsu: Bolge in adaylar:
				var uzaklik: float = dunya.bolgeler[bolge_id].konum.distance_squared_to(komsu.konum)
				if komsu.sahip == birlik.sahip and uzaklik < en_yakin:
					en_yakin = uzaklik
					hedef = komsu
			if hedef != null:
				break
		if hedef != null:
			birlik.bolge_id = hedef.id
		else:
			birlik.guc = 0.0
			birlikler.erase(birlik)
	birlikler_degisti.emit()


## İki ülke arasında ticaret kapalı mı (ambargo ya da savaş; bkz. Ticaret.ambargoda_mi)?
func ambargoda_mi(ulke_a: String, ulke_b: String) -> bool:
	return ticaret.ambargoda_mi(self, ulke_a, ulke_b)


## İki ülke savaşta mı?
func savasta_mi(ulke_a: String, ulke_b: String) -> bool:
	var karsilar: Variant = _ulke_savaslari.get(ulke_a)
	return karsilar != null and (karsilar as Dictionary).has(ulke_b)


## Savaş ilan eder. Yalnızca doğrudan (kara ya da deniz yoluyla) komşu, henüz savaşılmayan,
## var olan iki farklı ülke arasında kabul edilir. `su_anki_saat`, barış teklifinde savaşın
## ne kadar sürdüğünü ölçmek için saklanır. Kabul edilirse true döner.
func savas_ilan_et(ilan_eden: String, hedef: String, su_anki_saat: int) -> bool:
	if ilan_eden == hedef or not dunya.ulkeler.has(ilan_eden) or not dunya.ulkeler.has(hedef):
		return false
	if savasta_mi(ilan_eden, hedef) or not dunya.ulkeler_komsu_mu(ilan_eden, hedef):
		return false
	if not seferde_mi(ilan_eden) or not seferde_mi(hedef):
		return false
	if not diplomasi.savas_ilan_edilebilir_mi(ilan_eden, hedef, su_anki_saat):
		return false
	_savasa_gir(ilan_eden, hedef, su_anki_saat)
	var ilan_eden_ulke: Ulke = dunya.ulkeler[ilan_eden]
	if hedef == oyuncu_ulkesi and ilan_eden != oyuncu_ulkesi:
		bildirim_gonder.emit(Dil.m("%s sana savaş ilan etti.") % ilan_eden_ulke.ad, ilan_eden_ulke.baskent_bolgesi)
	haberler.ekle(self, Haberler.SAVAS, Dil.m("%s, %s ülkesine savaş ilan etti.") % [ilan_eden_ulke.ad, dunya.ulkeler[hedef].ad],
			dunya.ulkeler[hedef].baskent_bolgesi, [ilan_eden, hedef], su_anki_saat)
	# Savunma ittifakı: hedefin müttefikleri saldırgana karşı savaşa girer (komşu olmasalar da).
	for muttefik: String in diplomasi.savasa_girecek_muttefikler(self, ilan_eden, hedef):
		_savasa_gir(muttefik, ilan_eden, su_anki_saat)
		var hedef_ulke: Ulke = dunya.ulkeler[hedef]
		haberler.ekle(self, Haberler.SAVAS, Dil.m("%s, müttefiki %s için %s ile savaşa girdi.") % [dunya.ulkeler[muttefik].ad,
				hedef_ulke.ad, ilan_eden_ulke.ad], dunya.ulkeler[muttefik].baskent_bolgesi, [muttefik, hedef, ilan_eden], su_anki_saat)
		if muttefik == oyuncu_ulkesi:
			bildirim_gonder.emit(Dil.m("Müttefikin %s saldırıya uğradı: sen de %s ile savaştasın.") % [hedef_ulke.ad, ilan_eden_ulke.ad],
					hedef_ulke.baskent_bolgesi)
		elif ilan_eden == oyuncu_ulkesi:
			bildirim_gonder.emit(Dil.m("%s, müttefiki %s için sana savaş ilan etti.") % [dunya.ulkeler[muttefik].ad, hedef_ulke.ad],
					dunya.ulkeler[muttefik].baskent_bolgesi)
	# Kuklalar efendilerinin açtığı savaşa da girer (TASARIM 8l).
	for kukla: String in diplomasi.kuklalari(ilan_eden):
		if kukla == hedef or savasta_mi(kukla, hedef) or diplomasi.pakt_var_mi(kukla, hedef) or diplomasi.muttefik_mi(kukla, hedef):
			continue
		_savasa_gir(kukla, hedef, su_anki_saat)
		haberler.ekle(self, Haberler.SAVAS, Dil.m("%s, efendisi %s ile birlikte %s ile savaşa girdi.") % [dunya.ulkeler[kukla].ad,
				ilan_eden_ulke.ad, dunya.ulkeler[hedef].ad], dunya.ulkeler[kukla].baskent_bolgesi, [kukla, ilan_eden, hedef], su_anki_saat)
	return true


## İki ülkeyi savaşa sokar (komşuluk ve diplomasi denetimi çağıranın işidir).
func _savasa_gir(a: String, b: String, su_anki_saat: int) -> void:
	_savaslar[_savas_anahtari(a, b)] = su_anki_saat
	savas_kayiplari.erase("%s>%s" % [a, b])
	savas_kayiplari.erase("%s>%s" % [b, a])
	_savas_dizinini_kur()
	ticaret.savas_basladi(self, a, b)
	if oyuncu_ulkesi != "" and oyuncu_ulkesi in [a, b]:
		sayac_artir("savas")
	savas_ilan_edildi.emit(a, b)


## Barış teklif eder (TASARIM 8d). `tazminat`: günlük gelir yüzdesi, artıysa hedeften istenir,
## eksiyse teklif eden öder. `bolge_sayisi`: artıysa hedeften istenen, eksiyse verilen sınır
## bölgesi sayısı. Hedef, teklif edenin savaş puanı şartın bedeline yetiyorsa kabul eder (bkz.
## Baris.sart_ozeti). Savaşta değillerse ya da teklif reddedilirse false döner.
func baris_teklif_et(teklif_eden: String, hedef: String, su_anki_saat: int, tazminat: int = 0,
		bolge_sayisi: int = 0, kukla: bool = false) -> bool:
	if not _savaslar.has(_savas_anahtari(teklif_eden, hedef)):
		return false
	var sart: Dictionary = baris.sart_ozeti(self, teklif_eden, hedef, tazminat, bolge_sayisi, su_anki_saat, kukla)
	if not bool(sart["kabul"]):
		return false
	_barisi_uygula(teklif_eden, hedef, su_anki_saat, sart)
	return true


## İki ülke arasındaki savaşın ilan edildiği saat; savaşta değillerse -1.
func savas_ilan_saati(a: String, b: String) -> int:
	return int(_savaslar.get(_savas_anahtari(a, b), -1))


## Savaşı bitirir: şarttaki bölgeler devredilir (oradaki eski sahibin tümenleri komşu kendi
## bölgesine çekilir), şarttaki tazminat başlar, ticaret ilişkileri yenilenir, diplomasi
## hafızasına yazılır. `sart` boşsa beyaz barış (bkz. Baris.sart_ozeti).
func _barisi_uygula(teklif_eden: String, hedef: String, su_anki_saat: int, sart: Dictionary = {}) -> void:
	if oyuncu_ulkesi != "" and oyuncu_ulkesi in [teklif_eden, hedef]:
		var karsi: String = hedef if teklif_eden == oyuncu_ulkesi else teklif_eden
		var fark: int = int(savas_kayiplari.get("%s>%s" % [karsi, oyuncu_ulkesi], 0)) \
				- int(savas_kayiplari.get("%s>%s" % [oyuncu_ulkesi, karsi], 0))
		if fark != 0:
			sayac_artir("savas_kazanilan" if fark > 0 else "savas_kaybedilen")
	_savaslar.erase(_savas_anahtari(teklif_eden, hedef))
	_savas_dizinini_kur()
	ticaret.iliskiler_degisti(teklif_eden, hedef)
	savas_kayiplari.erase("%s>%s" % [teklif_eden, hedef])
	savas_kayiplari.erase("%s>%s" % [hedef, teklif_eden])
	var bolge_sayisi: int = int(sart.get("bolge", 0))
	var alan: String = teklif_eden if bolge_sayisi > 0 else hedef
	for bolge_id: String in (sart.get("bolgeler", []) as Array):
		var bolge: Bolge = dunya.bolgeler[bolge_id]
		var eski_sahip: String = bolge.sahip
		_bolgeyi_devret(bolge, alan, su_anki_saat)
		var kalanlar: Array[Birlik] = []
		for birlik: Birlik in bolgedeki_birlikler(bolge_id):
			if birlik.sahip == eski_sahip and not birlik.yuruyor_mu():
				kalanlar.append(birlik)
		if not kalanlar.is_empty():
			_geri_cek(kalanlar, bolge_id)
			_dizini_gecersiz_kil()
	var tazminat: int = int(sart.get("tazminat", 0))
	if teklif_eden == oyuncu_ulkesi and (tazminat > 0 or bolge_sayisi > 0):
		sayac_artir("sartli_baris")
	if tazminat != 0:
		var oduyen: String = hedef if tazminat > 0 else teklif_eden
		ekonomi.tazminat_baslat(self, oduyen, teklif_eden if oduyen == hedef else hedef,
				absf(float(tazminat)) / 100.0, su_anki_saat)
	diplomasi.baris_yapildi(teklif_eden, hedef, su_anki_saat)
	haberler.ekle(self, Haberler.BARIS, Dil.m("%s ile %s barış yaptı.") % [dunya.ulkeler[teklif_eden].ad, dunya.ulkeler[hedef].ad],
			dunya.ulkeler[hedef].baskent_bolgesi, [teklif_eden, hedef], su_anki_saat)
	baris_yapildi.emit(teklif_eden, hedef)
	# Kuklalar efendilerinin barışına uyar (TASARIM 8l).
	for cift: Array in [[teklif_eden, hedef], [hedef, teklif_eden]]:
		for kukla: String in diplomasi.kuklalari(cift[0]):
			if savasta_mi(kukla, cift[1]):
				_barisi_uygula(kukla, cift[1], su_anki_saat)
	if bool(sart.get("kukla", false)) and diplomasi.kukla_yap(self, teklif_eden, hedef):
		var e_ulke: Ulke = dunya.ulkeler[teklif_eden]
		var k_ulke: Ulke = dunya.ulkeler[hedef]
		haberler.ekle(self, Haberler.BARIS, Dil.m("%s, %s ülkesinin kuklası oldu.") % [k_ulke.ad, e_ulke.ad],
				k_ulke.baskent_bolgesi, [hedef, teklif_eden], su_anki_saat)
		if teklif_eden == oyuncu_ulkesi:
			bildirim_gonder.emit(Dil.m("%s artık senin kuklan: gelirinin %%%d'ini sana öder, savaşlarına katılır.")
					% [k_ulke.ad, roundi(diplomasi.kukla_gelir_payi * 100.0)], k_ulke.baskent_bolgesi)


## Yapay zekâ, birbirine ulaşamayan (kara ya da deniz komşusu olmayan; ör. ittifakla girilen
## uzak) bir savaşı `_yz_uzak_savas_baris_gun` (60) gün sonra beyaz barışla bitirir. Komşusuyla
## en az `Baris.yz_asgari_gun` (90) gün savaşmış ve puanı −`yz_teklif_esigi` ya da daha kötü
## olan YZ, karşısının kabul edeceği en hafif şartı teklif eder (TASARIM 8d). Oyuncuyla olan
## savaşlar oyuncunun kararıdır; bunlara dokunulmaz.
func _yz_baris_dusun(ulke_id: String, su_anki_saat: int) -> void:
	if kural_degeri("baris") <= 0.0:
		return
	for dusman: Variant in (_ulke_savaslari.get(ulke_id, {}) as Dictionary).keys():
		var diger: String = str(dusman)
		if diger == oyuncu_ulkesi:
			continue
		var anahtar: String = _savas_anahtari(ulke_id, diger)
		if not _savaslar.has(anahtar):
			continue
		var sure: int = su_anki_saat - _savaslar[anahtar]
		if not dunya.ulkeler_komsu_mu(ulke_id, diger, _cikarma_menzili):
			if sure >= _yz_uzak_savas_baris_gun * 24:
				_barisi_uygula(ulke_id, diger, su_anki_saat)
			continue
		if sure < baris.yz_asgari_gun * 24:
			continue
		var puan: float = baris.savas_puani(self, ulke_id, diger, su_anki_saat)
		if puan <= -baris.yz_teklif_esigi:
			var sart: Dictionary = baris.yz_teklifi(self, ulke_id, diger, su_anki_saat)
			if not sart.is_empty():
				_barisi_uygula(ulke_id, diger, su_anki_saat, sart)
			continue
		# Kazanan da doyar: karşısının başlangıç bölgelerinin yeterince payını aldıysa barış ister.
		var alinan: int = int(savas_kayiplari.get("%s>%s" % [diger, ulke_id], 0))
		var gereken: int = maxi(1, ceili(dunya.ulkeler[diger].baslangic_bolgeleri.size() * baris.yz_doyma_orani))
		if puan > 0.0 and alinan >= gereken:
			# Bazen bölge yerine kukla devlet ister (TASARIM 8l).
			if _rng.randf() < diplomasi.kukla_yz_olasilik:
				var kukla_sarti: Dictionary = baris.sart_ozeti(self, ulke_id, diger, 0, 0, su_anki_saat, true)
				if bool(kukla_sarti["kabul"]):
					_barisi_uygula(ulke_id, diger, su_anki_saat, kukla_sarti)
					continue
			var sart: Dictionary = baris.yz_kazanan_teklifi(self, ulke_id, diger, su_anki_saat)
			if bool(sart["kabul"]):
				_barisi_uygula(ulke_id, diger, su_anki_saat, sart)


## Yapay zekâ, isyandaki ve içinde tümeni olmayan her bölgesine, komşu bir kendi bölgesinde
## duran tümenlerinden birini gönderir (TASARIM 8e).
func _yz_isyan_dusun(ulke_id: String, su_anki_saat: int) -> void:
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		if bolge.isyan <= 0.0:
			continue
		var asker_var: bool = false
		for birlik: Birlik in bolgedeki_birlikler(bolge.id):
			if birlik.sahip == ulke_id:
				asker_var = true
				break
		if asker_var:
			continue
		for komsu_id: String in bolge.kara_komsulari:
			if dunya.bolgeler[komsu_id].sahip != ulke_id:
				continue
			var gonderilecek: Array[Birlik] = []
			for birlik: Birlik in bolgedeki_birlikler(komsu_id):
				if birlik.sahip == ulke_id and not birlik.yuruyor_mu():
					gonderilecek.append(birlik)
					break
			if not gonderilecek.is_empty() and birlikleri_yurut(gonderilecek, bolge.id, su_anki_saat):
				break


func _ulkenin_toplam_gucu(ulke_id: String) -> float:
	var toplam: float = 0.0
	for birlik: Birlik in birlikler:
		if birlik.sahip == ulke_id:
			toplam += birlik.guc
	return toplam


## Birlik paneli için bölgedeki oyuncu tümenlerinin komutan durumu (TASARIM 8k): atanmış komutan
## varsa {"komutan": …}; yoksa {"eylem": "ata" | "tut" | "", "bedel": tutma bedeli}.
func komutan_durumu(secilenler: Array[Birlik]) -> Dictionary:
	for birlik: Birlik in secilenler:
		if birlik.komutan_id > 0 and komutanlar.liste.has(birlik.komutan_id):
			return {"komutan": komutanlar.komutan(birlik.komutan_id)}
	var eylem: String = ""
	if not komutanlar.bostakiler(self, oyuncu_ulkesi).is_empty():
		eylem = "ata"
	elif komutanlar.ulkenin(oyuncu_ulkesi).size() < komutanlar.sinir(self, oyuncu_ulkesi):
		eylem = "tut"
	return {"eylem": eylem, "bedel": roundi(Komutanlar.tutma_bedeli())}


## Komutanlarını yapay zekânın yönettiği ülkeler: seferdeki, oyuncu olmayan (ya da oyuncuyu yapay zekâ
## yönetiyorsa o da) ülkeler.
func _komutan_yonetilenleri() -> Dictionary:
	var sonuc: Dictionary = {}
	for ulke: Ulke in dunya.ulke_listesi:
		if (ulke.id != oyuncu_ulkesi or yz_oyuncuyu_yonetsin) and seferde_mi(ulke.id):
			sonuc[ulke.id] = true
	return sonuc


## Hâlâ var olan (en az bir bölgesi kalan) her ülkeyi toplam askeri gücüne göre büyükten
## küçüğe sıralar. Her öge `{"ulke_id": String, "guc": float}`. Arayüzdeki güç sıralaması
## paneli için.
func guc_siralamasi() -> Array[Dictionary]:
	var sonuc: Array[Dictionary] = []
	for ulke: Ulke in dunya.ulke_listesi:
		if dunya.ulkenin_bolgeleri(ulke.id).is_empty() or not seferde_mi(ulke.id):
			continue
		sonuc.append({"ulke_id": ulke.id, "guc": _ulkenin_toplam_gucu(ulke.id)})
	sonuc.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["guc"] > b["guc"])
	return sonuc


func _savas_anahtari(ulke_a: String, ulke_b: String) -> String:
	return "%s|%s" % [ulke_a, ulke_b] if ulke_a < ulke_b else "%s|%s" % [ulke_b, ulke_a]


## Her oyun günü başında (Zaman.gun_basladi) çağrılır: her ülkenin günlük bütçesi (gelir ve
## gider kalemleri, faiz, iflas; bkz. Ekonomi) işlenir. `su_anki_saat`, gün başındaki
## Zaman.toplam_saat değeridir.
func gun_basladi(su_anki_saat: int) -> void:
	simdiki_saat = su_anki_saat
	diplomasi.gunu_isle(self, su_anki_saat)
	_yabanci_topraktakileri_isle(su_anki_saat)
	if not komutanlar.dagitildi:
		komutanlar.baslangicta_dagit(self)
	_ikmali_isle()
	insan_gucu.gunu_isle(self)
	komutanlar.yz_gunu_isle(self, _komutan_yonetilenleri())
	_casus_aglarini_isle()
	gorevler.gunu_isle(self, _rng.randf)
	if kararlar.gunu_isle(self, su_anki_saat, _rng.randf) != "":
		karar_geldi.emit()
	istikrar.gunu_isle(self, su_anki_saat, _rng.randf)
	donanma.gunu_isle(self)
	hava.gunu_isle(self)
	ekonomi.gunu_isle(self, su_anki_saat)
	tarihce.gunu_isle(self, su_anki_saat)
	var mucadele_yildizi: int = mucadele.gunu_isle(self, su_anki_saat)
	if mucadele_yildizi >= 0:
		mucadele_bitti.emit(mucadele_yildizi)
	_ulke_birlik_bolgelerini_hesapla()
	hazine_degisti.emit()
	birlikler_degisti.emit()


## Tümen listesi dışarıdan (ör. iflas kayıpları, terhis) değişince bölge dizinini geçersiz kılar.
func _dizini_gecersiz_kil() -> void:
	_saat_dizini_saati = -1
	_tarama_gerekli = true
	birlikler_degisti.emit()


## Verilen tümenleri terhis eder (orduyu dağıtır): tümenler silinir, bakımları biter, para
## geri gelmez, askerler insan gücü havuzuna döner. Silinen tümen sayısını döndürür.
func terhis_et(liste: Array[Birlik]) -> int:
	insan_gucu.terhis_edildi(self, liste)
	var silinecek: Dictionary = {}
	for birlik: Birlik in liste:
		silinecek[birlik] = true
	var kalanlar: Array[Birlik] = []
	for birlik: Birlik in birlikler:
		if not silinecek.has(birlik):
			kalanlar.append(birlik)
	var sayi: int = birlikler.size() - kalanlar.size()
	if sayi > 0:
		birlikler = kalanlar
		_dizini_gecersiz_kil()
	return sayi


## Verilen ülkenin, verilen (kendi) bölgesinde verilen türde yeni bir tümen sıralar; tür Ozgun.SECIM
## ise ülkenin özgün birimini. Kuyruk doluysa, bölge o ülkeye ait değilse, tür bilinmiyorsa, özgün
## tümen sınırı doluysa, hazine ya da insan gücü yetmezse false döner (para ve asker hemen düşülür).
func tumen_sirala(ulke_id: String, bolge_id: String, tur: String = BirlikTurleri.VARSAYILAN) -> bool:
	var ozgun_mu: bool = tur == Ozgun.SECIM
	if ozgun_mu and not Ozgun.kurulabilir_mi(self, ulke_id):
		return false
	if (not ozgun_mu and not BirlikTurleri.gecerli_mi(tur)) or not insan_gucu.tumen_kurulabilir_mi(self, ulke_id):
		return false
	if not _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.TUMEN, tumen_maliyeti(tur, ulke_id), tumen_suresi(tur, ulke_id),
			Ozgun.birim_turu(ulke_id) if ozgun_mu else tur, ozgun_mu):
		return false
	insan_gucu.tumen_icin_harca(self, ulke_id)
	return true


## Verilen ülkenin, verilen (kendi) bölgesinde tahkimatı bir seviye yükseltecek işi sıralar.
## Bölge (kuyrukta bekleyen tahkimat işleri de sayılarak) en yüksek seviyedeyse false döner.
func tahkimat_sirala(ulke_id: String, bolge_id: String) -> bool:
	var seviye: int = sonraki_tahkimat_seviyesi(ulke_id, bolge_id)
	if seviye < 1:
		return false
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.TAHKIMAT, tahkimat_maliyeti(seviye),
			insaat_suresi(ulke_id, _tahkimat_suresi_saat))


## Bölgenin, bu ülkenin kuyruğundaki tahkimat işleri de bittiğinde ulaşacağı seviyenin bir
## fazlası; en yüksek seviyeye zaten ulaşılacaksa (ya da bölge yoksa) 0.
func sonraki_tahkimat_seviyesi(ulke_id: String, bolge_id: String) -> int:
	var bolge: Bolge = dunya.bolgeler.get(bolge_id)
	if bolge == null:
		return 0
	var seviye: int = bolge.tahkimat + 1
	for is_: InsaIsi in (insa_kuyruklari.get(ulke_id, []) as Array):
		if is_.tur == InsaIsi.Tur.TAHKIMAT and is_.bolge_id == bolge_id:
			seviye += 1
	return seviye if seviye <= _tahkimat_azami else 0


## Verilen ülkenin, verilen (kendi) bölgesinde altyapıyı bir seviye yükseltecek işi sıralar (TASARIM 8n).
func altyapi_sirala(ulke_id: String, bolge_id: String) -> bool:
	var seviye: int = sonraki_altyapi_seviyesi(ulke_id, bolge_id)
	if seviye < 1:
		return false
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.ALTYAPI, altyapi_maliyeti(seviye),
			insaat_suresi(ulke_id, _altyapi_suresi_saat))


## Bölgenin altyapısının, kuyruktaki işler de bitince ulaşacağı seviyenin bir fazlası; en yüksek
## seviyeye zaten ulaşılacaksa (ya da bölge yoksa) 0.
func sonraki_altyapi_seviyesi(ulke_id: String, bolge_id: String) -> int:
	var bolge: Bolge = dunya.bolgeler.get(bolge_id)
	if bolge == null:
		return 0
	var seviye: int = bolge.altyapi + 1
	for is_: InsaIsi in (insa_kuyruklari.get(ulke_id, []) as Array):
		if is_.tur == InsaIsi.Tur.ALTYAPI and is_.bolge_id == bolge_id:
			seviye += 1
	return seviye if seviye <= _altyapi_azami else 0


func altyapi_maliyeti(seviye: int) -> float:
	return _altyapi_taban_maliyet * seviye


func altyapi_azami_seviye() -> int:
	return _altyapi_azami


## Verilen ülkenin, elindeki bölgede duran özgün binayı bir seviye geliştirecek işi sıralar (TASARIM 8p).
func ozgun_bina_sirala(ulke_id: String, bolge_id: String) -> bool:
	var seviye: int = sonraki_ozgun_bina_seviyesi(ulke_id, bolge_id)
	if seviye < 1:
		return false
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.OZGUN_BINA, Ozgun.gelistirme_bedeli(self, ulke_id, seviye),
			insaat_suresi(ulke_id, Ozgun.gelistirme_suresi(seviye)))


## Bölgedeki özgün binanın, kuyruktaki işler de bitince ulaşacağı seviyenin bir fazlası; bölgede bina
## yoksa ya da en yüksek seviyeye zaten ulaşılacaksa 0.
func sonraki_ozgun_bina_seviyesi(ulke_id: String, bolge_id: String) -> int:
	var bolge: Bolge = dunya.bolgeler.get(bolge_id)
	if bolge == null or bolge.ozgun_bina == "":
		return 0
	var seviye: int = bolge.ozgun_seviye + 1
	for is_: InsaIsi in (insa_kuyruklari.get(ulke_id, []) as Array):
		if is_.tur == InsaIsi.Tur.OZGUN_BINA and is_.bolge_id == bolge_id:
			seviye += 1
	return seviye if seviye <= Ozgun.bina_azami_seviye() else 0


## Yapıların (fabrika, tahkimat, liman, yol, özgün bina) ülkenin özgün binasıyla kısalan süresi.
func insaat_suresi(ulke_id: String, saat: int) -> int:
	return maxi(1, roundi(saat * (1.0 - ozgun.deger(ulke_id, "insaat"))))


## `seviye`ye yükseltmenin maliyeti (seviye arttıkça pahalılaşır).
func tahkimat_maliyeti(seviye: int) -> float:
	return _tahkimat_taban_maliyet * seviye


func tahkimat_azami_seviye() -> int:
	return _tahkimat_azami


## Verilen ülkenin, verilen (kendi) bölgesinde fabrika sıralar; tamamlanınca bölgenin
## sanayisini kalıcı olarak artırır.
## Verilen ülkenin, limanı olan kendi kıyı bölgesinde filo sıralar (bkz. Donanma).
func filo_sirala(ulke_id: String, bolge_id: String) -> bool:
	if not donanma.filo_kurulabilir_mi(self, ulke_id, bolge_id):
		return false
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.FILO, filo_maliyeti(ulke_id), donanma.sure_saat)


## Bir filonun maliyeti; ülkenin özgün binası ucuzlatabilir.
func filo_maliyeti(ulke_id: String) -> float:
	return donanma.maliyet * (1.0 - ozgun.deger(ulke_id, "filo"))


## Verilen ülkenin, verilen (kendi) bölgesinde hava kanadı sıralar (bkz. HavaKuvvetleri).
func kanat_sirala(ulke_id: String, bolge_id: String) -> bool:
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.KANAT, hava.maliyet, hava.sure_saat)


func fabrika_sirala(ulke_id: String, bolge_id: String) -> bool:
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.FABRIKA, fabrika_maliyeti(ulke_id),
			insaat_suresi(ulke_id, _fabrika_suresi_saat))


## Verilen ülkenin, verilen (kendi) kıyı bölgesinde limanı bir seviye geliştirecek işi sıralar
## (para peşin, inşaat sürerken maden harcar). Bölge kıyıda değilse ya da (kuyruktakilerle
## birlikte) en yüksek seviyedeyse false döner.
func liman_sirala(ulke_id: String, bolge_id: String) -> bool:
	var seviye: int = sonraki_liman_seviyesi(ulke_id, bolge_id)
	if seviye < 1:
		return false
	return _ise_sirala(ulke_id, bolge_id, InsaIsi.Tur.LIMAN, ticaret.liman_maliyeti(seviye),
			insaat_suresi(ulke_id, ticaret.liman_suresi_saat))


## Bölgenin limanının, kuyruktaki liman işleri de bitince ulaşacağı seviyenin bir fazlası; kıyı
## bölgesi değilse ya da en yüksek seviyeye zaten ulaşılacaksa 0.
func sonraki_liman_seviyesi(ulke_id: String, bolge_id: String) -> int:
	var bolge: Bolge = dunya.bolgeler.get(bolge_id)
	if bolge == null or not ticaret.kiyi_bolgeleri.has(bolge_id):
		return 0
	var seviye: int = bolge.liman + 1
	for is_: InsaIsi in (insa_kuyruklari.get(ulke_id, []) as Array):
		if is_.tur == InsaIsi.Tur.LIMAN and is_.bolge_id == bolge_id:
			seviye += 1
	return seviye if seviye <= 3 else 0


## Verilen ülkenin kuyruğunun önündeki (o an yürümekte olan) iş; kuyruk boşsa null.
## Üst çubuktaki üretim göstergesi için (bkz. Arayuz.uretimi_goster).
func onde_ki_is(ulke_id: String) -> InsaIsi:
	var kuyruk: Array = insa_kuyruklari.get(ulke_id, [])
	return kuyruk[0] if not kuyruk.is_empty() else null


## Bir tümen işinin maliyeti (bkz. BirlikTurleri; Ozgun.SECIM ülkenin özgün birimidir); arayüzdeki
## düğme yazısı için. `ulke_id` verilirse ülkenin piyade bonusu, politikası ve özgün binası uygulanır.
func tumen_maliyeti(tur: String = BirlikTurleri.VARSAYILAN, ulke_id: String = "") -> float:
	var temel_tur: String = Ozgun.birim_turu(ulke_id) if tur == Ozgun.SECIM else tur
	var maliyet: float = BirlikTurleri.maliyet(temel_tur)
	if tur == Ozgun.SECIM:
		maliyet *= Ozgun.maliyet_carpani()
	if temel_tur == "piyade":
		maliyet *= 1.0 - UlkeBonuslari.deger(ulke_id, "piyade_indirimi")
	return maliyet * (1.0 + politikalar.deger(ulke_id, "tumen_maliyeti")) \
			* (1.0 - ozgun.deger(ulke_id, "tumen_maliyeti"))


## Bir tümen işinin süresi (saat); politika ve özgün bina uygulanmış.
func tumen_suresi(tur: String, ulke_id: String) -> int:
	var saat: float = float(BirlikTurleri.sure_saat(Ozgun.birim_turu(ulke_id) if tur == Ozgun.SECIM else tur))
	if tur == Ozgun.SECIM:
		saat *= Ozgun.sure_carpani()
	return maxi(1, roundi(saat * (1.0 + politikalar.deger(ulke_id, "tumen_suresi"))
			* (1.0 - ozgun.deger(ulke_id, "tumen_suresi"))))


## Bir fabrika işinin maliyeti; arayüzdeki düğme yazısı için.
## `ulke_id` verilirse ülkenin fabrika bonusu ve özgün binası uygulanır.
func fabrika_maliyeti(ulke_id: String = "") -> float:
	return _fabrika_maliyeti * (1.0 - UlkeBonuslari.deger(ulke_id, "fabrika_indirimi")) \
			* (1.0 - ozgun.deger(ulke_id, "fabrika"))


## Ülkenin araştırma süresi çarpanı (bonusu ya da özgün binası kısaltıyorsa 1'den küçük).
func arastirma_sure_carpani(ulke_id: String) -> float:
	return (1.0 - UlkeBonuslari.deger(ulke_id, "arastirma_hizi")) * (1.0 - ozgun.deger(ulke_id, "arastirma"))


## Verilen ülkenin kuyruğunda bekleyen iş sayısı (öndeki dahil).
func kuyruktaki_is_sayisi(ulke_id: String) -> int:
	return (insa_kuyruklari.get(ulke_id, []) as Array).size()


func _ise_sirala(ulke_id: String, bolge_id: String, tur: InsaIsi.Tur, maliyet: float, sure_saat: int,
		birlik_turu: String = BirlikTurleri.VARSAYILAN, ozgun_mu: bool = false) -> bool:
	var bolge: Bolge = dunya.bolgeler.get(bolge_id)
	if bolge == null or bolge.sahip != ulke_id:
		return false
	var kuyruk: Array = insa_kuyruklari.get(ulke_id, [])
	if kuyruk.size() >= AZAMI_KUYRUK_UZUNLUGU or hazineler.get(ulke_id, 0.0) < maliyet:
		return false
	if ekonomi.iflasta_mi(ulke_id):
		return false  # İflasta inşaat durur.

	hazineler[ulke_id] = hazineler.get(ulke_id, 0.0) - maliyet
	var yeni_is: InsaIsi = InsaIsi.new()
	yeni_is.tur = tur
	yeni_is.sahip = ulke_id
	yeni_is.bolge_id = bolge_id
	yeni_is.kalan_saat = sure_saat
	yeni_is.birlik_turu = birlik_turu
	yeni_is.ozgun = ozgun_mu
	kuyruk.append(yeni_is)
	insa_kuyruklari[ulke_id] = kuyruk

	hazine_degisti.emit()
	insa_kuyrugu_degisti.emit(ulke_id)
	return true


## Her ülkenin kuyruğunun önündeki işi bir saat ilerletir; süresi dolan iş tamamlanır ve
## kuyruktan çıkar (tek kuyruk: arkadaki işler önceki bitmeden ilerlemez).
func _insa_islerini_isle() -> void:
	for ulke_id: String in insa_kuyruklari.keys():
		var kuyruk: Array = insa_kuyruklari[ulke_id]
		if kuyruk.is_empty() or ekonomi.iflasta_mi(ulke_id):
			continue
		var on: InsaIsi = kuyruk[0]
		# Maden açığı inşaatı yavaşlatır: saatlik ilerleme 1'den az olabilir.
		on.kesir += ekonomi.piyasa.insaat_hizi(ulke_id)
		if on.kesir < 1.0:
			continue
		on.kesir -= 1.0
		on.kalan_saat -= 1
		if on.kalan_saat > 0:
			continue
		kuyruk.pop_front()
		_insayi_tamamla(on)
		insa_kuyrugu_degisti.emit(ulke_id)


func _insayi_tamamla(is_: InsaIsi) -> void:
	var bolge: Bolge = dunya.bolgeler.get(is_.bolge_id)
	var ne: String = "Fabrika"
	match is_.tur:
		InsaIsi.Tur.TUMEN:
			# Bölge bu arada el değiştirdiyse tümen doğmaz (para geri gelmez).
			if bolge == null or bolge.sahip != is_.sahip:
				return
			var yeni: Birlik = Birlik.new()
			yeni.sahip = is_.sahip
			yeni.tur = is_.birlik_turu
			yeni.ozgun = is_.ozgun
			yeni.bolge_id = is_.bolge_id
			yeni.guc = _baslangic_gucu
			yeni.tecrube = minf(Tecrube.AZAMI, Ozgun.baslangic_tecrubesi(yeni) + ozgun.deger(yeni.sahip, "tecrube"))
			birlikler.append(yeni)
			if _saat_dizini_saati >= 0:
				var liste: Array = _saat_dizini.get(yeni.bolge_id, [])
				liste.append(yeni)
				_saat_dizini[yeni.bolge_id] = liste
				# Dizine işlendi: tümen sayısı değişti diye yeniden tarama gerekmez.
				if _son_tarama_tumen_sayisi == birlikler.size() - 1:
					_son_tarama_tumen_sayisi = birlikler.size()
			birlikler_degisti.emit()
			ne = Ozgun.birim_adi(is_.sahip) if is_.ozgun else Dil.m("%s tümen") % BirlikTurleri.ad(is_.birlik_turu)
		InsaIsi.Tur.TAHKIMAT:
			# Bölge bu arada el değiştirdiyse iş boşa gider.
			if bolge != null and bolge.sahip == is_.sahip:
				bolge.tahkimat = mini(_tahkimat_azami, bolge.tahkimat + 1)
				tahkimat_degisti.emit(bolge.id)
			ne = "Tahkimat"
		InsaIsi.Tur.ALTYAPI:
			if bolge != null and bolge.sahip == is_.sahip:
				bolge.altyapi = mini(_altyapi_azami, bolge.altyapi + 1)
				tahkimat_degisti.emit(bolge.id)
			ne = "Yol"
		InsaIsi.Tur.OZGUN_BINA:
			if bolge == null or bolge.sahip != is_.sahip:
				return
			bolge.ozgun_seviye = mini(Ozgun.bina_azami_seviye(), bolge.ozgun_seviye + 1)
			ozgun.seviye_degisti()
			tahkimat_degisti.emit(bolge.id)
			ne = Dil.m("%s (%d. seviye)") % [Ozgun.bina_adi(bolge.ozgun_bina), bolge.ozgun_seviye]
		InsaIsi.Tur.KANAT:
			# Bölge bu arada el değiştirdiyse kanat doğmaz.
			if bolge == null or bolge.sahip != is_.sahip:
				return
			hava.kanat_ekle(is_.sahip)
			kanatlar_degisti.emit()
			ne = "Hava kanadı"
		InsaIsi.Tur.FILO:
			# Bölge bu arada el değiştirdiyse filo doğmaz.
			if bolge == null or bolge.sahip != is_.sahip:
				return
			donanma.filo_ekle(is_.sahip, bolge.id)
			filolar_degisti.emit()
			ne = "Filo"
		InsaIsi.Tur.LIMAN:
			if bolge != null and bolge.sahip == is_.sahip:
				bolge.liman = mini(3, bolge.liman + 1)
				ticaret.bolge_degisti(self, bolge.id, is_.sahip, is_.sahip)
				ticaret_degisti.emit()
			ne = "Liman"
		_:
			if bolge != null:
				bolge.fabrika_sanayisi += _fabrika_sanayi_artisi
	insa_tamamlandi.emit(is_.sahip, is_.bolge_id, ne)
	if is_.sahip == oyuncu_ulkesi and bolge != null:
		bildirim_gonder.emit(Dil.m("%s tamamlandı: %s.") % [ne, bolge.ad], is_.bolge_id)


# --- Teknoloji ---------------------------------------------------------------

## Ülkenin bir teknoloji dalındaki seviyesi (0-3).
func teknoloji_seviyesi(ulke_id: String, dal: String) -> int:
	var seviyeler: Variant = teknolojiler.get(ulke_id)
	if seviyeler == null:
		return 0
	return int((seviyeler as Dictionary).get(dal, 0))


## Ülkenin süren araştırması; yoksa boş sözlük. {"dal", "kalan_saat", "toplam_saat"}
func suren_arastirma(ulke_id: String) -> Dictionary:
	return arastirmalar.get(ulke_id, {})


## Ülke, verilen dalda bir sonraki seviyenin araştırmasına başlar; maliyet hazineden peşin
## düşülür. Zaten bir araştırma sürüyorsa, dal en yüksek seviyedeyse ya da hazine yetmezse
## false döner.
func arastirma_baslat(ulke_id: String, dal: String) -> bool:
	if not Teknoloji.DALLAR.has(dal) or not dunya.ulkeler.has(ulke_id) or arastirmalar.has(ulke_id):
		return false
	var seviye: int = teknoloji_seviyesi(ulke_id, dal) + 1
	if seviye > Teknoloji.azami_seviye():
		return false
	var maliyet: float = Teknoloji.maliyet(seviye)
	if hazineler.get(ulke_id, 0.0) < maliyet:
		return false
	hazineler[ulke_id] = hazineler.get(ulke_id, 0.0) - maliyet
	var sure: int = maxi(1, roundi(Teknoloji.sure_saat(seviye) * arastirma_sure_carpani(ulke_id)))
	arastirmalar[ulke_id] = {"dal": dal, "kalan_saat": sure, "toplam_saat": sure}
	hazine_degisti.emit()
	teknoloji_degisti.emit(ulke_id)
	return true


## Her saat, süren araştırmaları bir saat ilerletir; biten araştırma dalın seviyesini artırır.
func _arastirmalari_isle() -> void:
	if arastirmalar.is_empty():
		return
	for ulke_id: String in arastirmalar.keys():
		var arastirma: Dictionary = arastirmalar[ulke_id]
		arastirma["kalan_saat"] = int(arastirma["kalan_saat"]) - 1
		if int(arastirma["kalan_saat"]) > 0:
			continue
		arastirmalar.erase(ulke_id)
		var dal: String = arastirma["dal"]
		var seviyeler: Dictionary = teknolojiler.get(ulke_id, {})
		seviyeler[dal] = int(seviyeler.get(dal, 0)) + 1
		teknolojiler[ulke_id] = seviyeler
		teknoloji_degisti.emit(ulke_id)
		if ulke_id == oyuncu_ulkesi:
			bildirim_gonder.emit(Dil.m("Araştırma tamamlandı: %s %d (%s).") % [
				Teknoloji.ad(dal), seviyeler[dal], Teknoloji.seviye_aciklamasi(dal, seviyeler[dal])],
				dunya.ulkeler[ulke_id].baskent_bolgesi)


## Bir ülkenin günlük geliri: o an sahip olduğu bölgelerin sanayilerinin toplamı, Sanayi
## teknolojisinin çarpanıyla.
func ulkenin_geliri(ulke_id: String, su_anki_saat: int) -> float:
	var toplam: float = 0.0
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		toplam += bolge_sanayisi(bolge, su_anki_saat)
	return toplam * _gelir_carpani(ulke_id)


## Gelir çarpanı: Sanayi teknolojisi, ülkenin gelir bonusu, özgün binası, istikrarı ve "Ekonomi hızı" kuralı.
func _gelir_carpani(ulke_id: String) -> float:
	return Teknoloji.gelir_carpani(teknoloji_seviyesi(ulke_id, "sanayi")) * (1.0 + UlkeBonuslari.deger(ulke_id, "gelir")) \
			* (1.0 + ozgun.deger(ulke_id, "gelir")) \
			* istikrar.gelir_carpani(ulke_id) * _ekonomi_hizi * (1.0 + politikalar.deger(ulke_id, "gelir")) \
			* (zorluk_carpani("gelir") * kararlar.gelir_carpani() if ulke_id == oyuncu_ulkesi else 1.0)


## Özel kuralın bu oyundaki değeri (seçilmediyse varsayılan seçeneğinki).
func kural_degeri(kural_id: String) -> float:
	return float(OzelKurallar.secenek(kural_id, kurallar.get(kural_id, "")).get("deger", 1.0))


## Varsayılandan farklı en az bir özel kural var mı (varsa başarım açılmaz)?
func ozel_kurallar_var_mi() -> bool:
	return not kurallar.is_empty()


## Seçili zorluğun oyuncuya uygulanan çarpanı ("gelir", "hazine", "hasar", "yz_savas_esigi").
func zorluk_carpani(alan: String) -> float:
	return float(_zorluk_tanimi.get(alan, 1.0))


## Bir bölgenin günlük ürettiği sanayi. Taban değer, bölgenin "ev sahibi" ülkesinin (bölge
## id'sinin öneki, ör. "TUR_1" -> "TUR") GSYH'sinden ve o ülke içindeki nüfus payından türer;
## buna bölgedeki fabrikaların kattığı sanayi eklenir. Kimin elinde olduğundan bağımsızdır
## (toprağın kendi ekonomik niteliğini yansıtır). Son `isgal_cezasi_gun` gün içinde ele
## geçirilmiş ve hâlâ ev sahibinde olmayan bölge toplamın `isgal_cezasi_orani` kadarını üretir.
func bolge_sanayisi(bolge: Bolge, su_anki_saat: int) -> float:
	# Taban sanayi yalnızca ev sahibi ülkenin verisine bağlıdır, hiç değişmez: bir kez hesaplanır.
	if bolge.taban_sanayi < 0.0:
		# Özgün ülkenin özgün verisi: harita düzenlense de bölgenin sanayisi değişmez (TASARIM 5f).
		var koken: Ulke = dunya.ulkeler.get(bolge.koken)
		bolge.taban_sanayi = 0.0
		if koken != null and koken.ozgun_nufus > 0:
			var ulke_sanayisi: float = sqrt(float(koken.ozgun_gsyh) / _sanayi_gsyh_bolen)
			bolge.taban_sanayi = ulke_sanayisi * (float(bolge.nufus) / float(koken.ozgun_nufus))
	if bolge.isyan > 0.0:
		return 0.0  # İsyandaki bölge üretmez.
	var sanayi: float = bolge.taban_sanayi + bolge.fabrika_sanayisi
	if bolge_isgal_altinda_mi(bolge, su_anki_saat):
		sanayi *= _isgal_cezasi_orani
	if hava.bombalaniyor_mu(self, bolge):
		sanayi *= hava.bombardiman
	return sanayi


## Bölge, son isgal_cezasi_gun (60) gün içinde ele geçirilmiş ve hâlâ ev sahibine
## dönmemiş mi (bkz. bolge_sanayisi'ndeki üretim cezası, harita_gorunumu.gd'deki turuncu
## çerçeve).
func bolge_isgal_altinda_mi(bolge: Bolge, su_anki_saat: int) -> bool:
	var ev_ulke: Ulke = _bolge_ev_sahibi(bolge)
	return ev_ulke != null and bolge.isgal_saati >= 0 and bolge.sahip != ev_ulke.id \
			and su_anki_saat - bolge.isgal_saati < _isgal_cezasi_gun * 24


func _bolge_ev_sahibi(bolge: Bolge) -> Ulke:
	return dunya.ulkeler.get(bolge.ev_sahibi)


## Her saat çağrılır; o saat "düşünme sırası" gelen (elenmemiş) her ülke bir karar verir.
## Ülkeler saatlere yayılmıştır (bkz. _ulkenin_dusunme_saati) ki hepsi aynı karede
## düşünmeye çalışıp yığılma yapmasın; her ülke günde tam bir kez düşünür. Oyuncunun ülkesi,
## "ordumu yapay zekâ yönetsin" (yz_oyuncuyu_yonetsin) açık değilse atlanır.
func _yapay_zekayi_isle(su_anki_saat: int) -> void:
	var saat_dilimi: int = su_anki_saat % 24
	# Tümenlerin bölgelere göre dizini: bu saatin muharebesinde kurulmuşsa o kullanılır,
	# yoksa savaştaki bir ülke düşündüğünde bir kez kurulur (bkz. _ulke_dusun).
	var onbellek: Dictionary = {}
	if _saat_dizini_saati == su_anki_saat:
		onbellek["birlik_dizini"] = _saat_dizini
	for ulke: Ulke in dunya.ulke_listesi:
		if ulke.id == oyuncu_ulkesi and not yz_oyuncuyu_yonetsin:
			continue
		if _ulkenin_dusunme_saati(ulke.id) != saat_dilimi:
			continue
		if dunya.ulkenin_bolge_sayisi(ulke.id) == 0:
			continue  # Teslim olmuş; artık yok.
		if not seferde_mi(ulke.id):
			continue  # Kıta seferinin dışında: donmuş (TASARIM 5e).
		_ulke_dusun(ulke.id, su_anki_saat, onbellek)


## Ülkenin günde bir kez düşündüğü saat (0-23); ülke id'sinden türer, hep aynıdır.
## Her saat 176 ülke için yeniden hesaplanmasın diye önbellekte tutulur.
func _ulkenin_dusunme_saati(ulke_id: String) -> int:
	if not _dusunme_saatleri.has(ulke_id):
		_dusunme_saatleri[ulke_id] = absi(ulke_id.hash()) % 24
	return _dusunme_saatleri[ulke_id]


## Bölge id'si -> o bölgedeki tümenler (yürüyenler dahil; bolgedeki_birlikler() ile aynı).
## Bu saatin dizini (bkz. _dizini_kur) geçerli değilse yeniden kurulur.
func _bolgelere_gore_birlikler() -> Dictionary[String, Array]:
	_dizini_kur(_saat_dizini_saati)
	return _saat_dizini


## Bir ülkenin günlük kararı: önce (savaşta olsun olmasın) savaş ilanını değerlendirir,
## sonra savaştaysa saldırır, barıştaysa tümen/fabrika kurar.
## `onbellek`, aynı saat içinde düşünen ülkelerin paylaştığı bir sözlüktür; tümen dizini
## (bkz. _bolgelere_gore_birlikler) yalnızca savaştaki bir ülke düşünürken, saatte bir kez
## kurulup burada saklanır.
func _ulke_dusun(ulke_id: String, su_anki_saat: int, onbellek: Dictionary = {}) -> void:
	politikalar.yz_dusun(self, ulke_id, _ulkenin_savasta_mi(ulke_id), su_anki_saat)
	_yz_terhis_dusun(ulke_id)
	_yz_ambargo_dusun(ulke_id)
	# Seyrek kararlar: her ülke `_yz_seyrek_karar_araligi` günde bir (günü ülkeye göre kaydırılır);
	# zarlar aynı oranda küçültülür ki olasılıklar o kadar kat büyüsün.
	@warning_ignore("integer_division")
	var gun: int = su_anki_saat / 24
	if (gun + _ulkenin_dusunme_saati(ulke_id)) % _yz_seyrek_karar_araligi == 0:
		var bolen: float = float(_yz_seyrek_karar_araligi)
		ticaret.yz_dusun(self, ulke_id, su_anki_saat, _rng.randf() / bolen, _rng.randf())
		diplomasi.yz_dusun(self, ulke_id, su_anki_saat, _rng.randf() / bolen)
		_yz_baris_dusun(ulke_id, su_anki_saat)
		_yz_isyan_dusun(ulke_id, su_anki_saat)
		donanma.yz_dusun(self, ulke_id, su_anki_saat, _rng.randf() / bolen)
		hava.yz_dusun(self, ulke_id, _rng.randf() / bolen)
	_savas_ilanini_degerlendir(ulke_id, su_anki_saat)
	_yz_arastirma_dusun(ulke_id)
	_yz_tahkimat_dusun(ulke_id)
	_yz_altyapi_dusun(ulke_id)
	_yz_ozgun_bina_dusun(ulke_id)
	if _ulkenin_savasta_mi(ulke_id):
		if not onbellek.has("birlik_dizini"):
			onbellek["birlik_dizini"] = _bolgelere_gore_birlikler()
		_savastaki_ulke_dusun(ulke_id, su_anki_saat, onbellek["birlik_dizini"])
	else:
		_baristaki_ulke_dusun(ulke_id, su_anki_saat)


## Savaştaki ülkenin günlük kararı (TASARIM 10, "Savaşta"): önce hedefleri sırayla (başkent,
## savunmasız, sanayisi yüksek) ele alıp yetecek kadar komşu yığını birlikte yürütür; sonra
## cephe gerisindeki yığınları ihtiyacı en büyük cephe bölgesine toplar. Başkentteki tümenler
## saldırmaz.
##
## `birlik_dizini` verilirse (bkz. _bolgelere_gore_birlikler) bölgelerdeki tümenler oradan
## okunur; verilmezse kurulur.
func _savastaki_ulke_dusun(ulke_id: String, su_anki_saat: int, birlik_dizini: Dictionary[String, Array] = {}) -> void:
	var ulke: Ulke = dunya.ulkeler.get(ulke_id)
	if ulke == null:
		return
	if birlik_dizini.is_empty():
		birlik_dizini = _bolgelere_gore_birlikler()
	# Kendi bölgelerindeki duran yığınlar (içinde düşman olan bölgeler savunmada kalır), cephe
	# bölgelerinin komşu düşman gücü ve hedeflerin savunma gücü.
	var yiginlar: Dictionary[String, Array] = {}
	var cephe: Dictionary[String, float] = {}
	var hedefler: Dictionary[String, float] = {}
	var kaynaklar: Dictionary[String, Array] = {}  # hedef -> ona komşu kendi bölgeleri
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		var buradakiler: Array[Birlik] = []
		var dusman_icerde: bool = false
		for birlik: Birlik in (birlik_dizini.get(bolge.id, []) as Array):
			if birlik.sahip == ulke_id:
				if birlik.hedef_bolge_id == "":
					buradakiler.append(birlik)
			elif birlik.hedef_bolge_id == "":
				dusman_icerde = true
		if not buradakiler.is_empty() and not dusman_icerde:
			yiginlar[bolge.id] = buradakiler
		for komsu: Bolge in dunya.bolgenin_komsulari(bolge.id):
			if komsu.sahip == ulke_id or not savasta_mi(ulke_id, komsu.sahip) \
					or not cikarma_yapilabilir_mi(ulke_id, bolge, komsu):
				continue
			if not hedefler.has(komsu.id):
				var savunan_guc: float = 0.0
				for birlik: Birlik in (birlik_dizini.get(komsu.id, []) as Array):
					if birlik.sahip != ulke_id and birlik.hedef_bolge_id == "":
						# Savunan özgün tümenler gerçek güçleriyle sayılır; ona göre daha çok asker toplanır.
						savunan_guc += birlik.guc * Ozgun.hasar_carpani(dunya, birlik, false, komsu)
				hedefler[komsu.id] = savunan_guc * arazi_savunma_carpani(komsu.id) * tahkimat_carpani(komsu)
			cephe[bolge.id] = float(cephe.get(bolge.id, 0.0)) + float(hedefler[komsu.id])
			(kaynaklar.get_or_add(komsu.id, []) as Array).append(bolge.id)
	if hedefler.is_empty():
		return
	var kullanilan: Dictionary[String, bool] = {}
	for hedef_id: String in _hedef_sirasi(hedefler, su_anki_saat):
		var savunma: float = hedefler[hedef_id]
		var adaylar: Array[String] = []
		for kaynak_id: String in (kaynaklar[hedef_id] as Array):
			if yiginlar.has(kaynak_id) and not kullanilan.has(kaynak_id) and kaynak_id != ulke.baskent_bolgesi:
				adaylar.append(kaynak_id)
		if adaylar.is_empty():
			continue
		if savunma <= 0.0:
			# Savunmasız: en kalabalık yığından tek tümen yeter.
			adaylar.sort_custom(func(a: String, b: String) -> bool: return yiginlar[a].size() > yiginlar[b].size())
			var gonderilen: Array[Birlik] = [yiginlar[adaylar[0]][0]]
			if birlikleri_yurut(gonderilen, hedef_id, su_anki_saat):
				(yiginlar[adaylar[0]] as Array).remove_at(0)
				if (yiginlar[adaylar[0]] as Array).is_empty():
					kullanilan[adaylar[0]] = true
			continue
		var etkin: Dictionary[String, float] = {}
		for kaynak_id: String in adaylar:
			var guc: float = _toplam_guc(_birlik_dizisi(yiginlar[kaynak_id]))
			if dunya.nehirli_mi(kaynak_id, hedef_id):
				guc *= _nehir_cezasi
			etkin[kaynak_id] = guc
		adaylar.sort_custom(func(a: String, b: String) -> bool: return etkin[a] > etkin[b])
		var secilen: Array[String] = []
		var toplam: float = 0.0
		for kaynak_id: String in adaylar:
			secilen.append(kaynak_id)
			toplam += etkin[kaynak_id]
			if toplam >= _yz_saldiri_esigi * savunma:
				break
		if toplam < _yz_saldiri_esigi * savunma:
			continue
		for kaynak_id: String in secilen:
			if birlikleri_yurut(_birlik_dizisi(yiginlar[kaynak_id]), hedef_id, su_anki_saat):
				kullanilan[kaynak_id] = true
	_cepheye_topla(ulke, yiginlar, kullanilan, cephe, su_anki_saat)


## Hedefleri saldırı sırasına koyar: düşman başkentleri, savunmasızlar, sonra sanayisi yüksekler.
func _hedef_sirasi(hedefler: Dictionary[String, float], su_anki_saat: int) -> Array[String]:
	var puanlar: Dictionary[String, float] = {}
	for hedef_id: String in hedefler:
		var bolge: Bolge = dunya.bolgeler[hedef_id]
		var puan: float = bolge_sanayisi(bolge, su_anki_saat)
		var sahip: Ulke = dunya.ulkeler.get(bolge.sahip)
		if sahip != null and sahip.baskent_bolgesi == hedef_id:
			puan += 1000000.0
		if hedefler[hedef_id] <= 0.0:
			puan += 1000.0
		puanlar[hedef_id] = puan
	var sira: Array[String] = []
	sira.assign(hedefler.keys())
	sira.sort_custom(func(a: String, b: String) -> bool: return puanlar[a] > puanlar[b])
	return sira


## Cephe gerisindeki (savaştığı bir ülkeye komşu olmayan) yığınları ihtiyacı en büyük, yakın cephe
## bölgesine yürütür. Başkentteki, işgal edilmiş topraktaki ve isyandaki bölgelerdeki tümenler kalır.
func _cepheye_topla(ulke: Ulke, yiginlar: Dictionary[String, Array], kullanilan: Dictionary[String, bool],
		cephe: Dictionary[String, float], su_anki_saat: int) -> void:
	if cephe.is_empty():
		return
	var ihtiyac: Dictionary[String, float] = {}
	for cephe_id: String in cephe:
		var kendi: float = 0.0
		if yiginlar.has(cephe_id) and not kullanilan.has(cephe_id):
			kendi = _toplam_guc(_birlik_dizisi(yiginlar[cephe_id]))
		ihtiyac[cephe_id] = maxf(0.0, cephe[cephe_id] - kendi) + 1.0
	for kaynak_id: String in yiginlar:
		if cephe.has(kaynak_id) or kullanilan.has(kaynak_id) or kaynak_id == ulke.baskent_bolgesi:
			continue
		var kaynak: Bolge = dunya.bolgeler[kaynak_id]
		if kaynak.ev_sahibi != ulke.id or kaynak.isyan > 0.0:
			continue
		var yigin: Array[Birlik] = _birlik_dizisi(yiginlar[kaynak_id])
		var yolsuzlar: Dictionary[String, bool] = {}
		# En uygun cepheye yol yoksa (kopuk toprak) sıradaki iki cephe daha denenir.
		for deneme: int in 3:
			var en_iyi: String = ""
			var en_iyi_puan: float = 0.0
			for cephe_id: String in ihtiyac:
				if yolsuzlar.has(cephe_id):
					continue
				var uzaklik: float = kaynak.konum.distance_to(dunya.bolgeler[cephe_id].konum)
				var puan: float = ihtiyac[cephe_id] / (1.0 + uzaklik / _yz_toplanma_mesafe_olcegi)
				if puan > en_iyi_puan:
					en_iyi_puan = puan
					en_iyi = cephe_id
			if en_iyi == "":
				break
			if birlikleri_yurut(yigin, en_iyi, su_anki_saat):
				# Gelen güç o cephenin ihtiyacını azaltır; sonraki yığınlar başka cepheye gidebilir.
				ihtiyac[en_iyi] = maxf(0.0, ihtiyac[en_iyi] - 1.0 - _toplam_guc(yigin)) + 1.0
				break
			yolsuzlar[en_iyi] = true


static func _birlik_dizisi(liste: Array) -> Array[Birlik]:
	var sonuc: Array[Birlik] = []
	sonuc.assign(liste)
	return sonuc


## Barıştaki ülke, gelirinin elverdiği ve kuyruğunda yer olduğu sürece tümen kurar (seçtiği
## türün parası birikene kadar bekler, bkz. _yz_bekleyen_tur); ara sıra (yz_fabrika_olasiligi)
## bunun yerine fabrika kurar. Hangisi olursa olsun,
## başkente ya da bir sınır bölgesine (rastgele) kurulur.
func _baristaki_ulke_dusun(ulke_id: String, _su_anki_saat: int) -> void:
	var kuyruk: Array = insa_kuyruklari.get(ulke_id, [])
	if kuyruk.size() >= AZAMI_KUYRUK_UZUNLUGU:
		return
	var ulke: Ulke = dunya.ulkeler.get(ulke_id)
	if ulke == null:
		return
	var hazine: float = hazineler.get(ulke_id, 0.0)
	var fabrika: bool = _rng.randf() < _yz_fabrika_olasiligi and hazine >= fabrika_maliyeti(ulke_id)
	# Ordusu en güçlü kara komşusunun (müttefikler hariç) `_yz_baris_ordu_carpani` katına ulaştıysa
	# tümen kurmaz.
	if not fabrika and _yz_ordu_yeterli_mi(ulke_id):
		return
	if not _yz_yerlesim_onbellegi.has(ulke_id):
		_yz_yerlesim_onbellegi[ulke_id] = OrduKurucu.yerlesim_bolgeleri(dunya, ulke)
	var secenekler: Array = _yz_yerlesim_onbellegi[ulke_id]
	if secenekler.is_empty():
		return
	var hedef_bolge_id: String = secenekler[_rng.randi() % secenekler.size()]
	# Sınır bölgesi gün içinde el değiştirmiş olabilir; kendisinin değilse başkente kurulur.
	if dunya.bolgeler[hedef_bolge_id].sahip != ulke_id:
		hedef_bolge_id = ulke.baskent_bolgesi
	if fabrika:
		fabrika_sirala(ulke_id, hedef_bolge_id)
		return
	var tur: String = _yz_bekleyen_tur.get(ulke_id, "")
	if tur == "":
		tur = _yz_tur_sec(ulke_id)
		# Seçtiği tür özgün biriminin türüyse bazen onu kurar.
		if tur == Ozgun.birim_turu(ulke_id) and _rng.randf() < Ozgun.yz_birim_olasiligi():
			tur = Ozgun.SECIM
	if tur == Ozgun.SECIM and not Ozgun.kurulabilir_mi(self, ulke_id):
		tur = Ozgun.birim_turu(ulke_id)
	# Bütçe: yeni tümenin bakımı düşüldükten sonra net, gelirin en az %10'u kalmalı.
	var gelir: float = ekonomi.gunluk_gelir(self, ulke_id)
	if ekonomi.net(self, ulke_id) - ekonomi.yeni_tumen_bakimi(self, ulke_id, tur) < _yz_uretim_net_payi * gelir:
		return
	if hazine >= tumen_maliyeti(tur, ulke_id) and tumen_sirala(ulke_id, hedef_bolge_id, tur):
		_yz_bekleyen_tur.erase(ulke_id)
	else:
		_yz_bekleyen_tur[ulke_id] = tur


## Barışta ordu yeterli mi: kara komşusu varsa ve gücü (müttefiklerinin gücünün yarısı eklenerek),
## müttefik olmayan en güçlü kara komşusunun `_yz_baris_ordu_carpani` katını geçiyorsa. Kara
## komşusu olmayan (ada) ülke yalnızca bütçeye bakar.
func _yz_ordu_yeterli_mi(ulke_id: String) -> bool:
	var komsular: Array[String] = ticaret._kara_komsulari(self, ulke_id)
	if komsular.is_empty():
		return false
	var tehdit: float = 0.0
	for komsu: String in komsular:
		if not diplomasi.muttefik_mi(ulke_id, komsu):
			tehdit = maxf(tehdit, diplomasi.guc(self, komsu))
	var kendi: float = diplomasi.guc(self, ulke_id)
	for muttefik: Variant in diplomasi.muttefikleri(ulke_id):
		kendi += _yz_muttefik_gucu_payi * diplomasi.guc(self, str(muttefik))
	return kendi >= _yz_baris_ordu_carpani * tehdit


## Bütçesi tehlikedeyse tümen terhis eder: iflastaysa, borcu limitin `_yz_terhis_borc_orani`'nı
## (%50) geçtiyse ya da neti açıkken bu gidişle `_yz_terhis_ongoru_gun` (60) gün içinde borç
## limitine ulaşacaksa. Netini artıya çevirecek kadar, günde en çok `_yz_gunluk_azami_terhis`
## birlik dağıtır: önce kanatlar ve filolar, sonra bakımı yüksek tümenler; cephedekiler ancak iflastayken. Başkentteki son
## tümen kalır.
func _yz_terhis_dusun(ulke_id: String) -> void:
	var net: float = ekonomi.net(self, ulke_id)
	var borc: float = ekonomi.borc(self, ulke_id)
	var limit: float = ekonomi.borc_limiti(self, ulke_id)
	var iflasta: bool = ekonomi.iflasta_mi(ulke_id)
	var gidisat: float = -float(hazineler.get(ulke_id, 0.0)) - net * _yz_terhis_ongoru_gun
	var tehlike: bool = iflasta or (borc > 0.0 and borc >= _yz_terhis_borc_orani * limit) \
			or (net < 0.0 and gidisat > limit)
	if not tehlike:
		return
	var borclu: bool = iflasta or borc >= _yz_terhis_borc_orani * limit
	var kazanc: float = 0.0
	var sayi: int = 0
	var yer_carpani: float = 1.0 if _ulkenin_savasta_mi(ulke_id) else ekonomi.bakim_baris_kendi
	var kanatlar: Array[Kanat] = hava.ulkenin_kanatlari(ulke_id)
	while not kanatlar.is_empty() and sayi < _yz_gunluk_azami_terhis and (borclu or kazanc <= -net):
		hava.terhis_et(self, kanatlar.pop_back())
		kazanc += hava.bakim * yer_carpani
		sayi += 1
	var filolar: Array[Filo] = donanma.ulkenin_filolari(ulke_id)
	while not filolar.is_empty() and sayi < _yz_gunluk_azami_terhis and (borclu or kazanc <= -net):
		var tek: Array[Filo] = [filolar.pop_back()]
		donanma.terhis_et(self, tek)
		kazanc += donanma.bakim * yer_carpani
		sayi += 1
	var ulke: Ulke = dunya.ulkeler.get(ulke_id)
	var adaylar: Array[Birlik] = []
	var baskenttekiler: Array[Birlik] = []
	for birlik: Birlik in birlikler:
		if birlik.sahip != ulke_id or birlik.hedef_bolge_id != "":
			continue
		var bolge: Bolge = dunya.bolgeler.get(birlik.bolge_id)
		if bolge == null:
			continue
		if ulke != null and bolge.id == ulke.baskent_bolgesi:
			baskenttekiler.append(birlik)
			continue
		var on_cephe: bool = bolge.sahip != ulke_id
		for komsu: Bolge in dunya.bolgenin_komsulari(birlik.bolge_id):
			if savasta_mi(ulke_id, komsu.sahip):
				on_cephe = true
				break
		if not on_cephe or iflasta:
			adaylar.append(birlik)
	# Başkentte en az bir tümen kalır (bakımını geliri karşılayamıyorsa o da gider); fazlası da aday olur.
	if baskenttekiler.size() > 1:
		adaylar.append_array(baskenttekiler.slice(1))
	if not baskenttekiler.is_empty() and ekonomi.gunluk_gelir(self, ulke_id) < BirlikTurleri.bakim(baskenttekiler[0].tur):
		adaylar.append(baskenttekiler[0])
	# Özgün tümenler en son dağıtılır.
	adaylar.sort_custom(func(a: Birlik, b: Birlik) -> bool:
		return b.ozgun if a.ozgun != b.ozgun else BirlikTurleri.bakim(a.tur) > BirlikTurleri.bakim(b.tur))
	var secilen: Array[Birlik] = []
	for birlik: Birlik in adaylar:
		if sayi + secilen.size() >= _yz_gunluk_azami_terhis or (kazanc > -net and not borclu):
			break
		secilen.append(birlik)
		kazanc += ekonomi.birlik_bakimi(self, birlik, not _ulkenin_savasta_mi(ulke_id))
	terhis_et(secilen)


## Karşılık: kendisine ambargo uygulayana yapay zekâ da ambargo uygular; o kaldırınca kaldırır.
func _yz_ambargo_dusun(ulke_id: String) -> void:
	for anahtar: String in ticaret.ambargolar.keys():
		var taraflar: PackedStringArray = anahtar.split(">")
		if taraflar.size() == 2 and taraflar[1] == ulke_id and not ticaret.ambargo_uyguluyor_mu(ulke_id, taraflar[0]):
			ticaret.ambargo_uygula(self, ulke_id, taraflar[0])
	for anahtar: String in ticaret.ambargolar.keys():
		var taraflar: PackedStringArray = anahtar.split(">")
		if taraflar.size() == 2 and taraflar[0] == ulke_id and not ticaret.ambargo_uyguluyor_mu(taraflar[1], ulke_id):
			ticaret.ambargo_kaldir(self, ulke_id, taraflar[1])


## Yapay zekânın kuracağı tümen türü: taban ağırlıklara (karışık ordu) göre rastgele seçilir;
## gördüğü bölgelerdeki (bkz. _yz_gorunur_bolgeler) yabancı tümenlerin en çok kullandığı türe
## üstün gelen türün ağırlığı `karsi_tur_bonusu` kadar artırılır. Uzaktaki tümenleri bilmez.
func _yz_tur_sec(ulke_id: String) -> String:
	var agirliklar: Dictionary[String, float] = {}
	for tur: String in BirlikTurleri.SIRA:
		agirliklar[tur] = float(_yz_tur_agirliklari.get(tur, 0.0))

	var komsu_gucleri: Dictionary[String, float] = {}
	var dizin: Dictionary[String, Array] = _yz_dizini()
	for bolge_id: String in _yz_gorunur_bolgeler(ulke_id):
		for birlik: Birlik in (dizin.get(bolge_id, []) as Array):
			if birlik.sahip != ulke_id:
				komsu_gucleri[birlik.tur] = komsu_gucleri.get(birlik.tur, 0.0) + birlik.guc
	var en_cok: String = ""
	var en_cok_guc: float = 0.0
	for tur: String in komsu_gucleri:
		if komsu_gucleri[tur] > en_cok_guc:
			en_cok = tur
			en_cok_guc = komsu_gucleri[tur]
	var karsi: String = BirlikTurleri.yenildigi(en_cok) if en_cok != "" else ""
	if agirliklar.has(karsi):
		agirliklar[karsi] *= 1.0 + _yz_karsi_tur_bonusu
	# Petrolü yetmeyen ülke (açığını alamıyor) zırhlıyı daha az kurar.
	var piyasa: Piyasa = ekonomi.piyasa
	if piyasa.acik_orani(ulke_id, "petrol") > piyasa.yz_petrol_acigi_zirhli_esigi:
		agirliklar["zirhli"] = agirliklar.get("zirhli", 0.0) * piyasa.yz_petrol_acigi_zirhli_carpani

	var toplam: float = 0.0
	for tur: String in agirliklar:
		toplam += agirliklar[tur]
	var zar: float = _rng.randf() * toplam
	for tur: String in agirliklar:
		zar -= agirliklar[tur]
		if zar <= 0.0:
			return tur
	return BirlikTurleri.VARSAYILAN


## Her ülkenin tümenlerinin bulunduğu bölgeler (yapay zekânın görüşü için, günde bir kez).
func _ulke_birlik_bolgelerini_hesapla() -> void:
	_yz_gorunur_onbellegi = {}
	_yz_yerlesim_onbellegi = {}
	_ulke_birlik_bolgeleri = {}
	for birlik: Birlik in birlikler:
		var bolgeler: Dictionary = _ulke_birlik_bolgeleri.get(birlik.sahip, {})
		bolgeler[birlik.bolge_id] = true
		_ulke_birlik_bolgeleri[birlik.sahip] = bolgeler


## Yapay zekâ ülkesinin gördüğü bölgeler (bkz. Gorunurluk): kendi bölgeleri, tümenlerinin
## bulunduğu bölgeler ve bunların komşuları. Yapay zekâ kararlarında yalnızca bunlardaki
## yabancı tümenleri hesaba katar.
func _yz_gorunur_bolgeler(ulke_id: String) -> Dictionary[String, bool]:
	if not _yz_gorunur_onbellegi.has(ulke_id):
		_yz_gorunur_onbellegi[ulke_id] = Gorunurluk.gorunur_bolgeler(dunya, ulke_id, _ulke_birlik_bolgeleri.get(ulke_id, {}))
	return _yz_gorunur_onbellegi[ulke_id]


## Barıştaki yapay zekânın tümen kurabileceği bölgeler (başkent ve sınır bölgeleri), gün başında
## temizlenen önbellekte (bkz. OrduKurucu.yerlesim_bolgeleri).
var _yz_yerlesim_onbellegi: Dictionary[String, Array] = {}


## Yapay zekânın gördüğü bölgeler, gün başında temizlenen önbellekte (tümen bölgeleriyle aynı
## sıklıkta güncellenir, bkz. _ulke_birlik_bolgelerini_hesapla).
var _yz_gorunur_onbellegi: Dictionary[String, Dictionary] = {}


## Yapay zekânın kullandığı bölge -> tümen dizini: bu saatinki geçerliyse o, değilse yeni kurulur.
func _yz_dizini() -> Dictionary[String, Array]:
	if _saat_dizini_saati >= 0:
		return _saat_dizini
	return _bolgelere_gore_birlikler()


## `gorunenler` bölgelerindeki, `hedef` ülkesine ait tümenlerin toplam gücü.
func _gorunen_guc(hedef: String, gorunenler: Dictionary[String, bool]) -> float:
	var dizin: Dictionary[String, Array] = _yz_dizini()
	var toplam: float = 0.0
	for bolge_id: String in gorunenler:
		for birlik: Birlik in (dizin.get(bolge_id, []) as Array):
			if birlik.sahip == hedef:
				toplam += birlik.guc
	return toplam


## Bir araştırması yoksa ara sıra (arastirma_olasiligi) en geride kalan dalda araştırma başlatır.
func _yz_arastirma_dusun(ulke_id: String) -> void:
	if arastirmalar.has(ulke_id) or _rng.randf() >= _yz_arastirma_olasiligi:
		return
	var secilen: String = ""
	var en_dusuk: int = Teknoloji.azami_seviye()
	for dal: String in Teknoloji.DALLAR:
		var seviye: int = teknoloji_seviyesi(ulke_id, dal)
		if seviye < en_dusuk:
			en_dusuk = seviye
			secilen = dal
	if secilen != "":
		arastirma_baslat(ulke_id, secilen)


## Ara sıra (tahkimat_olasiligi) başkentini ya da savaştığı bir ülkeye komşu bölgelerinden
## en az tahkim edilmiş olanı bir seviye tahkim eder.
func _yz_tahkimat_dusun(ulke_id: String) -> void:
	if _rng.randf() >= _yz_tahkimat_olasiligi:
		return
	var ulke: Ulke = dunya.ulkeler.get(ulke_id)
	if ulke == null:
		return
	var adaylar: Array[Bolge] = []
	var baskent: Bolge = dunya.bolgeler.get(ulke.baskent_bolgesi)
	if baskent != null and baskent.sahip == ulke_id:
		adaylar.append(baskent)
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		for komsu: Bolge in dunya.bolgenin_komsulari(bolge.id):
			if komsu.sahip != ulke_id and savasta_mi(ulke_id, komsu.sahip):
				adaylar.append(bolge)
				break
	var secilen: Bolge = null
	for bolge: Bolge in adaylar:
		if sonraki_tahkimat_seviyesi(ulke_id, bolge.id) == 0:
			continue
		if secilen == null or bolge.tahkimat < secilen.tahkimat:
			secilen = bolge
	if secilen != null and hazineler.get(ulke_id, 0.0) >= tahkimat_maliyeti(sonraki_tahkimat_seviyesi(ulke_id, secilen.id)):
		tahkimat_sirala(ulke_id, secilen.id)


## Barıştaki YZ, hazinesi bedelin üç katından çoksa küçük bir zarla yolu en düşük sınır bölgesine
## yol yapar (TASARIM 8n).
func _yz_altyapi_dusun(ulke_id: String) -> void:
	if _rng.randf() >= _yz_altyapi_olasiligi or _ulkenin_savasta_mi(ulke_id):
		return
	var secilen: Bolge = null
	for bolge: Bolge in dunya.ulkenin_bolgeleri(ulke_id):
		if sonraki_altyapi_seviyesi(ulke_id, bolge.id) == 0:
			continue
		var sinirda: bool = false
		for komsu_id: String in bolge.kara_komsulari:
			if dunya.bolgeler[komsu_id].sahip != ulke_id:
				sinirda = true
				break
		if sinirda and (secilen == null or bolge.altyapi < secilen.altyapi):
			secilen = bolge
	if secilen == null:
		return
	var maliyet: float = altyapi_maliyeti(sonraki_altyapi_seviyesi(ulke_id, secilen.id))
	if float(hazineler.get(ulke_id, 0.0)) >= maliyet * 3.0:
		altyapi_sirala(ulke_id, secilen.id)


## Barıştaki YZ, hazinesi bedelin birkaç katından çoksa küçük bir zarla elindeki, seviyesi en düşük
## özgün binayı geliştirir (TASARIM 8p).
func _yz_ozgun_bina_dusun(ulke_id: String) -> void:
	if _rng.randf() >= Ozgun.yz_bina_olasiligi() or _ulkenin_savasta_mi(ulke_id):
		return
	var secilen: Bolge = null
	for bolge: Bolge in ozgun.elindekiler(ulke_id):
		if sonraki_ozgun_bina_seviyesi(ulke_id, bolge.id) == 0:
			continue
		if secilen == null or bolge.ozgun_seviye < secilen.ozgun_seviye:
			secilen = bolge
	if secilen == null:
		return
	var bedel: float = Ozgun.gelistirme_bedeli(self, ulke_id, sonraki_ozgun_bina_seviyesi(ulke_id, secilen.id))
	if float(hazineler.get(ulke_id, 0.0)) >= bedel * Ozgun.yz_bina_hazine_kati():
		ozgun_bina_sirala(ulke_id, secilen.id)


## Yaklaşık ayda bir (yz_savas_ilani_gun_araligi) değerlendirilir: zaten azami sayıda
## savaştaysa ya da zar (küçük bir olasılık) tutmazsa hiçbir şey yapmaz. Tutarsa, doğrudan
## komşu olup kendisinden en az yz_savas_ilani_esigi (×2) kat güçsüz, henüz savaşılmayan
## bir ülke arar (oyuncu, ilk yz_oyuncuya_dokunulmazlik_gun gün boyunca aday sayılmaz) ve
## bulduğu ilk adaya savaş ilan eder.
func _savas_ilanini_degerlendir(ulke_id: String, su_anki_saat: int) -> void:
	@warning_ignore("integer_division")
	var gun: int = su_anki_saat / 24
	if gun % _yz_savas_ilani_gun_araligi != 0:
		return
	if _ulkenin_savas_sayisi(ulke_id) >= _yz_azami_eszamanli_savas:
		return
	if _rng.randf() >= _yz_savas_ilani_olasiligi * kural_degeri("savas_sikligi"):
		return
	# Günlük neti eksi olan ya da hazinesinde `_yz_savas_sandigi_gun` günlük gelir bulunmayan ülke
	# yeni savaş açmaz (savaşta bakım artar, ticaret kesilir).
	if ekonomi.net(self, ulke_id) < 0.0 \
			or float(hazineler.get(ulke_id, 0.0)) < _yz_savas_sandigi_gun * ekonomi.gunluk_gelir(self, ulke_id):
		return

	var kendi_guc: float = _ulkenin_toplam_gucu(ulke_id)
	if kendi_guc <= 0.0:
		return
	# Komşunun gücü yalnızca görülen bölgelerinden (sınır boyundan) bilinir; uzaktaki
	# tümenleri savaş sisi yüzünden hesaba katılmaz.
	var gorunenler: Dictionary[String, bool] = _yz_gorunur_bolgeler(ulke_id)
	var dokunulmazlik_saati: int = int(_zorluk_tanimi.get("dokunulmazlik_gun", _yz_oyuncuya_dokunulmazlik_gun)) * 24
	for diger: Ulke in dunya.ulke_listesi:
		if diger.id == ulke_id or savasta_mi(ulke_id, diger.id):
			continue
		if diger.id == oyuncu_ulkesi and su_anki_saat < dokunulmazlik_saati:
			continue
		# Yapay zekâ ancak askerinin varabileceği (kara ya da menzil içi deniz) komşusuna savaş açar.
		if not dunya.ulkeler_komsu_mu(ulke_id, diger.id, _cikarma_menzili):
			continue
		if not diplomasi.savas_ilan_edilebilir_mi(ulke_id, diger.id, su_anki_saat):
			continue
		var diger_guc: float = _gorunen_guc(diger.id, gorunenler)
		# Hedefin (savaşa girecek) müttefiklerinin gücünün bir payı da hesaba katılır.
		for muttefik: String in diplomasi.savasa_girecek_muttefikler(self, ulke_id, diger.id):
			diger_guc += _yz_muttefik_gucu_payi * diplomasi.guc(self, muttefik)
		var esik: float = _yz_savas_ilani_esigi
		if not ticaret.anlasma(ulke_id, diger.id).is_empty():
			esik *= _yz_ticaret_ortagi_savas_carpani
		if diger.id == oyuncu_ulkesi:
			esik *= zorluk_carpani("yz_savas_esigi")
		if diger_guc <= 0.0 or kendi_guc < esik * diger_guc:
			continue
		savas_ilan_et(ulke_id, diger.id, su_anki_saat)
		return


func _ulkenin_savas_sayisi(ulke_id: String) -> int:
	return (_ulke_savaslari.get(ulke_id, {}) as Dictionary).size()


## Ülke herhangi bir savaştaysa true döner.
func _ulkenin_savasta_mi(ulke_id: String) -> bool:
	return _ulkenin_savas_sayisi(ulke_id) > 0


## _savaslar'dan _ulke_savaslari dizinini yeniden kurar (savaş ilanı, barış ve yüklemede;
## savaşlar seyrek değiştiği için baştan kurmak yeterince ucuzdur).
func _savas_dizinini_kur() -> void:
	_ulke_savaslari = {}
	for anahtar: String in _savaslar:
		var taraflar: PackedStringArray = anahtar.split("|")
		if taraflar.size() != 2:
			continue
		for i: int in 2:
			var karsilar: Dictionary = _ulke_savaslari.get(taraflar[i], {})
			karsilar[taraflar[1 - i]] = true
			_ulke_savaslari[taraflar[i]] = karsilar


## Oyuncu bu bölgeyi görüyor mu? Savaş sisi kapalıysa ya da oyuncu henüz seçilmediyse her yer
## görünür. Görünmeyen bölgede yabancı tümenler ve muharebeler gösterilmez; bölgenin sahibi
## her zaman görünür.
func oyuncu_bolgeyi_goruyor_mu(bolge_id: String) -> bool:
	if not savas_sisi or oyuncu_ulkesi == "":
		return true
	return _oyuncu_gorunenleri.has(bolge_id)


func _oyuncu_secilince(ulke_id: String) -> void:
	hazineler[ulke_id] = float(hazineler.get(ulke_id, 0.0)) * zorluk_carpani("hazine")
	# Savaşla başlayan senaryolarda ("Ateş çemberi") ülkenin hazır savaşları da sayılır.
	if _ulkenin_savasta_mi(ulke_id):
		sayac_artir("savas", _ulkenin_savas_sayisi(ulke_id))
	tarihce.kaydet(self, simdiki_saat)
	_oyuncu_gorunurlugunu_guncelle()
	gorevler.doldur(self, _rng.randf)


## Oyuncunun bir sayacını artırır (başarımlar için).
func sayac_artir(ad: String, miktar: int = 1) -> void:
	sayaclar[ad] = int(sayaclar.get(ad, 0)) + miktar


func _oyuncu_gorunurlugunu_guncelle() -> void:
	var yeni: Dictionary[String, bool] = {}
	if savas_sisi and oyuncu_ulkesi != "":
		var birlik_bolgeleri: Dictionary = {}
		for birlik: Birlik in birlikler:
			if birlik.sahip == oyuncu_ulkesi:
				birlik_bolgeleri[birlik.bolge_id] = true
		yeni = Gorunurluk.gorunur_bolgeler(dunya, oyuncu_ulkesi, birlik_bolgeleri)
		# Dolmuş casus ağları hedefin bütün bölgelerini gösterir (TASARIM 8o).
		for hedef: String in istihbarat.gorulen_ulkeler(oyuncu_ulkesi):
			for bolge: Bolge in dunya.ulkenin_bolgeleri(hedef):
				yeni[bolge.id] = true
	if yeni != _oyuncu_gorunenleri:
		_oyuncu_gorunenleri = yeni
		gorunurluk_degisti.emit()


## Gün başında casus ağlarını doldurur; oyuncunun ağı dolunca bildirir ve görünürlüğü yeniler.
func _casus_aglarini_isle() -> void:
	var oyuncununki_doldu: bool = false
	for cift: PackedStringArray in istihbarat.gunu_isle():
		if cift[0] == oyuncu_ulkesi and dunya.ulkeler.has(cift[1]):
			oyuncununki_doldu = true
			var hedef: Ulke = dunya.ulkeler[cift[1]]
			bildirim_gonder.emit(Dil.m("Casus ağın kuruldu: %s artık görünüyor.") % hedef.ad, hedef.baskent_bolgesi)
	if oyuncununki_doldu:
		_oyuncu_gorunurlugunu_guncelle()


## Oyuncu bir ülkeye casus ağı kurar ya da (varsa) dağıtır; olmazsa nedenini, olursa boş metin döndürür.
func casus_agi_degistir(hedef: String) -> String:
	if istihbarat.doluluk(oyuncu_ulkesi, hedef) >= 0.0:
		if istihbarat.dagit(oyuncu_ulkesi, hedef):
			_oyuncu_gorunurlugunu_guncelle()
		return ""
	var neden: String = istihbarat.engel(self, oyuncu_ulkesi, hedef)
	if neden != "":
		return neden
	istihbarat.kur(self, oyuncu_ulkesi, hedef)
	hazine_degisti.emit()
	return ""


## Zafer için kıtadaki bölgelerin ne kadarı gerekir (seferde daha az; bkz. TASARIM 5e).
func zafer_orani() -> float:
	return Sefer.zafer_orani() if sefer != "" else ZAFER_ORANI


## Ülke kıta seferinin içinde mi (sefer yoksa her ülke içindedir; bkz. TASARIM 5e).
func seferde_mi(ulke_id: String) -> bool:
	if _sefer_ulkeleri.is_empty():
		return true
	# Kendi ülken yalnızca seferin bölgelerinden kurulur (TASARIM 5f).
	return _sefer_ulkeleri.has(ulke_id) or ulke_id == HaritaDuzeni.ID


func oyuncu_secildi_mi() -> bool:
	return oyuncu_ulkesi != ""


## Oyuncunun ülkesini belirler. Ülke yalnızca bir kez seçilebilir.
## Seçim geçerliyse true döner.
func oyuncuyu_sec(ulke_id: String) -> bool:
	if oyuncu_secildi_mi() or not dunya.ulkeler.has(ulke_id) or not seferde_mi(ulke_id):
		return false
	oyuncu_ulkesi = ulke_id
	tekrar.baslat(dunya, simdiki_saat)
	oyuncu_secildi.emit(ulke_id)
	return true


## Oyunun durumunu (zaman hariç; onu çağıran Zaman.durumu_al() ile ekler) kaydedilebilir
## düz bir sözlük olarak döndürür. KayitYoneticisi.kaydet() tarafından kullanılır.
func kaydet_icin_veri() -> Dictionary:
	var bolgeler: Array = []
	for bolge: Bolge in dunya.bolge_listesi:
		if bolge.isgal_saati == -1 and bolge.fabrika_sanayisi == 0.0 and bolge.tahkimat == 0 \
				and bolge.sahip == bolge.ev_sahibi and bolge.isyan == 0.0 and bolge.altyapi == 0 \
				and bolge.ozgun_seviye <= 1:
			continue  # Hiç değişmemiş bölge; yer kaplamasın.
		var kayit: Dictionary = {
			"id": bolge.id, "sahip": bolge.sahip,
			"isgal_saati": bolge.isgal_saati, "fabrika_sanayisi": bolge.fabrika_sanayisi,
			"tahkimat": bolge.tahkimat, "isyan": bolge.isyan, "altyapi": bolge.altyapi,
		}
		if bolge.ozgun_seviye > 1:
			kayit["ozgun_seviye"] = bolge.ozgun_seviye
		bolgeler.append(kayit)

	var birlik_verisi: Array = []
	for birlik: Birlik in birlikler:
		var kayit: Dictionary = {
			"sahip": birlik.sahip, "tur": birlik.tur, "bolge_id": birlik.bolge_id, "guc": birlik.guc,
			"tecrube": birlik.tecrube, "komutan": birlik.komutan_id,
			"hedef_bolge_id": birlik.hedef_bolge_id, "varis_saati": birlik.varis_saati,
			"cikis_saati": birlik.cikis_saati,
			"son_adim_deniz_mi": birlik.son_adim_deniz_mi,
			"son_adim_nehir_mi": birlik.son_adim_nehir_mi,
		}
		if birlik.ozgun:
			kayit["ozgun"] = true
		birlik_verisi.append(kayit)

	var savas_verisi: Array = []
	for anahtar: String in _savaslar:
		savas_verisi.append({"anahtar": anahtar, "ilan_saati": _savaslar[anahtar]})

	var kuyruk_verisi: Dictionary = {}
	for ulke_id: String in insa_kuyruklari:
		var liste: Array = []
		for is_: InsaIsi in (insa_kuyruklari[ulke_id] as Array):
			var kayit: Dictionary = {
				"tur": is_.tur, "sahip": is_.sahip, "birlik_turu": is_.birlik_turu,
				"bolge_id": is_.bolge_id, "kalan_saat": is_.kalan_saat,
			}
			if is_.ozgun:
				kayit["ozgun"] = true
			liste.append(kayit)
		kuyruk_verisi[ulke_id] = liste

	return {
		"oyuncu_ulkesi": oyuncu_ulkesi,
		"bolgeler": bolgeler,
		"birlikler": birlik_verisi,
		"filolar": donanma.kayit_verisi(),
		"kanatlar": hava.kayit_verisi(),
		"savaslar": savas_verisi,
		"savas_kayiplari": savas_kayiplari,
		"hazineler": hazineler,
		"insa_kuyruklari": kuyruk_verisi,
		"zafer_kazanildi": _zafer_kazanildi,
		"yz_oyuncuyu_yonetsin": yz_oyuncuyu_yonetsin,
		"savas_sisi": savas_sisi,
		"teknolojiler": teknolojiler,
		"arastirmalar": arastirmalar,
		"ekonomi": ekonomi.kayit_verisi(oyuncu_ulkesi),
		"ticaret": ticaret.kayit_verisi(self),
		"diplomasi": diplomasi.kayit_verisi(),
		"istikrar": istikrar.kayit_verisi(),
		"insan_gucu": insan_gucu.kayit_verisi(),
		"gorevler": gorevler.kayit_verisi(),
		"kararlar": kararlar.kayit_verisi(),
		"komutanlar": komutanlar.kayit_verisi(),
		"politikalar": politikalar.kayit_verisi(),
		"istihbarat": istihbarat.kayit_verisi(),
		"mucadele": mucadele.kayit_verisi(),
		"sayaclar": sayaclar,
		"senaryo": senaryo,
		"zorluk": zorluk,
		"kurallar": kurallar,
		"sefer": sefer,
		"haberler": haberler.kayit_verisi(),
		"tarihce": tarihce.kayit_verisi(),
		"tekrar": tekrar.kayit_verisi(),
		"duzen": duzen.kayit_verisi(self),
		"simdiki_saat": simdiki_saat,
	}


## kaydet_icin_veri()'nin ürettiği biçimdeki bir sözlüğü uygular; başlangıçta OrduKurucu'nun
## ürettiği taze orduyu ve dünyanın başlangıç sahipliklerini tamamen değiştirir. Eski (1.
## sürüm) kayıtlarda olmayan alanlar varsayılanını alır: tümenler piyade, teknoloji ve
## tahkimat sıfır, özgün binalar 1. seviye.
func kayittan_yukle(veri: Dictionary) -> void:
	oyuncu_ulkesi = str(veri.get("oyuncu_ulkesi", ""))
	# Düzenlenmiş harita önce: kendi ülken ve yeni ev sahipleri, sahiplikler bunun üstüne uygulanır.
	duzen.kayittan_yukle(self, veri.get("duzen", {}))

	for b: Dictionary in (veri.get("bolgeler", []) as Array):
		var bolge: Bolge = dunya.bolgeler.get(str(b.get("id", "")))
		if bolge == null:
			continue
		bolge.sahip = str(b.get("sahip", bolge.sahip))
		bolge.isgal_saati = int(b.get("isgal_saati", -1))
		bolge.fabrika_sanayisi = float(b.get("fabrika_sanayisi", 0.0))
		bolge.tahkimat = clampi(int(b.get("tahkimat", 0)), 0, _tahkimat_azami)
		bolge.isyan = clampf(float(b.get("isyan", 0.0)), 0.0, 100.0)
		bolge.altyapi = clampi(int(b.get("altyapi", 0)), 0, _altyapi_azami)
		if bolge.ozgun_bina != "":
			bolge.ozgun_seviye = clampi(int(b.get("ozgun_seviye", 1)), 1, Ozgun.bina_azami_seviye())
	ozgun.seviye_degisti()

	birlikler = []
	_saat_dizini_saati = -1
	_tarama_gerekli = true
	for b: Dictionary in (veri.get("birlikler", []) as Array):
		var birlik: Birlik = Birlik.new()
		birlik.sahip = str(b.get("sahip", ""))
		birlik.tur = _gecerli_tur(str(b.get("tur", BirlikTurleri.VARSAYILAN)))
		birlik.ozgun = bool(b.get("ozgun", false)) and Ozgun.birim_var_mi(birlik.sahip)
		birlik.bolge_id = str(b.get("bolge_id", ""))
		birlik.guc = float(b.get("guc", 0.0))
		birlik.tecrube = clampf(float(b.get("tecrube", 0.0)), 0.0, Tecrube.AZAMI)
		birlik.komutan_id = int(b.get("komutan", 0))
		birlik.hedef_bolge_id = str(b.get("hedef_bolge_id", ""))
		birlik.varis_saati = int(b.get("varis_saati", -1))
		birlik.cikis_saati = int(b.get("cikis_saati", birlik.varis_saati))
		birlik.son_adim_deniz_mi = bool(b.get("son_adim_deniz_mi", false))
		birlik.son_adim_nehir_mi = bool(b.get("son_adim_nehir_mi", false))
		birlikler.append(birlik)

	_savaslar = {}
	for s: Dictionary in (veri.get("savaslar", []) as Array):
		_savaslar[str(s.get("anahtar", ""))] = int(s.get("ilan_saati", 0))
	savas_kayiplari = {}
	var kayiplar: Dictionary = veri.get("savas_kayiplari", {})
	for anahtar: String in kayiplar:
		savas_kayiplari[anahtar] = int(kayiplar[anahtar])
	_savas_dizinini_kur()

	hazineler = {}
	var hazine_verisi: Dictionary = veri.get("hazineler", {})
	for ulke_id: String in hazine_verisi:
		hazineler[ulke_id] = float(hazine_verisi[ulke_id])

	insa_kuyruklari = {}
	var kuyruk_verisi: Dictionary = veri.get("insa_kuyruklari", {})
	for ulke_id: String in kuyruk_verisi:
		var liste: Array[InsaIsi] = []
		for is_verisi: Dictionary in (kuyruk_verisi[ulke_id] as Array):
			var is_: InsaIsi = InsaIsi.new()
			var is_turu: int = int(is_verisi.get("tur", 0))
			is_.tur = is_turu as InsaIsi.Tur if is_turu in InsaIsi.Tur.values() else InsaIsi.Tur.TUMEN
			is_.birlik_turu = _gecerli_tur(str(is_verisi.get("birlik_turu", BirlikTurleri.VARSAYILAN)))
			is_.ozgun = bool(is_verisi.get("ozgun", false)) and Ozgun.birim_var_mi(ulke_id)
			is_.sahip = str(is_verisi.get("sahip", ulke_id))
			is_.bolge_id = str(is_verisi.get("bolge_id", ""))
			is_.kalan_saat = int(is_verisi.get("kalan_saat", 0))
			liste.append(is_)
		insa_kuyruklari[ulke_id] = liste

	_zafer_kazanildi = bool(veri.get("zafer_kazanildi", false))
	yz_oyuncuyu_yonetsin = bool(veri.get("yz_oyuncuyu_yonetsin", false))
	# Görünürlük (savas_sisi ataması) casus ağlarına bakar; önce onlar yüklenir.
	istihbarat.kayittan_yukle(veri.get("istihbarat", {}))
	# 3. sürüm kayıtlarda bu alan yok: savaş sisi açık sayılır.
	savas_sisi = bool(veri.get("savas_sisi", true))

	teknolojiler = {}
	var teknoloji_verisi: Dictionary = veri.get("teknolojiler", {})
	for ulke_id: String in teknoloji_verisi:
		var seviyeler: Dictionary = {}
		var kayitli: Dictionary = teknoloji_verisi[ulke_id]
		for dal: String in kayitli:
			if Teknoloji.DALLAR.has(dal):
				seviyeler[dal] = clampi(int(kayitli[dal]), 0, Teknoloji.azami_seviye())
		teknolojiler[ulke_id] = seviyeler
	arastirmalar = {}
	var arastirma_verisi: Dictionary = veri.get("arastirmalar", {})
	for ulke_id: String in arastirma_verisi:
		var a: Dictionary = arastirma_verisi[ulke_id]
		if Teknoloji.DALLAR.has(str(a.get("dal", ""))):
			arastirmalar[ulke_id] = {"dal": str(a["dal"]), "kalan_saat": int(a.get("kalan_saat", 1)),
					"toplam_saat": int(a.get("toplam_saat", 1))}
	# 5. sürümden eski kayıtlarda bütçe yok: kalemler ilk gün başında hesaplanır.
	ekonomi.kayittan_yukle(veri.get("ekonomi", {}), oyuncu_ulkesi)
	ticaret.kayittan_yukle(self, veri.get("ticaret", {}))
	diplomasi.kayittan_yukle(veri.get("diplomasi", {}))
	istikrar.kayittan_yukle(veri.get("istikrar", {}))
	insan_gucu.kayittan_yukle(veri.get("insan_gucu", {}))
	gorevler.kayittan_yukle(veri.get("gorevler", {}))
	kararlar.kayittan_yukle(veri.get("kararlar", {}))
	# Eski kayıtlarda komutan yok: ilk gün başında dağıtılır.
	komutanlar.kayittan_yukle(veri.get("komutanlar", {}))
	politikalar.kayittan_yukle(veri.get("politikalar", {}))
	mucadele.kayittan_yukle(veri.get("mucadele", {}))
	senaryo = str(veri.get("senaryo", "serbest"))
	zorluk = str(veri.get("zorluk", Zorluk.VARSAYILAN))
	kurallar = OzelKurallar.temizle(veri.get("kurallar", {}))
	var kayitli_sefer: String = str(veri.get("sefer", ""))
	sefer = kayitli_sefer if not Sefer.tanim(kayitli_sefer).is_empty() else ""
	haberler.kayittan_yukle(veri.get("haberler", []))
	tarihce.kayittan_yukle(veri.get("tarihce", {}))
	tekrar.kayittan_yukle(veri.get("tekrar", {}))
	simdiki_saat = int(veri.get("simdiki_saat", 0))
	sayaclar = {}
	var sayac_verisi: Dictionary = veri.get("sayaclar", {})
	for ad: String in sayac_verisi:
		sayaclar[ad] = int(sayac_verisi[ad])
	donanma.kayittan_yukle(self, veri.get("filolar", []))
	hava.kayittan_yukle(self, veri.get("kanatlar", []))
	_ulke_birlik_bolgelerini_hesapla()


## Kayıttaki tür bilinmiyorsa (ör. eski kayıt) piyade sayılır.
static func _gecerli_tur(tur: String) -> String:
	return tur if BirlikTurleri.gecerli_mi(tur) else BirlikTurleri.VARSAYILAN
