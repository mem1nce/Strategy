# Elle test listesi

Her madde "şunu yap → şunu görmelisin" biçimindedir. Beklenen sonucu görmezsen maddenin
numarasını, ne yaptığını ve ne gördüğünü not al.

Bilgisayarda fare parmak yerine geçer: tıklama = dokunma, basılı tutup sürükleme =
kaydırma, tekerlek = yakınlaştırma.

## Oyunu açmak (3 adım)

1. Godot 4.7.2'yi aç, proje listesinden **Yerküre**'yi seç. Liste boşsa **İçe Aktar**'a
   bas ve `Documents\yeni-oyun-projesi\project.godot` dosyasını göster.
2. Düzenleyici açılınca sağ üstteki **▶ (Projeyi Çalıştır)** düğmesine ya da **F5**'e bas.
3. 1280 × 720 bir pencere açılır ve ana menü görünür. Kapatmak için pencereyi kapat ya da
   düzenleyicide **■ (Durdur)**'a bas.

## Maddeler

1. **Ana menü** — Oyunu aç → arkada yavaşça kayan harita, solda altın renkli "YERKÜRE", altında Yeni
   oyun, Mücadeleler, Nasıl oynanır, Ayarlar; sağ altta günün mücadelesi, Başarımlar ve Mağaza
   görünmeli. Kaydın varsa başlığın altında kayıt kartı çıkmalı: üç kayıt sekmesi, ülkenin bayrağı ve
   adı, tarih ve altın "Devam et". Hiç kaydın yoksa kart görünmemeli, "Yeni oyun" altın olmalı. Her
   düğme tam ekran bir sayfa açmalı; sol üstteki ok geri döndürmeli.

2. **Yeni oyun (kayıt varken)** — Dolu bir kayıt seçiliyken Yeni oyun → "Başla" → "Seçili kayıttaki
   oyun silinip…" sorusu çıkmalı. "Vazgeç" (ya da pencerenin dışına dokunmak) hiçbir şey yapmamalı.
   "Sil ve başla"ya basınca menü kapanmalı ve haritada bir ülkeye dokununca altta bilgisi açılmalı.

3. **Ülke seçimi** — Sol üstte "ÜLKENİ SEÇ" varken bir ülkeye dokun → altta ülkenin bayrağı, adı,
   nüfus / sanayi / ordu çubukları, sarı yıldızlı bonusu ve altın "Bu ülkeyle oyna" görünmeli; hepsi
   **ekranın içinde** olmalı. "Bu ülkeyle oyna"ya basınca kamera ülkeye kaymalı, ülke altın çerçeve
   almalı, üstte ülke kartı ve zaman düğmeleri, sol ve sağ kenarda düğmeler çıkmalı.

4. **Birlik yürütme** — Kendi ülkende üstünde sayılı kutu (tümen) olan bir bölgeye tıkla →
   altta "Ordu" sekmesi açık bir sayfa çıkmalı: türlere göre tümen sayısı, toplam güç, tecrübe, komutan.
   Sonra komşu kendi bölgene dokun → iki bölge arasında sarı yol çizgisi çıkmalı. Oynat düğmesine bas;
   kart hedef bölgeye geçmeli. "Bölge" sekmesi aynı bölgenin bilgisini ve inşa düğmelerini göstermeli.
   Süre bölgeler arasındaki uzaklığa bağlıdır (en az 8, en çok 48 oyun saati): Hollanda'da
   iki komşu bölge arası, Rusya'da ya da Kanada'da iki komşu bölge arasından belirgin kısa sürmeli.

5. **Yarısını ayırma** — İki ya da daha fazla tümenli bir bölgenin kartını aç, "Yarısını
   ayır"a bas → karttaki tümen sayısı yarıya inmeli (tek tümense güç ikiye bölünmeli).
   Sonra bir hedefe tıkla → yalnızca ayrılan kısım yürümeli, kalanı yerinde durmalı.

6. **Deniz yolu** — Kıyıdaki bir bölgendeki tümeni, denizin karşısındaki kendi
   bölgene (ya da komşusu olmayan uzak bir kıyı bölgene) gönder → emir kabul edilmeli;
   varış, kara komşusuna gitmekten belirgin daha uzun sürmeli (48 saatten fazla).

7. **Savaş ilanı** — Komşu bir ülkenin bölgesine tıkla → panelde "Savaş ilan et" düğmesi
   olmalı. Bas, çıkan soruda kırmızı "Savaş ilan et" → o ülke haritada kırmızı çerçeveyle işaretlenmeli.
   Komşu olmayan bir ülkenin bölgesinde bu düğme görünmemeli.

8. **Muharebe** — Savaştığın ülkenin tümenli bir bölgesine kendi tümenlerini yürüt →
   varınca bölgede kırmızı bir daire (muharebe işareti) çıkmalı ve iki tarafın gücü saat
   saat azalmalı; zayıf taraf geri çekilmeli ya da yok olmalı.

9. **İşgal** — Savaştığın ülkenin boş (tümensiz) bir bölgesine yürü ya da muharebeyi kazan
   → bölge senin rengine dönmeli, turuncu "yeni işgal" çerçevesi almalı ve sağ üstte bölge
   kazanıldı bildirimi çıkmalı.

10. **Teslim** — Küçük bir komşunun başkentini ve bölgelerinin yarısından fazlasını al →
    o ülke teslim olmalı: kalan bütün bölgeleri sana geçmeli, tümenleri haritadan silinmeli.

11. **Barış teklifi** — Savaştığın ülkenin bir bölgesine tıkla → panelde "Savaş ilan et"
    yerine "Barış teklif et" görünmeli. Karşı taraf senden zayıfsa ya da savaş 180 günden
    uzun sürdüyse kabul etmeli (kırmızı çerçeve kalkmalı); güçlü bir rakip erken teklifi
    reddetmeli (savaş sürmeli).

12. **Üretim kuyruğu** — Kendi bölgende "Fabrika"ya bas → hazine düşmeli, ülke kartının altında
    "Fabrika · 30 gün" yazmalı ve gün azalmalı; ikinci bir iş eklersen "+1 sırada". "Ordu YZ"yi açıp birkaç
    gün ilerletince senin ülken de kendi kendine iş sıralamalı.

13. **Bildirimler** — Bir bölge kazan, bir bölge kaybet ya da bir üretim işini bitir → sağ
    üstte üst çubuğun altında bir kart çıkmalı. Karta tıklayınca kart kapanmalı ve kamera
    ilgili bölgeye kaymalı. Dörtten fazla bildirim gelirse en eskisi kaybolmalı.

14. **"Ordu YZ" ve hız düğmeleri** — Sağ kenarda en alttaki "Ordu YZ"ye bas → düğme altın (açık)
    olmalı; oyun akarken senin ülken de kendi kendine tümen/fabrika kurmalı, savaştaysa saldırmalı.
    Tekrar basınca kapanmalı. Sağ üstteki oynat düğmesi zamanı başlatıp durdurmalı; 1×, 2×, 3×'te
    bir oyun günü yaklaşık 12, 4 ve 1 saniye sürmeli, seçili hız altın görünmeli. Ülke seçilmeden
    önce bu düğmeler görünmemeli.

15. **Kapatıp kayıttan devam** — Ülke seç, birkaç gün oynat (savaş, hareket emri olsun),
    tarihi ve hazineyi not et, pencereyi kapat. Oyunu yeniden aç → "Devam et" etkin olmalı;
    basınca aynı ülke, tarih, hazine, bölgeler, tümenler ve savaşlarla devam etmeli. "Ordu
    YZ" açık bıraktıysan açık gelmeli.

16. **Tümen türü seçimi** — Kendi bölgende "Tümen kur"a bas → ortada "Hangi tümeni kuralım?"
    penceresi açılmalı, arkası kararmalı: Piyade (40, 4 gün, Yener: Topçu), Zırhlı (90, 7 gün, Yener:
    Piyade), Topçu (60, 5 gün, Yener: Zırhlı), Hava kanadı (150, 8 gün). Zırhlı'ya bas → pencere
    kapanmalı, hazine 90 düşmeli, üstte kısa bir ileti çıkmalı, ülke kartının altında "Zırhlı · 7 gün"
    yazmalı. × ya da pencerenin dışına dokunmak hiçbir şey sıralamamalı.

17. **Haritada tür işaretleri** — Kendi ülkene yakınlaş → tümen kartlarında bayrak, türlerin
    simgeleri (piyade, zırhlı, topçu) ve tümen sayısı görünmeli. Zengin bir ülkede (ABD, Almanya) zırhlı
    ve topçu, yoksul bir ülkede (ör. Çad, Nijer) piyade daha çok olmalı.

18. **Üstünlük üçgeni ve hız** — Savaşta, aynı güçte zırhlı ağırlıklı bir yığınla düşmanın
    piyade ağırlıklı yığınına saldır → senin tarafın belirgin daha az kayıp vermeli. Bir
    zırhlı tümeni ve bir piyadeyi aynı anda komşu bölgeye yürüt → zırhlı daha önce varmalı;
    zırhlı ile topçuyu birlikte yürütürsen yığın topçunun (en yavaşın) hızıyla gitmeli.

