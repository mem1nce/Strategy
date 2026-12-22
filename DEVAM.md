# DEVAM

Bu dosya, uzun bir otomatik çalışma oturumunun durumunu tutar. Yeni bir oturum yalnızca
bu dosyayı okuyarak devam edebilmeli.

## Durum (en son güncelleme: bu oturumun başı)

- Aşama 1 (Dünya haritası temeli) ✅ — önceki oturumlardan, git geçmişinden doğrulandı.
- Aşama 2 / A) BÖLGELER ✅ — bu oturumda tamamlandı:
  - `kiyi` alanı: bölge en az bir deniz sınırına değiyorsa `true` (data/regions.json,
    scripts/sim/bolge.gd).
  - Deniz yolu kuralı değişti: iki kıyı bölgesi arasında çizgi karadan geçmiyorsa ve 220
    birimden kısaysa deniz yoludur; her bölge için en yakın 3 tanesi tutulur (eski kural
    yalnızca 6 birimden dar sularda deniz geçişi sayıyordu — HOI4 tarzı uzun deniz
    yolculuklarını kapsamıyordu).
  - Dünya bağlantısı: kara + deniz yollarıyla her bölgeye her bölgeden ulaşılabildiği
    doğrulanıyor; 220 birim içinde deniz yolu bulamayan adalar (ör. Hawaii, Fransız Güney
    Toprakları) en yakın erişilebilir kıyıya otomatik bağlanıyor.
  - Yeni sonuç: 516 bölge, 314 kıyı bölgesi, 1121 kara komşuluğu, 450 deniz yolu.
  - TASARIM.md güncellendi (Deniz yolu + Doğrulama bölümleri).
  - `tools/dunya_donustur.py` güncellendi, yeniden çalıştırıldı, doğrulama geçti.
  - Godot headless import + run testi geçti (176 ülke, 516 bölge, 637 çokgen,
    üçgenlenemeyen 0).

## Ortam notları

- Bu makinede (macOS) Godot PATH'te değil; şu yolda bulundu:
  `/Users/aysegulkahraman/Downloads/Godot.app/Contents/MacOS/Godot`
  (CLAUDE.md'deki Windows yolu bu makineye uymuyor; macOS yolu burada not edildi.)
- Python 3.12 kurulu; shapely bu oturumda `python3 -m pip install -r tools/requirements.txt`
  ile kuruldu.
- `node` bu makinede yok (kullanılmıyor zaten).
- Headless import: `Godot --headless --path . --import`
- Headless çalıştırma: `Godot --headless --path . --quit-after <tick>`

## Kendi kendini test etme

Altyapı bu oturumda kuruldu:
- `tests/calistirici.gd`: `tests/sim/` altındaki `sina_` işlevlerini çalıştıran headless
  sınama çalıştırıcısı. `Godot --headless --path . --script res://tests/calistirici.gd`.
  Şu an 13 sınama var (Dünya yükleme/sorgular, Takvim, Zaman) — hepsi geçiyor.
- Uzun koşu sınaması (`tests/sim/zaman_testi.gd`): 5 oyun yılını (43800 saat) anında,
  çerçeveye bağlı olmadan ilerletiyor; hata/sonsuz döngü yok. Yapay zekâ/savaş/ekonomi
  eklendikçe gerçek bir oyun döngüsünü kapsayacak şekilde büyütülmeli.
- Ekran görüntüsü aracı (`scripts/main.gd`): `Godot --path . -- --ekran-goruntusu <dosya>`
  (headless OLMADAN) 2 saniye bekleyip PNG kaydediyor, denendi ve çalıştı.
- CLAUDE.md'nin Sınama bölümü bu makineye göre güncellendi (macOS Godot yolu, yeni komutlar).

B) BİRLİKLER VE HAREKET — ilk alt adım tamamlandı: birlik verisi, başlangıç ordusu ve
haritada gösterim.
- `sim/birlik.gd`: tümen verisi (sahip, bölge, güç 0-100).
- `sim/ordu_kurucu.gd`: ülke başına 1-24 tümen, nüfus+GSYH puanıyla (data/balance.json →
  "ordu"); başkente ve kara sınırı olan bölgelere sırayla dağıtılır.
- `Oyun.birlikler` + `Oyun.bolgedeki_birlikler()`: oyunun o anki tümen listesi ve sorgusu.
- Harita: aynı bölgedeki tümenler tek kutuda (ülke rengi, toplam güç yazılı) gösterilir;
  kutular bölge sınırları/adlarıyla aynı yakınlık eşiğinde belirir (ilk sürümde her zaman
  açıktı, dünya görünümünü karmaşıklaştırdığı için eşik eklendi — ekran görüntüsüyle
  görüldü ve düzeltildi).
- 3 yeni sınama (`tests/sim/ordu_kurucu_testi.gd`): her ülkenin 1-24 tümeni var, başkentte
  tümen var, tümenler kendi sahibinin bölgesinde. Toplam 16/16 sınama geçiyor.
- Ekran görüntüsüyle sınandı: dünya görünümü temiz (kutular gizli); yakınlaşınca
  belirmesi, bölge adları gibi aynı koddan geldiği için güvenilir ama ayrıca ekran
  görüntüsüyle doğrulanmadı (kamerayı sınama aracından yakınlaştırmanın bir yolu yok).

B) BİRLİKLER VE HAREKET — yol bulma alt yapısı tamamlandı:
- `sim/yol_bulucu.gd` (`YolBulucu extends AStar2D`): bölgeler arası en hızlı yolu saat
  cinsinden bulur. Kara komşuluğu sabit `kara_saat` (24); deniz yolu
  `deniz_taban_saat + uzaklık * deniz_saat_birim_basi` (data/balance.json → "hareket").
  `_compute_cost`/`_estimate_cost` override edilerek AStar2D'nin varsayılan Öklid
  maliyeti yerine gerçek saat kullanılıyor; tahmini maliyet her zaman 0 (her zaman
  kabul edilebilir/admissible, performans yerine doğruluk tercih edildi — 516 düğümde
  fark etmiyor).
  `Dunya.yol_bulucu`, `Dunya.yukle()` içinde bir kez kuruluyor.
- 4 yeni sınama (`tests/sim/yol_bulucu_testi.gd`): aynı bölgeye süre 0, kara komşuluğu tam
  24 saat, deniz yolu karadan belirgin yavaş, uzak bölgeler (TUR_1 -> AUS_1) arasında yol
  bulunuyor. Toplam 20/20 sınama geçiyor.
- Henüz yok: "savaşta olmadığın ülkeye giremezsin" kısıtlaması (hareket emri verildiğinde
  uygulanacak, henüz emir arayüzü yok), gerçek birlik hareketi/animasyon.

B) BİRLİKLER VE HAREKET — seçme (birlik kartı) tamamlandı:
- `arayuz/birlik_paneli.gd` (BirlikPaneli): bölge paneliyle aynı alt panel yuvasını
  paylaşır, ikisi karşılıklı dışlanır (`Arayuz.bolgeyi_goster`/`birligi_goster` birbirini
  gizler).
- `main.gd._bolgeyi_sec()`: dokunulan bölge oyuncunun kendi ülkesine aitse ve orada tümen
  varsa birlik paneli açılır (bölge adı, tümen sayısı, toplam güç); değilse eskisi gibi
  bölge paneli açılır.
- Geçici bir hata ayıklama satırıyla (oyuncu=TUR, TUR_1 seçili) ekran görüntüsü alınıp
  panel doğrulandı, sonra kod geri alındı (commit edilen kodda yok).
- Henüz yok: hedef bölge seçip birlik yürütme, "Yarısını ayır" düğmesi.

B) BİRLİKLER VE HAREKET — emir (hedef seçip yürütme) tamamlandı:
- `Birlik.hedef_bolge_id`/`varis_saati`; `Oyun.birlikleri_yurut(kaynak, hedef, su_anki_saat)`
  (yalnızca aynı ülkeye ait iki bölge arasında kabul edilir — savaş henüz yok) ve
  `Oyun.saat_ilerledi(su_anki_saat)` (varış saatine ulaşanları hedefe taşır). İkisi de
  `Zaman` autoload'ına değil, parametre olarak verilen saate bağlı; `zaman_testi.gd`'deki
  gibi autoload'sız sınanabilir.
- `main.gd`: birlik kartı açıkken başka bir bölgeye dokunmak hareket emri verir (kabul
  edilmezse dokunulan bölge normal gösterilir); `Zaman.saat_gecti` → `Oyun.saat_ilerledi`,
  `Oyun.birlikler_degisti` → `HaritaGorunumu.birlikleri_yenile()` bağlandı.
- Harita: yürüyen tümenlerin kaynak-hedef çizgisi sarı bir çizgiyle gösterilir (yakınlıktan
  bağımsız her zaman görünür).
- 3 yeni sınama (`tests/sim/hareket_testi.gd`): kendi toprağına yürüyüp süresi dolunca
  varıyor, düşman toprağına yürütme reddediliyor, var olmayan bölgeden yürütme false
  dönüyor. Toplam 23/23 sınama geçiyor.
- **Ekran görüntüsüyle bulunan ve düzeltilen hata:** tümen kutusunun konum payı
  (BIRLIK_KONUM_PAYI) yanlışlıkla dönüşüm KÖKENİNE ekleniyordu; bu da kamera yakınlığıyla
  birlikte ekranda büyüyüp kutuyu bölge etiketinden uzaklaştırıyordu (dünya görünümünde
  fark edilmiyordu, bir ülkeye yakınlaşınca kutu yıldızdan uzağa kayıyordu). Payı,
  ölçeklenmiş yerel çerçeve içine taşıyarak (adlar/yıldız gibi) düzeltildi; ekran
  görüntüsüyle doğrulandı.
- Henüz yok: "Yarısını ayır" düğmesi, birlik hareketinin görsel animasyonu (şu an anlık
  ışınlanma gibi; yalnızca varış anında bölge değişir).

B) BİRLİKLER VE HAREKET tamamlandı (TASARIM.md yol haritasında ✅):
- `Oyun.birlikleri_yurut()` artık bir bölge id'si değil, doğrudan `Array[Birlik]` alıyor
  (daha genel: "yarısını ayır" gibi alt kümeleri de yürütebilsin diye). Çağıran taraf
  (main.gd) `_secili_birlikler: Array[Birlik]` tutar.
  - `Oyun.yariya_ayir(stok)`: tek tümende gücü ikiye böler (yeni bir Birlik oluşturur,
    `Oyun.birlikler`e ekler); birden çok tümende sayıca yarısını (aşağı yuvarlayarak)
    ayırıp döndürür. Ayrılan liste, main.gd'nin `_secili_birlikler`'i olur.
  - `BirlikPaneli`'ye "Yarısını ayır" düğmesi eklendi (`yarisini_ayir_basildi` sinyali,
    `Arayuz.yarisini_ayir_istendi` ile main.gd'ye kadar iletiliyor).
- 5 yeni sınama (`tests/sim/hareket_testi.gd`): boş listeden yürütme false döner, tek
  tümen tam ortadan ikiye bölünür (yeni tümen `Oyun.birlikler`e eklenir), çoklu tümen
  sayıca yarıya ayrılır (3'te 1 ayrılır), gücü 2'den az tek tümen ayrılmaz. Toplam
  26/26 sınama geçiyor.
- Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı): düğme panelde doğru görünüyor.

C) SAVAŞ — savaş ilanı ve boş bölge işgali tamamlandı:
- `Dunya.ulkeler_komsu_mu(a, b)`: iki ülke o anki bölge sahipliklerine göre kara/deniz
  yoluyla DOĞRUDAN komşu mu (üçüncü ülke toprağından "geçerek" ulaşmak sayılmaz — savaş
  yalnızca gerçek komşulara ilan edilebilir, tam dünya bağlantısı değil; TASARIM.md'nin
  "yalnızca ulaşabildiğin ülkelere" ifadesi böyle yorumlandı, bkz. Kararlar).
- `Oyun._savaslar` (çift başına), `savasta_mi()`, `savas_ilan_et()` (komşu değilse ya da
  zaten savaştaysa reddeder), `savas_ilan_edildi` sinyali.
- `Oyun.birlikleri_yurut()`: hedef kendi toprağın değilse artık yalnızca o ülkeyle
  savaştaysan kabul ediyor (önceki "yalnızca kendi toprağın" kısıtlaması gevşetildi).
- `Oyun.saat_ilerledi()`: varan tümen, savaşta olunan ve savunanı kalmamış bir bölgeye
  giriyorsa bölgeyi hemen ele geçirir (`bolge_sahipligi_degisti` sinyali →
  `HaritaGorunumu.yenile()`). Savunan varsa (muharebe yok) işgal olmaz.
- Arayüz: bölge panelinde (düşman + komşu + henüz savaşılmayan ülkenin bölgesi
  gösterildiğinde) "Savaş ilan et" düğmesi + onay penceresi (ConfirmationDialog).
  Henüz tam bir "ülke paneli" yok; mevcut bölge paneli (zaten ülke bilgisi gösteriyordu)
  yeniden kullanıldı — G) ARAYÜZ aşamasında "bağlama göre değişen panel" ile resmîleşecek.
- 6 yeni sınama (`tests/sim/savas_testi.gd`): komşu olmayana ilan edilemez, komşuya
  edilebilir (iki yönde de), aynı savaş tekrar ilan edilemez, kendine ilan edilemez, boş
  düşman bölgesi işgal edilir, savunması olan bölge işgal edilmez. Toplam 32/32 sınama
  geçiyor. Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı).
- Henüz yok: muharebe, teslim, barış teklifi.

C) SAVAŞ — muharebe tamamlandı:
- `Oyun._muharebeleri_isle()`: her saat, birden çok ülkenin tümeni bulunan her bölgede
  `_muharebeyi_coz()` çağrılır. Her taraf, karşı tarafın etkin (bonus/ceza uygulanmış)
  toplam gücüyle orantılı kayıp alır (`saatlik_kayip_orani`); savunan `savunan_avantaji`
  (×1,25) avantajlı, son adımı deniz yoluyla gelen saldırgan `deniz_cezasi` (×0,70) cezalı.
  Sabitler data/balance.json → "savas".
- Güç `ASGARI_GUC` (1.0) altına düşen tümen silinir. Bir taraf tükenirse ya da karşı
  tarafın `cekilme_esigi`'nin (×0,25) altına düşerse geri çekilir (`_geri_cek`): en yakın
  dost komşuya taşınır, yoksa yok olur.
  - **Bulunup düzeltilen hata:** savunan geri çekildiğinde bölge sahipliği değişmiyordu
    (savunan fiilen terk etmiş olsa da bölge hâlâ eski sahibindeydi, saldırgan asla
    ele geçiremiyordu — "yarı boş" bir durumda kalıyordu). Savunan tükenince ya da
    çekilince (ikisinde de bölgede artık savunan kalmaz) bölge hemen saldırganın olacak
    şekilde düzeltildi. Sınamalarla (2000 saate kadar ilerleterek) yakalandı.
- Harita: birlik kutusunun yanında, birden çok ülkenin tümeni olan bölgede kırmızı bir
  daire (muharebe işareti); kutu iki tarafın toplam gücünü gösterir. Ekran görüntüsüyle
  doğrulandı.
- `Birlik.son_adim_deniz_mi`: `Oyun.birlikleri_yurut()` içinde, YolBulucu'nun bulduğu
  yolun son adımı deniz yoluysa işaretlenir; muharebede saldırgan deniz cezası için kullanılır.
- 4 yeni sınama (`tests/sim/muharebe_testi.gd`): ezici saldırgan bölgeyi alır, savunan
  avantajıyla eşit güçte saldırganı yener (geri çekilir/tükenir), deniz cezası saldırganı
  gerçekten zayıflatır (karşılaştırmalı sınama), gerçek başlangıç ordusuyla (savaş yokken)
  200 saat hatasız ilerliyor (performans/çökme regresyon sınaması). Toplam 36/36 sınama
  geçiyor.

C) SAVAŞ tamamlandı (TASARIM.md yol haritasında ✅):
- `Oyun._bolgeyi_devret(bolge, yeni_sahip)`: bölge sahipliği değiştiren TEK yer (işgal ve
  muharebe artık bunu çağırıyor); sinyal yayar ve eski sahibin teslim olup olmadığını
  denetler (`_teslimi_kontrol_et`). Başkenti düşmüş VE oyun başındaki bölge sayısının
  yarısından fazlasını kaybetmiş ülke teslim olur: kalan bölgeleri galibe geçer, bütün
  tümenleri silinir (`ulke_teslim_oldu` sinyali). `Ulke.baslangic_bolgeleri` (zaten A
  aşamasından vardı) bu yüzden ilk kez kullanıldı.
- `Oyun.savas_ilan_et()` artık savaşın başladığı saati de saklıyor (`_savaslar` artık
  `Dictionary[String, int]`, değer = ilan saati); `Oyun.baris_teklif_et()`: hedef, kendi
  toplam askeri gücü teklif edenden azsa ya da savaş 180 günden (`BARIS_ESIGI_SAAT`) uzun
  sürdüyse kabul eder.
- Bölge panelinde savaşta olunan ülkenin bölgesi gösterilince "Savaş ilan et" yerine
  "Barış teklif et" düğmesi görünür (onaysız, tek dokunuş).
- 6 yeni sınama (`tests/sim/teslim_ve_baris_testi.gd`): başkent+yarı kaybıyla teslim,
  zayıf taraf barışı kabul eder, kazanan erken teklifi reddeder, 180 günden uzun savaşta
  barış kabul edilir, savaşta olmayanlar arasında teklif reddedilir. Toplam 41/41 sınama
  geçiyor.
  - **Test yazarken bulunan GDScript gotcha'sı (üretim kodu değil):** lambda'lar yerel
    değişkenleri değer olarak yakalar; sinyal geri çağrımı içinde `bool`/`String`
    değişkenine atama yapmak dışarıdaki değişkeni GÜNCELLEMEZ. Çözüm: değiştirilebilir
    bir konteyner (`Array`) kullanmak. Gelecekte sinyal dinleyen sınamalar yazılırken
    hatırlanmalı.
- Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı): "Barış teklif et" düğmesi
  savaş sırasında "Savaş ilan et" yerine doğru görünüyor.

D) EKONOMİ — üretim ve gelir tamamlandı:
- `Bolge.isgal_saati`: son ele geçirilme saati (-1 = hiç); `Oyun._bolgeyi_devret()` ve
  `_teslimi_kontrol_et()` içinde kaydediliyor (iki yerde de su_anki_saat parametresi
  eklendi — bu, `_bos_dusman_bolgesini_isgal_et`, `_muharebeleri_isle`, `_muharebeyi_coz`
  zincirine de yayıldı).
- `Oyun.bolge_sanayisi(bolge, saat)`: bölgenin "ev sahibi" ülkesinin (id önekinden, ör.
  "TUR_1"→"TUR") GSYH'sinden `sqrt` ile yumuşatılıp nüfus payına göre dağıtılır — kimin
  elinde olduğundan bağımsız (toprağın kendi niteliği); işgal altındaysa (ele geçirileli
  `isgal_cezasi_gun` (60) günden az olmuş VE hâlâ ev sahibinde değilse) `isgal_cezasi_orani`
  (×0,5) uygulanır.
- `Oyun.ulkenin_geliri()`: o an sahip olunan bölgelerin sanayileri toplamı.
- `Oyun.gun_basladi(saat)`: her ülkenin günlük geliri hazinesine eklenir
  (`Oyun.hazineler`, `hazine_degisti` sinyali). `Zaman.gun_basladi` main.gd'de saate
  çevrilip (`gun*24`) çağrılıyor — Oyun yine Zaman autoload'ına bağlı değil.
- Üst çubukta oyuncunun hazinesi yazılı ("Hazine: N").
- 6 yeni sınama (`tests/sim/ekonomi_testi.gd`): sanayi pozitif ve cezasız başlar, işgal
  altında yarı üretir, 60 günden sonra ceza kalkar, ev sahibi geri alınca ceza olmaz,
  ülke geliri bölge toplamına eşit, gün başlayınca hazine artıyor (iki kez, sinyal
  sayısıyla doğrulandı). Toplam 47/47 sınama geçiyor.
- Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı): "Hazine: 12" üst çubukta
  doğru görünüyor.
- Henüz yok: harcama (tümen kur, fabrika kur — tek kuyruk, en fazla 5 iş), bakım (her
  tümen günlük üretim yer; gelir eksiye düşerse tümenler güç kaybeder).