19. **Teknoloji paneli** — Sağ kenarda "Teknoloji"ye bas → alt sayfa gizlenmeli, ortada 4 satır
    (Sanayi, Silah, Savunma, Lojistik) × 3 kutu açılmalı; her kutuda seviye, ne verdiği (ör. "Gelir
    +%10"), fiyat ve gün yazmalı. Bir 1. seviye kutusuna bas → hazine 150 düşmeli, başlığın yanında
    "… araştırılıyor, 30 gün kaldı", kutuda altın kenar ve ilerleme çubuğu olmalı, diğer kutular
    basılamamalı. ×, "Teknoloji"ye tekrar basmak ya da haritaya dokunmak paneli kapatmalı. "Sıralama"
    açılınca teknoloji paneli kapanmalı (ikisi üst üste binmemeli).

20. **Araştırma bitince** — 3x hızda araştırmayı bekle (30 gün) → sağ üstte "Araştırma
    tamamlandı: Sanayi 1 (Gelir +%10)." bildirimi çıkmalı; panelde o kutu yeşil ve onay işaretli
    olmalı ve 2. seviye basılabilir hâle gelmeli. Sanayi'den sonra günlük hazine artışı
    biraz büyümeli.

21. **Tahkimat** — Kendi bölgende "Tahkimat" düğmesine (altında "0/3" ve 40) bas → hazine 40 düşmeli,
    düğmedeki fiyat 80 olmalı (kuyruktaki iş sayılır). 10 gün sonra haritada
    bölge adının solunda gri kule ve içinde "1" görünmeli. Üç seviye sıralayınca düğme
    "Tam" yazıp soluklaşmalı. Başka bir ülkenin tahkimatlı bölgesine dokununca panelde
    "Tahkimat n/3" karosu olmalı. Tahkimatlı bir bölge el değiştirince seviyesi bir düşmeli.

22. **Eski kayıt** — Bölgeler yeniden üretilmeden önce kaydedilmiş bir oyunun varsa oyunu aç → kayıt
    kartında kırmızımsı "Eski sürüm; bu kayıt açılamaz." yazmalı, "Devam et" soluk (basılamaz) olmalı.
    Yeni oyun → "Başla" → onay sormadan yeni oyun başlamalı. Oyun hiçbir adımda çökmemeli.

23. **Nasıl oynanır ve geniş ekran** — Ana menü → "Nasıl oynanır" → solda on konu, sağda seçili
    konunun kısa maddeleri olmalı; konuya dokununca sağ taraf değişmeli. Pencereyi genişletip (ör.
    2400 × 1080 gibi geniş, telefona benzer oran) ve daraltıp (16:9) menülere, üst çubuğa, alt sayfaya ve
    teknoloji paneline bak → hiçbir düğme ekran dışına taşmamalı.

24. **Yeni bölgeler** — Haritayı uzaktan aç → yalnızca ülkeler, ülke sınırları ve ülke adları
    görünmeli (bölge sınırı, kutu yok). Avrupa'ya yavaşça yakınlaş → önce ince bölge sınırları
    ve adlar, biraz daha yakında tümen kutuları belirmeli; adlar ve kutular üst üste binmemeli.
    Benelüks, Lübnan-İsrail ve Kore gibi sık yerlerde kutu yerinden kaydıysa bölgesine ince
    siyah bir çizgiyle bağlı olmalı.

25. **Bölge sayıları ve adları** — Türkiye'yi seç → 10 bölge olmalı: Ankara, İstanbul, İzmir,
    Antalya, Tarsus, Gaziantep, Diyarbakır, Van, Trabzon, Samsun. Rusya, ABD, Çin, Kanada,
    Brezilya, Hindistan ve Avustralya'da 25 ile 40 arası, Hollanda ve Portekiz'de 3 bölge
    görmelisin. Sibirya ve Avustralya'nın içi de birkaç bölgeye bölünmüş olmalı.

26. **Savaş sisi** — Ana menü → Yeni oyun → altta "Savaş sisi" anahtarı açık gelmeli (satırın
    herhangi bir yerine dokunmak çevirmeli). Açık bırakıp Türkiye ile başla, Orta Doğu'ya yakınlaş → İran'ın ve
    Irak'ın içerideki bölgeleri biraz daha koyu olmalı, oralarda tümen kutusu görünmemeli;
    sınırdaki komşu bölgelerin kutuları görünmeli. Koyu bir bölgeye dokun → panelde
    "Birlikler: bilinmiyor" karosu olmalı. Bir tümeni İran içine yürüt → yürürken ve vardığında
    çevresi aydınlanmalı.

27. **Sis kapalı** — Yeni oyunda "Savaş sisi" anahtarını kapat → hiçbir bölge koyu olmamalı, her
    yerde tümenler görünmeli, panelde "Birlikler: 2 · güç 200" gibi sayı yazmalı.

28. **Kayan tümen ve muharebe** — Bir tümeni uzak bir bölgeye yürüt ve 1x hızda izle → kutu
    yol çizgisi boyunca kayarak ilerlemeli (sıçramamalı). Bir muharebe başlayınca kırmızı
    daire hafifçe atmalı, altında iki renkli küçük bir güç çubuğu olmalı. Bir bölge ele
    geçirince bölge kısa bir beyaz parlamayla yeni rengine dönmeli. 3x hızda tümenler
    kaymamalı (eskisi gibi bölgede durup varınca geçmeli).

29. **Panel ve düğme tepkileri** — Teknoloji, Sıralama ve "Tümen kur" panelleri solarak açılıp
    kapanmalı; bir düğmeye basılı tutunca hafifçe küçülmeli. Yeni bildirim sağdan kayarak
    gelmeli. Bir düşman ülke teslim olunca ekranın ortasından "… TESLİM OLDU" şeridi geçmeli.

30. **Sesler** — Düğmelere basınca kısa bir tık; tümen/fabrika/araştırma sıralayınca onay,
    hazine yetmeyince hata sesi; yürüyüş emri, savaş ilanı, muharebe başlangıcı, bölge ele
    geçirme, üretim bitti, zafer ve kaybetmede ayrı kısa sesler duyulmalı. Başka ülkeler
    arasındaki olaylar ses çıkarmamalı. 3x hızda sesler üst üste binip gürültü yapmamalı.

31. **Ayarlar** — Ana menü → Ayarlar: solda Görüntü, Ses, Oyun, Hakkında. Görüntü → "Animasyonlar"
    anahtarını kapat → tümenler kaymamalı, paneller anında açılmalı. "Kare hızı" 30 → harita kaydırırken
    biraz daha kesik, 60 → akıcı olmalı. Ses → sürgüyü parmakla kaydır (yanında yüzde değişmeli);
    "Sessiz"i aç → hiç ses çıkmamalı. Oyunu kapatıp aç → ayarlar aynı kalmalı.

32. **Ülke bonusu** — Ülke seçerken bir bölgeye dokun → altta sarı yıldızlı bonus satırı
    olmalı (ör. Fransa "Verimli tarım toprakları: bakım %15 ucuz", Rusya "En geniş topraklar:
    kendi toprağında savunma +%15"). Hindistan ile başla → "Tümen kur"da piyade fiyatı 34
    olmalı (40 değil). Çin ile başla → "Fabrika" düğmesinde 425 yazmalı. Almanya ile başla →
    Teknoloji panelinde 1. seviyeler 26 gün yazmalı (30 değil).

33. **Android (telefonda)** — ANDROID_KURULUM.md'deki adımlarla APK'yı yükle. Uygulama yatay ve
    tam ekran açılmalı; simgesi altın halkalı yerküre olmalı (Android 13+ "temalı simgeler" açıkken tek
    renk). Bir panel açıkken geri tuşu paneli kapatmalı; panel yokken "Ana menüye dönülsün mü?" sormalı,
    "Menüye dön" deyince ana menü
    "Devam et" etkin gelmeli. Ana menüde geri tuşu uygulamadan çıkmalı. Oyun akarken telefonu
    ana ekrana al ve geri dön → oyun durmuş olmalı, kaldığı yerden devam etmeli. Zaman akarken
    ekran kendiliğinden kararmamalı; durdurunca normal süresinde kararmalı. Çentikli
    telefonda üst çubuk ve paneller çentiğe girmemeli.

34. **Harita görünümü** — Kıyılar gerçeğe yakın ve ayrıntılı olmalı (Ege adaları, Norveç fiyortları,
    Büyük Göller ayrı ayrı görünmeli). Deniz kıyıya yakın yerlerde açık, açıkta koyu olmalı; oyun akarken
    çok hafif dalgalanmalı (durunca durmalı). Karada dağlar gölgeli görünmeli. Ülke adları büyük harf ve
    eğik olabilir; açık renkli ülkede koyu, koyu renkli ülkede açık yazılmalı. Oyuncunun ülkesinde ince
    altın çerçeve olmalı. Bir bölgeye dokun → içi parlamalı, kenarı beyaz olmalı. Çok yakınlaşınca bile
    kaydırma akıcı kalmalı.

35. **Harita modları** — Ülkeni seçtikten sonra sol kenarda dört düğme çıkmalı: Siyasi, Diplomasi,
    Ekonomi, Ticaret. Diplomasi: sen yeşil, savaştığın ülke kırmızı, diğerleri gri; bir ülkeye savaş ilan
    et → hemen kırmızıya dönmeli. Ekonomi: bölgeler koyudan altına doğru renklenmeli. Siyasi dışındaki
    modlarda düğmelerin yanında renklerin anlamını yazan küçük bir kart olmalı.

36. **Tümen kartları ve işaretler** — Yakınlaşınca her tümenli bölgede bayraklı bir kart
    görünmeli (tür simgeleri, sayı, altta yeşil güç çubuğu). Kendi tümenlerine dokun → kartın
    çevresinde altın halka olmalı. Yürüt → kaynaktan hedefe ok uçlu, kesikli bir yol çizilmeli,
    oyun akarken kesikler hedefe doğru akmalı. Muharebede kırmızı çapraz kılıç rozeti ve iki
    renkli çubuk çıkmalı. Tahkimat kur → bölge adının solunda kale simgesi ve seviyesi; fabrika
    kur → sağında fabrika simgesi.

37. **Oyun içi yerleşim** — Üstte solda ülke kartı (bayrak, bölge ve tümen sayısı; hazine, petrol,
    maden, istikrar, asker), üstte sağda tarih ve hız düğmeleri; solda harita modları ve gazete; sağda
    Görevler, Sıralama, Teknoloji, Ticaret, Ordu YZ. Bir bölgeye dokun → altta sayfa açılmalı, × ile
    kapanmalı. Sağdaki bir düğmeye bas → ortada panel açılmalı, alt sayfa gizlenmeli, sağdaki bildirim
    kartları yalnızca simgeye daralmalı. Hiçbir panel ekrandan taşmamalı (16:9 ve geniş telefon).

38. **Grafik ve lisanslar** — Ayarlar → Görüntü → Grafik: "Düşük" → dalga, kabartma ve kâğıt dokusu
    kalkmalı (harita düz renkli). Ayarlar → Hakkında → Natural Earth, flag-icons (MIT), Cinzel ve Inter
    (OFL) metinleri okunmalı, parmakla kaydırılabilmeli.

39. **Bütçe** — Ülkeni seç, sol üstteki ülke kartına dokun → ortada "Bütçe" paneli açılmalı:
    solda gelirler (Sanayi, Ticaret, Kaynak ihracatı, Geçiş ücretleri, Savaş tazminatı), sağda
    giderler (Ordu bakımı, Kaynak ithalatı, Borç faizi, Ödenen tazminat), altta günlük net,
    borç / limit çubuğu, petrol-maden tablosu (üretim, tüketim, fiyat okuyla) ve hazine grafiği.
    Panel sağdaki bildirimlerin ve sol üstteki kartın altına binmemeli. Kartın altında petrol
    ve maden dengesi artıysa yeşil, eksiyse kırmızı yazmalı.

40. **Terhis ve iflas** — Kendi tümenine dokun → kırmızı "Terhis et" → soru; onaylayınca
    tümen kalkmalı, günlük bakım azalmalı. (İflas için çok tümen kurup bekle: borç limiti
    aşılınca "İflas ettin" bildirimi gelmeli, inşaat durmalı.)

41. **Ticaret paneli** — Sağ kenardaki "Ticaret" düğmesine bas → panel açılmalı, başlıkta
    "Kapasite 2/5" gibi rozet olmalı. Anlaşmalar: ortağın bayrağı, günlük değer, "Rota ≈ … km",
    geçtiği geçitler ve kırmızı "Bitir". Adaylar: "Teklif et"e bas → kabul edilirse "… ile
    ticaret anlaşması yapıldı", edilmezse "… reddetti" bildirimi. Ambargolar sekmesi
    uygulananları göstermeli.

42. **Gelen teklif** — Oyunu biraz akıt → sağda bayraklı, "Ticaret +0,8/gün" yazan bir teklif kartı
    gelmeli (aynı anda en çok 2); çarpı reddeder, yeşil onay işareti kabul eder. Kabul → anlaşma Ticaret
    panelinde görünmeli. Reddet → kart kapanmalı ve o ülke uzun süre yeniden teklif etmemeli.

43. **Diplomasi panelinde ticaret** — Yabancı bir bölgeye dokun → "Diplomasi" → "Ticaret anlaşması teklif et" (anlaşma
    varsa kırmızı "Anlaşmayı bitir") ve "Ambargo uygula" düğmeleri olmalı. Ambargo uygula →
    o ülkeyle anlaşma bitmeli, düğme "Ambargo kaldır"a dönmeli, teklif düğmesi kaybolmalı.

44. **Liman** — Kendi kıyı bölgene dokun → "Liman" düğmesi (altında "2/3" ve fiyatı) olmalı, iç
    bölgede olmamalı. Bas → ülke kartının altında "Liman · 20 gün" görünmeli; bitince seviye artmalı.

45. **Ticaret haritası** — Sol kenardaki dördüncü (⇄) düğme → ülke renkleri soluklaşmalı,
    rotalar çizilmeli (senin rotaların altın ve kalın), limanlarda çapa ve seviye, geçitlerde
    halka ve bayrak, petrol/maden simgeleri olmalı. Oyun akarken küçük gemi ve kamyonlar
    rotalarda gidip gelmeli, durunca durmalı. Ayarlar → "Grafik: Düşük" → araçlar kaybolmalı.
    Siyasi moda dönünce yalnızca kendi rotaların ince ve soluk görünmeli.

46. **Geçit paneli** — Ticaret modunda İstanbul Boğazı'nın halkasına dokun → altta "İstanbul
    Boğazı · Açık" paneli: kontrol eden Türkiye, Karadeniz – Akdeniz, geçen rota sayısı ve
    günlük geçiş ücreti. Başka bir bölgeye dokununca kapanmalı.

47. **Savaş ve geçit** — Türkiye olarak Rusya'yla savaşa gir (ya da Rusya'yla savaştaki bir
    ülkeyi seç) → ertesi gün Ticaret modunda Rusya rotaları İstanbul Boğazı'ndan geçmemeli.

48. **Olaylar ve tazminat** — Uzun oynayınca yılda bir kadar "Petrol krizi", "Küresel
    durgunluk", "Geçit kazası" gibi bildirim kartları gelmeli. Bir savaşı daha çok bölge alarak
    bitir → "Tazminat: … sana ödeyecek" bildirimi ve bütçede "Savaş tazminatı" geliri.

49. **Sıralama: Ekonomi** — "Sıralama" → "Ekonomi" sekmesi → günlük gelire göre ilk 10 ülke,
    yanında ⇄ simgesiyle ticaret geliri; senin satırın altın çerçeveli.

50. **Diplomasi paneli** — Yabancı bir bölgeye dokun → altta "Diplomasi" düğmesi (ticaret ve
    ambargo düğmeleri artık burada). Bas → ortada ülkenin paneli: rozetler (Tarafsız / Ticaret
    ortağı / Müttefik / Pakt · N gün / Ambargo / Savaşta), "Sana yakınlığı" çubuğu ve
    gerekçeleri (ör. "Ticaret anlaşması +25"), müttefikleri ve dört düğme.

51. **Pakt** — Yakınlığı +15 ve üstü bir ülkeye "Saldırmazlık paktı teklif et" → kabul edilmeli,
    rozet "Saldırmazlık paktı · 365 gün" olmalı; o ülkenin bölgesinde "Savaş ilan et" düğmesi
    görünmemeli. Yakınlığı düşük ülke reddetmeli ("… reddetti (yakınlık +0)").

52. **İttifak** — Yakınlığı +50 ve üstü bir ülkeyle (ör. ticaret ortağı ve ortak düşman)
    "İttifak teklif et" → kabul. Diplomasi haritasında müttefik mavi, paktlı ülke açık mavi
    olmalı. Bir ülke müttefikine saldırınca "Müttefikin … saldırıya uğradı: sen de … ile
    savaştasın" bildirimi gelmeli. "İttifaktan çık" (kırmızı) ittifakı bozmalı.

53. **Diplomasi teklifi** — Oyunu akıt → bazen "Saldırmazlık paktı" ya da "İttifak" yazan bayraklı
    teklif kartı gelmeli.

54. **Filo kurma** — Limanı olan kendi kıyı bölgene dokun → "Tümen kur" → dört seçenek, sonuncusu
    "Filo · Fiyat 120 · Süre 10 gün". Limanı olmayan bölgede Filo seçeneği çıkmamalı. Bitince
    bölge adının altında bayraklı, gemi simgeli filo kartı görünmeli.

55. **Filo yürütme** — Filo kartına dokun → altta "… açıkları · 1 filo" kartı. Başka bir kıyı
    bölgesine dokun → filo deniz yolunda kayarak gitmeli, kalan yolu soluk altın çizgi olmalı.
    İç bölgeye dokununca "Filolar yalnızca kıyı bölgelerine gidebilir" uyarısı gelmeli.

56. **Deniz muharebesi ve abluka** — Savaştığın ülkenin limanına daha güçlü filo gönder → "…
    açıklarında deniz muharebesi başladı", kartın yanında kırmızı işaret; zayıf taraf çekilmeli ya
    da batmalı. Düşman filosu senin kıyında güçlüyse o kıyıda kırmızı halkalı abluka işareti
    çıkmalı ve oradan denizden tümen yürütülememeli.

58. **Rehber** — Yeni oyun, ülkeni seç → üstte ortada "Hoş geldin · Adım 1/9" kartı. Oynat'a bas → kart
    bir sonraki adıma geçmeli (her adım anlattığı iş yapılınca kendiliğinden ilerler; "Anladım" da
    geçirir). "Rehberi kapat" → kart kaybolmalı ve yeni oyunda da çıkmamalı. Ana menü → Ayarlar → Oyun →
    "Rehber" anahtarını aç → yeni oyunda yeniden 1. adımdan başlamalı.

57. **Geçit ve filo** — Türkiye olarak Rusya ile savaştayken, bir Rus filosu İstanbul Boğazı'ndan
    Akdeniz'e geçememeli (yalnızca gözlem; YZ filoları dolanır ya da gidemez).

59. **Arazi ve nehirler** — Alplerde ya da Kafkaslarda bir bölgeye dokun → bölge panelinde
    "Arazi: Dağ +%30" yazmalı; Sahra'da "Çöl", ovada "Düz".
    Haritayı yakınlaştır → Tuna, Nil gibi büyük nehirler ince mavi çizgiyle görünmeli
    (uzaklaşınca kaybolmalı). Dağlık bir bölgeye yürüyüş, düz bir bölgeye göre belirgin uzun sürmeli.

60. **İkmal** — Savaştayken tümenlerini kendi sınırından iki bölge öteye yürüt (ya da düşman
    kıyısına denizden çıkar) → ertesi gün "… tümenin ikmalsiz" bildirimi gelmeli, birlik
    satırında "senin tümenlerin ikmalsiz" yazmalı ve güçleri her gün azalmalı. Aynı kıyıya
    kendi filonu getirince kayıp durmalı.

61. **Barış şartları** — Bir komşuya savaş ilan et, birkaç gün oynat, savaştığın ülkenin bölgesine
    dokun → "Barış teklif et" → barış paneli açılmalı: savaş puanı çubuğu, gerekçeler, Tazminat
    ve Bölge sekmeleri. "İste 1" seçince altta istenen bölgenin adı, "Kabul eder/Reddeder"
    rozeti ve "Puanın … · bu şart … istiyor" yazmalı. Kabul edilecek bir şartla "Teklif et" →
    savaş bitmeli, istenen bölge sana geçmeli, tazminat bütçede görünmeli.

62. **İstikrar ve isyan** — Ülke kartında "%70 İstikrar" görünmeli; savaşa girince günler
    geçtikçe düşmeli. Ele geçirdiğin bir bölgeyi tümensiz bırakıp oyunu hızlı oynat → bir süre
    sonra "… bölgesinde isyan çıktı" bildirimi, bölgenin adının yanında kırmızı işaret ve bölge
    panelinde "İsyan %…" satırı. Tümen gönderince isyan azalmalı ve "bastırıldı" bildirimi gelmeli.

63. **İnsan gücü** — Ülke kartının sonunda asker sayısı (ör. "390 B Asker")
    görünmeli. "Tümen kur" panelinin üstünde "İnsan gücü: … · tümen başına 10 B" yazmalı; tümen
    sıralayınca sayı 10 B azalmalı. Küçük bir ülkeyle (ör. Kıbrıs) arka arkaya tümen kurunca
    sayı kırmızıya dönmeli ve "İnsan gücü yetmiyor" bildirimi gelmeli. Muharebeden yıpranmış
    bir tümeni kendi toprağına çekince gücü her gün biraz artmalı.

64. **Görevler** — Ülkeni seç → sağ kenarda "Görevler"e dokun → 3 görev kartı (ad, açıklama,
    "şu an / hedef", çubuk, ödül) görünmeli. Bir görevi bitir (ör. "2 fabrikaya ulaş" için fabrika
    kur ve bitmesini bekle) → ertesi gün "Görev tamamlandı: … Ödül: …" bildirimi, ödülün hazineye
    ya da askere eklenmesi ve yerine yeni bir görev gelmesi.

65. **Başarımlar** — Bir bölge ele geçir → ertesi gün "Başarım açıldı: İlk fetih" bildirimi. Ana
    menü → "Başarımlar": üstte "1 / 12", "İlk fetih" altın ve tarihli, ötekiler soluk. Kaydı silip yeni oyun açınca
    başarım listede kalmalı.

66. **Senaryolar** — Ana menü → Yeni oyun → "Senaryo" kartlarından birine dokununca altın kenar almalı
    ve sağda açıklaması yazmalı. "Ateş çemberi" ile başla → Diplomasi harita modunda birkaç
    savaş görünmeli. "Büyük kriz" ile başla → hazine yarı yarıya düşük, istikrar 50 ve petrol
    krizi bildirimi.

67. **Müzik ve sesler** — Ana menüde sakin bir müzik çalmalı; oyuna geçince başka bir parça,
    savaşa girince birkaç saniyede yumuşakça gergin savaş müziğine geçmeli, barışınca geri
    dönmeli. Ayarlar → Ses → "Müzik" anahtarı müziği susturmalı. Barış, deniz muharebesi, isyan, görev
    tamamlama, başarım ve düşman teslimi kendi seslerini çalmalı.

68. **Hava kuvvetleri** — Kendi bölgende "Tümen kur" → "Hava kanadı" seçeneği (fiyat 150, 8 gün)
    görünmeli; sıralanıp bitince "Hava kanadı tamamlandı" bildirimi. Bir komşuya savaş ilan et,
    onun sınır bölgesine dokun → "Hava görevi (1 boşta)" düğmesi; basınca bölge adının yanında
    altın uçak işareti ve panelde "Hava: Senin 1 · başka 0". Çok uzak bir düşman bölgesinde
    düğme "Menzil dışında" yazıp kapalı olmalı. "Kanatları geri çağır" işareti kaldırmalı.
    Barış yapınca görev kendiliğinden bitmeli.

69. **Mağaza ve temalar** — Ana menü → "Mağaza" → üstte altın kenarlı "Tam sürüm", altında öteki
    ürünler; "Deneme modu: gerçek para çekilmez." yazmalı. Yeni oyunda kilitli "Ateş çemberi"ni seç →
    "Kilitli: Tam sürüm ile açılır." ve "Mağazada gör". Tam sürümü al → "Alındı", ötekiler "Sende zaten
    var" olmalı; geri dönünce düğme "Başla" olmalı. Ayarlar → Görüntü → harita temalarından birine dokun →
    arkadaki harita hemen boyanmalı; kilitli temaya dokunmak mağazayı açmalı. "Denemeyi sıfırla" kilitleri
    geri koymalı, ücretli tema seçiliyse harita standarda dönmeli. Oyunu kapatıp açınca satın alım
    kalmalı.

70. **Komşu ülkeler** — Türkiye'nin tümensiz bir bölgesine dokun → "Komşu ülkeler" karosuna (göz
    simgeli) dokun → Yunanistan, Bulgaristan, Gürcistan, Ermenistan, İran, Irak, Suriye bütün
    topraklarıyla yeşil-turkuaz; yalnızca denizden komşu ülkeler turuncu olmalı. Türkiye'nin kendi
    bölgeleri boyanmamalı. Karodaki "8 kara 7 deniz" sayıları boyanan ülke sayısıyla aynı olmalı.