D) EKONOMİ tamamlandı (TASARIM.md yol haritasında ✅):
- `InsaIsi` (sim/insa_isi.gd): tek bir inşa işi (tür, sahip, bölge, kalan saat).
- `Oyun.tumen_sirala()`/`fabrika_sirala()`: kendi bölgende, maliyet hemen hazineden
  düşülerek sıralanır (yetmezse ya da kuyruk (5 iş) doluysa false). Tek kuyruk: yalnızca
  önündeki iş ilerler (`Oyun._insa_islerini_isle()`, saat_ilerledi içinden her saat
  çağrılır). Süresi dolan tümen işi `baslangic_gucu` ile yeni tümen doğurur; fabrika işi
  `Bolge.fabrika_sanayisi`'ni kalıcı artırır (artık `bolge_sanayisi()`'ne ekleniyor).
- `Oyun._bakimi_uygula()`: her gün başı (gelir eklendikten sonra), tümen sayısı ×
  bakim_birim_maliyeti hazineden düşülür; yetmezse açık, muharebedeki `_guc_azalt` ile
  AYNI mekanizma kullanılarak tümenlere orantılı güç kaybı olarak yansıtılır (kod tekrarı
  yerine var olan yardımcı yeniden kullanıldı).
- 9 yeni sınama (`tests/sim/insa_testi.gd`): başkasının bölgesine sıralanamaz, hazine
  yetmezse sıralanamaz, sıralanınca maliyet düşer, kuyruk 5'i aşamaz, süre dolunca tümen
  doğar, tek kuyrukta ikinci iş ilerlemez, fabrika tamamlanınca sanayi artar, bakım
  karşılanamazsa güç azalır, karşılanırsa etkilemez. Toplam 56/56 sınama geçiyor.
  - **Testte bulunan kurulum hatası (üretim kodu değil):** "hazine yetersiz" sınaması
    `gun_basladi()` üzerinden kurulmuştu, ama `gun_basladi` önce geliri EKLİYOR —
    TUR'un gerçek geliri bakım masrafını karşılayabildiği için önkoşul hiç
    sağlanmıyordu. `_bakimi_uygula()` doğrudan çağrılarak (gelirden izole) düzeltildi.
- Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı): tümen sıralanıp süresi
  dolunca Ankara kutusu 200→300 oldu, hazine 1000→950 düştü.
- **Henüz yok (bilinçli olarak bu aşamaya dahil edilmedi):** tümen/fabrika kurma
  düğmeleri arayüzde yok — yalnızca `Oyun` sim katmanında var (YolBulucu'nun da önce
  sadece backend olarak eklenip sonra arayüze bağlanması gibi). Hangi bölgede
  kurulacağını seçme arayüzü de yok ("başkentte ya da seçilen bölgede" — şimdilik
  yalnızca `tumen_sirala(ulke_id, bolge_id)` çağrısı herhangi bir kendi bölgeni kabul
  ediyor, main.gd'den henüz çağrılmıyor).

E) YAPAY ZEKÂ — ilk alt adım (barış davranışı) tamamlandı:
- `OrduKurucu._yerlesim_bolgeleri` → `yerlesim_bolgeleri` (artık public): başlangıç
  ordusu VE yapay zekânın yeni tümenleri aynı "başkent + sınır bölgeleri" mantığını
  paylaşıyor; kod tekrarı yerine yeniden kullanıldı.
- `Oyun._yapay_zekayi_isle(saat)`: her saat çağrılır (saat_ilerledi içinden). Her ülkenin
  sabit bir "düşünme saati" vardır (`absi(ulke_id.hash()) % 24`), günde tam bir kez o
  saat gelince düşünür — 176 ülke 24 saate yayılır, tek karede yığılma olmaz. Oyuncunun
  ülkesi ve bölgesi kalmamış (teslim olmuş) ülkeler düşünmez.
- `Oyun._baristaki_ulke_dusun()`: kuyrukta yer ve hazine varsa iş sıralar — %20
  olasılıkla (yapay_zeka.fabrika_olasiligi) fabrika, yoksa tümen; başkente ya da rastgele
  bir sınır bölgesine. Savaştaki ülkeler şimdilik hiçbir şey yapmaz (sıradaki alt adım).
  `Oyun._rng: RandomNumberGenerator` rastgelelik için (GDScript'in `randf()`'i değil,
  ileride sınamalarda tohumlanabilsin diye örnek değişkeni).
- 7 yeni sınama (`tests/sim/yapay_zeka_testi.gd`): düşünme saatleri 0-23 ve deterministik,
  oyuncu düşünmez, sırası gelmeyen ülke düşünmez, zengin ülke sırası gelince kurar, fakir
  ülke kurmaz, savaştaki ülke şimdilik kurmaz, teslim olmuş ülke düşünmez. Toplam 63/63
  sınama geçiyor.
  - **Testlerde bulunan izolasyon hatası (üretim kodu değil):** `insa_testi.gd`'deki
    (`tests/sim/insa_testi.gd`) üç sınama, hazine yüksek ayarlayıp `saat_ilerledi()`'yi
    uzun döngüde çağırıyordu; oyuncu hiç seçilmediği için (oyuncu_ulkesi == "") yapay
    zekâ TUR için de çalışıp kuyruğa beklenmedik işler ekleyebiliyordu. `_kurulu_oyun()`
    yardımcısına `oyuncuyu_sec("TUR")` eklenerek düzeltildi (gerçek oyunda zaman zaten
    oyuncu seçilene kadar kilitli, bu senaryo hiç oluşmaz — yalnızca testin saat_ilerledi'yi
    doğrudan çağırması bunu ortaya çıkardı).
- Diyagnostik betikle (geçici, silindi) doğrulandı: GEO'ya yüksek hazine verilip 360 saat
  ilerletilince tümen sayısı 1'den 3'e çıktı, hazine doğru düştü.
- **Performans gözlemi:** tam sınama takımı artık ~20 saniye sürüyor (önceki ~birkaç
  saniyeye göre belirgin artış); muharebe_testi.gd'nin 2000 saatlik döngüsü ve her saat
  176 ülke üzerinde gezinen yapay zekâ kontrolü muhtemel nedenler. Henüz optimize
  edilmedi — I) PERFORMANS VE ANDROID aşamasının işi (TASARIM.md'de zaten "uzun koşu
  testi 2 dakikadan kısa sürsün" hedefi var); şimdilik dokunulmadı.

E) YAPAY ZEKÂ tamamlandı (TASARIM.md yol haritasında ✅; kalan tek parça "ordumu yapay
zekâ yönetsin" anahtarı, bkz. Sıradaki iş):
- `Oyun._savastaki_ulke_dusun()`: her sınır bölgesinde (başkent HARİÇ — başkent hiç
  saldırmaz, böylece hep korunur) kendi gücünü savaştaki komşu bölgenin gücüyle kıyaslar;
  `yz_saldiri_esigi` (×1,3) katıysa `birlikleri_yurut()` ile saldırır.
- `Oyun._savas_ilanini_degerlendir()`: yaklaşık ayda bir (gün % 30 == 0) değerlendirilir;
  azami savaş sayısına (2) ulaşmışsa ya da zar (%10) tutmazsa hiçbir şey yapmaz. Tutarsa,
  doğrudan komşu ve kendisinden 2 kat güçsüz ilk ülkeye ilan eder. Oyuncu, ilk 90 gün aday
  sayılmaz — bu kısıtlama yalnızca YZ'nin kendi kararında (Oyun.savas_ilan_et API'si
  kendisi serbest bırakır, oyuncu da istediği an herhangi bir komşuya ilan edebilir).
- 9 yeni sınama (`tests/sim/yz_savas_testi.gd`): güçlü sınır bölgesi saldırır, zayıf
  saldırmaz, başkent ezici üstünlükte bile saldırmaz, gün uyumsuzsa/zar tutmazsa/komşu
  değilse/güç farkı yetersizse/azami savaşa ulaşılmışsa ilan edilmez, ilk 90 gün oyuncuya
  ilan edilmez, 90 günden sonra edilebilir. Toplam 73/73 sınama geçiyor.
  - **Testte bulunan kurulum hatası (üretim kodu değil):** oyuncu dokunulmazlığı
    sınamalarında ilan EDEN ülkenin değil, HEDEFİN (TUR/oyuncu) güçlü bırakılmıştı — bu
    yüzden güç eşiği hiç sağlanmıyor, sınama yanlış sebeple "geçiyordu" (dokunulmazlık
    hiç sınanmamış oluyordu). İlan edeni güçlü, hedefi zayıf bırakacak şekilde düzeltildi.
- Ekran görüntüsü bu adımda alınmadı (saf sim mantığı, UI yok); 9 hedefli sınama ve
  temiz headless çalıştırma ile doğrulandı.

F) OYUN AKIŞI — ilk alt adım, kayıt/yükleme, tamamlandı (TASARIM.md yol haritasında
"7. Kayıt" artık ✅):
- `Oyun.kaydet_icin_veri()`/`kayittan_yukle()`: oyunun tüm durumunu (oyuncu ülkesi,
  değişmiş bölgeler — hiç değişmemiş olanlar atlanır, tümenler, savaşlar, hazineler, inşa
  kuyrukları) düz bir sözlüğe çevirir/geri uygular.
- `Zaman.durumu_al()`/`durumu_uygula()`: aynı şey zaman için. `KayitYoneticisi`
  (`sim/kayit_yoneticisi.gd`) ikisini birleştirip `user://kayit.json`'a JSON olarak
  yazar/okur; tek kayıt yuvası, sürüm numarası (uyuşmazsa kayıt yok sayılır).
- Otomatik kayıt: her oyun günü başında (`Zaman.gun_basladi`) ve uygulama arka plana
  geçince/kapatılmak istenince (`_notification`, `NOTIFICATION_APPLICATION_PAUSED` /
  `NOTIFICATION_WM_CLOSE_REQUEST`). Oyuncu seçilmediyse kaydedilmez.
- Açılışta (`main.gd _ready()`) kayıt varsa otomatik yüklenir (henüz "Yeni oyun/Devam et"
  seçen bir ana menü yok — bu F'nin sıradaki alt adımı).
- 9 yeni sınama (`tests/sim/kayit_testi.gd`): kayıt yoksa boş döner, oyuncu ülkesi/birlik
  gücü/bölge sahipliği-işgal saati-fabrika sanayisi/savaş/hazine/inşa kuyruğu doğru
  korunur, sürüm uyuşmazsa yok sayılır. GERÇEK user:// kayıt yuvasını kullanır (ayrı bir
  sınama yolu yok); her sınama başında ve sonunda dosyayı siler ki ne sınamalar birbirini
  etkilesin ne de gerçek bir oturumun kaydını ezsin. Toplam 81/81 sınama geçiyor.
- **Uçtan uca ekran görüntüsüyle doğrulandı** (iki ayrı süreç): birinci çalıştırmada
  (geçici debug ile) TUR seçilip 24 saat ilerletildi, otomatik kayıt tetiklendi; kayıt
  dosyası gerçek, tutarlı veri içeriyordu (176 ülkenin tümenleri, bir YZ hareket emri
  dahil). İKİNCİ, debug'sız TEMİZ bir çalıştırmada oyun "2 Ocak 2026" ve "Hazine: 10" ile
  açıldı — kayıt gerçekten otomatik yüklendi. Test dosyaları temizlendi.

F) OYUN AKIŞI — kaybetme/zafer koşulları tamamlandı:
- `Oyun.oyun_kaybedildi`: oyuncunun ülkesi teslim olunca (`_teslimi_kontrol_et` içinde,
  `ulke_id == oyuncu_ulkesi` ise) bir kez yayılır.
- `Oyun.oyun_kazanildi` / `ZAFER_ORANI` (×0,6): oyuncunun kıtasındaki bölgelerin (bir
  bölgenin kıtası "ev sahibi" ülkesininkidir, ekonomideki gibi kimin elinde olduğundan
  bağımsız) yeterince payı kendisininse bir kez yayılır (`_zafer_kazanildi` bayrağı,
  kayıtta da saklanır — yeniden yüklenince tekrar yayılmaz). `_bolgeyi_devret()`'in
  sonunda kontrol edilir.
- `SonucPaneli` (`arayuz/sonuc_paneli.gd`): ekranın ortasında kapatılabilir bir bildirim
  (başlık + metin + "Kapat"); `Arayuz.zaferi_goster()`/`kaybi_goster()`. main.gd, bu
  sinyaller gelince paneli gösterip `Zaman.durdur()` çağırıyor (önemli olay, bkz. F'nin
  "Bildirimler" maddesindeki "önemli olayda oyun otomatik dursun" — bu kural buraya da
  uygulandı).
- 5 yeni sınama (`tests/sim/sonuc_testi.gd`): oyuncu teslim olunca kaybedildi yayılır,
  başkası teslim olunca yayılmaz, kıtanın %60'ı olunca kazanıldı yayılır (gerçek oranla
  doğrulandı), zafer bir kez yayılır, oyuncu seçilmemişken kontrol patlamaz. Toplam
  86/86 sınama geçiyor. Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı):
  "Zafer!" paneli doğru görünüyor.
- TASARIM.md'nin orijinal 8 aşamalı yol haritası (1-7 artık hepsi ✅, yalnızca 8) Android
  kaldı) kullanıcının daha ayrıntılı F-J talimatıyla birebir eşleşmiyor (bu talimat daha
  sonra geldi); yeni satırlar eklemek yerine bu dosya (DEVAM.md) F-J'nin ayrıntılı takibini
  sürdürüyor.

E) YAPAY ZEKÂ artık tam anlamıyla tamamlandı: "Ordumu yapay zekâ yönetsin" anahtarı
eklendi.
- `Oyun.yz_oyuncuyu_yonetsin: bool`: açıkken `_yapay_zekayi_isle()` oyuncunun ülkesini
  atlamaz; aynı barış/savaş karar fonksiyonları oyuncu için de çalışır. Kayıtta saklanır.
- Üst çubukta "Ordu: YZ" aç/kapa düğmesi (`UstCubuk` → `Arayuz` → main.gd →
  `_oyun.yz_oyuncuyu_yonetsin`); kayıttan yüklenirken düğme durumu da senkronlanır.
- 3 yeni sınama: anahtar açıkken oyuncu için de karar veriliyor
  (`tests/sim/yapay_zeka_testi.gd`), kayıtta korunuyor (`tests/sim/kayit_testi.gd`).
  Toplam 88/88 sınama geçiyor. Ekran görüntüsüyle doğrulandı.

F) OYUN AKIŞI — güç sıralaması paneli tamamlandı:
- `Oyun.guc_siralamasi()`: hâlâ var olan (en az bir bölgesi kalan) her ülkeyi toplam askeri
  gücüne göre büyükten küçüğe sıralar.
- `arayuz/siralama_paneli.gd` (`SiralamaPaneli`): ilk 10 ülkeyi ve oyuncu ilk 10'da değilse
  ayraçla ayrılmış kendi sırasını gösterir (oyuncunun satırı vurgu renginde). `UstCubuk`'a
  "Sıralama" aç/kapa düğmesi eklendi; `Arayuz.siralama_istendi` sinyaliyle main.gd güncel
  veriyi isteyip paneli besliyor (diğer panellerle aynı, sinyal-çağırma deseni).
- 3 yeni sınama (`tests/sim/siralama_testi.gd`): büyükten küçüğe sıralı, her yaşayan ülke
  tam bir kez var, teslim olmuş ülke sıralamada yok. Toplam 91/91 sınama geçiyor. Ekran
  görüntüsüyle doğrulandı (geçici debug, geri alındı): panel ilk 10 + "23. Türkiye" satırını
  doğru gösteriyor.
  - **Bulunup düzeltilen kırılgan (flaky) sınama (üretim kodu değil):** bu artış sırasında
    `yapay_zeka_testi.gd.sina_zengin_ulke_sirasi_gelince_tumen_veya_fabrika_kurar` ara sıra
    başarısız oluyordu — ilgisiz bir sebeple: `Oyun._rng` hem savaş ilanı zarına hem inşa
    kararına ortak kullanılıyor, ve `_savas_ilanini_degerlendir`'deki "ayda bir" kapısı
    `gun = saat/24` sıfırsa (sınamadaki `dusunme_saati` her zaman < 24 olduğundan hep
    sıfırdır) hiç engellemiyor. Şans eseri savaş ilan eden bir ülke, aynı düşünme turunda
    inşa dalına hiç girmiyordu. Düzeltme: bu sınamalarda (ve "YZ oyuncuyu yönetsin" sınamasında)
    `oyun._yz_savas_ilani_olasiligi = 0.0` ayarlanarak sınamayla alakasız rastgelelik
    kapatıldı. 5 ardışık tam koşuyla (91/91) doğrulandı.

F) OYUN AKIŞI — ana menü tamamlandı:
- `arayuz/ana_menu.gd` (`AnaMenu extends CanvasLayer`, `layer = 10` ki `Arayuz`'un üstünde
  kalsın): açılışta haritanın üstünde görünen, dokunuşu yutan tam ekran bir menü. Dört
  düğme: Yeni oyun, Devam et (yalnızca kayıt varken etkin), Nasıl oynanır (bilgi paneli),
  Ayarlar (şu an yalnızca "Kaydı sil" — ses/grafik ayarı yok, eklenecek başka ayar da yok).
  Kendi teması (`ArayuzTemasi.olustur()`), kendi `ConfirmationDialog`'ları (Yeni oyun ve
  Kaydı sil, ikisi de onaylı — geri dönüşsüz bir silme).
- `KayitYoneticisi.sil()`: kayıt dosyasını siler (yoksa no-op). 2 yeni sınama
  (`tests/sim/kayit_testi.gd`): siler, kayıt yokken hata vermez.
- `main.gd` yeniden düzenlendi: kayıt artık açılışta OKUNUR ama HEMEN UYGULANMAZ
  (`_bekleyen_kayit` üyesi); "Devam et" basılınca `_devam_secildi()` içinde uygulanır
  (eskiden otomatikti). "Yeni oyun" içinse yapacak bir şey yok — `_oyun`/`Dunya` zaten hiç
  kayıt uygulanmadan taze kurulmuş durumda, AnaMenu kaydı kendi içinde zaten sildi. Bu
  tasarım, "kaydı önce uygulayıp Yeni oyun'da geri almak" yerine seçildi — çok daha az
  kod ve sıfır sıfırlama mantığı gerektiriyor (bkz. Kararlar).
- Ekran görüntüsüyle doğrulandı (geçici debug, geri alındı): boş/dolu kayıtla menü doğru
  görünüyor (Devam et pasif/etkin), Nasıl oynanır ve Ayarlar panelleri doğru açılıyor,
  "Devam et" çağrısı gerçekten ülkeyi/kamerayı/üst çubuğu doğru yüklüyor.
  - **Ekran görüntüsünde bulunup düzeltilen hata (üretim kodu, commit edilmeden):** alt
    panelleri göster/gizlerken yanlış düğüm tutuluyordu — dönen değer içteki `PanelContainer`
    idi ama gizlenen onu saran `CenterContainer`; `panel.show()` görünür bir panel üretiyordu
    ama gizli ebeveyni yüzünden yine ekranda görünmüyordu. Fonksiyonlar artık `CenterContainer`
    döndürüyor.
  - **Ayrıca bulunan Türkçe ünlü uyumu hatası:** "Nasıl oynanır" metnindeki "%60'ini" yanlıştı
    (olması gereken "%60'ını"); ZAFER_ORANI ileride değişebileceğinden (H) DENGE) sayıya özel
    bir ek yerine "%60 ya da daha fazlası" gibi her sayıda doğru kalan bir ifadeye çevrildi.
  - **Üretim kodu değil, GDScript dili notu:** `const` içinde `"%%%d" % roundi(...)` gibi bir
    ifade yazarken `%` operatörünün + zincirinin EN SONUNDAKİ parçaya değil tüm ifadeye
    uygulandığını varsaymak hataya yol açtı ("not all arguments converted" hatası) — metin
    `const` olarak biçimsiz (`_BICIMI` sonekli) tutulup `%` çalışma zamanında, parantezle
    tüm metne uygulanacak şekilde kullanıldı.

F) OYUN AKIŞI — bildirimler tamamlandı (TASARIM.md'de F artık tamamen bitti):
- `Oyun.bildirim_gonder(metin, bolge_id)`: oyuncuyla ilgili üç olayda yayılır — sana savaş
  ilanı (`savas_ilan_et`, yalnızca `hedef == oyuncu_ulkesi and ilan_eden != oyuncu_ulkesi`
  ise; bölge id'si ilan edenin başkenti), bölge kaybı/kazancı (`_bolgeyi_devret`, TEK
  sahiplik değiştirme noktası — `_teslimi_kontrol_et`'in TOPLU teslim devri buradan
  GEÇMİYOR, bilinçli: tek seferde onlarca bölge değişince tek tek bildirim yerine sessiz
  kalması tercih edildi), üretim bitti (`_insayi_tamamla`, yalnızca `is_.sahip ==
  oyuncu_ulkesi` ise).
- `Bolge.sinir_kutusu()`: bölgenin bütün çokgenlerinin birleşik sınır kutusu (`Cokgen.
  sinir_kutusu` zaten vardı, tek tek birleştirildi) — kamerayı bölgeye odaklamak için
  (`Ulke.anakara_kutusu`'nun bölge karşılığı, ama veri değil çalışma zamanında hesaplanıyor).
- `arayuz/bildirim_kutusu.gd` (`BildirimKutusu extends VBoxContainer`): her bildirim bir
  Button ("kart"); dokununca hem kendini kapatır hem `bildirime_dokunuldu(bolge_id)` yayar.
  En fazla 4 kart (`AZAMI_KART`), aşan en eski kart sessizce atılır (okunmamış bildirimler
  sonsuza kadar birikmesin diye). `Arayuz`, sağ üstte üst çubuğun altında sabit boyutlu bir
  `MarginContainer`e yerleştiriyor; main.gd `_bildirime_dokunuldu()`'da
  `_kamera.odaklan(bolge.sinir_kutusu())` çağırıyor.
- 6 yeni sınama (`tests/sim/bildirim_testi.gd`): düşman ilan edince gelir (oyuncu ilan
  edince gelmez), bölge kazanınca/kaybedince gelir, başkasının bölge değişikliğinde
  gelmez, üretim bitince gelir. Toplam 99/99 sınama geçiyor.
  - **Ekran görüntüsünde bulunup düzeltilen hata (üretim kodu, commit edilmeden):**
    bildirim kutusunun konumu `set_anchors_and_offsets_preset(PRESET_TOP_RIGHT)` ile TEK
    SEFERLİK kuruluyordu — o anda kutu boş (sıfır genişlik) olduğundan donup kalıyordu;
    sonradan `ekle()` ile kart eklense de kutunun ayrılmış alanı hiç büyümüyordu (`kok`
    bir Container değil düz `Control` olduğu için üst öge çocuğun minimum boyutunu da
    zorlamıyor). Düzeltme: `set_anchors_preset` (yalnızca çapa, ofset yok) + bütün
    ofsetler `BildirimKutusu.KART_BOYUTU`'na göre elle, sabit hesaplandı. Ayrıca metin
    480 px kart genişliğini taşıyordu (480→620 px, yazı boyutu 36→32).

G) ARAYÜZ VE GÖRSEL CİLA — devam ediyor, ilk üç alt adım tamamlandı:
- **Tek tema kaynağı:** `ArayuzTemasi.olustur()` artık bir `static var _tema` içinde
  önbelleğe alınıyor; ilk çağrıda kurulur, sonraki her çağrı (Arayuz, AnaMenu, ileride
  başka her kök Control) AYNI Theme nesnesini paylaşır. Önceden her `kur()` çağrısı
  kendi Theme'ini yeniden inşa ediyordu — işlevsel fark yoktu (hepsi aynı değerleri
  üretiyordu) ama "tek kaynak" talimatına uyması ve gereksiz tekrar kurmayı önlemesi için
  önbelleğe alındı.
- **Üst çubukta üretim göstergesi:** `Oyun.onde_ki_is(ulke_id)`/`kuyruktaki_is_sayisi()`
  eklendi; `UstCubuk` hazinenin altında "İnşa: Tümen (45 sa)" (birden fazla iş kuyrukta
  beklerse "+N" eklenir) gösteriyor, kuyruk boşsa gizleniyor. Hem her saat
  (`Zaman.saat_gecti`, canlı geri sayım için) hem kuyruk her değiştiğinde
  (`Oyun.insa_kuyrugu_degisti`, anlık tepki için — ör. "Durdur"dayken kurunca beklemeden
  görünsün) güncelleniyor.
- **Savaştaki ülkeler kırmızı çerçeve, yeni işgal turuncu çerçeve:**
  `HaritaGorunumu.savaslari_yenile()` (savaş ilanı/barışta çağrılır) oyuncuyla savaştaki
  ülkelerin dış sınırını kırmızı; `isgalleri_yenile(su_anki_saat)` (her oyun günü başında
  çağrılır) son `isgal_cezasi_gun` içinde el değiştirmiş, hâlâ ev sahibine dönmemiş
  bölgelerin TAM çevresini turuncu çizer — ikisi de mevcut `_cerceve_ciz()` yardımcısı
  yeniden kullanılarak (bkz. 7. Birlikler/8. Savaş'taki seçim/oyuncu çerçeveleri ile aynı
  desen). `Oyun.bolge_isgal_altinda_mi(bolge, saat)` eklendi; `bolge_sanayisi()`'nin zaten
  sahip olduğu aynı mantık (kod tekrarı yerine) oraya taşındı, böylece hem ekonomi hem
  harita aynı tek kaynağı kullanıyor.
  - **Ekran görüntüsünde bulunan sıralama hatası (üretim kodu, commit edilmeden):**
    "Devam et" akışında `_oyuncu_secildi()` (yeni eklenen `isgalleri_yenile(Zaman.
    toplam_saat)` çağrısıyla) `Zaman.durumu_uygula()`'dan ÖNCE çalışıyordu — kayıttan
    dönen gerçek saat yerine henüz sıfırlanmamış/taze `Zaman.toplam_saat` (0) kullanılmış
    olurdu. main.gd._devam_secildi()'de iki satırın sırası değiştirildi (önce
    `Zaman.durumu_uygula()`, sonra `_oyuncu_secildi()`) — ikisi arasında başka bir
    bağımlılık olmadığı kontrol edildi.
  - Ekran görüntüleriyle doğrulandı (geçici debug, geri alındı): kırmızı çerçeve iki
    komşu ülkede doğru görünüyor; turuncu çerçeve, oyuncunun beyaz çerçevesiyle
    çakışmayan bağımsız bir örnekte (Atina, Bulgaristan'a "verilip") net görüldü.

G) ARAYÜZ VE GÖRSEL CİLA — üç alt adım daha, kod değişikliği olmadan, gözden geçirilip
zaten karşılandığı doğrulanarak kapatıldı:
- **Bağlama göre değişen alt panel:** `BolgePaneli.goster(bolge, dunya, oyna_dugmesi_gorunur,
  savas_dugmesi_gorunur, baris_dugmesi_gorunur)` zaten bağlama göre düğmeleri gösterip
  gizliyor; oyuncunun kendi tümenli bölgesine dokununca `BirlikPaneli` onun yerine açılıyor
  (`Arayuz.bolgeyi_goster`/`birligi_goster` birbirini dışlıyor). Zaten "bağlama göre
  değişen" — ek koda gerek görülmedi.
- **Yumuşak kamera:** `HaritaKamerasi.odaklan()` zaten her programatik odaklanmada
  (ülke seçimi, bildirime dokunma) `Tween` ile yumuşak geçiş yapıyor (0,6 sn, sinüs
  giriş-çıkış, yakınlık logaritmik aradeğerlenerek). Elle kaydırma/yakınlaştırma kasıtlı
  olarak 1:1 anlık (dokunmatik haritalarda beklenen davranış). Ek koda gerek görülmedi.
- **Kısa öğretici:** ana menüdeki "Nasıl oynanır" paneli (bkz. F) bu ihtiyacı zaten
  karşılıyor. Ek bir oyun-içi öğretici akışı eklenmedi.
- **Ertelendi — tek çeviri dosyası:** dağınık arayüz metinlerini (yaklaşık 10-15 dosyaya
  yayılmış) tek bir kaynağa toplamak kapsamlı ve riskli bir değişiklik; oyun kalıcı olarak
  tek dilli (Türkçe) olduğundan (CLAUDE.md, kapsam dışı listesinde çeviri/yerelleştirme
  yok) pratik faydası düşük, regresyon riski göreceli yüksek (çoğu arayüz dosyasına
  dokunmak gerekir). H) ve I)'nin oyun kalitesine daha doğrudan katkısı olduğu için önce
  onlara geçiliyor; bu madde atlanmadı, ertelendi — zaman kalırsa J) cila döngüsünde ele
  alınacak.

H) DENGE — başlandı, henüz tamamlanmadı. "Uzun koşu" sınaması hâlâ yalnızca `Zaman`'ı
(bkz. `tests/sim/zaman_testi.gd`) ilerletiyor, gerçek bir YZ oyununu değil — CLAUDE.md'nin
kendi notu bunun "büyütülmesi" gerektiğini söylüyordu, bu oturumda henüz yapılmadı.
Denemek için (geçici, commit edilmemiş bir betikle) 176 ülkenin tamamını YZ'nin yönettiği
gerçek bir oyunu 30 gün ilerlettim ve süreyi ölçtüm: 30 gün ≈ 3,3 saniye; 5 yıla (1825 gün)
doğrusal ölçeklenirse ≈ 200 saniye (3,3 dakika) — CLAUDE.md'nin kendi hedefi olan "2
dakikadan kısa" sınırını aşıyor. Üç alt adımı ayrı ayrı ölçtüm (30 gün için):
`_muharebeleri_isle` ~1 sn, `_insa_islerini_isle` ~0 sn (önemsiz), `_yapay_zekayi_isle`
~1,4 sn. En olası ortak darboğaz: `Dunya.ulkenin_bolgeleri(ulke_id)`
(scripts/sim/dunya.gd:68) — önbelleksiz, HER çağrıda bütün `bolge_listesi`'ni (516 bölge)
baştan tarıyor; `_yapay_zekayi_isle`, `ulkenin_geliri`, `_teslimi_kontrol_et`,
`_savastaki_ulke_dusun` gibi birçok yerden saatte/günde defalarca çağrılıyor. Henüz
DOKUNULMADI (ölçüm/teşhis aşamasında kaldı, kod değişikliği yapılmadı).

Windows test turu ve düzeltmeler (2026-10-06; ayrıntı TEST_RAPORU.md):
- **Performans:** 5 yıllık tam YZ koşusu 196 sn'den 66,5 sn'ye indi. Ölçünce asıl
  darboğazın `ulkenin_bolgeleri()` değil, her saat bütün tümenleri (~1400) tarayan iki
  adım olduğu görüldü: `_muharebeleri_isle` artık önce yalnızca çekişmeli bölgeleri buluyor,
  tümen listesini yalnızca onlar için kuruyor; yapay zekâ, bölgelere göre tümen dizinini
  her ülke/bölge/komşu için ayrı ayrı taramak yerine saatte bir kez (yalnızca savaştaki bir
  ülke düşünürken) kuruyor. `ulkenin_bolgeleri()` de yine önbelleğe alındı (Bolge.sahip
  ayarlayıcısı `Bolge.sahiplik_surumu`'nu artırıyor; sınamalar sahibi doğrudan
  değiştirdiğinde de önbellek doğru kalıyor).
- **Sınamalar gerçek kaydı siliyordu:** `KayitYoneticisi.kayit_dosyasi` artık değişken;
  `tests/calistirici.gd` onu `user://sinama_kayit.json` yapıyor.
- **Arayüz:** tümen/fabrika kurma düğmeleri (bölge ve birlik panelinde), "Ordu: YZ" ve
  "Sıralama" ülke seçilene kadar gizli (16:9'da üst çubuk taşıyor, aynı VBox'taki alt
  paneli de genişletip "Bu ülkeyle oyna"yı ekran dışına itiyordu), sıralama paneli alt
  panele binmiyor, onay pencereleri Türkçe ve büyük düğmeli, tümen kutuları birbirine
  binmeyecek yer arıyor ve çarptıkları bölge adlarını gizliyor, seçili bölgenin adı uzaktan
  ülke adının üstüne yazılmıyor.

## Sıradaki iş

Kalan parçalar (hepsi bağımsız, küçük adımlara bölünebilir):
1. ✅ (2026-10-06) 5 yıllık tam YZ koşusu artık ayrı bir betik: `tests/uzun_kosu.gd`
   (~71 sn, denge hedeflerini raporlar; bkz. "Paket: birlik türleri, teknoloji, tahkimat").
2. H) DENGE: uzun koşunun hedefleri tutuyor. Gözlem: dünya çok durağan — en büyük ülke
   5 yılda bölgelerin yalnızca ~%6'sına ulaşıyor, teslim olanlar çoğunlukla küçük ülkeler.
   Daha hareketli bir oyun istenirse YZ savaş ilanı olasılığı/eşiği gevşetilebilir.
3. I) PERFORMANS VE ANDROID'in geri kalanı: dışa aktarma, gerçek cihazda ölçüm.
4. G)'den ertelenen: tek çeviri dosyası (yukarıya bkz.).
F) OYUN AKIŞI tamamen bitti (ana menü + kayıt/yükleme + zafer/kaybetme + güç sıralaması +
bildirimler). Oyun artık baştan sona (ana menü → seçim → savaş/ekonomi/YZ → zafer ya da
kaybetme → kapat-aç sürdür, bildirimlerle takip) oynanabilir; bundan sonraki iş G-I, yani
büyük ölçüde tamamlama/cila/denge/performans.

## Paket: birlik türleri, teknoloji, tahkimat (2026-10-06)

Adımlar (her biri ayrı commit):
1. ✅ Simülasyon + sınamalar: `BirlikTurleri` (piyade/zırhlı/topçu, üçgen +%50),
   `Teknoloji` (Sanayi/Silah/Savunma/Lojistik, 3 seviye, tek araştırma), bölge
   `tahkimat` (0-3, seviye başına savunana +%15, el değiştirince -1), YZ tür seçimi /
   araştırma / tahkimat, kayıt sürümü 2 (1. sürüm kayıtlar açılır, tümenler piyade).
   Yeni sınama dosyaları: birlik_turu_testi, teknoloji_testi, tahkimat_testi; kayit_testi'ne
   eski kayıt + yeni alanların korunması eklendi. 124/124 geçiyor.
2. ✅ Arayüz: tümen kutusu "güç ✕piyade ⬭zırhlı ●topçu" sayılarıyla; tahkimatlı bölgenin
   adının solunda gri kule + seviye; "Tümen kur" → ortada üç seçenekli TumenSecimPaneli
   (fiyat, süre, neye karşı güçlü); "Tahkimat 1/3 / Kur (160)" düğmesi bölge ve birlik
   panelinde (yabancı bölgede seviye komşu satırında yazar); üst çubukta "Teknoloji" →
   TeknolojiPaneli (4 dal × 3 kutu, başlık yanında ilerleme çubuğu). Teknoloji paneli
   açılınca bölge seçimi kalkar, bölge seçilince panel kapanır (ikisi aynı yeri kaplıyor).
   Üst çubuk 16:9'a sığsın diye daraltıldı (sol panel 480, hız düğmeleri 104).
   16:9 (1600×900) ve 20:9 (1924×900) ekran görüntüleriyle denetlendi. 124/124.
3. ✅ Denge: `tests/uzun_kosu.gd` (ayrı betik, sınama takımında değil:
   `Godot --headless --path . --script res://tests/uzun_kosu.gd -- --tohum 1`) bütün
   ülkeleri YZ'ye yönettirip 5 yıl ilerletir, hedefleri [tamam]/[TUTMADI] diye yazar.
   İlk koşuda piyade %88 çıktı: YZ her gün rastgele tür seçip parası yetmezse vazgeçiyordu,
   ucuz piyade hep önce alınıyordu. Düzeltme: `_yz_bekleyen_tur` — YZ seçtiği türün parası
   birikene kadar kararını korur (yeni sınama). Sonuç (tohum 1/2/3): teslim 12/10/8, en
   büyük ülke %5,6/%5,4/%5,8, piyade ~%42, zırhlı ~%36, topçu ~%22, süre ~71 sn.
   balance.json sayılarına dokunmak gerekmedi. 125/125.