71. **3B modeller (deneme)** — Haritaya iyice yakınlaş → tümen kartlarının üstünde asker, tank ve
    top modelleri belirmeli, uzaklaşınca kaybolmalı. Tümen yürüt → model gittiği yöne dönmeli.
    Savaşta iki taraf karşı karşıya durup ateş etmeli; hava görevi verilen bölgede uçak dönmeli.
    Ayarlar → Görüntü → "3B modeller" anahtarı hepsini kaldırmalı. Telefonda akıcılığa ve ısınmaya bak.

72. **Tümen kur resimleri** — Kendi bölgende "Tümen kur" → her seçenekte asker, tank, top, uçak
    (limanlı bölgede gemi de) resmi, ülkenin renginde görünmeli; yazılar sığmalı.

73. **Yeni şehirler** — Yeni oyun, Türkiye → 15 şehir; Konya, Kayseri, Eskişehir, Erzurum ve
    Denizli haritada ayrı bölgeler olmalı. Adlar yakınlaşınca okunmalı, üst üste binmemeli.

74. **Zorluk** — Yeni oyun → Kolay / Normal / Zor yan yana durmalı; seçilince sağdaki açıklama
    değişmeli. Zor'da aynı ülkenin başlangıç parası Kolay'dakinden belirgin az
    olmalı. Kaydedip açınca para yeniden değişmemeli.