4. ✅ Belgeler: "Nasıl oynanır"a tümen türleri, teknoloji, tahkimat paragrafları (metin
   uzadığı için panel genişletildi, yazı 30 px, paragraf boşluğu 18 px, gövde gerekirse
   kaydırılır; 16:9 ve 20:9'da denetlendi). TASARIM.md: 7. Birlikler (tür tablosu, üçgen),
   8. Savaş, 9. Ekonomi, 10. YZ, yeni 10a. Teknoloji ve 10b. Tahkimat, 11. Kayıt (sürüm 2),
   kod mimarisi, yol haritası (7a ✅) ve denge hedefleri. TEST_LISTESI.md: 4 ve 12 güncel,
   16-23 yeni maddeler.

Paket tamam. Kalan iş "Sıradaki iş" bölümündedir (Android dışa aktarma vb.).

## Paket: daha gerçekçi bölgeler (2026-10-06)

Adımlar (her biri ayrı commit):
1. ✅ Veri ve bağlı sistemler: şehirler `ne_10m_populated_places` (7342 yer); bölge sayısı
   = −0,5 + 0,27·√(km²/1000) + 0,32·√(nüfus/1 milyon), 1-40 (katsayılar
   `tools/bolge_ayarlari.json`'da); tohum aralığı ülke büyüklüğüne göre; ≥8 bölgeli ülkede
   %20'yi geçen bölgeye en uzak kasaba tohum eklenir; küçük bölgeler komşuya katılır.
   Sonuç 1095 bölge (eski 516), 2580 kara komşuluğu, 881 deniz yolu; doğrulama geçti
   (uyarı: LBY, NER, MLI, GRL'de yerleşimsiz çöl/kutup hücresi %20'yi aşıyor). Kayıt sürümü 3,
   eski kayıtta ana menü "Bu kayıt eski bir sürüme ait" der. Kara hareketi mesafeyle orantılı
   (0,33 sa/birim, 8-48 sa). Tahkimat taban maliyeti 80 → 40. Kırılan iki sınama (muharebe,
   YZ savaş) başlangıç ordusundan bağımsız hâle getirildi. 127/127.
2. ✅ Görünüm: bölge ayrıntılarının belirme eşiği 1,7-2,6 → 2,4-3,4; tümen kutuları ancak
   ayrıntılar en az yarı belirince (yakınlık ~2,9) çizilir (önceden yakınlık 2,5'te Avrupa
   kutularla kaplanıyordu); kutu küçüldü (yazı 22, yükseklik 34); 4 kat × (üst, sol, sağ)
   yedek konum denenir, yerinden kayan kutu bölgesine ince bir çizgiyle bağlanır.
   Avrupa (uzak/yakın/Benelüks), Orta Doğu, Türkiye, Doğu Asya ve ABD doğusu ekran
   görüntüleriyle denetlendi; kare süresi her yakınlıkta 7-12 ms. Kullanılmayan
   ne_50m_populated_places.geojson silindi.
3. Denge ve performans: yeni haritada uzun koşu ilk denemede bütün denge hedeflerini tuttu
   ama süre 103-119 sn idi (sınıra çok yakın). Ölçünce (5 yıl, bölüm bölüm) asıl yükün her saat
   bütün tümenleri gezip bölge dizini kurmak olduğu görüldü (~111 sn, muharebe yalnızca 699
   bölge-saat). Yapılanlar:
   - Saatlik tarama yalnızca bir şey değişebilecekken yapılır: varış vakti gelen tümen,
     önceki saatte muharebe, tümen sayısı değişimi, teslim/yükleme ya da 24 saattir tarama
     yapılmamışsa (`_tarama_gerekli`, `_en_yakin_varis`, `_son_tarama_*`). Değişmeyen saatte
     önceki (yamalanmış) dizin kullanılır.
   - Varışlar, bölge dizini ve çekişmeli bölgeler tek geçişte (`_dizini_kur`); listeler bölge
     nesnesinde damgayla toplanır. Dizin muharebeden sonra yamalanır ve aynı saat yapay
     zekâya verilir (yapay zekâ artık her saat kendi dizinini kurmuyor).
   - Savaş sorguları ülke başına dizinden (`_ulke_savaslari`; önceden her çağrıda metin
     anahtarı kuruluyor ya da bütün savaşlar bölünüyordu). Ülke-bölge önbelleği artımlı
     (`Bolge.sahip_dinleyicisi`). Gelir tek geçişte, bölgenin ev sahibi yüklemede bir kez.
     Hareket emri yolu iki kez değil bir kez arıyor.
   - Uzun koşu betiği üretimi olaydan sayıyor (her saat 176 kuyruğu gezmiyor).
   Ölçüm sırasında bilgisayarda bir oyun açıktı (Steam/Overwolf); süreler bu yüzden 95-195 sn
   arasında oynadı. Karşılaştırma aynı koşulda art arda yapıldı.
   ✅ Sonuç (tohum 1/2/3): teslim 24/22/24, en büyük ülke %4,2/%5,0/%3,7, piyade ~%42,
   zırhlı ~%36, topçu ~%22, süre 55/49/52 sn. Aynı koşulda optimizasyon öncesi sürüm 103 sn
   (tohum 2). Sonuçlar optimizasyondan önceki koşularla birebir aynı. 127/127.
4. ✅ Belgeler: TEST_LISTESI.md 4, 21, 22 güncel; 24 (yeni bölgeler, yakınlaşma) ve 25 (bölge
   sayıları, Türkiye'nin bölgeleri) eklendi.

Gözlem (kural değişmediği için dokunulmadı): bir ülke teslim olunca onunla süren savaşlar
`_savaslar`'dan silinmiyor. Galip, artık var olmayan bir ülkeyle "savaşta" kalıyor; bu yüzden
barıştaki üretimi yapmıyor ve en çok 2 savaş sınırına takılıp yeni savaş ilan edemiyor.
Ayrı bir iş olarak düzeltilmesi önerilir.

## Paket: savaş sisi, animasyon ve ses, Android, ülke bonusları (2026-10-07)

Adımlar (her biri ayrı commit):
1. ✅ Savaş sisi: `Gorunurluk` (kendi bölgeleri + tümenlerin bölgeleri + kara/deniz
   komşuları), `Oyun.savas_sisi`, `oyuncu_bolgeyi_goruyor_mu`, `gorunurluk_degisti` (yalnızca
   tümen/sahiplik değişince, sonuç değişirse). Harita: görünmeyen bölge %32 koyu, orada
   yabancı tümen/muharebe/yürüyüş/tahkimat çizilmez. Bölge paneli "Birlikler: bilinmiyor".
   Ana menü "Yeni oyun" → seçenek paneli (Savaş sisi: Açık/Kapalı, Başla, Vazgeç). Yapay
   zekâ savaş ilanında ve tür seçiminde yalnızca gördüğünü kullanıyor. Kayıt sürümü 4
   (3 açılır). Yeni sınamalar: savas_sisi_testi (10), kayıt 3. sürüm. 137/137. Uzun koşu
   tohum 1: 14 teslim, en büyük %4,7, süre 62 sn.
2. ✅ Animasyon ve ses: `Ayarlar` (user://ayarlar.json; animasyonlar, ses düzeyi, sessiz;
   ana menü → Ayarlar). Harita: kayan tümenler (`Birlik.cikis_saati`, `Zaman.saat_kesri`),
   atan muharebe işareti + güç çubuğu, ele geçirme parlaması; üst katman yalnızca animasyon
   sürerken her kare çizilir, en yüksek hızda ve "Azaltılmış"ta animasyon yok. `Gecis`:
   panellerin solarak açılıp kapanması, düğme basma tepkisi (main.gd'de `node_added` ile her
   düğmeye/panele bağlanır); bildirimler sağdan kayar; `SeritPaneli` (zafer, kaybetme, düşman
   teslimi). Sim olayları: `muharebe_basladi`, `bolge_el_degistirdi`, `insa_tamamlandi`.
   `tools/ses_uret.py` 10 WAV sentezler (sounds/); `SesYoneticisi` bekleme süresi ve 4 kanal.
   Bulunan sızıntı: Oyun kendi sinyaline kendini yakalayan bir lambda bağlamıştı (çıkışta
   "8 resources still in use"); yöntemle değiştirildi. Yeni sınamalar: ayarlar_testi (6).
   143/143. Ekran görüntüleriyle denetlendi (kayan kutu, muharebe çubuğu, parlama, şerit).
3. ✅ Android: `export_presets.cfg` (izin yok, internet yok, yatay (sensor_landscape), tam ekran,
   yalnız arm64, geçici paket adı `com.ornek.yerkure`). **Mağazaya çıkmadan önce kalıcı paket
   adına karar verilmeli** (yayımlandıktan sonra değiştirilemez). Simge `tools/simge_uret.py`
   ile (icons/: 512, 192, uyarlanabilir 432 ön/arka plan). Geri tuşu (`quit_on_go_back=false`):
   açık pencere/panel → seçim → "Ana menüye dönülsün mü?" (onayla: kaydet + sahneyi baştan
   yükle); ana menüde alt panel yoksa çıkış. Arka plana geçince zaman durur ve kaydeder. Zaman
   durmuşken `OS.low_processor_usage_mode`, akarken `screen_set_keep_on`. Sahne yeniden
   yüklenince `Zaman` (autoload) sıfırlanır. Dokunma hedefleri 1280×720 ve 1920×1080'de
   10 ekranda ölçüldü: 96 birimden küçük düğme yok (2560×1440 pencere bu ekrana sığmadı;
   arayüz orantılı ölçeklendiği için birimler aynı, 96 birim = 128 px). Güvenli alan
   Arayuz'da zaten uygulanıyordu. Araçlar: JDK 21 ✅, Android SDK ✅, debug keystore ✅,
   **Godot export şablonları ❌** → APK üretilemedi; adımlar ANDROID_KURULUM.md'de.
4. ✅ Ülke bonusları: `data/bonuses.json` (`tools/bonus_uret.py`; GSYH'de ilk 20 ülkeye elle yazılmış
   özel bonus, diğerlerine veriye göre 4 genel bonustan biri; hepsi ≤ %15). 8 tür
   (`UlkeBonuslari`), Oyun'un gelir, fabrika/piyade maliyeti, deniz cezası, savunma, araştırma
   süresi, yürüyüş süresi ve bakım hesaplarında uygulanır; yapay zekâ da fiyatlarını bonuslu
   görür. Bölge panelinde "Bonus · …" satırı; oyuncunun tümen fiyatları, fabrika düğmesi ve
   araştırma süreleri bonuslu. Yeni sınamalar: bonus_testi (11). Hareket sınaması tümenin
   kendi varış saatine baktırıldı (Türkiye'nin hareket bonusu yüzünden). 154/154.
5. ✅ Denge, sınama, belgeler: uzun koşu (tohum 1/2/3): teslim 10/16/24, en büyük ülke Çin
   %4,0/%4,3/%5,2, piyade ~%40, zırhlı ~%36, topçu ~%24, süre 65/64/60 sn — bütün hedefler
   tutuyor; bonuslar hiçbir ülkeyi ezici yapmadı (önceki pakete göre en büyük ülke payı
   değişmedi). Kayıt sürümü 4 (3 açılır). "Nasıl oynanır"a savaş sisi ve bonus; TASARIM.md
   10c-10f; TEST_LISTESI.md 26-33. 154/154 sınama.

Not: Godot düzenleyicisi bu oturum sırasında projede açıktı. Düzenleyici `project.godot` ya
da `export_presets.cfg`'yi kendi bellekteki hâliyle yeniden kaydederse bu pakette yapılan
değişiklikler (simge, `quit_on_go_back`, Android ön ayarı) ezilebilir; düzenleyiciyi kapatıp
açmak yeterli.

## Paket: görsel yenileme (2026-10-07)

Hedef: zengin, modern strateji haritası görünümü (başka oyundan görsel, simge, logo ya da
düzen kopyalanmadan). Kurallar değişmiyor. Her adımın önce/sonra görüntüleri docs/gorsel/
altında (`tests/gorsel_cek.gd`, JPG; 16:9 = 1600×900, 20:9 = 1924×900 — pencere bu ekrana
sığacak kadar geniş).

Adımlar:
0. ✅ Önce görüntüleri: docs/gorsel/once/ (15 ekran × 2 oran).
1. ✅ Dış kaynaklar (yalnızca izin verilenler):
   - Bayraklar: lipis/flag-icons 4x3 SVG (MIT), `tools/bayrak_indir.py` (Natural Earth ISO_A2;
     "-99" olan Fransa, Norveç vb. için Natural Earth'ün ISO_A2_EH alanı). 173 ülke; Kuzey
     Kıbrıs, Somaliland ve Tayvan (ISO_A2 "CN-TW", depoda yok) yedek bayrak alır.
     `tools/bayrak_atlasi.gd` Godot'nun SVG çiziciyle tek atlas yapar: assets/flags/flags.png
     (96×72 hücre, 1536×792, 278 KB) + flags.json.
   - Yazı tipleri (SIL OFL 1.1): Cinzel (başlık/harita, değişken ağırlık 400-900) ve Inter
     (arayüz). fontTools ile ğ ş ı İ ö ü ç (büyükleri dahil) doğrulandı. assets/fonts/.
   - Kabartma: Natural Earth SR_50M (kamu malı) → `tools/kabartma_uret.py` Miller'e çevirir:
     assets/relief.png, 4096×2066 gri tek doku (1,8 MB). Kaynak zip depoya girmez.
   - Lisans metinleri lisanslar/ (export'a `include_filter` ile dahil).
2. ✅ Stil kılavuzu: STIL.md + ortak tema (`ArayuzTemasi.olustur()`: koyu lacivert-kömür
   zemin, tek altın-kehribar vurgu, başarı/tehlike, yazı ölçeği, 8 px ızgara, köşe, gölge).
   Ortak bileşenler: `Bilesenler` (birincil/ikincil düğme, kart, rozet, ilerleme çubuğu),
   `BaslikliPanel`, `IstatistikSatiri`, `SekmeGrubu`, `Bayraklar` (atlas + ülke renginde yedek
   bayrak), `Simgeler` (art/icons, `tools/simgeler_uret.py` ile 31 SVG, tek çizgi kalınlığı).
   `Bicim.kisa()` büyük sayıları kısaltır (1,2 Mn; 3,4 B). Ülke paleti `HaritaPaleti`'ne
   taşındı (Zaman'a bağlı olmasın diye). CLAUDE.md'ye kural 7 eklendi. Vitrin:
   docs/gorsel/stil_vitrini.jpg (`tests/bilesen_vitrini.gd`); sonra: docs/gorsel/adim1_stil/.
3. ✅ Harita (ayrıntı STIL.md → Harita). Sonra: docs/gorsel/adim2_harita/ (16, 17: yeni modlar).
   - Deniz `deniz.gdshader`: derinlik geçişi + iki katmanlı sinüs dalgası. Kıyıya yakınlık,
     relief.png'nin deniz piksellerine yazıldı (`tools/kabartma_uret.py`, oyunun kendi
     çokgenlerinden kara maskesi + üç bulanıklık katmanı); böylece tek doku kaldı. Dalga
     zamanı yalnızca oyun akarken ilerler (dururken ekran yeniden çizilmesin, pil).
   - Kara `kara.gdshader`: ülke rengi × kabartma (yakınlaşınca yumuşar) × kâğıt gürültüsü.
     Yeni palet: tonu yakın renklerin açıklığı farklı.
   - Ülke sınırına iki yanlı iç bant (`sinir_bandi.gdshader`; her sınırda `a` bölgesinin hangi
     yanda kaldığı açılışta nokta-çokgen sınamasıyla bulunur). Kıyı koyu mavi, bölge sınırı soluk.
   - Ülke adları: Cinzel (MSDF açıldı; tek taban boyutta çizilip ölçeklenir), büyük harf, harf
     aralıklı; en büyük kara parçasının ikinci momentlerinden uzun eksen ve boy; uzun adlar iki
     satır; orta çizgisi denize taşan ad küçültülür. Yerleşim ülke başına önbellekte (toprağı
     değişmeyen ülke yeniden hesaplanmaz; tamamı ~20 ms).
   - Bölge adları Inter 500 / 20 px; başkent rozeti; seçili bölgeye iç parıltı; oyuncuya altın çerçeve.
   - Harita modları: Siyasi / Diplomasi / Ekonomi (`HaritaModuSecici`, `HaritaPaleti.Mod`).
   - `tests/sim/bicim_testi.gd`: Bicim.kisa, Türkçe büyük harf, ekonomi merdiveni.
4. ✅ Birlikler ve harita üstü öğeler. Sonra: docs/gorsel/adim3_birlikler/.
   - Tümen kartı (StyleBoxFlat: köşe, sahip renginde kenar, gölge): bayrak (atlas), tür
     simgeleri (SVG), tümen sayısı, ortalama güç çubuğu; birlik kartı açık bölgede altın halka
     (`HaritaGorunumu.birlik_secimini_ayarla`, main.gd çağırır).
   - Yürüyüş: ok uçlu, akan kesik çizgi (yalnızca oyun akarken ve animasyon açıkken akar).
   - Muharebe: kırmızı rozet + muharebe simgesi + beyaz ayraçlı üstünlük çubuğu.
   - Tahkimat / fabrika / başkent simgeleri art/icons'tan; simge ve bayrak dokularına mipmap
     açıldı (küçük çizilince pürüzsüz).
   - `tests/gorsel_cek.gd` 07 görüntüsünde boş bölgeye tahkimat ve fabrika koyar (simgeler görünsün).
5. ✅ Arayüz. Sonra: docs/gorsel/adim4_arayuz/.
   - Üst çubuk: bayraklı ülke kartı + simgeli kaynaklar (hazine, günlük gelir, tümen, bölge;
     main.gd `_kaynaklari_guncelle`), süren inşa; tarih + durdur/oynat + 1×/2×/3× tek hapta;
     "Ordu YZ" / "Sıralama" / "Teknoloji" simgeli araç düğmeleri (`Bilesenler.arac_dugmesi`).
   - Alt panel: bayraklı başlık, ilişki rozeti (Senin / Savaşta / Tarafsız), simgeli istatistik
     satırları, bonus satırı; tek birincil düğme (Tümen kur / Bu ülkeyle oyna / Barış);
     "Savaş ilan et" tehlike renginde (`ArayuzTemasi.TEHLIKE_DUGME`).
   - Ülke seçimi kartı: büyük bayrak, ad, nüfus / sanayi / ordu çubukları (dünyadaki en büyüğe
     karekök oranı; main.gd `_ulke_ozeti`), "Bu ülkeyle oyna".
   - Birlik paneli, sıralama (bayrak + güç çubuğu), teknoloji (dal simgeleri), tümen seçimi,
     sonuç, şerit, ayarlar / yeni oyun / nasıl oynanır aynı başlıklı panel düzeninde.
   - Bildirimler: konu simgesi + ilgili ülkenin bayrağı + renkli sol kenar (`Arayuz._bildirim_turu`
     metinden seçer).
   - Ana menü: arkada harita yavaşça kayar (`HaritaKamerasi.menu_gezintisi`, animasyonlar
     azaltılmışsa durur), soldan koyulaşan örtü, Cinzel başlık; oyun arayüzü menüdeyken gizli.
   - Lisanslar ekranı: Ayarlar → Lisanslar (lisanslar/*.txt).
   - Cinzel artık sabit 700 örnek (`tools/cinzel_sabitle.py`, çakışmalar kaldırıldı): değişken
     sürümde MSDF harflerin üstünde leke bırakıyordu. Özgün dosya tools/kaynak/fontlar/.
6. ✅ Performans ve kontrol.
   - Ayarlar → "Grafik: Yüksek / Düşük" (`Ayarlar.grafik_dusuk`; gölgelendiricilerde `ayrinti`).
     Düşük: dalga yok, kara dokuyu hiç okumaz (kabartma ve kâğıt yok). Sınaması ayarlar_testi'nde.
   - `tests/performans_olc.gd` (bu bilgisayarda, 1600×900, oyun akarken; arka planda oyun
     uygulamaları açıktı): Yüksek dünya ~2,2 ms, Avrupa ~2,3-3,0 ms, yakın ~4,8 ms; Düşük
     yakın ~2,5 ms. Pahalı kısım yakından kara gölgelendiricisi; zayıf telefonda Düşük önerilir.
     Ucuz tutulanlar: tek kabartma dokusu (denizin kıyı geçişi de onda), blur yok, dalga zamanı
     yalnızca oyun akarken ilerler, ülke adı yerleşimi ülke başına önbellekte, adlar MSDF ile
     tek boyutta.
   - Önce/sonra: docs/gorsel/once/ ve docs/gorsel/sonra/ (16:9 = 1600×900, 20:9 = 2000×900 →
     pencere 1924×900); yan yana: docs/gorsel/karsilastirma/ (`tools/karsilastirma_yap.py`).
     "Sonra"da yeni 16_diplomasi, 17_ekonomi, 18_grafik_dusuk görüntüleri de var.
   - Uzun koşu (tohum 1/2/3): teslim 10 / 16 / 24, en büyük ülke %4,0 / %4,3 / %5,2, tür
     payları değişmedi (simülasyon kodu değişmedi). Süre 93-100 sn (önceki 60-65 sn; ölçüm
     sırasında bilgisayarda oyun uygulamaları çalışıyordu, sınır 120 sn).
   - Atlanan madde yok. Not: flag-icons'ta Tayvan (CN-TW) yok; Tayvan, Kuzey Kıbrıs ve
     Somaliland ülke renginde yedek bayrak alır.

## Paket: ekonomi ve ticaret (2026-10-22)

İstek: hazine/bütçe/bakım/borç, petrol ve maden piyasası, limanlar ve ticaret anlaşmaları,
ticaret yolları ve geçitler, haritada ticaret, olaylar ve tazminat, denge ve sınama, belgeler.
Her sistemle birlikte yapay zekâ da onu kullanır; yeni sayılar data/balance.json'da.

Adımlar:
1. ✅ Hazine, bütçe ve ordu bakımı (`sim/ekonomi.gd`): 60 günlük gelirle başlangıç, günlük
   kalemler, bakımın yere göre çarpanı (barışta kendi toprağı %60, yabancı toprak %130),
   borç + aylık %2 faiz, 90 günlük gelir borç limiti, iflas (inşaat durur, tümenler günde %4
   güç kaybeder, limitin %80'ine inince biter), "Terhis et" (onaylı), Bütçe paneli (ülke
   kartına dokununca; kalemler, net, borç/limit, 90 günlük grafik). YZ: neti açığa
   düşürecek tümeni kurmaz, borçta günde en çok 2 tümen terhis eder. Kayıt sürümü 5 (eski
   kayıt açılır, bütçe ilk gün hesaplanır). `tests/sim/butce_testi.gd` (9 sınama).
   - Uzun koşu (tohum 1) bu adımdan sonra: teslim 28 (önce 10), süre 123 sn — barışta bakım
     ucuzladığı için ordular büyüdü. Denge, ticaret geliri de eklenince 7. adımda ayarlanacak.
   - Görev sistemi projede yok: "görev şablonları" maddesi uygulanmayacak.
2. ✅ Kaynaklar ve dünya piyasası (`sim/piyasa.gd`, data/resources.json ←
   `tools/kaynak_uret.py`, havza listeleri betikte). Petrol (sanayi × 0,09 + zırhlı × 0,05) ve
   maden (süren inşaat) tüketimi, fazla satış / açık alım, erişim (kıyı ya da barıştaki kıyılı
   komşu), fiyat (talep/arz oranına 4. kuvvetten tepki, %6/gün yumuşak, 0,5-3 kat; referans
   oran %0,5/gün uyar). Açık etkileri: sanayi, zırhlı gücü, inşaat hızı (InsaIsi.kesir). Üst
   kartta petrol/maden dengesi, Bütçe panelinde kaynak tablosu. Simgeler: petrol, maden.
   `tests/sim/piyasa_testi.gd` (8 sınama; İran-Suudi savaşında 30 günde fiyat ≥ ×1,25).
   - YZ: bütçe payı 0,3; 60 gün içinde limite gidecekse ya da iflastaysa terhis (en çok 3/gün).
   - Uzun koşu tohum 1: teslim 18, iflas 10, petrol 0,97-1,67, maden 0,50-3,00, 75 sn.
     Maden fiyatı oynak (inşaat talebi dalgalı); 7. adımda bakılacak.
3. ✅ (simülasyon) Limanlar, ticaret anlaşmaları, rotalar ve geçitler (`sim/ticaret.gd`,
   `sim/rota_agi.gd`, data/trade.json ← `tools/ticaret_uret.py`; TASARIM 9b, 9c).
   - Liman seviyeleri Natural Earth `ne_10m_ports` (tools/kaynak/) + kıyı başkentleri:
     538 kıyı bölgesi; seviye 1/2/3: 68/51/60. Havzalar betikte tohum noktalarıyla taşma
     doldurmayla (yarım çözünürlüklü kara maskesi, geçit kesit çizgileri engel) bulunur;
     1495 deniz kenarı, 20'si geçit kenarı; geçidi atlayan 2 kenar atılır.
   - Rota A* (AStar2D): kara ×3, kutup denizi (66° üstü) ×8; geçit kapatma düğümü kapatarak.
     Askerî deniz hareketi `YolBulucu.gecici_kapat` ile savaştığı ülkenin geçidinden geçmez.
   - Başlangıçta ~130 anlaşma, ortalama ülkede ticaret gelirin ~%13'ü. Türkiye: kapasite 5, en
     iyi liman TUR_2 (İstanbul).
   - YZ: %5 olasılıkla teklif (aday: en büyük 40 ekonomi + kara komşuları + boş kapasiteli
     ülkeler; kabul etmeyecek dolu ülkeler ucuzca elenir, en çok 40 tahmin), ambargoya
     karşılık, dolunca ara sıra liman.
   - Performans: gün başı önbellekleri (ham sanayi, en iyi liman, kapasite, sıralı ekonomiler),
     ortak dizini, bölge sahipliği değişince yalnızca etkilenen rotalar kirlenir; piyasa
     erişimi için sınır bölge çiftleri bir kez kurulur.
   - `tests/sim/ticaret_testi.gd` (12 sınama: Türkiye-Rusya savaşında Rusya rotaları
     Boğaz'dan geçmez, Mısır savaşında Fransa-Japonya rotası Afrika'yı dolanır ve değeri düşer,
     ortak indirimi, ambargo, geçiş ücreti, kabul kuralları…). Toplam 183/183.
   - Uzun koşu (P-çekirdekte; tohum 1/2/3): süre 105/102/119 sn, iflas 6/9/3, ticaret payı
     %18,7/%19,3/%19,6, anlaşma 2,17/2,17/2,27, fiyatlar sınırda. Tohum 3 süresi sınıra yakın.
   - Arayüz: üst çubukta "Ticaret" düğmesi ve `arayuz/ticaret_paneli.gd` (Anlaşmalar /
     Adaylar / Teklifler / Ambargolar sekmeleri, kapasite rozeti); ülke panelinde ticaret ve
     ambargo düğmeleri; kıyı bölgesinde "Liman" düğmesi (bölge ve birlik panelinde); gelen
     teklif Kabul / Reddet düğmeli bildirim kartı; oyuncunun anlaşması başlayınca/bitince
     bildirim. Bütçe panelinde ticaret ve geçiş ücreti kalemleri. Yeni simgeler: ticaret, liman,
     gecit, gemi, kamyon, ambargo. Üst çubuk 1920 genişliğe sığıyor ("Daha fazla" gerekmedi).
   - YZ oyuncuya teklif yağdırıyordu (20 günde 33): artık aynı anda en çok 2 teklif bekler,
     reddedilen ülke 90 gün beklemeli (`sina_oyuncuya_teklif_sinirli`). Toplam 184/184.
   - Bütçe ve Ticaret panelleri bildirim sütununun ve ülke kartının altına binmesin diye
     arada (sol 140, üst 200) ortalanıyor; bütçe grafiği 120 px'e indi.
   - `SekmeGrubu.sec` öbür sekmeleri de bırakıyor (önce iki sekme birden seçili görünebiliyordu).
4. ✅ Ticaret yolları ve geçitler: simülasyonu 3. adımla birlikte yapıldı (rota, 8 geçit,
   geçiş ücreti, savaş/ambargoda geçit kapanır, askerî deniz hareketi de uyar).
5. ✅ Haritada ticaret (`gorsel/ticaret_katmani.gd`, TASARIM 9d): Ticaret harita modu
   (rotalar değere göre kalın, oyuncunun altın; limanlar seviye rakamıyla; geçitler bayrakla;
   petrol/maden simgeleri), geçide dokununca `arayuz/gecit_paneli.gd`, en çok 120 gemi/kamyon
   (MultiMesh, oyun zamanıyla, Düşük grafikte kapalı), siyasi modda oyuncunun rotaları soluk.
   - Mod seçicinin açıklama kartı uzayınca alt paneli ekrandan itiyordu: seçici artık en
     küçük boyutu olmayan bir kabın içinde.
   - Görsel sınama: `tests/gorsel_cek.gd` 20-26 (ticaret paneli, ülke ticaret düğmeleri, liman,
     Ticaret modu dünya/Akdeniz, geçit paneli), 16:9 ve 20:9'da bakıldı.
6. ✅ Olaylar ve tazminat (TASARIM 9e): `sim/ekonomik_olaylar.gd` + data/events.json (petrol
   krizi, küresel durgunluk, ticaret patlaması, maden bolluğu, geçit kazası; yılda ~1, tohumlu,
   aynı anda tek olay, bildirim kartıyla). Barışta daha çok bölge kaybeden 180 gün gelirinin
   %15'ini öder (`Oyun.savas_kayiplari`, `Ekonomi.tazminatlar`, bütçe kalemleri). Teslim olanın
   artı hazinesi başkenti alana geçer. Sıralama panelinde "Güç / Ekonomi" sekmeleri.
   - Eski hata düzeltildi: tek bölgeli ülke başkentini kaybedince teslim işlemi hiç
     çalışmıyordu (tümenleri ve hazinesi ortada kalıyordu); artık son bölgesini kaybeden de
     teslim olur.
   - `tests/sim/olay_testi.gd` (7 sınama). Toplam 191/191.
   - Görev sistemi yok: görev şablonu eklenmedi.
7. ✅ Denge ve sınama.
   - Uzun koşuya "bölgesiz kalan ülke" bilgisi eklendi. Ölçünce, tek bölgeli ülkelerin
     başkentini kaybedince teslim sayılmadan yok olduğu (önceki teslim sayısı eksik
     sayılıyordu) ve teslim olan ülkenin inşa kuyruğu silinmediği için biten tümen işinin onu
     "dirilttiği" görüldü (listede aynı ülke iki kez). İkisi düzeltildi: teslimde kuyruk
     silinir, el değiştirmiş bölgede tümen doğmaz.
   - Dürüst sayımla teslim 33-37'ye çıktı (hedef 5-30). YZ'nin savaş kararına ekonomi
     eklendi (data/balance.json → yapay_zeka): neti eksiyse ya da hazinesinde 30 günlük gelir
     ("savaş sandığı", `savas_sandigi_gun`) yoksa savaş açmaz; ticaret ortağına savaş için
     güç üstünlüğü eşiği ×2 (`ticaret_ortagi_savas_carpani`). Savaş ilanı olasılığını 0,08'e
     indirmek ters tepti (ordular büyüdü, süre 440 sn'ye çıktı); 0,1'de bırakıldı.
   - Uzun koşu (P-çekirdekte; tohum 1/2/3): teslim 29/25/25, iflas 8/6/7, petrol 1,00-1,86 /
     0,90-3,00 / 0,78-2,99, maden 0,50-3,00 (üçünde de sınıra değiyor), ticaret payı
     %19,2/%19,1/%18,5, anlaşma 2,20/2,11/2,09, en büyük ülke %4-6, tür payları ≥%21, süre
     111/120/119 sn. **Süre sınıra çok yakın**: savaş azalınca ordular büyüdü (piyade üretimi
     ~640'tan ~1200'e). Bilgisayarda Chrome/VS Code açıkken ölçüldü; sonraki pakette tümen
     sayısı ya da dizin maliyeti düşürülmeli.
   - 16:9 (1600×900) ve 20:9 (2000×900) ekran görüntüleri: bütçe, ticaret paneli, ülke
     ticaret düğmeleri, liman, Ticaret modu, geçit paneli, sıralama Ekonomi sekmesi.
8. ✅ Belgeler: "Nasıl oynanır" (bütçe, kaynaklar, ticaret, geçitler, tazminat, Ticaret modu),
   TASARIM 9-9e ve yol haritası (7c), STIL (Ticaret modu), TEST_LISTESI 39-49.

## Paket: diplomasi ve deniz kuvvetleri (2026-11-22)

İstek: "diplomasi ve deniz kuvvetlerini ayarla". Tasarım TASARIM.md 8a ve 8b'de.

Adımlar:
1. ✅ Tasarım (TASARIM 8a, 8b; yol haritasında 7d).
2. ✅ Diplomasi simülasyonu ve yapay zekâ (`sim/diplomasi.gd`; pakt, ittifak, yakınlık,
   müttefiklerin savaşa girmesi, teklifler, kayıt). `tests/sim/diplomasi_testi.gd` (8 sınama).
   - İlk ayarla 5 yılda ~180 pakt ve ~90 ittifak kuruldu; savaşlar durdu, ordular büyüdü,
     uzun koşu 145-206 sn sürdü. Eşikler sıkılaştırıldı (pakt 15, ittifak 50, müttefik ≤ 2,
     pakt 1 yıl, teklif olasılığı %1,5).
   - YZ hiç barış teklif etmiyordu; ittifakla girilen uzak savaşlar sonsuza kadar sürüyordu:
     uzak savaşta 60 günde barış kuralı eklendi. Denenen "270 günden uzun savaşta barış"
     kuralı ordu birikimini artırdığı için kaldırıldı.
   - Süre tümen sayısıyla büyüyor: barışta ordu tavanı (müttefik gücü yarı sayılarak en güçlü
     kara komşusuna eşit) eklendi; komşunun 1,3-1,5 katı denenince silahlanma yarışı oldu.
   - Hız: ülkelerin kara komşuları önbellekte (sahiplik sürümüyle); bütçedeki bakım döngüsü
     sadeleşti; yakınlıkta pahalı komşuluk denetimi en sona alındı.
   - Hata: teslim olan ülke, aynı saatin birlik dizininde kalan tümenleriyle muharebe kazanıp
     "diriliyordu" (listede aynı ülke iki kez). Bölgesi kalmamış ülke artık bölge alamaz.
   - Uzun koşu (P-çekirdekte, tohum 1/2/3): teslim 20/33/24, ittifak 50/53/42, pakt 42/25/33,
     iflas 5/3/7, ticaret payı ~%19, anlaşma ~2,2, süre 122/116/120 sn (sınırda; tohum 2'de
     teslim 33 hedefin biraz üstünde).
3. ✅ Diplomasi arayüzü: bölge panelinde ticaret/ambargo yerine tek "Diplomasi" düğmesi;
   `arayuz/diplomasi_paneli.gd` (durum rozetleri, yakınlık çubuğu ve gerekçeleri, müttefikleri,
   ittifak / pakt / ticaret / ambargo düğmeleri); pakt ve ittifak teklifleri Kabul / Reddet
   kartıyla; Diplomasi haritasında müttefik mavi, pakt açık mavi; yeni simge "ittifak". Pakt ya
   da ittifak varken "Savaş ilan et" görünmez.
4. ✅ Donanma simülasyonu ve yapay zekâ (`sim/filo.gd`, `sim/donanma.gd`; TASARIM 8b): filo
   kurma (InsaIsi FILO, maden tüketir), ticaret deniz ağında yürüme (savaştığı ülkenin geçidi
   kapalı), saatlik deniz muharebesi ve çekilme, abluka (tümenlerin deniz geçişi kapanır; günlük
   abluka görüntüsü ticaret rotalarında o kıyıların denizini kapatır: `RotaAgi.rota_bul`
   kapali_denizler), bakım (bütçede ordu bakımına eklenir), teslimde filolar batar, kayıt.
   `tests/sim/donanma_testi.gd` (7 sınama). Toplam 206/206.
   - İlk ayarla 5 yılda ~270 filo ve ~90 ablukadaki ülke oldu; barışta filo kurma kapatıldı,
     savaşta en çok 3 filo (%15 zar), barışa dönen fazla filoyu terhis eder.
   - Hız: abluka bölgeleri saatlik önbellekte; en iyi üs ve kara komşuları günlük önbellekte
     (önceden her bölge el değiştirişinde, yani savaşta neredeyse her saat temizleniyordu).
5. ✅ Donanma arayüzü: `gorsel/filo_katmani.gd` (bölge adının altında bayraklı filo kartları,
   aynı kıyıda yan yana; yürüyen filo yolda kayar, oyuncununkinin kalan yolu çizilir; deniz
   muharebesi işareti; oyuncunun ablukadaki kıyılarında abluka işareti); `arayuz/filo_paneli.gd`
   (Yarısını ayır, Terhis et); "Tümen kur" seçiminde limanlı kıyıda dördüncü seçenek "Filo"
   (tür seçim paneli dört seçeneğe sığsın diye daraldı ve orta alana taşındı); kart açıkken kıyıya
   dokunmak gitme emri; deniz muharebesi bildirimi ve sesi.
6. ✅ Denge ve belgeler: "Nasıl oynanır" (diplomasi, donanma), TASARIM 8a/8b ve yol haritası 7d,
   STIL (filo kartı, Diplomasi renkleri), TEST_LISTESI 50-57; görsel çekim 28-33 (16:9 ve 20:9).
   - Son uzun koşu (P-çekirdekte; tohum 1/2/3): teslim 21/27/20, ittifak 45/38/44, pakt
     20/28/32, filo 230/212/205, deniz muharebesi 163/238/184, iflas 9/6/3, petrol 0,8-3,0,
     maden 0,5-2,4, ticaret payı %17,7/%18,3/%19,0, anlaşma 2,04/2,10/2,15, en büyük ülke
     %3,5-4,5, tür payları ≥ %20. **Süre 171/190/177 sn: 120 sn hedefi tutmuyor.**
   - 2 yıllık ölçüm (~54 sn): donanma ~5 sn, diplomasi ~2 sn; kalanı mevcut sistemler (yapay
     zekâ ~25 sn, ekonomi günlük işi ~11 sn, saatlik birlik dizini ~10 sn). Sonraki iş olarak
     ayrı bir hız paketi öneriliyor (ör. yapay zekâ kararlarını seyreltmek, ekonomi döngülerini
     ülke başına önbelleğe almak, birlik dizinini artımlı tutmak).

## Paket: geliştirme yol haritası (2026-11-30)

İstek: "çok oyunculu olmasına gerek yok, diğerlerini sırasıyla uygulamaya başla". Sıra:
1. ✅ Hız çalışması (aşağıda).
2. ✅ Android'i bitirme ve oyun içi rehber (eğitim ipuçları) — aşağıda.
3. ✅ Arazi (dağ/çöl, nehir cezası) ve ikmal (üsse uzak ordu güç kaybeder) — aşağıda.
4. ✅ Barış şartları (bölge isteme, tazminat pazarlığı), istikrar ve isyan — aşağıda.
5. ✅ İnsan gücü (nüfusa göre sınırlı asker) — aşağıda.
6. ✅ Görevler ve başarımlar — aşağıda.
7. ✅ Senaryolar, müzik ve zengin sesler — aşağıda.
8. ✅ Hava kuvvetleri — aşağıda.
9. ⏳ 3D (en son; ayrıca konuşulacak).

### 1. Hız çalışması ✅
- Ölçüm sırasında bilgisayarın güç modu "Silent" idi (işlemci kısılı); süreler önceki ölçümlerle
  karşılaştırılamaz. Aynı modda 2 oyun yılı (tests/ altında geçici ölçüm betiğiyle, iş bitince
  silindi): **139,6 sn → 100,6 sn (%28 daha hızlı)**.
- Yapılanlar:
  - **Hata:** savaştaki YZ bir bölgedeki bütün tümenleri yürütüyordu: yürümekte olanların varışı
    her gün sıfırlanıyordu (24 saatten uzun yolda hiç varamıyorlardı) ve bölgedeki düşman
    tümenlerine de emir verebiliyordu. Artık yalnızca kendi, duran tümenlerini yürütür.
  - Birlik dizini: yalnızca süren muharebeler varsa bütün tümenler yeniden taranmaz, çekişmeli
    bölgeler yamalanmış dizinden yeniden çözülür; yeni doğan tümen dizine işlenip sayaç
    güncellendiği için tümen sayısının değişmesi tarama gerektirmez.
  - YZ ticaret araması: aday bilgileri (ekonomi, boş kapasite, en zayıf anlaşma, liman yeri ve
    seviyesi) günlük düz dizilerde; anlaşma değişince yalnızca ilgili satırlar yenilenir.
  - Ticaret, diplomasi ve donanma kararları 3 günde bir (zarlar 3'e bölünür; toplam karar sayısı
    aynı) — `yapay_zeka.seyrek_karar_araligi_gun`.
  - Günlük önbellekler: ülkenin gelir/gider toplamları, inşaat hızı, YZ'nin gördüğü bölgeler,
    tümen kurulacak bölgeler; abluka görüntüsü 7 günde bir (`donanma.abluka_guncelleme_gun`).
- Denge (yürüyüş hatası düzelince tümenler hedefe vardığı için savaşlar sonuçlandı: teslim 32-39,
  iflas 12-14): `yapay_zeka.saldiri_esigi` 1,3 → 1,6, `savas_sandigi_gun` 30 → 45,
  `terhis_ongoru_gun` 60 → 90. Uzun koşu (tohum 1/2/3): teslim 20/25/28, iflas 7/10/6, ticaret
  payı %18,2/%18,0/%17,8, anlaşma 2,34/2,30/2,22, fiyatlar sınırda, tür payları ≥ %19.
  Süre bu güç modunda ölçülemedi (paralel ve kısılı); normal modda yeniden ölçülmeli.

### 2. Android ve oyun içi rehber ✅
- **Rehber** (TASARIM 10e-1): `arayuz/rehber.gd` (akış), `arayuz/rehber_karti.gd` (kart),
  data/tutorial.json (8 adım: oyunu başlat, bütçe, inşa, yürüt, diplomasi, ticaret, harita
  modları, hedef). Adım "Anladım"la ya da anlattığı iş yapılınca biter (main.gd `_rehber_olayi`).
  İlerleme `Ayarlar.rehber_adimi`'nde (-1 = kapalı); Ayarlar'da "Rehber: Açık/Kapalı" düğmesi
  (açmak baştan başlatır). Kart üstte ortada, orta panellerin altında kalır.
  `tests/sim/rehber_testi.gd` (3 sınama). Görsel çekim 34_rehber.
- **Android:** kod tarafı hazır (dışa aktarma ön ayarı, geri tuşu, güvenli alan, dokunma
  boyutları). Eksik olan Godot **export şablonları** (bilgisayara ~1 GB indirme; proje dışı
  olduğu için kurulmadı) ve gerçek telefonda deneme: adımlar ANDROID_KURULUM.md'de. Bu ikisi
  kullanıcıda; yapılınca TEST_LISTESI'ndeki maddeler telefonda gözden geçirilmeli.
- Görsel çekimdeki filo sahnesi, Türkiye'nin limanlı Akdeniz bölgesi kalmayınca (yürüyüş hatası
  düzeldiği için Yunanistan İstanbul'u alabiliyor) en iyi üsse düşer.

### 3. Arazi ve ikmal ✅
- **Veri** (TASARIM 8c): `tools/arazi_uret.py`, Natural Earth "geography regions" ve "rivers"
  dosyalarından (tools/kaynak/, depoda yok; adresler betiğin başında) data/terrain.json üretir:
  269 dağ, 119 çöl bölge, 275 nehirli sınır, çizim için 499 nehir çizgisi. Natural Earth'te orman
  verisi olmadığı için orman yok.
- **Kurallar:** dağda savunan ×1,3; dağa ×1,5, çöle ×1,2 yavaş yürüme (yol bulucu); son adımda
  nehirli sınırı geçen saldırgan ×0,8; ikmalsiz (kendi/müttefik toprağına değmeyen, kendi filosu
  olmayan kıyıdaki) duran tümen günde %3 (çölde %6) güç kaybeder. Sayılar balance.json →
  "arazi", "ikmal". YZ saldırı hesabında arazi ve nehri hesaba katar.
- **Arayüz:** bölge panelinde "Arazi" satırı (Dağ +%30 / Çöl / Düz), birlik satırında
  "senin tümenlerin ikmalsiz", ilk ikmalsizlikte bildirim, yakınlaşınca haritada mavi nehirler,
  "Nasıl oynanır"a iki paragraf. Görsel çekim 35_arazi.
- `tests/sim/arazi_testi.gd` (6 sınama); yol_bulucu_testi'ndeki mesafe sınaması artık düz
  araziyle kurulur. Uzun koşu (tohum 1/2/3): teslim 25/30/25, iflas 3/3/10, ticaret payı
  %17,8/%17,5/%17,6, anlaşma 2,21/2,25/2,21, fiyatlar sınırda, tür payları ≥ %20 — hepsi hedefte
  (süre yine güç modu yüzünden ölçülemedi).

### 4. Barış şartları, istikrar ve isyan ✅
- **Barış** (TASARIM 8d): `sim/baris.gd`. Savaş puanı (ele geçirilen bölge farkı, ordu gücü,
  180 günden sonra yorgunluk); şart = tazminat (−30…+30) ve bölge (−3…+3); karşı taraf puan şartın
  bedeline yetiyorsa kabul eder. Eski "çok kaybeden kendiliğinden %15 öder" kuralı kalktı;
  tazminat oranı artık her anlaşmada kayıtlı. Barıştan sonra 365 gün **ateşkes** (pakt değil:
  ilk denemede pakt kurulmuştu, müttefiklerin savunmaya girmesini engelliyordu).
- `arayuz/baris_paneli.gd`: puan çubuğu, gerekçeler, Tazminat/Bölge sekmeleri, devredilecek
  bölge adları, "Kabul eder/Reddeder" önizlemesi. Diplomasi panelinde "Ateşkes · N gün" rozeti.
- **YZ:** komşusuyla 90 günden uzun savaşan ve puanı −60 ya da daha kötü olan YZ, karşısının
  kabul edeceği en hafif şartı teklif eder. Oyuncuya barış teklif etmez.
- **İstikrar ve isyan** (TASARIM 8e): `sim/istikrar.gd`, `Bolge.isyan`. Ülke kartında istikrar,
  bölge panelinde "İsyan %…", haritada kırmızı işaret, bildirimler; YZ isyana tümen gönderir.
- `tests/sim/baris_testi.gd` (10 sınama); olay_testi tazminat sınaması yeni kurala göre.
  Uzun koşuya "barış, isyan (bölge koparan), ortalama istikrar" bilgi satırı eklendi.
- Görsel çekim 36_baris, 37_isyan.
- **Denge:** YZ'nin barış istemesi savaşları bitirince, barıştaki YZ yeniden tümen kurup yeni
  savaşlara giriyor; ilk denemede teslim 38/34/36, iflas 12-14 çıktı. Deneme kopyalarıyla
  ayrıştırıldı (yalnızca barış ya da yalnızca istikrar/isyan açıkken teslim 19-27). Seçilen:
  `yz_teklif_esigi` 60, `isyan_olasiligi` 0,0005, istikrar `gelir_etkisi` 0,15, ateşkes.
  `baris.tazminat_bedeli` 1,5 → 2 (kaybeden YZ bölge yerine tazminatla barış alır). `savas_ilani_esigi`
  2,3 ve 2,6 da denendi, belirgin etkisi görülmedi (2,0 kaldı).
  Son ayarla uzun koşu (tohum 1/2/3): teslim 29/27/26, iflas 8/5/10, barış ~105, isyan ~130
  (bölge koparan ~65), ortalama istikrar 55-56; ticaret, fiyat ve tür payları hedefte. Teslim
  tohumdan tohuma ±5 oynuyor (bedel 1,5 iken tohum 4/5/6'da 35/32/28 görüldü): hedefin üst
  sınırına yakın; sonraki adımda (insan gücü) yeniden ölçülmeli.

### 5. İnsan gücü ✅
- TASARIM 8f, `sim/insan_gucu.gd`. Sınır nüfusun %1'i (ele geçirilen bölgeler ×0,25, en az 3
  tümen); havuz bir yılda dolar; tümen 10 bin asker ister; kendi toprağında duran tümen günde
  5 güç takviye alır (güç başına 100 asker); terhis askeri havuza döndürür.
- Arayüz: ülke kartında nüfus simgesiyle havuz (kart 470 → 520 px), tümen seçim panelinde
  "İnsan gücü: … · tümen başına 10 B", yetmezse bildirim. "Nasıl oynanır"a paragraf.
- `tests/sim/insan_gucu_testi.gd` (6 sınama).
- **Denge:** ilk deneme %0,5'ti: küçük ve zengin ülkeler başlangıç ordusuyla tavana dayandı,
  tümen üretimi yarıya indi, iflas 7/12/16 oldu. %1 ile (tohum 1/2/3): teslim 18/36/25, iflas
  5/6/5, üretim ~1350-1500 tümen (önce ~1900), ticaret ve fiyatlar hedefte. 2. tohumdaki 36
  hedefin üstünde; teslim sayısı tohumdan tohuma çok oynuyor (aynı ayarda 18-36). Ayrı bir
  denge çalışmasında birden çok tohumla (ör. 6) ortalamaya bakılmalı.
- Bu koşularda bilgisayar normal güç modundaydı: 5 yıl ~150-165 sn (3 koşu paralel).

### 6. Görevler ve başarımlar ✅
- **Görevler** (TASARIM 8g): `sim/gorevler.gd`, data/missions.json (8 şablon). Oyuncunun aynı
  anda 3 görevi; hedef o anki değerden kurulur, ulaşılamayan (ör. bütün araştırmalar bitmişken
  "Bilim") verilmez; ödül günlük gelir, asker ya da istikrar. Üst çubukta "Görevler" düğmesi,
  `arayuz/gorev_paneli.gd`. Görevler yalnızca oyuncu içindir; YZ dengesi değişmez.
- **Başarımlar** (TASARIM 8h): `sim/basarimlar.gd`, data/achievements.json (12 başarım).
  Ayarlar gibi `user://basarimlar.json`'da kalıcı; sınama, görsel çekim ve performans betikleri
  ayrı dosya kullanır. Sayaçlar (`Oyun.sayaclar`): ele geçirilen, teslim alınan, şartlı barış,
  bastırılan isyan, zafer. Ana menüde "Başarımlar" listesi.
- Yeni simgeler `gorev`, `basarim` (tools/simgeler_uret.py). Üst çubuğa 5. araç düğmesi
  sığsın diye araç düğmeleri dar iç boşluklu yeni tema türünü (`ARAC_DUGMESI`) kullanıyor.
- `tests/sim/gorev_testi.gd` (6 sınama). Görsel çekim 38_gorevler, 39_basarimlar.

### 7. Senaryolar, müzik ve sesler ✅
- **Senaryolar** (TASARIM 5a): `sim/senaryo.gd`, data/scenarios.json: Serbest oyun, Büyük kriz,
  Silahlanma yarışı, Ateş çemberi, İttifaklar dünyası. Kurallarla tanımlı (gerçek bir çatışma
  canlandırılmaz). Yeni oyun panelinde dönen "Senaryo: …" düğmesi ve açıklama. Uzun koşuya
  `--senaryo <id>` eklendi. Tohum 1 ile: Büyük kriz teslim 21 / iflas 8, Silahlanma 20 / 8,
  İttifaklar 22 / 6, Ateş çemberi 35 / 9 (12 savaşla başladığı için çöküş fazla; senaryonun
  doğası, serbest oyunun hedefi bu senaryoya uygulanmadı).
- **Müzik** (TASARIM 10d): `tools/muzik_uret.py` menü/barış/savaş parçalarını sentezler
  (`music/`, döngülü içe aktarma, QOA ile parça başına ~0,5 MB). `arayuz/muzik_yoneticisi.gd`
  2 sn yumuşak geçişle değiştirir; Ayarlar'da "Müzik: Açık/Kapalı". Parçaları dinleyemediğim
  için yalnızca sayısal denetlendi (düzey dengeli, döngü noktasında sıçrama yok); kulakla
  dinlenip beğenilmezse betikteki akorlar/tempo değiştirilebilir.
- **Sesler:** barış, deniz muharebesi, isyan, görev, başarım, teslim (`tools/ses_uret.py`).
- Ayarlar paneli tek sütunda ekrandan taşıyordu ("Kapat" görünmüyordu); iki sütuna geçti.
- `tests/sim/senaryo_testi.gd` (9 sınama). Görsel çekim 40_yeni_oyun.

### 8. Hava kuvvetleri ✅
- TASARIM 8f-1: `sim/hava_kuvvetleri.gd`, `sim/kanat.gd`. Kanat "Tümen kur" panelinden kurulur
  (InsaIsi.Tur.KANAT); haritada dolaşmaz, boşta ya da bir görev bölgesinde durur. Görev:
  muharebe varsa destek, yoksa bombardıman; menzil 150 harita birimi; aynı bölgedeki düşman
  kanatları hava muharebesi yapar (üstünlük yoksa destek yok). Boştaki kanatlar kendi
  toprağındaki muharebeye destek verir. YZ savaşta en çok 2 kanat kurar ve görevlendirir.
- Arayüz: bölge panelinde (müttefik ya da savaşılan bölge) "Hava görevi (N boşta)" / "Menzil
  dışında" / "Kanatları geri çağır" düğmesi ve "Hava" satırı; haritada uçak işareti; tümen
  seçim panelinde "Hava kanadı" seçeneği (beş seçenek sığsın diye seçenekler daraldı).
  Kendi bölgende görev düğmesi yok (panel dolu; kendi toprağını boştaki kanatlar savunur).
- `tests/sim/hava_testi.gd` (9 sınama). Görsel çekim 41_hava. Yeni simge `ucak`.
- **Denge:** ilk ayarda (destek %15, bombardıman ×0,75) teslim 25/32/25, iflas 10/13/8.
  Bombardıman ×0,85 yapılınca iflas 5/8/10 oldu; teslim 32/31/28. Destek %10'a inince teslim
  32/34/29 (1. tohum aynen aynı: destek sonucu pek etkilemiyor). Teslim hedefin (≤30) biraz
  üstünde; 4. adımdan beri tohumdan tohuma çok oynuyor (aynı ayarda 18-36). Ayrı bir denge
  çalışmasında çok tohumla bakılmalı; olası kaldıraçlar: barıştaki YZ'nin kanat terhisi (5 yıl
  sonunda ~160 kanat duruyor), bombardımanın etkisi, YZ'nin savaş ilanı sıklığı.

### Ek: Mağaza ve harita temaları (2026-12)
- TASARIM 10e-2. Ürünler data/store.json (`tam_surum`, `tema_paketi`, `destek`), `sim/magaza.gd`
  (sahiplik, kilit), `sim/odeme.gd` (sağlayıcı arayüzü; kendisi satmaz), `sim/deneme_odeme.gd`
  (yalnızca hata ayıklama derlemesi, ayrı dosya), `arayuz/magaza_paneli.gd`.
- Dört ek senaryo ve iki tema (Eski kâğıt, Gece) ücretli; "Kolay ayırt edilen" tema erişilebilirlik
  olduğu için ücretsiz. Temalar data/map_themes.json; `HaritaPaleti` seçili temayı tutar.
- ⏳ Kalan: Google Play sağlayıcısı (Play hesabı, kalıcı paket adı ve ürün tanımları gerekir);
  adımlar ANDROID_KURULUM.md 4. bölümde. Yayın derlemesinde mağaza o zamana dek kapalı görünür.
- Sahiplik telefonda düz dosyadadır; değiştirilebilir. Play sağlayıcısı açılışta Play'den tazeler.
- `tests/sim/magaza_testi.gd` (8 sınama). Görsel çekim 42-44.

### 3B birlik modelleri ✅
- TASARIM 10d-1. `gorsel/model_atolyesi.gd` (modeller kodda basit şekillerden),
  `gorsel/model_katmani.gd` (saydam SubViewport + MultiMesh). Ayarlar'da "3B modeller".
- Görüntü ve kare süresi: `Godot --path . --resolution 1600x900 --script
  res://tests/model_cek.gd -- <klasör>`. Bu bilgisayarda 3B açıkken kare başına ~1 ms fazla
  (1,7 → 2,6 ms); telefonda ölçülmedi.
- main'e birleştirildi.

### Şehir sayısı artırıldı (1095 → 1671 bölge) ✅
- `tools/bolge_ayarlari.json`: alan katsayısı 0,27 → 0,4, nüfus katsayısı 0,32 → 0,5, en çok 40 → 60.
  Türkiye 10 → 15 (Konya, Kayseri, Eskişehir, Erzurum, Denizli eklendi), 32 → 16 tek bölgeli ülke.
- Bölge kimlikleri değişti: dunya_donustur'dan sonra ticaret_uret, kaynak_uret, arazi_uret ve
  bonus_uret de çalıştırıldı. Kayıt sürümü 6; eski kayıtlar açılmaz.
- "Kıyı ülkesi" bonusunun eşiği %80 → %50 (iç bölge çoğalınca kıyı ülkeleri düşüyordu).
- Denge (son hâl): teslim 28/23/33 (hedef ≤30), iflas 12/10/14 (hedef ≤10). Denenip geri alınanlar: tahkimat 40 → 27
  (iflas 14/14/15) ve `terhis_borc_orani` 0,5 → 0,25 (10/11/14); ikisi de belirgin etki etmedi.
  İflas artışının olası nedeni: zayıf ülke daha çok bölgesi olduğu için teslim olmadan önce
  gelirini yavaş yavaş kaybedip borca batıyor.

## Paket: zorluk, haberler, oyun sonu, 3B binalar, denge (2026-12-14)

### Zorluk seviyesi ✅
- TASARIM 5b. `sim/zorluk.gd`, data/difficulty.json; `Oyun.zorluk` ve `zorluk_carpani()`. Çarpanlar
  yalnızca oyuncuya uygulanır, uzun koşu etkilenmez. Yeni oyun paneli iki sütunlu oldu.
- `tests/sim/zorluk_testi.gd` (5 sınama).

### Dünya haberleri ve oyun özeti ✅
- TASARIM 12, 12a. `sim/haberler.gd` (son 80 haber, `Oyun.haber_eklendi`), `sim/tarihce.gd` (büyüme
  noktaları), `arayuz/haber_dugmesi.gd`, `haber_paneli.gd`, `ozet_gorunumu.gd`, `ozet_grafigi.gd`.
- Yeni sayaçlar: kaybedilen, savas, savas_kazanilan, savas_kaybedilen. `Oyun.simdiki_saat` kayıtta.
- Düzeltilen hata: teslim olan ülkeyle savaş bitmiyordu (oyuncuda hiç, yapay zekâda 60 gün sonra);
  galip savaş bakımı ödemeyi sürdürüyordu. Artık `_savaslarini_dusur()` hemen bitirir.
- Sınamalarda yalnızca bir dosya çalıştırmak için: `calistirici.gd -- --yalniz haber`.
- `tests/sim/haber_testi.gd` (7 sınama).

### Şehir binaları ✅
- TASARIM 10d-1. `ModelAtolyesi`: baskent, fabrika, liman, kale_1..3 ve yeni TAS yüzeyi;
  `HaritaGorunumu._bina_yerleri()` yerlerini, `ModelKatmani` çizimini yapar. Binalar görünürken kale
  ve fabrikanın 2B işaretleri gizlenir; limanında filo olan bölgede binalar aşağı kayar.
- Hız: yürüyüş ya da muharebe sürerken bütün adlar ve kartlar her karede yeniden çiziliyordu
  (savaş sahnesinde ~20 ms/kare). Üst katman dörde ayrıldı; animasyonda yalnızca yollar ve
  hareketliler çizilir (3B kapalı ~3 ms, açık ~5 ms; `model_cek.gd` ölçer).

### Denge ✅
- `uzun_kosu.gd` artık her iflasın ayrıntısını (bölge, savaş, ordu, bütçe) yazar. Çoğu iflasın nedeni
  denge sayıları değil, hatalardı:
  - `birlikleri_yurut()` tümenin değil bastığı toprağın sahibine bakıyordu; barıştan sonra yabancı
    toprakta kalan ordu eve dönemiyor, ×1,3 bakım ödetiyordu. Artık her gün başında kendiliğinden
    eve yürür (`Oyun._yabanci_topraktakileri_isle`, TASARIM 8 "Eve dönüş"; oyuncuda da).
  - Muharebe savaş durumuna bakmıyordu; barıştan sonra da sürüyordu (`_muharebe_var_mi`).
- Borçlu ülke ithalata gelirinin en çok yarısını harcar (`piyasa.borclu_ithalat_payi`). Borçtaki YZ
  önce kanat ve filo dağıtır.
- Ordular serbest kalınca teslimler arttı; `savas_ilani_olasiligi` 0,1 → 0,055.
- Ölçüm (5 yıl): önce teslim 34/16/27/34, iflas 16/11/12/11 (tohum 1-4); sonra teslim
  29/28/29/24/27/28, iflas 5/3/6/2/3/2 (tohum 1-6). Hedefler: teslim 5-30, iflas 0-10.
- Açık kalan: koşu süresi hedefi (120 sn) tutmuyor; tek başına 172 sn (1671 bölge).

## Paket: his, yapay zekâ, olaylar, ilk 10 dakika, İngilizce (2026-12-15)

### His ve geri bildirim ✅
- TASARIM 10d. `HaritaGorunumu.yazi_efekti()` / `halka_efekti()` (yol katmanında çizilir),
  `HaritaKamerasi.sars()` (offset'e uygulanır), `arayuz/titresim.gd` (yalnızca telefonda; Android
  "vibrate" izni açıldı), üst çubukta sayarak değişen hazine. `Oyun.insa_tamamlandi` artık işin adını da
  taşır. Ayarlar'da "Titreşim" (ses sırasında).

### Daha akıllı yapay zekâ ✅
- TASARIM 10 "Savaşta", 8d. Hedef sırası (başkent, savunmasız, sanayi), savunma gücüne göre birleşik
  saldırı (eşik ×2,0), savunmasız bölgeye tek tümen, cephe gerisinden cepheye toplanma, "kazanan da doyar"
  barışı (%30). Savaş ilanı olasılığı 0,025. 5 yıl, 6 tohum: teslim 24/30/27/20/34/19 (ort. 25,7),
  iflas 0-2, en büyük ülke ≤%5,6 (önce teslim ~25-29 ama savaşlar dağınıktı).

### Ülke olayları ve kararlar ✅
- TASARIM 8i. Olaylar `data/decisions.json`'da (16 olay, iki seçenek, koşullar). `sim/kararlar.gd`
  (`Oyun.kararlar`) gün başında olay çıkarır, `Oyun.karar_geldi` yayılır; main.gd oyunu durdurur ve
  `arayuz/karar_paneli.gd`'yi gösterir. Seçim `Kararlar.sec()` ile uygulanır. Süreli gelir etkisi
  `Oyun._gelir_carpani`'na girer. Yalnızca oyuncuya çıkar; oyuncu yoksa zar atılmaz (yapay zekâ oyunları
  aynı kalır). Kart seçim yapılmadan kapanmaz (geri tuşu yutulur); kayıtta bekleyen olay açılışta
  yeniden sorulur. Oyuncuyu yapay zekâ yönetiyorsa ilk seçenek kendiliğinden seçilir.

### İlk 10 dakika ✅
- TASARIM 10e-1. Rehber sırası: zaman → tümen kur → yürüt → **ilk hedef** → bütçe, diplomasi,
  ticaret, harita. `sim/hedef_onerisi.gd` en zayıf (müttefikleriyle) savaşılabilir kara komşusunun
  sınırdaki en boş bölgesini önerir; main.gd kamerayı bir kez oraya götürür, 2 sn'de bir parlatır ve
  halka çizer. Bölge alınınca "İLK ZAFER" şeridi + başarım sesi. Önerilecek bölge yoksa adım atlanır.

### İngilizce ✅
- TASARIM 10g. `sim/dil.gd` (Dil): `data/translation_en.json`'dan Godot `Translation` kurar; düz metinler
  kendiliğinden, biçimli metinler `Dil.m()` ile çevrilir. `VeriOkuyucu` veri metinlerini okurken çevirir;
  ülke/şehir adları dönüştürücünün yazdığı `ad_en`'den gelir. Ayarlar → "Dil: Türkçe / Language: English"
  sahneyi yeniden kurar. `tools/metinleri_topla.py` metinleri toplar (642 metin). Nasıl oynanır metni
  paragraf dizisine, lisans girişi satır dizisine çevrildi (const içinde Dil.m çağrılamaz). Bildirim
  simgesi kuralları iki dilde anahtar kelime taşır. `gorsel_cek.gd` üçüncü argüman `en` ile İngilizce çeker.

## Paket: premium yol haritası, P1 Mücadeleler (2026-12-15)

- TASARIM.md 14a: premium içerik yol haritası (P1–P7). P1 bitti, diğerleri bekliyor.
- TASARIM.md 5c: mücadele kuralları. Veri `data/challenges.json`, kod `scripts/sim/mucadele.gd`,
  en iyi yıldızlar `user://mucadeleler.json`.
- Arayüz: ana menüde "Mücadeleler" düğmesi (Başarımlar sağ alta, Mağaza'nın yanına taşındı),
  mücadele paneli (kartlar), oyun içi hedef göstergesi, yıldızlı sonuç ekranı.
- Barış yasağı (`barissiz_gun`) eklendi; olmasa oyuncu ilk gün tazminatla barış satın alabiliyordu.
- Mücadele bittiği gün karar kartı açıksa sonuç ekranı kart kapanana kadar ertelenir.
- Ölçümler (`tests/mucadele_olc.gd`):
  - Macaristan, 3 yıl, saldırgan yapay zekâ: en fazla 10 bölgeye ulaştı. Eşikler 9 / 12 / 16.
  - Finlandiya – Norveç, 90 gün hazırlık + 2 yıl: kayıplar 1–10 arası, pasif oynayan teslim oluyor.
    Eşikler 6 / 3 / 1. İsveç'e karşı ve aynı anda iki düşmana karşı çok zordu.
- Hata düzeltmeleri:
  - Türkçe modda bazı düğmeler İngilizce görünüyordu (Godot yedek dili "en").
    `Dil.uygula` artık İngilizce çeviriyi yalnızca İngilizcede yüklüyor; dil_testi'ne eklendi.
  - Sınama çalıştırıcısı betik hatası veren sınamayı "geçti" sayıyordu; artık başarısız sayıyor.
- Görsel denetim: `tests/gorsel_mucadele.gd` (menü, liste, hazırlık, oyun içi, barış yasağı,
  olay kartı, sonuç).

## Paket: P2 Mücadele paketi 1 (2026-12-15)

- Yeni ölçüler (`Mucadele.olc` artık float döndürür): `gelir` (günlük gelir, bir ondalık), `guc_sirasi`
  (az olan iyi, erken bitirmez), `alinan` (`savas` ülkelerinin başlangıç bölgelerinden oyuncunun
  elindekiler). Göstergede "kayıp" dışında hep sıradaki yıldızın eşiği yazar (`KORUNAN_OLCULER`).
- 6 mücadele (data/challenges.json) ve `mucadele_paketi_1` ürünü; tam sürüm de hepsini açar.
  `Magaza.paketi(tur, id)`: öğeyi açan en dar ürün; mücadele listesi buna göre gruplanır
  (grup başlığı, "Kilitli" rozeti, toplam yıldız).
- Mağaza ürün listesi kaydırılabilir oldu (dört ürün 1080 yüksekliğe sığmıyordu).
- Ölçümler (`tests/mucadele_olc.gd` artık `--olcu` ve `--senaryo` alır):
  - Kenya–Tanzanya ilk gün savaşla: pasif oyuncu 5 günde teslim; 30 gün hazırlıkla yapay zekâ 12-16
    alıyordu (kolay). Etiyopya'ya karşı 30 gün hazırlıkla yapay zekâ 5-10 → eşikler 12 / 15 / 18.
  - İki cephe: Kolombiya (Venezuela+Ekvador) ve Kenya (Etiyopya+Somali) teslim oluyordu, Mısır ve
    Tayland'ın komşuları fazla zayıf; Arjantin (Şili+Bolivya) 180 gün hazırlıkla 11-17 kayıp → 10 / 5 / 2.
  - Gerçek tanımlarla son koşu (tohum 7, 8): yapay zekâ çoğunlukla 0-1 yıldız, bazen 2.
- Görüntü: `tests/gorsel_mucadele.gd -- <klasör> <önek> tr <mücadele id>` paket listesini, mağazayı
  ve o mücadelenin 30. günündeki göstergesini çeker.

## Paket: P3 Özel kurallar (2026-12-15)

- `OzelKurallar` (data/custom_rules.json), `Oyun.kurallar` (yalnızca varsayılandan farklılar, kayıtta),
  `Oyun.kural_degeri(id)`. Ekonomi hızı `_gelir_carpani`'na (önbellekli `_ekonomi_hizi`), savaş sıklığı
  YZ savaş ilanı olasılığına, "Barış: Yok" `Baris.sart_ozeti` engeline ve `_yz_baris_dusun`'a bağlı.
  Eşit başlangıç senaryodan sonra: 3 piyade, ortanca hazine, filo/kanat yok.
- Özel kurallı oyunda `Basarimlar.denetle` boş döner. Ekonomi hızı ücretsiz; ötekiler `ozel_kurallar`
  ürünü ya da tam sürüm (`acar.kural`).
- Arayüz: `KurallarPaneli`, yeni oyun panelinde savaş sisinin yanında düğme. Görüntü:
  `tests/gorsel_premium.gd -- <klasör> <önek> tr kurallar`.

## Paket: P4 Oyun tekrarı (2026-12-15)

- `Tekrar` (sim): başlangıçta ev sahibinden farklı sahipli bölgeler + her el değiştirmenin saati,
  bölgesi, yeni sahibi (paketli diziler, kayıtta "tekrar"). `Oyun._bolgeyi_devret` ve teslimde
  sinyalden hemen önce `tekrar.kaydet` çağrılır (Oyun._init'te self'i yakalayan lambda sızıntı
  yapıyordu: "resources still in use at exit").
- Görsel: `TekrarKatmani` tek ağ; UV.x bölge indisi, renk 1 piksel yüksekliğinde palet dokusundan
  (`kara.gdshader` → `palet_kullan`). Sınır çizgileri ayrı düğümde, yakınlaştırmada yeniden çizilir.
  `TekrarOynatici` oyunu 1× hızda ~30 sn'de (en az 20 gün/sn) oynatır; 1/2/4×.
- Arayüz: özet görünümünde (sonuç paneli, sıralama) "Tekrarı izle"; `TekrarCubugu` altta.
  Görüntü Resimler klasörüne (olmazsa user://goruntuler) PNG; görsel sınama `klasor`'u
  user://sinama_goruntuler yapar ki kullanıcının Resimler klasörüne yazmasın.
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr tekrar`.

## Paket: P5 Kıta seferleri (2026-12-15)

- `Sefer` (data/campaigns.json), `Oyun.sefer` (kayıtta), `Oyun.seferde_mi(ulke_id)` (önbellekli kıta),
  `Oyun.zafer_orani()` (seferde %50). Sefer dışı ülkeler: `_yapay_zekayi_isle` atlar, `savas_ilan_et`
  ve `Diplomasi._gecerli_cift_mi` reddeder, `oyuncuyu_sec` reddeder, güç sıralamasında yok. Ticaret
  sürer (bilerek: dünya ekonomisi arka planda yaşasın).
- `Sefer.uygula` senaryodan ÖNCE çağrılır ki "Ateş çemberi" savaşları ve "İttifaklar" yalnızca kıtada
  kurulsun.
- Harita: `_bolge_dolgu_rengi` sefer dışını `TARAFSIZ_RENGI`ne çekip koyulaştırır; kamera
  `Sefer.kutusu` (ülkelerin anakara kutuları) üstüne odaklanır. Bölge panelinde "Sefer dışı" rozeti.
- Yeni oyun panelinde üçüncü sütun "Harita: …"; kilitli seferde "Başla" → "Mağazada gör".
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr sefer`.

## Paket: P6 Serbest mod ve kendi ülken (2026-12-15)

- `HaritaDuzeni` (`Oyun.duzen`, data/custom_country.json): `ozel` (kendi ülkenin tanımı) ve `bolgeler`
  (bölge → yeni ev sahibi). Boyama bölgenin hem `sahip`ini hem `ev_sahibi`ni değiştirir; yeni
  `Bolge.koken` (id öneki) değişmez ve taban sanayi artık `koken`in `ozgun_nufus`/`ozgun_gsyh`'sinden
  hesaplanır (düzenleme bölgenin sanayisini değiştirmesin). Ülke nüfus/GSYH/başkent ev sahipliğinden
  yeniden toplanır (`Ulke.ozgun_baskent` öncelikli). Kayıtta "duzen"; `kayittan_yukle` en başta uygular.
- Kendi ülken `OZL` kodlu bir `Ulke` olarak `dunya.ulkeler`/`ulke_listesi`ne eklenir; `ozel_renk`
  (HaritaPaleti.ulke_rengi önce buna bakar) ve `ozel_bayrak` (Bayraklar.uc_serit). Bölgesi kalmazsa
  `bitir`de silinir.
- Ücretsiz: kendi ülken ≤ 8 bölge. `serbest_mod` ürünü (`acar.ozellik`): "Fırça seç" ve sınırsız.
- Arayüz: üst çubukta "Haritayı düzenle" (ülke seçilince gizlenir), `DuzenleyiciCubugu` (altta kart,
  `KendiUlkenPaneli` aynı katmanda). LineEdit için ortak temaya stil eklendi.
- CanvasLayer'daki çubuklar ortak temayı kendiliğinden almıyor: kök Control'e
  `theme = ArayuzTemasi.olustur()` verilmeli (TekrarCubugu da düzeltildi).
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr duzen`.

## Paket: P7 Görünüm paketleri (2026-12-15)

- `gorunum_paketi` ürünü: `acar.tema` [buzul, col] (data/map_themes.json) ve `acar.ses` [seyir].
- Ses paketleri data/sound_packs.json'da; `SesPaketleri.yol(dosya)` seçili pakete göre
  `music/<klasör>/` ya da `sounds/<klasör>/` yolunu verir. `Ayarlar.ses_paketi` kaydedilir;
  ayarlardaki "Ses paketi" düğmesi `ses_paketi_degisti` yayar, main müzik ve ses yöneticisine
  `paketi_uygula()` dedirtir.
- Seyir müzikleri `tools/muzik_uret.py` (telli tını), efektler `tools/ses_uret.py` (`seyir()`
  son işlemi) ile üretilir; standart dosyaların içeriği değişmedi. music/seyir/*.import elle
  yazıldı (loop_mode=2).
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr gorunum`.

## Paket: P8 Mücadele paketi 2 (2026-12-16)

- 6 yeni mücadele data/challenges.json'da, `mucadele_paketi_2` ürünü; tam sürüm de açar. Eşikler
  `tests/mucadele_olc.gd` koşularıyla seçildi (sonuçlar TASARIM 5c'de). Elenen adaylar: Angola
  (Kongo DC + Namibya saldırısı fazla kolay), Ekvador/Peru (bir yön çok kolay, öteki çok zor),
  Bulgaristan Ateş çemberinde (yapay zekâ hiç büyümüyor), Mısır Büyük krizde (gelir çok oynak).
- Savunma mücadeleleri (Üç cephe) çok oynak: aynı ayarla yapay zekâ ya teslim oluyor ya savaşı kazanıyor.
- Görüntü: `tests/gorsel_mucadele.gd -- <klasör> <önek> tr <mücadele id>`; "paket açık" görüntüsü
  artık o mücadelenin paketini açar.

## Paket: P9 Bayrak atölyesi (2026-12-16)

- Desenler ve ek renkler data/custom_country.json'da (`desenler`, `ek_renkler`); `bayrak_atolyesi`
  ürünü `acar.desen` ve `acar.renk: ["ek_renkler"]` ile açar. Sim tarafı: `HaritaDuzeni.desenler`,
  `desen_acik_mi`, `bayrak_renkleri` (harita rengi hâlâ yalnız 8 temel renk), `bayrak_deseni` (eski
  kayıtlardaki "yon" alanını desen sayar).
- `Bayraklar.ozel(bayrak)` (eski `uc_serit`): 120 × 90, piksel başına 4 örnekle yumuşak kenar.
- Panelin bayrak önizlemesi P6'dan beri satır yüksekliğine uzayıp kare görünüyordu; düzeltildi.
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr bayrak`. Görüntülerde gerçek bir ülkenin
  bayrağına benzeyen renk birleşimleri kullanma.

## Paket: P10 Senaryo paketi 2 (2026-12-16)

- Altın çağ, Kırılgan barış (mevcut alanlarla) ve Devler çağı (yeni `buyuk_gucler` alanı:
  `Senaryo._buyuk_gucler`, güç sıralamasının ilk N ülkesine ordu/hazine çarpanı; `_ordulari_buyut`
  artık isteğe bağlı ülke süzgeci alır). Ürün `senaryo_paketi_2`; tam sürüm de açar.
- Yeni oyundaki kilit yazısı artık senaryoyu açan en dar paketin adını söyler (`Magaza.paketi`).
- 1 yıllık yapay zekâ koşuları hatasız: Devler çağında saldırgan ABD 46 → 87-109 bölge.
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr senaryo`.

## Paket: P11 Kıta seferleri 2 (2026-12-16)

- Sefer tanımında `kita` yerine `ulkeler` (id listesi) olabilir: `Sefer.ulkeleri(dunya, id)`.
  `Oyun._sefer_kitasi` yerine `_sefer_ulkeleri` kümesi; `seferde_mi` kendi ülkeni (OZL) de içeride sayar.
  Zafer seferde "ev sahibi seferde olan bölgeler"le sayılır; yazısı "Seferdeki bölgelerin…".
- Seferler: Akdeniz (19), İpek Yolu (12), Güneydoğu Asya ve Okyanusya (17); ürün `kita_seferleri_2`.
  Okyanusya tek başına yine yok (TASARIM 5e). Malta, Monako, Singapur, Filistin haritada ayrı ülke değil.
- Yeni oyundaki sefer kilit yazısı da açan paketin adını söyler.
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr bolgesel`.

## Paket: P12 Görünüm paketi 2 (2026-12-16)

- Temalar Gün batımı ve Orman (en yakın ülke çifti ΔE ~21-22; Buzul 13,6, Gece 15,5). Ses paketi Bozkır:
  `tools/muzik_uret.py` BOZKIR (`flut` ezgisi, `"pad": "dem"`), `tools/ses_uret.py` `bozkir()`
  (perde 0,93, kısa oda yansımaları). Standart ve Seyir dosyalarının md5'i değişmedi.
  music/bozkir/*.import: Seyir'in dosyalarından uid/path satırları silinerek yazıldı, `--import` doldurdu.
- Ürün `gorunum_paketi_2`; tam sürüm de açar.
- Mağaza: tam sürüm kartı 6 temanın örneklerini tek satıra dizip paneli ekrandan taşırıyordu;
  `_tema_ornekleri` artık HFlowContainer (alt satıra geçer).
- Görüntü: `tests/gorsel_premium.gd -- <klasör> <önek> tr gorunum2`.

## Derinlik yol haritası (TASARIM 14b, 2026-12-16)

Kullanıcı "roadmap şeklinde ayarla, adım adım devam et, soru sorma" dedi (D1-D9). Her aşama ayrı
commit + push; TEST_LISTESI'ne madde, TASARIM'da ✅.

### D1 Birlik tecrübesi

- `sim/tecrube.gd` (Tecrube, durumsuz): balance.json → "tecrube" (`saatlik`, `zafer`, `seviyeler`
  [{ad, esik, carpan}] — seviye adları `ad` alanında ki çeviri aracı toplasın).
- `Birlik.tecrube`; `Oyun._tecrube_ekle` (oyuncunun tümeni Usta/Seçkin olunca `bildirim_gonder`),
  `_zafer_tecrubesi`; `_verilen_hasar`'da `Tecrube.carpan`. Takviyede `Tecrube.takviye_sonrasi`.
- Tümen panelinde ortalama tecrübe satırı (yıldızlar + ad). Görüntü: `gorsel_premium.gd … tecrube`.

### D2 Komutanlar

- `sim/komutanlar.gd` (Komutanlar, `Oyun.komutanlar`), ayar data/commanders.json. Atama tümende durur
  (`Birlik.komutan_id`, kayıtta "komutan"); tümen yok olunca komutan kendiliğinden boşta.
- İlk gün başında `baslangicta_dagit` (`dagitildi` bayrağı; eski kayıtlar da ilk gün komutan alır).
- `_verilen_hasar` sonunda `hasar_carpani` (taraftaki en iyi tek komutan); `_ikmali_isle`'de
  `ikmal_carpanlari` (günde bir tek geçiş). Zafer: `_komutan_zaferi` (bölge alınınca saldıran,
  saldıran tükenince/çekilince savunan).
- Yapay zekâ `yz_gunu_isle(oyun, yonetilenler)` gün başında bütün ülkeler için tek geçiş (ülke başına
  ayrı tarama uzun koşuyu yavaşlatırdı).
- Panel: `Oyun.komutan_durumu` → BirlikPaneli "Komutan" satırı + "Komutan ata/tut" düğmesi →
  `main._komutan_istendi`. Panel 16:9'a sığsın diye düğmeler daraltıldı (DUGME_BOYUTU 180).

### D3 Kukla devlet

- Durum `Diplomasi.kuklalar` (kukla → {efendi, bagimsizlik}); ilişki aynı zamanda ittifaktır
  (`ittifaklar`'a yazılır, böylece savunma, ikmal, yakınlık hazır gelir) ama `ittifak_sayisi`
  sınırı saymaz. `savas_ilan_edilebilir_mi` kuklada false. Ayarlar balance.json → "kukla".
- Barış: `Baris.sart_ozeti(..., kukla)` (tazminat 0, bedel + kukla_bedeli, engel); panelde tazminat
  sekmelerinin sonu "Kukla" = `BarisPaneli.KUKLA_TAZMINATI` (1000) sinyalle gider, main çevirir.
- `Oyun.savas_ilan_et` sonunda efendinin kuklaları da girer; `_barisi_uygula` sonunda kuklalar
  efendinin barışına uyar, sonra `kukla_yap`. YZ "kazanan da doyar"da `kukla_yz_olasilik` zarıyla.
- Ekonomi `_kukla_paylarini_isle`: "kukla" / "kukla_odeme" kalemleri.

### D4 Kayıt yuvaları

- `KayitYoneticisi.yuva_dosyasi(n)` kökü o anki `kayit_dosyasi`'ndan türetir (sınama dosyası da
  sinama_kayit_2.json… olur; gerçek kayda dokunulmaz). `yuvayi_sec`, `yuva_ozeti`. `Ayarlar.kayit_yuvasi`.
- main `_ready`'de yuvayı seçer; ana menüdeki "Yuva N" düğmesi `yuva_degisti` → `main._yuva_degisti`.

### D5 Ülke politikaları

- `sim/politikalar.gd` (Politikalar, `Oyun.politikalar`), seçenekler data/policies.json (gruplar →
  seçenekler; etki alanları asker/gelir/istikrar/tumen_maliyeti/tumen_suresi). Olağan seçenek yazılmaz.
- Bağlantılar: `_gelir_carpani`, `tumen_maliyeti`, `tumen_sirala` (süre), `InsanGucu.sinirlar`,
  `Istikrar.hedef_ayrintisi` ("Politikalar" gerekçesi). YZ `_ulke_dusun` başında `yz_dusun`.
- Arayüz: ButcePaneli başlığında "Politikalar" → `politikalar_istendi` → `main._politika_ozeti` →
  PolitikaPaneli (bütçe ile aynı ortalayıcıda; `Arayuz._butceyi_kapat` ikisini kapatır).

### D6 Altyapı

- `Bolge.altyapi` (0-2), `InsaIsi.Tur.ALTYAPI` (iş adı "Yol"); `Oyun.altyapi_sirala`,
  `sonraki_altyapi_seviyesi`, `altyapi_maliyeti`. Sayılar balance.json → "altyapi".
- Hız: `_yola_cikar` adım adım `YolBulucu.adim_suresi × altyapi_hiz_carpani` toplar (yol seçimi
  A* ile değişmez). İkmal: `ikmalli_mi` sonunda iki adım öteye yollu dost bölge araması.
- YZ `_yz_altyapi_dusun` (`_yz_tahkimat_dusun`'dan sonra). Arayüz: `InsaDugmeleri.yol_durumunu_ayarla`,
  ikincil düğmeler simgesi üstte (`DAR_GENISLIK` 128); `main._insa_istendi("yol")`.

### D7 İstihbarat

- `sim/istihbarat.gd` (Istihbarat, `Oyun.istihbarat`): `aglar` {sahip: {hedef: doluluk 0-1}}, `kur`,
  `dagit`, `gunu_isle`, `gorulen_ulkeler`. `Oyun._casus_aglarini_isle` (gün başı), `casus_agi_degistir`.
- Görünürlük: `_oyuncu_gorunurlugunu_guncelle` dolmuş ağların hedef bölgelerini ekler. Yüklemede ağlar
  `savas_sisi` atamasından önce yüklenir (atama görünürlüğü hesaplar).
- Arayüz: DiplomasiPaneli altında tam genişlikte "Casus ağı kur (100)" / "Casus ağını dağıt" (eylem "casus").

### D8 Yazı boyutu

- `Ayarlar.yazi_buyuk`; `ArayuzTemasi.yazi(boyut)` ve `yazi_ayarla(dugum, boyut)` (yalnızca Label /
  RichTextLabel ölçeklenir; düğmeler sabit). Tema ölçek değişince yeniden kurulur (`_tema_olcegi`).
- Yeni arayüz kodunda `add_theme_font_size_override` yerine `ArayuzTemasi.yazi_ayarla` kullan.
- Ayarlar panelinde "Kapat" başlıktaki × oldu; bütçe panelinde kaynak tablosu ile grafik yan yana
  (panel 16:9'da taşıyordu).

### D9 Günün mücadelesi

- `Mucadele.tanim(id)` "gunluk_YYYY-AA-GG" id'lerini `gunluk_tanim(tarih)` ile üretir (havuz
  challenges.json → "gunluk"; tohum `tarih_tohumu`, FNV-1a). Yeni ölçü "kazanilan" (net bölge kazancı).
- MucadelePaneli en üstte günlük grup ve kart; gösterge ve hedef metinlerine "kazanilan" eklendi.
- D6 dengesi: altyapı `yz_olasilik` 0.03 → 0.01 (uzun koşuda teslim 34'e çıkmıştı; şimdi 25 / 22).

## Paket: modernizasyon (2026-12-22)

Kullanıcı oyunun baştan sona modernleştirilmesini istedi ve kararları bıraktı. **Oyun kuralları, denge
sayıları ve kayıt biçimi değişmedi**; eski sürümün kaydı aynı durumla açılıyor (denendi). Değişen:
harita verisi ve çizimi, bütün arayüz, uygulama simgesi. Önce/sonra görüntüleri: docs/gorsel/modernizasyon/.

### Harita verisi

- `tools/ayrinti_uret.py` → `data/geometry.json`: aynı bölgeler 1:50 milyonluk kaynaktan yeniden kesilir
  (kıyılar, doğal görünen iç sınırlar, göller, nehirler), üçgenlenmiş ve iki ayrıntı düzeyinde yazılır.
  Kurallar buna bağlı değildir. Yeni kaynaklar: `ne_50m_admin_0_countries`, `ne_50m_lakes`.
- `data/regions.json` artık yalnızca bölge bilgisi taşır; kaba çokgenler `tools/ara/kaba_geometri.json`'da.
- Dünya değişirse sıra: `dunya_donustur.py` → `ayrinti_uret.py` → arazi / kabartma / kaynak / ticaret.
- `sim/geometri.gd` (Geometri) dosyayı okur; `Dunya` çokgen ve sınır sorguları için onu kullanır.

### Harita çizimi

- `gorsel/harita_zemini.gd` (HaritaZemini): ağlar hiç değişmez; bölge başına renk, sahip, sis ve vurgu
  küçük bir durum dokusundadır. `rengi_yaz / sahibi_yaz / sisi_yaz / vurguyu_yaz` + `uygula()`.
  Sınırın türünü (ülke / bölge) `sinir.gdshader` iki yandaki sahibe bakarak bulur.
- `sinir_bandi` ve `sinir_cizgisi` gölgelendiricileri kalktı; yerlerine `sinir`, `cerceve`, `nehir`.
- Ölçüm (yazılımla çizen, ekran kartsız makine): bir bölge el değiştirince 89,5 → 5,1 ms; savaş sisi
  32,9 → 1,3 ms; oyunun açılışı 2370 → 838 ms. Telefonda ayrıca ölçülmeli.
- Ülke adlarının mürekkebi altındaki renge göre koyu ya da açık seçilir; bölge adlarının görüneceği
  yakınlık açılışta bir kez hesaplanır.

### Arayüz

- Tasarım dili ve ortak bileşenler: STIL.md (baştan yazıldı). Yeni sınıflar: `Anahtar`, `Surgu`, `ModalYeri`,
  `GenisDugme`, `IstatistikKarosu`, `EylemDugmesi`, `SecenekKarti`, `AyarSatiri`, `YanMenu`, `RenkSeridi`,
  `AltCubuk`, `AltPanel`, `MenuSayfasi`, `OnayPenceresi`, `GuvenliAlan`.
- Oyun içi: ülke kartı solda, tarih ve hız sağda, araçlar sağ kenarda, seçilen şey altta sayfa olarak
  açılır. Ortadaki panel açılınca alt sayfa gizlenir, bildirimler simgeye daralır.
- Menü: `AnaMenu` tam ekran sayfaları üst üste açar (`sayfa_ac` / `sayfa_kapat`). Sayfalar ilk açılışta
  kurulur (`yeni_oyun`, `ayarlar`, `magaza`… birer özellik). Dokundukça dönen düğmelerin yerini yan yana
  seçenekler aldı.
- El kitabı metinleri data/handbook.json'da; denge sayısı değişirse orası da güncellenmeli.
- `OnayPenceresi` Godot'nun onay penceresinin yerine geçti; geri tuşu `aciktakini_kapat()` ile kapatır.
- `--script` ile açılan betikler `Zaman` autoload'ına bağlı sınıfları derleyemez; menü bu yüzden `Arayuz`'a
  değil `GuvenliAlan`'a bağlıdır.
- Ayarlara kare hızı eklendi (`Ayarlar.kare_hizi`, `Engine.max_fps`; varsayılan 60).
- İngilizcede sayılı metinler `Dil.adet` ile yazılır (1 tekildir).
- Uygulama simgesi yeniden çizildi (`tools/simge_uret.py`, Pillow); Android 13+ için tek renkli katman var.

### Düzelen hatalar

- Barış panelinin kapat düğmesini bildirimler örtüyordu; "HÂKİMİ" yazısında â harfi kutu çıkıyordu.
- Bildirimler rehber kartının "Anladım" düğmesini ve mücadele göstergesini örtüyordu; artık onların
  altından başlar (`Arayuz._bildirim_yerini_uygula`).
- Kesilen yazılar: teknoloji kutuları, eylem düğmeleri, teklif kartları, İngilizcede birçok yer.
- Sonuç penceresi zafer şeridinin üstüne açılıyordu; artık şerit geçince açılır.

### Sınama

- Yeni: `tests/sim/geometri_testi.gd`, `tests/sim/menu_testi.gd`; ayar, dil ve kayıt sınamalarına ekler.
- Godot'nun dil sunucusunun gösterdiği bütün betik uyarıları giderildi (25 → 0).
- `tests/bilesen_vitrini.gd` bütün ortak bileşenleri tek görüntüde gösterir. `gorsel_cek`, `gorsel_premium`
  ve `gorsel_mucadele` yeni menüye uyarlandı.

## Paket: özgün birimler ve binalar (2026-12-22)

Kullanıcı "her ülkede kendine özgü birim ve bina olsun" dedi. Kurallar TASARIM 8p'de. Görüntüler:
docs/gorsel/ozgun/.

### Veri

- `data/national.json`: 176 ülke + `OZL` (oyuncunun kendi ülkesi). Ülke başına `birim` (ad, tür, özellik,
  görünüm) ve `bina` (ad, etki, görünüm, başkentte değilse bölge). Elle düzenlenir; sınama ad ve
  görünüşlerin birbirinden farklı, kalıp ve renk adlarının geçerli olduğunu denetler.
- `data/balance.json` → "ozgun": sayılar. Petrol / maden etkisi yalnızca üreten bölgesi olan ülkelerdedir.

### Simülasyon

- `sim/ozgun.gd` (Ozgun): başındaki iki tablo her özelliğin ve etkinin nerede uygulandığını yazar. Durağan
  işlevler birimi, `Oyun.ozgun` örneği binaları yönetir. `deger(ulke, etki)` çok sık sorulur; tablo yalnızca
  `Bolge.sahiplik_surumu` ya da bina seviyesi değişince yeniden kurulur.
- `Birlik.ozgun`, `InsaIsi.ozgun`, `InsaIsi.Tur.OZGUN_BINA` (listenin sonuna eklendi: kayıtta sayı olarak
  durur), `Bolge.ozgun_bina`, `Bolge.ozgun_seviye`. "Tür" yerine `Ozgun.SECIM` verilince özgün birim kurulur
  (`tumen_sirala`, `tumen_maliyeti`, `tumen_suresi`).
- Fiyat ve süreler artık ülkeye göre `Oyun`dan sorulur (`filo_maliyeti`, `insaat_suresi` yeni); arayüz de
  onları gösterir (`main._fiyatlari_guncelle`). Önceden politika süreyi kısaltınca pencere eskisini yazıyordu.
- Düzelen eski hata: düzenlenmiş haritada başkentler boyama sırasına bağlı olduğu için kayıttan sonra
  değişebiliyordu; artık kayıtta `duzen.baskentler` var.

### Modeller

- `gorsel/model_tezgahi.gd` (ModelTezgahi): kutu, silindir, koni, küre… parçalarını köşe renkli tek yüzeye
  ekler. Özgün model bu yüzden tek çizim çağrısıdır.
- Birim: gövde kalıbı + başlık + silah + ek + eşya + renkler (`gorsel/ozgun_birim_modeli.gd`). Bina: kalıp
  işlevi + parametreler (`ozgun_anit / yapi / tesis_modelleri.gd`); kaide, sancak ve boy
  `ozgun_bina_modeli.gd`'de. Yeni kalıp, bu dosyalardan birine `_ad` adlı işlev eklemektir.
- `gorsel/ozgun_modeller.gd` kurulan modelleri saklar. `ModelKatmani` ilk kez görünen modeli karede en çok
  4 ms harcayarak kurar; o sırada birim türünün sıradan modeliyle görünür.

### Arayüz

- `arayuz/ozgun_karti.gd` (OzgunKarti): ülke seçiminde iki, bölge sayfasında bir tane. "Tümen kur"da özgün
  kart ilk sıradadır. `EylemDugmesi` simgesiz de kurulabilir ("Geliştir"). Yeni simge: `anit`.

### Denge

- 5 yıllık YZ koşusu, 1-8. tohumlar: teslim olan ülke öncesinde 22-31 (ortalama 25), sonrasında 12-30
  (ortalama 22); öteki hedefler de tuttu (süre hedefi bu yavaş makinede iki sürümde de tutmuyor).
- İlk hâlinde özgün birimler saldıranları güçlendirip teslimleri artırıyordu (ortalama 27,5; bir koşuda 37).
  Şimdi YZ saldırmadan önce savunan özgün tümenleri gerçek güçleriyle sayıyor
  (`Oyun._savastaki_ulke_dusun`); özgün birimi seçme olasılığı da 0,35'ten 0,25'e indi.
- Simülasyon hızı değişmedi (200 gün, aynı makinede iki sürümde de en iyi 16 sn).

### Sınama

- Yeni: `tests/sim/ozgun_testi.gd` (27 sınama; hepsiyle birlikte 421). Gelir ve petrol sınamaları bina
  katkısını hesaba katar; uzun koşu raporunda özgün tümen ve bina satırları var. `bilesen_vitrini.gd`'ye
  OzgunKarti eklendi.
- Önceki sürümün kaydı açılıp oynatıldı: bölge, tümen ve hazineler aynı; o kayıtta özgün birim kurulup bina
  geliştirilebiliyor.

## Kararlar

- 2026-12-22: Bölgeler 1:50 milyonluk haritadan yeniden **üretilmedi**; kurallar kaba haritadan gelmeye
  devam ediyor, yalnızca görünüş ayrıntılandı. Yeniden üretilseydi kimlikler, komşuluklar ve denge
  değişir, eski kayıtlar açılmazdı.
- 2026-12-22: Hedef Android sürümü elle yazılmadı: Godot 4.7.2'nin varsayılanı (API 36) Google Play'in
  istediğiyle aynı.
- 2026-10-07: Yapay zekânın "yalnızca kendi komşuluğunu bilmesi" savaş sisi seçeneğinden
  bağımsız uygulandı: seçenek oyuncunun ne gördüğünü belirler; yapay zekânın kararlarını
  oyuncunun ayarına bağlamak iki farklı oyun dengesi demek olurdu.

- 2026-10-06: Bölge sayısı ayarları `data/balance.json` yerine `tools/bolge_ayarlari.json`'da:
  oyun bunları okumaz, yalnızca dönüştürücü okur (CLAUDE.md: "oyun kaynak dosyaları okumaz").
- 2026-10-06: İstenen gruplar (büyük 25-40, orta 9-15, küçük 3-6) ile toplam 800-1100'ü
  aynı anda tutan katsayılar arandı; sabit −0,5, alan 0,27, nüfus 0,32 seçildi. Bu kalıpta
  pozitif sabitle gruplar tutunca toplam ~1150'ye çıkıyordu; negatif sabit küçük ülkeleri
  1'de sınırlayarak toplamı indiriyor.
- 2026-10-06: Fabrika maliyeti değişmedi: fabrika bölgeye sabit bir sanayi (+2) ekler, ülkenin
  toplam gelirine göre değeri bölge sayısından bağımsızdır. Tahkimat ise bölge başınadır ve
  bir ülkeyi savunmak artık ~2 kat bölge tahkim etmeyi gerektirdiği için yarıya indi.

- 2026-10-06: Kullanıcı yeni sayıların `data/denge.json`'a yazılmasını istedi; ama projenin
  denge dosyası zaten `data/balance.json` (CLAUDE.md: data/ altındaki dosyalar İngilizce
  adlı; 2026-10-04 kararıyla aynı gerekçe). Yeni sayılar `balance.json`'a `birlik_turleri`,
  `teknoloji`, `tahkimat` bölümleri ve `ordu`/`yapay_zeka` altına eklendi; ayrı bir dosya
  açılmadı. Eski `ekonomi.tumen_maliyeti/tumen_suresi_saat/bakim_birim_maliyeti` kaldırıldı,
  yerlerini türe göre fiyat/süre/bakım aldı.
- 2026-10-06: Karışık yığında üstünlük bonusu, karşı tarafın gücünün o türdeki payıyla
  orantılı uygulanır (ör. yarısı piyade olan yığına zırhlı +%25). Hasar, alan tarafa
  güçleriyle orantılı dağıtılır; yığın en yavaş türünün hızıyla yürür.
- 2026-10-06: Tahkimat bitince `bolge_sahipligi_degisti` yerine yeni `tahkimat_degisti`
  sinyali yayılır; yalnızca harita üst katmanı yeniden çizilir (sahiplik sinyali bütün
  dolgu ağını yeniden kuruyordu, YZ sık tahkimat yaptığı için gereksiz yük olurdu).
- 2026-10-06: Savunma teknolojisi alınan hasarı böler (savunma_carpani); Silah verilen
  hasarı çarpar. Lojistik yürüyüş süresini böler ve denizden saldırı cezasını seviye başına
  0,1 azaltır.
- 2026-10-04: Deniz yolu uzaklık sınırı 220 harita birimi, bölge başına en yakın 3 olarak
  uygulandı (kullanıcının verdiği sayılar). Bir kenar, iki ucundan BİRİNİN en yakın 3'üne
  giriyorsa tutulur (simetrik ve her bölge için "yeterli" olacak şekilde) — bu yüzden bir
  bölgenin toplam deniz yolu sayısı 3'ü geçebilir.
- 2026-10-04: Dünya bağlantısı tamamlama adımı, ayrık kalan her kümeyi en büyük kümeye en
  yakın kıyı-kıyı çiftiyle bağlıyor; 220 birim sınırı bu ek bağlantıya uygulanmıyor (amaç
  "hiçbir ada ulaşılamaz kalmasın" garantisi).
- 2026-10-04: Tüm oturum boyunca, görev kapsamı ve kurallar kullanıcının verdiği uzun
  talimat metninden geliyor (A-J aşamaları, self-test kurulumu, commit/push disiplini).
  Belirsiz noktalarda en sade seçenek seçiliyor ve buraya not düşülüyor.
- 2026-10-04: Denge dosyasının adı `data/balance.json` olarak kaldı (kullanıcının talimatı
  "data/denge.json" diyordu, ama CLAUDE.md'nin kendi kuralı "data/ altındaki dosyalar
  İngilizce adlıdır" diyor ve dosya zaten balance.json olarak kurulu; gereksiz bir yeniden
  adlandırma yapılmadı).
- 2026-10-04: Başlangıç ordusu tümen sayısı formülü: `(sqrt(nüfus/2000000) +
  sqrt(gsyh_milyon_dolar/50000)) / 2`, 1-24 arasına sınırlı. Kaba bir ilk tahmindir;
  TASARIM.md'nin H) DENGE aşamasında uzun koşu sınamasıyla ayarlanacak.
- 2026-10-04: Tümen kutuları, bölge sınırları/adlarıyla aynı yakınlık eşiğinde (yakınlık
  > 1,7) görünür. İlk sürümde her zaman açıktı; dünya görünümünde yüzlerce kutu üst üste
  bindiği ekran görüntüsüyle görüldü, aynı eşik koda eklendi.
- 2026-10-04: Deniz yolu süresi `48 + uzaklık * 1,5` saat (taban + mesafeye bağlı). Yalnızca
  mesafeyle orantılı bir çarpan (ör. mesafe * 1,5) kısa boğazları (ör. Cebelitarık ~1-2
  birim) kara komşuluğundan (24 saat) HIZLI yapardı; "belirgin yavaş" isteğini karşılamak
  için bir taban süre eklendi. Sayılar kaba bir ilk tahmin, H) DENGE'de ayarlanacak.
- 2026-10-04: Oyun.birlikleri_yurut/saat_ilerledi, Zaman autoload'ına DOĞRUDAN bağlanmaz;
  çağıran (main.gd) güncel saati parametre olarak verir. Zaman'ın zaten kendi testinde
  (zaman_testi.gd) aynı sebeple autoload'sız örneklendiği görülmüştü; Oyun için de aynı
  deseni sürdürmek, --script sınama çalıştırıcısında autoload'ların kullanılabilir olup
  olmadığına güvenmeden sınanabilmesini sağlıyor.
- 2026-10-04: Savaş henüz yokken hareket, yalnızca kaynak ve hedef bölge aynı ülkeye aitse
  kabul edilir (Oyun.birlikleri_yurut içinde). Savaş eklenince ("savaşta olduğun ülkenin
  toprağına girebilirsin") bu denetim gevşetilecek.
- 2026-10-05: "Yalnızca kara ya da deniz yoluyla ulaşabildiğin ülkelere" savaş ilanı,
  DOĞRUDAN komşuluk olarak yorumlandı (Dunya.ulkeler_komsu_mu), tam dünya bağlantısı
  değil. Gerekçe: dünya zaten kara+deniz birleşimiyle tek parça (A aşamasında garanti
  edildi), yani "ulaşabilirlik" her ülkeye her ülkeden teknik olarak doğru olurdu —
  bu da kısıtlamayı anlamsızlaştırırdı. "Savaşta olmadığın toprağa giremezsin" kuralıyla
  birlikte okununca, asıl kısıtın "üçüncü bir ülkeden geçmeden ulaşabildiğin" (yani
  doğrudan komşu) ülkeler olduğu daha tutarlı.
- 2026-10-05: Savaş ilanı arayüzü, ayrı bir "ülke paneli" yerine mevcut bölge paneline
  eklendi (zaten ülke bilgisi gösteriyordu). G) ARAYÜZ aşamasında "bağlama göre değişen
  panel" ile resmîleştirilecek; şimdilik gereksiz bir UI bileşeni tekrarından kaçınıldı.
- 2026-10-05: Ana menüdeki "Ayarlar" yalnızca "Kaydı sil" içeriyor. Kullanıcının talimatı
  "Ayarlar" demişti ama projede ses/grafik gibi ayarlanabilecek başka bir sistem yok;
  tek anlamlı ayar zaten var olan tekil kayıt yuvasını yönetmek. Gereksiz yer tutucu
  seçenekler eklenmedi.
- 2026-10-05: AnaMenu, `KayitYoneticisi.sil()`'i main.gd üzerinden değil doğrudan kendi
  içinde çağırıyor (CLAUDE.md'nin "arayuz oyun durumunu doğrudan değiştirmez" kuralına
  rağmen). Gerekçe: KayitYoneticisi salt dosya G/Ç'si yapan bir yardımcı, aktif `Oyun`/
  `Dunya` nesnelerini değiştirmiyor; kural, SİMÜLASYON DURUMUNUN arayüzden mutasyona
  uğramasını önlemeyi hedefliyor, dosya sistemini değil. main.gd zaten aynı sınıfın
  `yukle()`/`kaydet()` fonksiyonlarını doğrudan çağırıyordu, aynı emsal sürdürüldü.

## Bilinen sorunlar

- `--quit-after 120` çıkışında arada bir "1 resources still in use at exit" (res://music/menu.wav)
  çıkıyor; P5'ten önceki koda dönünce de görülüyor, zamanlamaya bağlı. Oyunu etkilemiyor.