75. **Dünya haberleri** — Oyunu başlatıp birkaç ay ilerlet → soldaki gazete düğmesinin köşesinde
    okunmamış sayısı artmalı, komşularınla ilgili haberler düğmenin yanında kısa bir şeritte
    belirmeli. Düğmeye bas → liste açılmalı, sayı sıfırlanmalı; "Çevrem" yalnızca yakınındaki
    ülkeleri göstermeli; bir habere dokununca harita oraya gitmeli. Geri tuşu paneli kapatmalı.

76. **Oyun özeti** — Sıralama → "Ülkem": başta → şimdi bölge, gelir ve güç sırası; Bölge / Gelir /
    Güç düğmeleri grafiği değiştirmeli. Zaferde ve teslim olunca aynı özet ortada çıkmalı,
    bildirim kartları üstüne binmemeli.

77. **Biten savaş** — Savaştığın bir ülke teslim olunca savaş bitmeli: müzik barış müziğine dönmeli,
    ülke diplomasi haritasında kırmızı kalmamalı.

78. **Şehir binaları** — Haritaya iyice yakınlaş → başkentlerde kubbeli bina, liman olan yerde vinç;
    fabrika ya da tahkimat kurunca o bölgede fabrika ve kale (seviye kadar kule) belirmeli. Bölge el
    değiştirince çatı ve bayrak yeni sahibin rengine dönmeli. "3B modeller" kapalıyken eski küçük
    işaretler geri gelmeli.

79. **Barıştan sonra eve dönüş** — Savaştığın ülkenin toprağında tümenin varken barış yap → muharebe
    durmalı, ertesi gün "… tümenin yabancı topraktan eve dönüyor" bildirimi gelmeli ve tümenler kendi
    en yakın bölgene yürümeli.

80. **His ve geri bildirim** — Bir bölge al → bölgenin üstünde yeşil "+ Ad" yükselmeli, halka
    genişlemeli; bölge kaybedince kırmızı "− Ad". Tümen bitince "✓ Piyade tümen". Fabrika kurunca üstteki
    hazine sayarak azalmalı ve kısa kırmızı yanmalı. Sana savaş ilan edilince ekran hafifçe sarsılmalı.
    Telefonda bu anlarda titremeli; Ayarlar → Ses → "Titreşim" kapalıyken titrememeli. "Animasyonlar"
    kapalıyken yazı, halka ve sarsıntı olmamalı.

81. **Ülke olayları** — Bir ülkeyle oyna, 2–4 ay ilerlet → oyun kendiliğinden durmalı ve ortada iki
    seçenekli bir olay kartı çıkmalı (ör. "Fabrikalarda grev"). Seçeneklerin altında etkileri yazmalı.
    Geri tuşu kartı kapatmamalı. Bir seçeneğe bas → kart kapanmalı, "Karar: …" bildirimi gelmeli,
    hazine/istikrar yazdığı kadar değişmeli. Kart açıkken kaydedip çık, "Devam et" → kart yeniden çıkmalı.

82. **İlk 10 dakika** — Ayarlar → Oyun → "Rehber"i aç, yeni oyunda Türkiye'yi seç. Sıra: zamanı başlat →
    tümen kur → tümen yürüt → "İlk hedef". Bu adımda kamera komşu bir bölgeye gitmeli, bölge iki saniyede
    bir parlamalı. O ülkeye savaş ilan et, bölgeyi al → ortada "İLK ZAFER" şeridi çıkmalı, rehber
    "Bütçe" adımına geçmeli.

83. **İngilizce** — Ana menü → Ayarlar → Oyun → Dil: "English" → menü İngilizce yeniden açılmalı ("New
    game", "Settings"). Oyunda ülke ve şehir adları İngilizce olmalı (Turkey, Athens, Gyumri), sayılar
    noktayla yazılmalı (2.5 K), alt paneldeki düğmeler ekrana sığmalı. Bildirimler, rehber, olay kartları,
    Nasıl oynanır ve mağaza İngilizce olmalı; Türkçe kalan bir yazı görürsen not et. "Türkçe" seçince Türkçeye
    dönmeli; uygulamayı kapatıp açınca seçilen dil kalmalı.

84. **Akıllı yapay zekâ** — Güçlü bir komşunun sınırında oyna ve savaşa gir → düşman tümenleri tek tek değil
    yan yana bölgelerden birlikte saldırmalı, boş bıraktığın bölgeye tek tümen girmeli, arkadaki tümenleri
    cepheye yürümeli. Sen kazanırken ve bölge alırken bir süre sonra karşı taraf barış teklif etmeli.

85. **Mücadeleler** — Ana menüde "Yeni oyun"un altında "Mücadeleler" olmalı; "Başarımlar" ve "Mağaza" sağ
    altta yan yana durmalı. "Mücadeleler"e bas → en üstte günün mücadelesi, altında iki sütun kartlar: ad, bayrak, ülke ve süre, açıklama, sarı yıldız
    eşikleri, sağda üç boş yıldız ve "Başla". Kayıt varken "Başla" → eski kaydın silineceğini sormalı.
    - "Dayan"ı başlat → ülke seçmeden doğrudan o ülkeyle başlamalı. Üst çubuğun altında "Savaşa 90 gün"
      (kırmızı) yazan bir gösterge çıkmalı ve her gün azalmalı. Sıfıra inince komşu sana savaş ilan
      etmeli; gösterge "Kayıp: 0 bölge (en çok 1)" ve kalan günü göstermeli.
    - Savaştayken barış panelini aç → en ağır şartta bile "Reddeder" ve "Mücadele: ilk 365 gün barış
      yapılamaz." yazmalı.
    - "Küçük ülke, büyük hayal"i başlat → gösterge "5 / 9 bölge" gibi bir sonraki yıldızın eşiğini
      göstermeli; bölge aldıkça sayı artmalı, yıldızlar dolmalı.
    - Süre bitince (ya da büyümede son eşiğe ulaşınca) oyun durmalı, ortada yıldızlar ve "Mücadele
      tamamlandı" / "Mücadele başarısız" çıkmalı. "Kapat"tan sonra oynamaya devam edilebilmeli. Ana menüye
      dön → mücadele kartında kazandığın yıldızlar dolu görünmeli; daha kötü bir sonuç bunları azaltmamalı.
    - Ülken teslim olursa "Mücadele başarısız" ve "ülken teslim oldu" yazmalı, ayrıca "Kaybettin" paneli
      ikinci kez çıkmamalı. Mücadelede kıtanın %60'ını alsan da "Zafer!" çıkmamalı.
    - Türkçe seçiliyken bütün düğmeler Türkçe olmalı (önceki sürümde düğmeler İngilizce görünebiliyordu).
86. **Mücadele paketi 1** — Ana menü → "Mücadeleler" → listenin başında "Ücretsiz" başlığı ve sağında
    "★ 0 / 6" gibi toplam yıldız; aşağı kaydırınca "Mücadele paketi 1" başlığı, yanında "Kilitli" rozeti
    ve altı kart (Kalkınma hamlesi, Kriz yılı, Karşılık, Zirveye tırman, Silahların gölgesinde, İki cephe).
    Kilitli kartlarda "Başla" yerine "Mağazada gör" olmalı.
    - "Mağazada gör"e bas → mağazada "Mücadele paketi 1" ürünü olmalı; sayfa kaydırılabilmeli.
      Deneme modunda paketi al → mağazayı kapat → mücadele listesine dönülmeli, "Kilitli" rozeti
      kalkmalı ve kartlarda "Başla" çıkmalı. "Denemeyi sıfırla" → yeniden kilitlenmeli. "Tam sürüm"
      alınınca da paket açılmalı ve paket mağazada "Sende zaten var" demeli.
    - "Kalkınma hamlesi" → gösterge "Gelir: 8,1 / 13" gibi; fabrika kurdukça gelir artmalı.
    - "Zirveye tırman" → gösterge "Güç sırası: 62 (hedef ilk 25)" gibi; tümen kurdukça sıra küçülmeli.
      Sıra hedefe girse de mücadele süre dolmadan bitmemeli.
    - "Karşılık" → önce "Savaşa 30 gün", sonra Etiyopya savaş açmalı; gösterge "Alınan: 0 / 12 bölge".
      Etiyopya'nın bölgelerini aldıkça sayı artmalı; 18'in hepsini alınca (ya da Etiyopya teslim olunca)
      mücadele hemen 3 yıldızla bitmeli.
    - "Kriz yılı" Büyük kriz senaryosuyla, "Silahların gölgesinde" Silahlanma yarışı senaryosuyla
      başlamalı (senaryolar kilitli olsa da paket açıksa oynanabilmeli).
    - İngilizcede kartlar ve göstergeler İngilizce olmalı ("Development drive", "Income: 8.1 / 13").
87. **Özel kurallar** — Ana menü → Yeni oyun → savaş sisinin yanında "Özel kurallar · Hepsi olağan". Bas →
    dört kural satırı; "Ekonomi hızı"nın seçenekleri yan yana, ötekilerde "Mağazada gör" (mağazadan
    dönünce kurallar sayfasına dönülmeli). "Özel kurallar"ı ya da tam sürümü (deneme) al → hepsi
    seçilebilmeli, seçince açıklama değişmeli. Geri dön → satırda altın "2 kural değişik".
    "Varsayılana dön" hepsini sıfırlamalı.
    - "Ekonomi hızı: Hızlı" ile başla → üst çubuktaki gelir olağan oyunun iki katı olmalı.
    - "Barış: Yok" ile savaşa gir → barış panelinde her şartta "Reddeder" ve "Özel kural: barış
      yapılamaz." yazmalı.
    - "Eşit başlangıç: Etkin" → her ülkenin başkentinde 3 tümen olmalı, filo ve uçak olmamalı.
    - Özel kurallı oyunda bir bölge al → "İlk fetih" başarımı açılmamalı; kaydet, çık, devam et →
      kurallar sürmeli.
88. **Oyun tekrarı** — Bir oyunu birkaç ay oyna (savaşlar olsun), sonra "Sıralama" panelini aç →
    "Ülkem" sekmesinde "Tekrarı izle". Bas → arayüz kaybolmalı, bütün dünya görünmeli, harita başlangıçtaki
    sınırlarla düz renkli çizilmeli ve sınırlar tarih ilerledikçe değişmeli. Altta "Almanya · Tekrar",
    tarih, ilerleme çubuğu ve beş düğme (baştan, duraklat, hız, görüntüyü kaydet, kapat) olmalı.
    - "1×" → 2× → 4× → 1×; ortadaki altın düğme duraklatıp oynatmalı; ilk düğme ilk güne dönmeli.
    - Tekrar oynarken haritada kaydır ve iki parmakla yakınlaştır: çalışmalı, bölge seçilmemeli.
    - "Görüntüyü kaydet" → düğmeler bir an kaybolmalı, sonra "Görüntü kaydedildi: …" yazmalı ve
      dosya Resimler klasöründe olmalı.
    - × (ya da geri tuşu) → oyun aynı yerden, duraklatılmış olarak dönmeli; birlikler ve
      arayüz geri gelmeli. Kaydet, çık, devam et → tekrar yine izlenebilmeli.
    - Oyun bitince (zafer/yenilgi) sonuç panelinde de "Tekrarı izle" olmalı.
    - İngilizcede "Watch replay", "Germany · Replay", "Save screenshot".
89. **Kıta seferleri** — Ana menü → Yeni oyun → "Harita" bölümünde Bütün dünya, beş kıta ve üç bölgesel
    sefer yan yana durmalı; seçilince sağda açıklama, ülke sayısı ve "%50" yazmalı. Kilitlilerde kilit
    simgesi olmalı. Avrupa'da "Kilitli: Kıta seferleri ile açılır." ve "Başla"
    yerine "Mağazada gör" olmalı; mağazada "Kıta seferleri" ürünü olmalı (deneme modunda al → kilit
    kalkmalı). Güney Amerika ücretsiz.
    - Güney Amerika ile başla → kamera Güney Amerika'ya odaklanmalı, öteki kıtalar soluk gri
      olmalı. Gri bir bölgeye dokun → panelde "Sefer dışı" rozeti olmalı, "Bu ülkeyle oyna" çıkmamalı.
      Brezilya'yı seç → oyna.
    - Birkaç ay oynat: haberlerde yalnızca Güney Amerika ülkeleri savaşmalı; gri ülkeler hiç
      değişmemeli. Gri bir komşuya (ör. Fransız Guyanası) savaş düğmesi çıkmamalı.
    - Sıralama panelinde yalnızca Güney Amerika ülkeleri olmalı.
    - Kıtadaki bölgelerin yarısını al → "Zafer!" ve "Kıtandaki bölgelerin %50 ya da fazlası…".
    - Kaydet, çık, devam et → sefer sürmeli (öteki kıtalar yine gri).
    - İngilizcede "Map: South America", "Out of campaign".
90. **Serbest mod ve kendi ülken** — Yeni oyun → "Ülkeni seç"in yanında "Haritayı düzenle". Bas →
    arayüz kaybolmalı, altta "Haritayı düzenle" çubuğu ve dört düğme olmalı.
    - "Kendi ülken" → ad yaz (klavye açılmalı), harita rengi seç (seçilen renk altın kenarlı), küçük
      bayraklardan deseni seç, sonra bir şeride ve paletten bir renge dokun; soldaki önizleme hemen
      değişmeli.
      "Tamam" → fırça kendi ülken olmalı ("… · 0 bölge").
    - Haritada bölgelere dokun → seçtiğin renge boyanmalı, bölge sayısı artmalı. 9. bölgede "Ücretsiz
      sürümde kendi ülken en çok 8 bölge alır." yazmalı. Kıvrık ok son boyamayı kaldırmalı.
    - Bir ülkenin başkentini al → o ülkenin başkenti başka bölgesine geçmeli (başkent işareti).
    - Tek bölgeli bir ülkeye (ör. Lüksemburg) dokun → "Bir ülkenin son bölgesi alınamaz."
    - Kilit simgeli "Fırça seç" → mağaza uyarısı. Deneme modunda "Serbest mod"u al (Ana menü → Mağaza),
      yeniden düzenle: "Fırça seç" → bir ülkeye dokun → fırça o ülke olmalı; başka ülkenin bölgesine
      dokun → ona geçmeli. Kendi ülkene 8'den fazla bölge verilebilmeli.
    - "Bitir" → arayüz dönmeli. Kendi ülkenin bölgesine dokun → panelde adı, bayrağı,
      nüfusu ve "Bu ülkeyle oyna" olmalı. Oyna → üst çubukta kendi bayrağın ve adın olmalı, kamera
      ülkene gitmeli; başkentindeki tümenler senin olmalı.
    - Birkaç gün oynat, kaydet, çık, devam et → harita, kendi ülkenin adı/rengi/bayrağı aynı olmalı.
    - Düzenlenmiş haritada başarım açılmamalı. Mücadelede "Haritayı düzenle" görünmemeli.
    - Kıta seferinde yalnızca kıtanın bölgeleri boyanmalı ("Bu bölge seferin dışında.").
    - İngilizcede "Edit map", "Your own country", "Pick brush".
91. **Görünüm paketi** — Ana menü → Mağaza → listenin altında "Görünüm paketi" (Buzul ve Çöl renk
    örnekleri). Ayarlar → Ses → Ses paketi: Seyir'de kilit olmalı, dokunmak mağazayı açmalı. Deneme
    modunda "Görünüm paketi"ni al:
    - Ses paketi: Seyir → menü müziği yumuşakça başka bir parçaya geçmeli. Bir düğmeye
      bas → tıklama sesi daha pes ve yumuşak olmalı. "Standart" eski sesleri geri getirmeli.
    - Harita temalarında Buzul ve Çöl'ün kilidi kalkmalı; seçince harita renkleri (buz mavisi deniz / kum tonları)
      değişmeli, ülkeler ayırt edilebilmeli.
    - Oyunda savaşa gir → savaş müziği de Seyir paketinden çalmalı.
    - "Denemeyi sıfırla" → ses paketi ve tema Standart'a dönmeli.
    - İngilizcede "Voyage", "Glacier", "Desert", "Look pack".
92. **Mücadele paketi 2** — Ana menü → Mücadeleler → listenin en altında "Mücadele paketi 2" grubu,
    "Kilitli" rozeti ve "0 / 18"; altı kartta "Mağazada gör". Mağazada "Mücadele paketi 2" kartı olmalı.
    Deneme modunda paketi al:
    - Altı mücadele "Başla" ile açılmalı: Petrol fırtınası (Suudi Arabistan, Büyük kriz), Batı Afrika'nın
      yükselişi (Nijerya), İttifak ağı (Romanya, İttifaklar dünyası), Çemberin ortasında (Türkiye,
      Ateş çemberi), Karşı hamle (Fas; Cezayir 30 gün sonra saldırır), Üç cephe (Zimbabve; Mozambik,
      Botsvana ve Zambiya 180 gün sonra birlikte saldırır).
    - Üç cephe: göstergede "Savaşa 180 gün"; süre dolunca üç ülke de savaş açmalı ve bir yıl barış
      "Reddeder" olmalı.
    - Tam sürüm sahibinde paket "Sende zaten var" göstermeli.
    - İngilizcede "Challenge pack 2", "Oil storm", "Three fronts".
93. **Bayrak atölyesi** — Yeni oyun → "Haritayı düzenle" → "Kendi ülken":
    - Yedi desen küçük bayrak olarak yan yana durmalı; ilk ikisi açık, beşi kilitli. Kilitliye dokununca
      desen değişmemeli, altta "Daha çok desen ve renk: Ana menü → Mağaza → Bayrak atölyesi" altın renge
      dönmeli. Palette 8 renk olmalı.
    - Ana menü → Mağaza → "Bayrak atölyesi"ni al (deneme modu). Yeni oyunda pencereyi aç: kilitler
      kalkmalı; Haç, Çapraz, Üçgen, Yıldız, Daire seçilebilmeli. Çapraz, Yıldız ve Daire'de iki,
      ötekilerde üç şerit olmalı. Palette 16 renk olmalı (koyu kırmızı, lacivert, pembe, kahverengi,
      gri…).
    - Yıldızlı bir bayrakla "Tamam" → birkaç bölge ver → bitir → oyna: üst çubukta, tümen kutularında ve
      bölge panelinde aynı bayrak görünmeli. Kaydet, çık, devam et → bayrak aynı kalmalı.
    - P6'dan kalan eski bir kayıt (şeritli bayrak) sorunsuz açılmalı.
    - İngilizcede "Flag pattern", "Flag workshop".
94. **Senaryo paketi 2** — Ana menü → Yeni oyun → "Senaryo" bölümünde Altın çağ, Kırılgan barış ve
    Devler çağı da olmalı; seçince sağda "Kilitli: Senaryo paketi 2 ile açılır." ve "Mağazada gör".
    Mağazada "Senaryo paketi 2" kartı olmalı. Deneme modunda al:
    - Altın çağ: hazinen her zamankinin üç katı, istikrar 90; haberlerde ticaret patlaması; savaş yok.
    - Kırılgan barış: haberlerde 6 savaş; istikrar 40; küresel durgunluk.
    - Devler çağı: Sıralama panelindeki ilk ülkelerin (ABD, Çin…) başkentlerinde fazladan tümenler;
      küçük bir ülkeyle oynayınca hazinen değişmemeli.
    - Eski senaryolarda (ör. Büyük kriz) kilit yazısı "Tam sürüm ile açılır." olmalı.
    - İngilizcede "Golden age", "Fragile peace", "Age of giants", "Scenario pack 2".
95. **Kıta seferleri 2** — Ana menü → Yeni oyun → "Harita" bölümünde Akdeniz, İpek Yolu ve "Güneydoğu
    Asya ve Okyanusya" da olmalı; açıklamada ülke sayısı (19 / 12 / 17) ve "Kilitli:
    Kıta seferleri 2 ile açılır." Avrupa'da kilit yazısı "Kıta seferleri ile açılır." olmalı. Deneme
    modunda "Kıta seferleri 2"yi al:
    - Akdeniz: yalnızca İspanya, Fransa, İtalya, Balkan kıyıları, Türkiye, Kıbrıs, Levant ve Kuzey Afrika
      renkli; Almanya gri ("Sefer dışı"), seçilemez. Türkiye ile Mısır arasında savaş ilan edilebilmeli,
      Türkiye ile Irak arasında edilememeli.
    - İpek Yolu: kamera Kafkasya–Moğolistan'a odaklanmalı; Türkiye de seçilebilmeli.
    - Güneydoğu Asya ve Okyanusya: Avustralya ve Endonezya seferde, Çin ve Hindistan dışarıda.
    - Bir seferde zafer yazısı "Seferdeki bölgelerin %50 ya da fazlası…" demeli; bütün dünyada
      "Kıtandaki bölgelerin…".
    - Kaydet, çık, devam et → aynı sefer sürmeli.
    - İngilizcede "Silk Road", "Southeast Asia and Oceania", "Continental campaigns 2".
96. **Görünüm paketi 2** — Ana menü → Mağaza: "Görünüm paketi 2" kartında Gün batımı ve Orman renk
    şeritleri olmalı. Deneme modunda paketi al:
    - Ayarlar → Ses → Ses paketi: Bozkır'ın kilidi kalkmalı (Seyir alınmadıysa kilitli kalır). Bozkır'da
      menü müziği flüte benzer bir ezgiyle çalmalı; tıklama sesleri biraz pes ve kuru olmalı.
    - Harita temalarında Gün batımı (koyu mor deniz, sıcak renkler) ve Orman (koyu yeşil deniz, toprak
      tonları) seçilebilmeli; komşu ülkeler ayırt edilebilmeli.
    - Oyunda savaşa gir → savaş müziği de Bozkır paketinden (davullu, flütlü) çalmalı.
    - İngilizcede "Steppe", "Sunset", "Forest", "Look pack 2".
97. **Birlik tecrübesi** — Yeni oyun, bir ülke seç, kendi tümenlerinin olduğu bölgeye dokun: "Ordu"
    sekmesinde "Tecrübe: Acemi ☆☆☆" karosu olmalı.
    - Bir komşuya savaş aç, tümenlerini bir düşman bölgesine yürüt; muharebe sürdükçe ve bölge
      alınınca aynı tümenin tecrübesi artmalı (birkaç günlük muharebeden sonra "★☆☆ Deneyimli").
    - Tümenlerin biri Usta (★★) ya da Seçkin (★★★) olunca sağ üstte "Piyade tümenin Usta oldu: …"
      bildirimi gelmeli.
    - Yıpranmış tecrübeli tümeni kendi toprağında bırak: birkaç gün takviye alınca güç artmalı, tecrübe
      biraz düşmeli (yeni askerler acemi).
    - Kaydet, çık, devam et → tecrübe aynı kalmalı.
    - İngilizcede "Experience", "Green / Trained / Veteran / Elite".
98. **Komutanlar** — Yeni oyun, bir ülke seç, oyunu bir gün ilerlet, kendi tümenlerinin olduğu bölgeye
    dokun: "Ordu" sekmesinde "Komutan: Yok" karosu ve "Komutan ata" düğmesi olmalı.
    - "Komutan ata"ya bas: karoda "Demir Kartal · Saldırgan · 1. seviye" gibi bir ad, yetenek ve seviye
      çıkmalı; düğme kaybolmalı. Tümeni yürüt, başka bölgeye dokun: komutan tümenle gitmiş olmalı.
    - Boşta komutanın kalmayınca başka bir bölgede "Komutan tut" (120) çıkmalı; basınca hazine 120
      azalmalı ve yeni komutan oraya atanmalı. Hazine yetmezse "Komutan tutmak için 120 hazine gerekir."
    - Komutanlı tümenle savaşta 3 bölge al: "Komutanın … yükseldi: 2. seviye." bildirimi gelmeli.
    - Kaydet, çık, devam et → komutanlar ve atamaları aynı kalmalı.
    - İngilizcede "Commander", "Assign commander", "Hire commander (120)", adlar ("Iron Eagle").
99. **Kukla devlet** — Yeni oyun, bir komşuna savaş aç, birkaç bölgesini al; bölge panelinden
    "Barış teklif et": "Tazminat" sırasının sonunda "Kukla" seçeneği olmalı.
    - "Kukla"yı seç: altta "… kuklan olur: gelirinin %20'ini sana öder, savaşlarına katılır." yazmalı;
      puan 50'den azsa "Reddeder", çoksa "Kabul eder". "Teklif et" → "… artık senin kuklan" bildirimi.
    - O ülkenin diplomasi panelinde "Kuklan · bağımsızlık %0" rozeti ve kırmızı "Bağımsızlık ver" düğmesi.
    - Ertesi gün bütçede gelirlerde "Kukla devlet payı" artıda olmalı.
    - Başka bir komşuna savaş aç: kuklan da o ülkeyle savaşa girmeli (haberlerde "… efendisi … ile
      birlikte … savaşa girdi"). O savaşta barış yapınca kuklanın savaşı da bitmeli.
    - Kuklanın rozetindeki bağımsızlık yüzdesi günler geçtikçe artmalı; "Bağımsızlık ver"e basınca
      "… artık bağımsız." bildirimi gelmeli, rozet kalkmalı.
    - Kaydet, çık, devam et → kukla ilişkisi ve yüzdesi aynı kalmalı.
    - İngilizcede "Puppet", "Your puppet · independence 0%", "Grant independence", "Puppet tribute".
100. **Kayıtlar** — Ana menüde kayıt kartında "Kayıt 1", "Kayıt 2", "Kayıt 3" sekmeleri olmalı; dolu
    kayıtta ülkenin bayrağı, adı ve tarihi, boşta "Boş kayıt" yazmalı.
    - Boş kayıtta "Devam et" soluk (kapalı), "Yeni oyun" altın olmalı.
    - "Kayıt 2" seçiliyken "Yeni oyun" başlat, bir ülke seç, birkaç gün oynat, ana menüye dön: ikinci
      kayıtta yeni oyun görünmeli; birinciye geçince eski oyunun hâlâ orada olmalı ("Devam et" onu açmalı).
    - Kendi kurduğun ülkeyle oynadıysan kartta onun adı ve bayrağı görünmeli.
    - Oyunu kapatıp aç: en son seçtiğin kayıt seçili gelmeli.
    - Ayarlar → Oyun → "Kaydı sil" yalnızca seçili kaydı silmeli.
    - İngilizcede "Save 2", "Empty save".
101. **Ülke politikaları** — Oyunda sol üstteki ülke kartına dokun (Bütçe): başlıkta "Politikalar" düğmesi
    olmalı. Bas: Askerlik (Gönüllü ordu / Zorunlu askerlik / Seferberlik) ve Ekonomi (Sivil / Karma /
    Savaş ekonomisi) sıraları, seçililerin altında açıklaması.
    - "Seferberlik"e dokun → soru ("100 hazine; 30 gün değiştirilemez"). "Değiştir" → hazine 100
      azalmalı, "Yeni politika: Seferberlik." bildirimi, günlük gelir biraz düşmeli, Askerlik başlığının
      yanında "30 gün kilitli" rozeti. "Vazgeç" → seçim eski hâline dönmeli.
    - Kilitliyken başka askerlik seçeneğine dokun: "… gün sonra değiştirilebilir." bildirimi.
    - Seferberlikte tümen kurulabilecek asker (insan gücü) artmalı; istikrar birkaç gün içinde düşmeli.
    - "Savaş ekonomisi": tümen kur düğmesindeki fiyat düşmeli.
    - Kaydet, çık, devam et → politikalar ve kilit aynı kalmalı.
    - İngilizcede "Policies", "Mobilisation", "War economy".
102. **Altyapı (yollar)** — Kendi bölgene dokun: sağda Liman, Yol, Tahkimat, Fabrika ve Tümen kur düğmeleri
    olmalı; altlarında seviye ("0/2") ve fiyat yazmalı. Tümenli bölgede "Bölge" sekmesindedirler.
    - "Yol"a bas: hazine 150 azalmalı, üstte "Yol sıraya alındı: …" iletisi, ülke kartının altında
      "Yol · 10 gün". Düğme bir sonraki seviyenin bedelini (300) göstermeli; iki yol sıraya alınınca
      soluklaşıp "0/2 · Tam" yazmalı.
    - 10 gün sonra iş bitince düğme "Yol 1/2" olmalı.
    - Yollu iki bölge arasında yürüyen tümen yolsuzdan daha erken varmalı.
    - Kaydet, çık, devam et → yol seviyesi aynı kalmalı.
    - İngilizcede "Road", "Full".
103. **İstihbarat (casus ağı)** — Savaş sisi açık yeni oyunda uzak bir ülkeye dokun (Diplomasi paneli):
    altta "Casus ağı kur (100)" olmalı. Bas: hazine 100 azalmalı, "… içinde casus ağı kuruluyor (20 gün)."
    bildirimi, rozet "Casus ağı %0", düğme kırmızı "Casus ağını dağıt".
    - Günler geçtikçe rozetteki yüzde artmalı; 20 gün sonra "Casus ağın kuruldu: … artık görünüyor."
      bildirimi; o ülkenin bölgeleri koyuluğunu kaybetmeli, tümenleri haritada görünmeli.
    - Dördüncü bir ülkeye kurmayı dene: "En çok 3 casus ağın olabilir." bildirimi.
    - "Casus ağını dağıt" → ülke yeniden sisin içinde kalmalı.
    - Kaydet, çık, devam et → ağ ve doluluğu aynı kalmalı.
    - İngilizcede "Build spy network (100)".
104. **Yazı boyutu** — Ana menü → Ayarlar → Görüntü → "Yazı boyutu: Büyük": menü yeniden kurulmalı,
    başlık ve açıklama yazıları biraz büyümeli (düğme yazıları aynı kalır).
    - Oyunda ordu ve bölge sayfası, bütçe (kaynak tablosu ve grafik yan yana) ve diplomasi paneli
      ekrana sığmalı; hiçbir şey kenardan taşmamalı.
    - Oyunu kapatıp aç: "Büyük" kalmalı. İngilizcede "Text size".
105. **Günün mücadelesi** — Ana menü → Mücadeleler: en üstte "Günün mücadelesi · <bugünün tarihi>" ve
    kartı (ülke, süre, "Yıldızlar: 3 / 6 / 10 bölge kazan", "Başla").
    - Başla: oyun o ülkeyle açılmalı; göstergede "Kazanılan: 0 / 3 bölge".
    - Uygulamayı kapatıp aç: aynı gün aynı ülke ve hedef gelmeli; ertesi gün (ya da telefonun tarihini
      değiştirince) başka bir mücadele gelmeli.
    - Kaydet, çık, devam et → mücadele ve gösterge sürmeli. İngilizcede "Daily challenge".
106. **Hız** — Yakın görünümde (3-4 ülke ekranda) savaşların olduğu bir oyunu 3× hızda oynat: bölgeler el
    değiştirirken harita takılmamalı. Oyunun açılışı eskisinden belirgin kısa olmalı.
107. **Onay pencereleri** — Savaş ilanı, terhis, politika değişikliği, kaydı silme ve ana menüye dönüşte
    ortada soru çıkmalı, arkası kararmalı. "Vazgeç", pencerenin dışına dokunmak ve telefonun geri tuşu
    hiçbir şeyi değiştirmeden kapatmalı.
108. **Kaydırma** — Ayarlar, Nasıl oynanır, Mağaza, Mücadeleler ve oyun içi listelerde (Haberler,
    Sıralama) parmağını bir düğmenin üstünden başlatıp sürükle → liste kaymalı, düğmeye basılmış
    sayılmamalı.
109. **Özgün birim ve bina: ülke seçimi** — Yeni oyunda bir ülkeye dokun → alttaki ülke kartında, çubukların
    altında altın kenarlı iki kart olmalı: özgün birim (3B resim, ad, "Özgün birim · Piyade", ne kattığı) ve özgün
    bina (3B resim, ad, durduğu şehir, ne kattığı). Birkaç ülkeye dokun: her birinin adı, resmi ve etkisi farklı
    olmalı (ör. Türkiye: Bordo Bereliler ve Kapalıçarşı; Hollanda: Yel Değirmenleri).
    - Kendi ülkeni kurunca (Haritayı düzenle → Kendi ülken) kartında "Kurucu Muhafızlar" ve "Kuruluş Anıtı" olmalı;
      anıt haritada başkentinde (orada başka bir özgün bina varsa başka bir şehrinde) durmalı.
110. **Özgün birim** — Ülkeni seç, başkentine yakınlaş: tümen kartında altın yıldız, üstünde altın kenarlı yuvarlak
    kaidede ülkene özgü birim görünmeli. Bölgeye dokun: "Ordu" sayfasında yıldızlı karoda adı, altta ne kattığı
    yazmalı.
    - "Tümen kur": ilk kart özgün birimin olmalı; sağ üstünde "1/3" (elindeki / sınır), altında fiyat ve süre.
      Bas: hazine azalmalı, ülke kartının altında adı ve kalan gün yazmalı; süre dolunca başkentte ikinci bir
      özgün tümen olmalı.
    - Sınır dolunca kart soluklaşmalı, sayının yanında kilit çıkmalı ve basılamamalı. Yeni bölgeler alınca sınır
      artar (8 bölgede bir, en çok 8).
111. **Özgün bina** — Binanın şehrine yakınlaş: bölge adının altında kendi 3B modeli durmalı. Bölgeye dokun (tümen
    varsa "Bölge" sekmesi): altın kenarlı kartta "Özgün bina · 1/3", adı, ne kattığı ve "Geliştir" düğmesi olmalı.
    - "Geliştir"e bas: hazine azalmalı, düğmede bir sonraki seviyenin bedeli yazmalı, ülke kartının altında
      binanın adı ve kalan gün çıkmalı. Bitince "2/3" olmalı, etkisi artmalı, modelin köşesinde altın sancak
      dalgalanmalı. 3. seviyede düğmede "Tam" yazmalı.
    - Özgün binası olan bir düşman şehrini al: "… artık senin: …" bildirimi gelmeli, etkisi sana geçmeli.
    - Haritadan biraz uzaklaşınca (ya da Ayarlar → Görüntü → 3B modeller kapalıyken) modelin yerine şehrin
      adının yanında altın anıt simgesi çıkmalı; simge hiçbir adın üstüne binmemeli.
112. **Özgün içerik ve kayıt** — Özgün tümen kur, binanı geliştir, kaydet, çık, devam et → ikisi de aynı kalmalı.
    Bu güncellemeden önceki kaydın da açılmalı: tümenlerin sıradan olur, binalar 1. seviyede durur, "Tümen
    kur"dan özgün birim kurabilirsin. İngilizcede "Unique unit", "Unique building", "Upgrade".
