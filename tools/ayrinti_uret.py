#!/usr/bin/env python3
"""Haritanın ekranda çizilen ayrıntılı geometrisini üretir: data/geometry.json.

Kullanım (proje klasöründen, tools/dunya_donustur.py'den sonra):
    python -m pip install -r tools/requirements.txt     (shapely, numpy, mapbox_earcut)
    python tools/ayrinti_uret.py

Oyunun kuralları (bölgeler, komşuluklar, nüfus, deniz yolları) data/regions.json'dadır ve 1:110
milyonluk kaynaktan gelir; bu betik onlara dokunmaz. Yalnızca aynı bölgelerin 1:50 milyonluk
kaynaktan, gerçeğe yakın kıyılarla yeniden kesilmiş biçimini üretir (TASARIM.md 2 ve 3).

Kaynaklar (Natural Earth, kamu malı; tools/kaynak/ altında):
    ne_50m_admin_0_countries.geojson, ne_50m_lakes.geojson, ne_10m_rivers_lake_centerlines.geojson
    https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/<dosya adı>

Yaptıkları:
  1. Oyundaki her ülkenin ayrıntılı çokgenlerini okur. Oyunda olmayan küçük ülkelerin karadaki
     parçaları (Andorra, Lihtenştayn...), kaba haritada hangi ülkeye düşüyorsa ona katılır.
  2. Ülkeleri, dünyayı kurarken seçilen aynı şehirlerin çevresine göre bölgelere keser.
  3. Bölge sınırlarını doğal gösterir: cetvelle çizilmiş kesim çizgileri hafifçe kıvrılır. Kıyılar
     ve ülke sınırları gerçek yerinde kalır. Komşu bölgeler sınırlarını birebir paylaşır.
  4. Göllerle nehirleri karaya kırpar.
  5. Her şeyi üçgenlere ve çizgi ağlarına çevirip iki ayrıntı düzeyinde (yakın, uzak) yazar; oyun
     açılırken bunları hesaplamaz, olduğu gibi ekran kartına gönderir.
  6. Sonucu doğrular (bütün bölgeler var, çokgenler geçerli, örtüşme yok); hata varsa yazmaz.

Diziler küçük uçlu (little endian) ikili veridir; deflate ile sıkıştırılıp base64 olarak yazılır
(bkz. scripts/sim/geometri.gd).
"""

import base64
import json
import math
import random
import re
import sys
import zlib
from pathlib import Path

import numpy as np

try:
    import mapbox_earcut
    import shapely
    from shapely.geometry import LineString, MultiPoint, Point, Polygon
    from shapely.ops import polylabel, voronoi_diagram
    from shapely.strtree import STRtree
except ImportError:
    sys.exit("Eksik kütüphane var. Kurmak için:\n    python -m pip install -r tools/requirements.txt")

KOK = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(KOK / "tools"))
import dunya_donustur as donustur  # noqa: E402

KAYNAK = KOK / "tools" / "kaynak"
ULKE_KAYNAGI = KAYNAK / "ne_50m_admin_0_countries.geojson"
GOL_KAYNAGI = KAYNAK / "ne_50m_lakes.geojson"
NEHIR_KAYNAGI = KAYNAK / "ne_10m_rivers_lake_centerlines.geojson"
CIKTI = KOK / "data" / "geometry.json"
SURUM = 1

# Bütün köşeler bu ızgaraya oturur (1/64 birim: en yakın görünümde çeyrek piksel).
IZGARA = 1.0 / 64.0
# Bundan küçük ve hiçbir karaya değmeyen adacık çizilmez (birim kare).
ASGARI_ADA = 0.12
# Kıyı ve ülke sınırı bundan az sapacak kadar sadeleşir (birim).
SADELESTIRME = 0.045
# --- Doğal bölge sınırları ---
# Kesim çizgisi bu aralıkla noktalanır, sonra birkaç dalga boyunda rastgele (ama her çalıştırmada
# aynı) kaydırılır.
DOGAL_ADIM = 1.4
DOGAL_GENLIK = 2.6
# Kısa çizgide genlik, uzunluğun en çok bu kadarıdır.
DOGAL_GENLIK_ORANI = 0.13
# (dalga boyu, ağırlık)
DOGAL_DALGALAR = [(19.0, 1.0), (8.5, 0.6), (3.6, 0.34)]
# --- Uzak ayrıntı düzeyi (dünya görünümü) ---
UZAK_SADELESTIRME = 0.8
UZAK_ASGARI_ADA = 2.5
# --- Göller ve nehirler ---
ASGARI_GOL = 1.1
GOL_AZAMI_SIRA = 5
NEHIR_AZAMI_SIRA = 6
NEHIR_SADELESTIRME = 0.16
# Ağlar haritanın bu kadar parçasına bölünür (sütun, satır): ekran dışındaki parça çizilmez.
PARCA_SUTUN, PARCA_SATIR = 8, 4
# Çizgi köşelerindeki gönye payının üst sınırı.
AZAMI_GONYE = 2.2
# Kopuk küçük parçayı komşusuna katma eşiği (dunya_donustur ile aynı).
KIRPINTI_ALANI = donustur.KIRPINTI_ALANI


class Hata(Exception):
    """Üretilen geometri tutarsız; dosya yazılmaz."""


def yuvarla(p):
    return (round(p[0] / IZGARA) * IZGARA, round(p[1] / IZGARA) * IZGARA)


def halka_noktalari(halka):
    """Halkanın ızgaraya oturmuş noktaları; art arda tekrarlar ve kapanış noktası atılır."""
    sonuc = []
    for p in halka.coords:
        q = yuvarla(p)
        if not sonuc or sonuc[-1] != q:
            sonuc.append(q)
    while len(sonuc) > 1 and sonuc[0] == sonuc[-1]:
        sonuc.pop()
    return sonuc


# =============================================================================
# 1. Ayrıntılı ülkeler ve bölge tohumları
# =============================================================================

def cokgenleri_oku(geometri):
    """GeoJSON geometrisinin dış halkaları, harita biriminde shapely çokgenleri olarak."""
    sonuc = []
    for halkalar in donustur.halkalar(geometri):
        noktalar = donustur.cokgene_cevir(halkalar[0])
        if len(noktalar) < 3:
            continue
        geo = Polygon(noktalar)
        if not geo.is_valid:
            geo = shapely.make_valid(geo)
        sonuc.extend(g for g in shapely.get_parts(geo) if g.geom_type == "Polygon" and g.area >= 0.01)
    return sonuc


def ayrintili_ulkeler(bolgeler):
    """Ülke id'si -> ayrıntılı çokgenler. Oyunda olmayan ülkenin karada komşusuna değen parçası,
    kaba haritada içine düştüğü (ya da en yakın) ülkeye katılır; adalar çizilmez."""
    with open(ULKE_KAYNAGI, encoding="utf-8") as dosya:
        kayitlar = json.load(dosya)["features"]
    oyundakiler = {b["sahip"] for b in bolgeler}
    ulkeler = {u: [] for u in oyundakiler}
    digerleri = []
    for kayit in kayitlar:
        kod = donustur.ozellik(kayit["properties"], "ADM0_A3")
        if kod in donustur.CIKARILANLAR:
            continue
        cokgenler = cokgenleri_oku(kayit["geometry"])
        if kod in ulkeler:
            ulkeler[kod].extend(cokgenler)
        else:
            digerleri.extend((kod, c) for c in cokgenler)
    eksik = sorted(u for u, c in ulkeler.items() if not c)
    if eksik:
        raise Hata("Ayrıntılı kaynakta çokgeni olmayan ülkeler: %s" % ", ".join(eksik))

    kaba = [(b["sahip"], Polygon(c).buffer(0)) for b in bolgeler for c in b["cokgenler"] if len(c) >= 3]
    kaba_agaci = STRtree([g for _, g in kaba])
    birlesik = {u: shapely.union_all(c) for u, c in ulkeler.items()}
    katilan = []
    for kod, parca in digerleri:
        komsular = [u for u, g in birlesik.items() if g.intersects(parca) and
                    shapely.intersection(g.boundary, parca.boundary).length > 0.02]
        if not komsular:
            continue
        nokta = parca.representative_point()
        yakin = kaba[kaba_agaci.nearest(nokta)][0]
        hedef = yakin if yakin in komsular else max(
            komsular, key=lambda u: shapely.intersection(birlesik[u].boundary, parca.boundary).length)
        ulkeler[hedef].append(parca)
        katilan.append("%s→%s" % (kod, hedef))
    print("Komşusuna katılan küçük ülke parçaları: %s" % (", ".join(sorted(set(katilan))) or "yok"))
    return ulkeler


def tohumlari_bul(bolgeler):
    """Ülke id'si -> [(konum, bölge id'si)]. Dünyayı kurarken seçilen şehirlerin aynısıdır; sonradan
    komşusuna katılan küçük bölgelerin şehirleri, katıldıkları bölgenin tohumu sayılır."""
    ulkeler = donustur.ulkeleri_oku(donustur.ULKE_KAYNAGI)
    sehirler = donustur.sehirleri_oku(donustur.SEHIR_KAYNAGI)
    parcalar = donustur.parcalari_hazirla(ulkeler)
    secilenler, _ = donustur.tohumlari_sec(ulkeler, parcalar, sehirler)

    ulke_bolgeleri = {}
    for b in bolgeler:
        ulke_bolgeleri.setdefault(b["sahip"], []).append(b)
    sonuc = {}
    for ulke_id, liste in ulke_bolgeleri.items():
        kalan = {b["id"]: b["ad"] for b in liste}
        sekiller = {b["id"]: shapely.union_all([Polygon(c).buffer(0) for c in b["cokgenler"] if len(c) >= 3])
                    for b in liste}
        tohumlar = []
        for sehir in secilenler[ulke_id]:
            nokta = Point(sehir["konum"])
            # Bölge, tohum şehrinin adını taşır (aynı adlı iki şehir olabilir: yakın olan); adı kalmamış
            # şehir komşusuna katılmıştır.
            adaylar = [i for i, ad in kalan.items() if ad == sehir["ad"]]
            bolge_id = min(adaylar or sekiller, key=lambda i: sekiller[i].distance(nokta))
            if adaylar:
                del kalan[bolge_id]
            tohumlar.append((sehir["konum"], bolge_id))
        if not secilenler[ulke_id]:
            tohumlar = [(tuple(liste[0]["etiket"]), liste[0]["id"])]
            kalan.clear()
        if kalan:
            raise Hata("%s: tohumu bulunamayan bölgeler: %s" % (ulke_id, ", ".join(kalan)))
        sonuc[ulke_id] = tohumlar
    return sonuc


# =============================================================================
# 2. Bölgelere kesme
# =============================================================================

def bolgelere_kes(ulkeler, tohumlar, bolgeler):
    """Ülke çokgenlerini tohumlara göre keser. Dönen liste yüzlerdir: {"geo", "ulke", "bolge"}.

    Bütün ülke sınırları ve kesim çizgileri tek bir çizgi ağında ızgaraya oturtulur, sonra ağın
    çevrelediği yüzler çıkarılır; komşu yüzler sınırlarındaki noktaları birebir paylaşır."""
    parcalar = [{"ulke": u, "geo": g, "bolgeler": set(), "tohumlar": []} for u in sorted(ulkeler) for g in ulkeler[u]]
    agac = STRtree([p["geo"] for p in parcalar])
    ulke_parcalari = {}
    for parca in parcalar:
        ulke_parcalari.setdefault(parca["ulke"], []).append(parca)

    # Bir kara parçasını hangi bölgeler böler? Tohumu üstünde olanlar; ayrıca kaba haritada tohumlu
    # toprağı bu parçaya düşenler (ayrıntılı kıyıda şehir yakındaki bir adada kalmış olabilir, bölgenin
    # anakaradaki toprağı yine onundur: ör. Alaska'nın güneydoğu kıyısı).
    bolge_tohumlari = {}
    for ulke_id, liste in tohumlar.items():
        for konum, bolge_id in liste:
            bolge_tohumlari.setdefault(bolge_id, []).append((konum, bolge_id))
            nokta = Point(konum)
            min(ulke_parcalari[ulke_id], key=lambda p: (p["geo"].distance(nokta), -p["geo"].area))["bolgeler"].add(bolge_id)
    kaba = {}
    for b in bolgeler:
        for c in b["cokgenler"]:
            if len(c) < 3:
                continue
            geo = Polygon(c).buffer(0)
            ortusme = [(shapely.intersection(geo, parcalar[i]["geo"]).area, i) for i in agac.query(geo)
                       if parcalar[i]["ulke"] == b["sahip"]]
            if not ortusme:
                continue
            for pay, i in ortusme:
                kaba.setdefault(i, {}).setdefault(b["id"], 0.0)
                kaba[i][b["id"]] += pay
            pay, i = max(ortusme)
            tohumlu = any(geo.distance(Point(k)) <= donustur.KIYI_PAYI for k, _ in bolge_tohumlari[b["id"]])
            if tohumlu and pay >= 0.25 * geo.area:
                parcalar[i]["bolgeler"].add(b["id"])
    for i, parca in enumerate(parcalar):
        parca["tohumlar"] = [t for b in sorted(parca["bolgeler"]) for t in bolge_tohumlari[b]]
        # Tohumu olmayan ada, kaba haritada en çok üstüne düştüğü bölgenindir.
        paylar = {b: p for b, p in kaba.get(i, {}).items() if p > 0.0}
        parca["ada_bolgesi"] = max(paylar, key=paylar.get) if paylar else None

    cizgiler = []
    for parca in parcalar:
        cizgiler.append(LineString(parca["geo"].exterior.coords))
        cizgiler.extend(LineString(d.coords) for d in parca["geo"].interiors)
        if len(parca["tohumlar"]) >= 2:
            noktalar = MultiPoint([t[0] for t in parca["tohumlar"]])
            kenarlar = voronoi_diagram(noktalar, envelope=parca["geo"].buffer(50.0).envelope, edges=True)
            kesim = shapely.intersection(kenarlar, parca["geo"])
            if not kesim.is_empty:
                cizgiler.append(kesim)
    ag = shapely.unary_union(cizgiler, grid_size=IZGARA)
    yuzler = []
    for geo in shapely.get_parts(shapely.polygonize(shapely.get_parts(ag))):
        nokta = geo.representative_point()
        sahipler = [parcalar[i] for i in agac.query(nokta, predicate="intersects")]
        if not sahipler:
            continue
        parca = min(sahipler, key=lambda p: p["geo"].area)
        p = nokta.coords[0]
        if parca["tohumlar"]:
            bolge = min(parca["tohumlar"], key=lambda t: donustur.uzaklik(t[0], p))[1]
        else:
            # Kaba haritada hiç olmayan ada bütünüyle en yakın tohumun bölgesine girer.
            bolge = parca["ada_bolgesi"] or min(
                tohumlar[parca["ulke"]], key=lambda t: parca["geo"].distance(Point(t[0])))[1]
        yuzler.append({"geo": geo, "ulke": parca["ulke"], "bolge": bolge})
    return yuzler


def kirpintilari_kat(yuzler):
    """Bölgenin ana gövdesinden kopmuş küçük kara parçasını, en uzun sınırı paylaştığı aynı ülkeden
    bölgeye katar (bkz. dunya_donustur.kirpintilari_kat). Kaç yüzün taşındığını döndürür."""
    kenarlar = {}
    for i, yuz in enumerate(yuzler):
        for halka in [yuz["geo"].exterior] + list(yuz["geo"].interiors):
            n = halka_noktalari(halka)
            for k in range(len(n)):
                kenarlar.setdefault(donustur.kenar_anahtari(n[k], n[(k + 1) % len(n)]), []).append(i)
    komsular = [{} for _ in yuzler]
    for (p, q), sahipler in kenarlar.items():
        if len(sahipler) == 2 and sahipler[0] != sahipler[1]:
            a, b = sahipler
            boy = donustur.uzaklik(p, q)
            komsular[a][b] = komsular[a].get(b, 0.0) + boy
            komsular[b][a] = komsular[b].get(a, 0.0) + boy
    tasinan = 0
    for _ in range(12):
        en_buyuk = {}
        for yuz in yuzler:
            en_buyuk[yuz["bolge"]] = max(en_buyuk.get(yuz["bolge"], 0.0), yuz["geo"].area)
        degisti = False
        for i, yuz in enumerate(yuzler):
            alan = yuz["geo"].area
            if alan >= KIRPINTI_ALANI or alan >= en_buyuk[yuz["bolge"]]:
                continue
            paylasim = {}
            for j, boy in komsular[i].items():
                if yuzler[j]["ulke"] == yuz["ulke"]:
                    paylasim[yuzler[j]["bolge"]] = paylasim.get(yuzler[j]["bolge"], 0.0) + boy
            if not paylasim or yuz["bolge"] in paylasim:
                continue
            yuz["bolge"] = max(paylasim, key=paylasim.get)
            tasinan += 1
            degisti = True
        if not degisti:
            break
    return tasinan


# =============================================================================
# 3. Topoloji: halkalar ve ortak sınır zincirleri
# =============================================================================

class Topoloji:
    """Bölge çokgenleri, paylaşılan sınır zincirlerinden kurulur: bir zincir değişince iki yanındaki
    çokgenler de aynı biçimde değişir, aralarında boşluk ya da örtüşme kalmaz."""

    def __init__(self, yuzler):
        self.zincirler = []      # {"a", "b" (denizse ""), "noktalar", "tur"}
        self.halkalar = []       # {"bolge", "zincirler": [(sıra, ters mi)]}
        self._kur(yuzler)

    def _kur(self, yuzler):
        ulke = {y["bolge"]: y["ulke"] for y in yuzler}
        # Aynı bölgenin yüzleri arasındaki dikişler atılınca kalan yönlü kenarlar bölgenin çevresidir.
        yonlu = {}
        for yuz in yuzler:
            geo = shapely.geometry.polygon.orient(yuz["geo"])
            for halka in [geo.exterior] + list(geo.interiors):
                n = halka_noktalari(halka)
                for k in range(len(n)):
                    p, q = n[k], n[(k + 1) % len(n)]
                    if p == q:
                        continue
                    yonlu[(p, q)] = yuz["bolge"]
        cevre = {}
        for (p, q), bolge in yonlu.items():
            karsi = yonlu.get((q, p), "")
            if karsi != bolge:
                cevre[(p, q)] = (bolge, karsi)

        # Halkaları izle: bir noktadan çıkan birden çok kenar varsa en sağa dönen seçilir (bölge iki
        # parçasıyla tek noktada değiyorsa parçalar ayrı halka olur).
        cikanlar = {}
        for (p, q), (bolge, _) in cevre.items():
            cikanlar.setdefault((bolge, p), []).append(q)
        kullanilan = set()
        zincir_dizini = {}
        for bas in sorted(cevre):
            if bas in kullanilan:
                continue
            bolge = cevre[bas][0]
            kenarlar = []
            p, q = bas
            while (p, q) not in kullanilan:
                kullanilan.add((p, q))
                kenarlar.append((p, q))
                adaylar = [r for r in cikanlar[(bolge, q)] if (q, r) not in kullanilan]
                if not adaylar:
                    break
                if len(adaylar) > 1:
                    gelen = math.atan2(p[1] - q[1], p[0] - q[0])
                    adaylar.sort(key=lambda r: (math.atan2(r[1] - q[1], r[0] - q[0]) - gelen) % (2 * math.pi),
                                 reverse=True)
                p, q = q, adaylar[0]
            self._halkayi_ekle(bolge, kenarlar, cevre, zincir_dizini, ulke)

    def _halkayi_ekle(self, bolge, kenarlar, cevre, dizin, ulke):
        n = len(kenarlar)
        karsi = [cevre[k][1] for k in kenarlar]
        # Komşunun değiştiği köşeden başla; hiç değişmiyorsa (ada) en küçük noktadan (iki yönde aynı).
        bas = next((i for i in range(n) if karsi[i] != karsi[i - 1]), None)
        if bas is None:
            bas = min(range(n), key=lambda i: kenarlar[i][0])
        parcalar = []
        i = 0
        while i < n:
            diger = karsi[(bas + i) % n]
            noktalar = [kenarlar[(bas + i) % n][0]]
            while i < n and karsi[(bas + i) % n] == diger:
                noktalar.append(kenarlar[(bas + i) % n][1])
                i += 1
            parcalar.append((diger, noktalar))
        siralar = []
        for diger, noktalar in parcalar:
            anahtar = tuple(noktalar)
            ters = tuple(reversed(noktalar))
            if ters in dizin and diger != "":
                siralar.append((dizin[ters], True))
                continue
            tur = "kiyi" if diger == "" else ("ic" if ulke[bolge] == ulke[diger] else "ulke")
            dizin[anahtar] = len(self.zincirler)
            siralar.append((len(self.zincirler), False))
            self.zincirler.append({"a": bolge, "b": diger, "noktalar": noktalar, "tur": tur})
        self.halkalar.append({"bolge": bolge, "zincirler": siralar})

    def halka(self, h, noktalar):
        """Halkanın noktaları; `noktalar[i]`, i. zincirin (sadeleşmiş ya da kıvrılmış) hâlidir."""
        sonuc = []
        for sira, ters in h["zincirler"]:
            parca = noktalar[sira]
            sonuc.extend(list(reversed(parca))[:-1] if ters else parca[:-1])
        return sonuc


# =============================================================================
# 4. Sınırların son biçimi
# =============================================================================

def sadelestir(noktalar, pay):
    if len(noktalar) < 3 or pay <= 0.0:
        return list(noktalar)
    kapali = noktalar[0] == noktalar[-1]
    if kapali:
        # Kapalı çizgi (ada) iki yarıda sadeleşir ki tek noktaya çökmesin.
        orta = max(range(len(noktalar)), key=lambda i: donustur.uzaklik(noktalar[0], noktalar[i]))
        if orta in (0, len(noktalar) - 1):
            return list(noktalar)
        return sadelestir(noktalar[:orta + 1], pay)[:-1] + sadelestir(noktalar[orta:], pay)
    return [tuple(p) for p in LineString(noktalar).simplify(pay, preserve_topology=False).coords]


def _yumusak(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3.0 - 2.0 * t)


def dogallastir(noktalar, tohum, genlik):
    """Düz kesim çizgisini, uçları yerinde kalacak biçimde hafifçe kıvırır."""
    hat = LineString(noktalar)
    boy = hat.length
    if boy < 2.5 or genlik <= 0.0:
        return list(noktalar)
    genlik = min(genlik, boy * DOGAL_GENLIK_ORANI)
    rastgele = random.Random(tohum)
    dalgalar = []
    for dalga_boyu, agirlik in DOGAL_DALGALAR:
        if dalga_boyu > boy * 1.5:
            continue
        adet = int(boy / dalga_boyu) + 3
        dalgalar.append((dalga_boyu, agirlik, rastgele.random(),
                         [(rastgele.uniform(-1, 1), rastgele.uniform(-1, 1)) for _ in range(adet)]))
    adim_sayisi = max(2, round(boy / DOGAL_ADIM))
    uc = min(5.0, boy / 3.0)
    sonuc = [noktalar[0]]
    for i in range(1, adim_sayisi):
        s = boy * i / adim_sayisi
        p = hat.interpolate(s)
        dx = dy = 0.0
        for dalga_boyu, agirlik, kayma, degerler in dalgalar:
            t = s / dalga_boyu + kayma
            k = int(t)
            f = _yumusak(t - k)
            dx += agirlik * (degerler[k][0] * (1 - f) + degerler[k + 1][0] * f)
            dy += agirlik * (degerler[k][1] * (1 - f) + degerler[k + 1][1] * f)
        pencere = _yumusak(s / uc) * _yumusak((boy - s) / uc)
        q = yuvarla((p.x + dx * genlik * pencere, p.y + dy * genlik * pencere))
        if q != sonuc[-1]:
            sonuc.append(q)
    if sonuc[-1] == noktalar[-1]:
        sonuc.pop()
    sonuc.append(noktalar[-1])
    return sonuc


def sinirlari_bicimlendir(topoloji, pay, dogal, asgari_ada):
    """Zincirleri sadeleştirir, iç sınırları kıvırır. Bir çokgen bozulursa (çizgiler kesişirse) onun
    zincirleri adım adım yumuşatılır; sonunda bütün çokgenler geçerlidir. (noktalar, çokgenler) döner."""
    adet = len(topoloji.zincirler)
    seviye = [0] * adet
    carpan = [1.0, 0.5, 0.25, 0.0]

    def bicim(i):
        z = topoloji.zincirler[i]
        k = carpan[min(seviye[i], 3)]
        if z["tur"] == "ic" and dogal:
            kivrik = dogallastir(z["noktalar"], "%s|%s|%s" % (z["a"], z["b"], z["noktalar"][0]), DOGAL_GENLIK * k)
            return sadelestir(kivrik, pay * k)
        return sadelestir(z["noktalar"], pay * k)

    def suclular(geo, siralar):
        """Bozuk çokgende kesişmenin olduğu yerdeki zincirler (bulunamazsa hepsi): yalnızca onlar
        yumuşatılır, bölgenin öteki sınırları kıvrık kalır."""
        yer = re.search(r"\[(\S+) (\S+)\]", shapely.is_valid_reason(geo))
        adaylar = [i for i in siralar if seviye[i] < 3]
        if yer:
            nokta = Point(float(yer.group(1)), float(yer.group(2)))
            yakin = [i for i in adaylar if len(noktalar[i]) >= 2 and LineString(noktalar[i]).distance(nokta) < 0.05]
            # Önce kesim çizgileri düzelir; kıyı ve ülke sınırı gerçek yerinde kalsın.
            return [i for i in yakin if topoloji.zincirler[i]["tur"] == "ic"] or yakin or adaylar
        return adaylar

    noktalar = [bicim(i) for i in range(adet)]
    for tur in range(60):
        bozuk = set()
        for h in topoloji.halkalar:
            n = topoloji.halka(h, noktalar)
            siralar = [s for s, _ in h["zincirler"]]
            if len(n) < 3 or Polygon(n).area < 1e-6:
                bozuk.update(i for i in siralar if seviye[i] < 3)
            elif not Polygon(n).is_valid:
                bozuk.update(suclular(Polygon(n), siralar))
        if not bozuk:
            # Halkalar tek tek geçerli; delik ile dış çevre de birbirini kesmemeli.
            for c in cokgenleri_kur(topoloji, noktalar, asgari_ada):
                geo = Polygon(c["noktalar"], c["delikler"])
                if c["delikler"] and not geo.is_valid:
                    bozuk.update(suclular(geo, c["zincirler"]))
        if not bozuk:
            break
        for i in bozuk:
            seviye[i] += 1
            noktalar[i] = bicim(i)

    if dogal:
        icler = [seviye[i] for i in range(adet) if topoloji.zincirler[i]["tur"] == "ic"]
        print("Doğal bölge sınırı: %d tam, %d yumuşatılmış, %d düz" % (
            icler.count(0), icler.count(1) + icler.count(2), icler.count(3)))
    cokgenler = cokgenleri_kur(topoloji, noktalar, asgari_ada)
    return noktalar, cokgenler


def cokgenleri_kur(topoloji, noktalar, asgari_ada):
    """Halkalardan bölge çokgenleri: {"bolge", "dis", "delikler", "zincirler"}. Küçük adacıklar atılır
    (bölgenin tek parçası değilse)."""
    dislar, delikler = [], []
    for h in topoloji.halkalar:
        n = topoloji.halka(h, noktalar)
        if len(n) < 3:
            continue
        alan = 0.0
        for (x1, y1), (x2, y2) in zip(n, n[1:] + n[:1]):
            alan += x1 * y2 - x2 * y1
        ada = all(topoloji.zincirler[s]["b"] == "" for s, _ in h["zincirler"])
        kayit = {"bolge": h["bolge"], "noktalar": n, "alan": abs(alan) * 0.5, "ada": ada, "delikler": [],
                 "zincirler": [s for s, _ in h["zincirler"]]}
        (dislar if alan > 0.0 else delikler).append(kayit)
    en_buyuk = {}
    for d in dislar:
        en_buyuk[d["bolge"]] = max(en_buyuk.get(d["bolge"], 0.0), d["alan"])
    dislar = [d for d in dislar if not (d["ada"] and d["alan"] < asgari_ada and d["alan"] < en_buyuk[d["bolge"]])]
    bolge_dislari = {}
    for d in dislar:
        bolge_dislari.setdefault(d["bolge"], []).append(d)
    for delik in delikler:
        nokta = Point(delik["noktalar"][0])
        for d in sorted(bolge_dislari.get(delik["bolge"], []), key=lambda k: k["alan"]):
            if d["alan"] > delik["alan"] and Polygon(d["noktalar"]).buffer(1e-6).covers(nokta):
                d["delikler"].append(delik["noktalar"])
                d["zincirler"].extend(delik["zincirler"])
                break
    return dislar


# =============================================================================
# 5. Göller ve nehirler
# =============================================================================

def golleri_oku(kara):
    with open(GOL_KAYNAGI, encoding="utf-8") as dosya:
        kayitlar = json.load(dosya)["features"]
    sonuc = []
    for kayit in kayitlar:
        if float(kayit["properties"].get("scalerank") or 99) > GOL_AZAMI_SIRA or kayit["geometry"] is None:
            continue
        for halkalar in donustur.halkalar(kayit["geometry"]):
            dis = [yuvarla(donustur.duzleme_cevir(*p[:2])) for p in halkalar[0]]
            icler = [[yuvarla(donustur.duzleme_cevir(*p[:2])) for p in h] for h in halkalar[1:]]
            geo = shapely.make_valid(Polygon(dis, [i for i in icler if len(i) >= 4]))
            geo = shapely.intersection(geo, kara)
            for parca in shapely.get_parts(geo):
                if parca.geom_type == "Polygon" and parca.area >= ASGARI_GOL:
                    parca = parca.simplify(SADELESTIRME)
                    sonuc.append({"noktalar": halka_noktalari(parca.exterior),
                                  "delikler": [halka_noktalari(d) for d in parca.interiors if Polygon(d).area > 0.4]})
    return sonuc


def nehirleri_oku(kara, goller):
    """Karaya kırpılmış nehir çizgileri: (büyüklük sırası, noktalar). Göllerin içinden geçmez."""
    with open(NEHIR_KAYNAGI, encoding="utf-8") as dosya:
        kayitlar = json.load(dosya)["features"]
    gol_alani = shapely.union_all([Polygon(g["noktalar"]) for g in goller]) if goller else None
    sonuc = []
    for kayit in kayitlar:
        o = kayit["properties"]
        sira = float(o.get("scalerank") or 99)
        if o.get("featurecla") != "River" or sira > NEHIR_AZAMI_SIRA or kayit["geometry"] is None:
            continue
        g = kayit["geometry"]
        for koordinatlar in ([g["coordinates"]] if g["type"] == "LineString" else g["coordinates"]):
            noktalar = []
            for p in koordinatlar:
                q = donustur.duzleme_cevir(*p[:2])
                if not noktalar or noktalar[-1] != q:
                    noktalar.append(q)
            if len(noktalar) < 2 or max(p[0] for p in noktalar) - min(p[0] for p in noktalar) > 2000:
                continue
            hat = shapely.intersection(LineString(noktalar), kara)
            if gol_alani is not None:
                hat = shapely.difference(hat, gol_alani)
            hat = shapely.line_merge(hat) if hat.geom_type == "MultiLineString" else hat
            for parca in shapely.get_parts(hat):
                if parca.geom_type != "LineString" or parca.length < 1.5:
                    continue
                sade = [yuvarla(p) for p in parca.simplify(NEHIR_SADELESTIRME).coords]
                sade = [p for i, p in enumerate(sade) if i == 0 or p != sade[i - 1]]
                if len(sade) >= 2:
                    sonuc.append((int(sira), sade))
    return sonuc


# =============================================================================
# 6. Ağlar
# =============================================================================

def ucgenle(dis, delikler):
    """Delikli çokgenin üçgen indisleri; noktalar dış halka ve ardından deliklerdir."""
    noktalar = list(dis)
    sonlar = [len(noktalar)]
    for d in delikler:
        noktalar.extend(d)
        sonlar.append(len(noktalar))
    indisler = mapbox_earcut.triangulate_float64(np.asarray(noktalar, dtype=np.float64).reshape(-1, 2),
                                                 np.asarray(sonlar, dtype=np.uint32))
    return noktalar, indisler.astype(np.int64)


def gonyeler(noktalar):
    """Her noktada çizginin artı yanına (yönün saat yönünün tersine dik) dönük gönye yönü."""
    n = np.asarray(noktalar, dtype=np.float64)
    fark = np.diff(n, axis=0)
    boy = np.maximum(np.hypot(fark[:, 0], fark[:, 1]), 1e-9)
    yon = fark / boy[:, None]
    kapali = len(n) > 3 and np.allclose(n[0], n[-1])
    gelen = np.vstack([yon[-1] if kapali else yon[0], yon])
    giden = np.vstack([yon, yon[0] if kapali else yon[-1]])
    dik_gelen = np.column_stack([gelen[:, 1], -gelen[:, 0]])
    dik_giden = np.column_stack([giden[:, 1], -giden[:, 0]])
    g = dik_gelen + dik_giden
    uzunluk = np.hypot(g[:, 0], g[:, 1])
    g = np.where(uzunluk[:, None] > 1e-6, g / np.maximum(uzunluk, 1e-9)[:, None], dik_giden)
    ic = np.maximum(np.sum(g * dik_giden, axis=1), 1.0 / AZAMI_GONYE)
    return g / ic[:, None]


def parca_sirasi(x, y):
    sutun = min(PARCA_SUTUN - 1, max(0, int(x / donustur.HARITA_GENISLIGI * PARCA_SUTUN)))
    satir = min(PARCA_SATIR - 1, max(0, int(y / donustur.HARITA_YUKSEKLIGI * PARCA_SATIR)))
    return satir * PARCA_SUTUN + sutun


class DolguAgi:
    """Parçalara bölünmüş üçgen ağı. Köşenin bölgesi CUSTOM0'da (16 bit) durur."""

    def __init__(self):
        self.parcalar = {}

    def ekle(self, parca, noktalar, indisler, bolge):
        """Üçgenleri ekler; (parça, ilk köşe) döndürür."""
        p = self.parcalar.setdefault(parca, {"n": [], "i": [], "k": [], "adet": 0})
        p["n"].append(np.asarray(noktalar, dtype=np.float32))
        p["i"].append(indisler + p["adet"])
        p["k"].append(np.tile(np.array([bolge & 255, bolge >> 8, 0, 255], dtype=np.uint8), (len(noktalar), 1)))
        bas = p["adet"]
        p["adet"] += len(noktalar)
        return parca, bas

    def siralar(self):
        return {p: i for i, p in enumerate(sorted(self.parcalar))}

    def yaz(self):
        return [{"kose": dizi(np.vstack(p["n"]), "<f4"), "bilgi": dizi(np.vstack(p["k"]), "u1"),
                 "indis": dizi(np.concatenate(p["i"]), "<i4")} for _, p in sorted(self.parcalar.items())]


class CizgiAgi:
    """Parçalara bölünmüş çizgi ağı. Her nokta için iki köşe vardır (UV = ± gönye) ve köşeler üçgen
    şeridi (triangle strip) sırasındadır; her çizginin başında ve sonunda birer köşe yinelenir ki
    çizgiler tek şeritte art arda dizilebilsin (aradaki üçgenlerin alanı sıfırdır). CUSTOM0: a bölgesi
    (15 bit) + yan (1 bit), b bölgesi (16 bit; yoksa 65535)."""

    def __init__(self):
        self.parcalar = {}

    def ekle(self, parca, noktalar, a, b):
        """Çizgiyi ekler; (parça, ilk köşe, köşe sayısı) döndürür (yinelenen köşeler dahil)."""
        p = self.parcalar.setdefault(parca, {"n": [], "u": [], "k": [], "adet": 0})
        n = np.asarray(noktalar, dtype=np.float32)
        g = gonyeler(noktalar).astype(np.float32)
        adet = len(n)
        uv = np.empty((adet * 2, 2), dtype=np.float32)
        uv[0::2] = g
        uv[1::2] = -g
        # Gönye 1/256'ya yuvarlanır: gözle fark edilmez, dosya küçülür.
        uv = np.round(uv * 256.0) / 256.0
        k = np.empty((adet * 2, 4), dtype=np.uint8)
        k[:, 0] = a & 255
        k[0::2, 1] = (a >> 8) | 128
        k[1::2, 1] = a >> 8
        k[:, 2] = b & 255
        k[:, 3] = b >> 8
        sira = np.concatenate([[0], np.arange(adet * 2), [adet * 2 - 1]])
        p["n"].append(np.repeat(n, 2, axis=0)[sira])
        p["u"].append(uv[sira])
        p["k"].append(k[sira])
        bas = p["adet"]
        p["adet"] += len(sira)
        return parca, bas, len(sira)

    def yaz(self):
        return [{"kose": dizi(np.vstack(p["n"]), "<f4"), "yon": dizi(np.vstack(p["u"]), "<f4"),
                 "bilgi": dizi(np.vstack(p["k"]), "u1")} for _, p in sorted(self.parcalar.items())]

    def siralar(self):
        """Parça numarası -> yazılan listedeki sırası."""
        return {p: i for i, p in enumerate(sorted(self.parcalar))}


def dizi(veri, tur):
    """Diziyi [bayt sayısı, base64(deflate)] olarak yazar."""
    ham = np.asarray(veri).astype(tur).tobytes()
    return [len(ham), base64.b64encode(zlib.compress(ham, 9)).decode("ascii")]


# =============================================================================
# Ana akış
# =============================================================================

def agi_kur(topoloji, noktalar, cokgenler, bolge_sirasi, etiketler, tek_parca=False):
    """Dolgu, kara sınırı ve kıyı ağları. Her çokgene "yer", her zincire (parça, ilk köşe, köşe) yazılır.
    Uzak düzey tek parçadır: orada zaten bütün dünya ekrandadır."""
    dolgu, kara_siniri, kiyi = DolguAgi(), CizgiAgi(), CizgiAgi()

    def parca_sec(x, y):
        return 0 if tek_parca else parca_sirasi(x, y)

    kullanilan = {}
    for c in sorted(cokgenler, key=lambda k: bolge_sirasi[k["bolge"]]):
        x, y = c["noktalar"][0] if c["ada"] else etiketler[c["bolge"]]
        n, i = ucgenle(c["noktalar"], c["delikler"])
        if len(i) == 0:
            raise Hata("%s: çokgen üçgenlenemedi (%d nokta)" % (c["bolge"], len(n)))
        c["yer"] = dolgu.ekle(parca_sec(x, y), n, i, bolge_sirasi[c["bolge"]])
        for s in c["zincirler"]:
            kullanilan[s] = None
    for s in sorted(kullanilan):
        z = topoloji.zincirler[s]
        n = noktalar[s]
        if len(n) < 2:
            continue
        # Zinciri kuran halka artı alanlıdır (bölge gidiş yönünün bir yanında kalır). Çizginin artı yanı
        # her zaman `a` olsun diye çizgi ters yazılır.
        kullanilan[s] = (kiyi if z["b"] == "" else kara_siniri).ekle(
            parca_sec(*n[len(n) // 2]), list(reversed(n)), bolge_sirasi[z["a"]],
            65535 if z["b"] == "" else bolge_sirasi[z["b"]])
    return dolgu, kara_siniri, kiyi, {s: y for s, y in kullanilan.items() if y is not None}


def main():
    for yol in (ULKE_KAYNAGI, GOL_KAYNAGI, NEHIR_KAYNAGI):
        if not yol.exists():
            sys.exit("Kaynak yok: %s (adres için dosyanın başına bak)" % yol)
    veri = donustur.bolge_verisini_oku()
    bolgeler = veri["bolgeler"]
    bolge_sirasi = {b["id"]: i for i, b in enumerate(bolgeler)}

    ulkeler = ayrintili_ulkeler(bolgeler)
    tohumlar = tohumlari_bul(bolgeler)
    yuzler = bolgelere_kes(ulkeler, tohumlar, bolgeler)
    tasinan = kirpintilari_kat(yuzler)
    topoloji = Topoloji(yuzler)
    noktalar, cokgenler = sinirlari_bicimlendir(topoloji, SADELESTIRME, True, ASGARI_ADA)
    # Uzak düzey, yakın düzeyin sınırlarından sadeleşir (geçişte şekiller zıplamasın).
    uzak_topoloji = Topoloji.__new__(Topoloji)
    uzak_topoloji.halkalar = topoloji.halkalar
    uzak_topoloji.zincirler = [dict(z, noktalar=n) for z, n in zip(topoloji.zincirler, noktalar)]
    uzak_noktalar, uzak_cokgenler = sinirlari_bicimlendir(uzak_topoloji, UZAK_SADELESTIRME, False, UZAK_ASGARI_ADA)

    hatalar = []
    parcalari = {}
    for c in cokgenler:
        parcalari.setdefault(c["bolge"], []).append(c)
    eksik = [b["id"] for b in bolgeler if b["id"] not in parcalari]
    if eksik:
        hatalar.append("Toprağı kalmayan bölgeler: %s" % ", ".join(eksik))
    sekiller = {}
    for bolge_id, liste in parcalari.items():
        liste.sort(key=lambda c: -c["alan"])
        geolar = [Polygon(c["noktalar"], c["delikler"]) for c in liste]
        for g in geolar:
            if not g.is_valid:
                hatalar.append("%s: geçersiz çokgen (%s)" % (bolge_id, shapely.is_valid_reason(g)))
        sekiller[bolge_id] = geolar
    if hatalar:
        raise Hata("\n  ".join(hatalar[:20]))
    kara = shapely.union_all([g for l in sekiller.values() for g in l], grid_size=IZGARA)
    toplam = sum(g.area for l in sekiller.values() for g in l)
    if abs(kara.area - toplam) > 1e-4 * toplam:
        raise Hata("Çokgenler örtüşüyor: toplam alan %.1f, birleşimin alanı %.1f" % (toplam, kara.area))

    # Etiket noktası (ad ve kartların yeri) oyunun kendi verisidir; yeni kıyılarda denize ya da komşuya
    # düştüyse yalnızca çizim için bölgenin içindeki en ferah noktaya taşınır.
    etiketler, kayan = {}, []
    for b in bolgeler:
        en_buyuk = sekiller[b["id"]][0]
        nokta = Point(b["etiket"])
        ic = polylabel(en_buyuk, tolerance=0.2)
        ferahlik = en_buyuk.exterior.distance(ic)
        if en_buyuk.contains(nokta) and en_buyuk.exterior.distance(nokta) >= 0.4 * ferahlik:
            etiketler[b["id"]] = tuple(b["etiket"])
        else:
            etiketler[b["id"]] = donustur.yuvarla(ic.coords[0])
            kayan.append(b["id"])

    goller = golleri_oku(kara)
    nehirler = nehirleri_oku(kara, goller)

    # Komşuluk karşılaştırması: çizimde sınırdaş görünen bölgeler ile oyunun komşuluk listesi.
    gorunen = {}
    for s in {s for c in cokgenler for s in c["zincirler"]}:
        z = topoloji.zincirler[s]
        if z["b"] != "":
            k = donustur.kenar_anahtari(z["a"], z["b"])
            gorunen[k] = gorunen.get(k, 0.0) + LineString(noktalar[s]).length
    oyun = {donustur.kenar_anahtari(b["id"], k) for b in bolgeler for k in b["kara_komsulari"]}
    fazla = {k: v for k, v in gorunen.items() if k not in oyun}
    eksik_komsu = {k for k in oyun if k not in gorunen}

    dolgu, kara_siniri, kiyi, kullanilan = agi_kur(topoloji, noktalar, cokgenler, bolge_sirasi, etiketler)
    u_dolgu, u_kara, u_kiyi, _ = agi_kur(uzak_topoloji, uzak_noktalar, uzak_cokgenler, bolge_sirasi, etiketler,
                                           tek_parca=True)

    gol_agi, gol_kiyisi = DolguAgi(), CizgiAgi()
    for g in goller:
        n, i = ucgenle(g["noktalar"], g["delikler"])
        gol_agi.ekle(0, n, i, 0)
        for halka in [g["noktalar"]] + g["delikler"]:
            gol_kiyisi.ekle(0, halka + halka[:1], 0, 65535)
    nehir_agi = CizgiAgi()
    for sira, n in nehirler:
        nehir_agi.ekle(0, n, sira, 65535)

    # Dokunma için bölge çokgenleri: dış halka, dolgu ağındaki köşe aralığıdır. Kutu: x, y, genişlik, yükseklik.
    dolgu_sirasi = dolgu.siralar()
    cokgen_kaydi, cokgen_kutusu = [], []
    for b in bolgeler:
        for c in parcalari[b["id"]]:
            n = np.asarray(c["noktalar"])
            cokgen_kaydi.append((bolge_sirasi[b["id"]], dolgu_sirasi[c["yer"][0]], c["yer"][1], len(n)))
            alt, ust = n.min(axis=0), n.max(axis=0)
            cokgen_kutusu.append((alt[0], alt[1], ust[0] - alt[0], ust[1] - alt[1], c["alan"]))
    # Çerçeveler için sınırlar: a, b (kıyıda -1), çizgi ağındaki parça, ilk köşe, köşe sayısı.
    kara_sirasi, kiyi_sirasi = kara_siniri.siralar(), kiyi.siralar()
    sinir_kaydi = []
    for s in sorted(kullanilan, key=lambda i: (topoloji.zincirler[i]["a"], topoloji.zincirler[i]["b"], i)):
        z, (parca, ilk, adet) = topoloji.zincirler[s], kullanilan[s]
        deniz = z["b"] == ""
        sinir_kaydi.append((bolge_sirasi[z["a"]], -1 if deniz else bolge_sirasi[z["b"]],
                            (kiyi_sirasi if deniz else kara_sirasi)[parca], ilk, adet))

    # Ülke adlarının yerleşimi için her bölgenin alanı, ağırlık merkezi ve ikinci momentleri.
    momentler = np.zeros((len(bolgeler), 6), dtype=np.float64)
    for b in bolgeler:
        m = momentler[bolge_sirasi[b["id"]]]
        for c in parcalari[b["id"]]:
            n, i = ucgenle(c["noktalar"], c["delikler"])
            u = np.asarray(n)[i].reshape(-1, 3, 2)
            p, q, r = u[:, 0], u[:, 1], u[:, 2]
            a = np.abs((q[:, 0] - p[:, 0]) * (r[:, 1] - p[:, 1]) - (q[:, 1] - p[:, 1]) * (r[:, 0] - p[:, 0])) * 0.5
            t = p + q + r
            m[0] += a.sum()
            m[1] += (a * t[:, 0]).sum() / 3.0
            m[2] += (a * t[:, 1]).sum() / 3.0
            m[3] += (a * (t[:, 0] ** 2 + p[:, 0] ** 2 + q[:, 0] ** 2 + r[:, 0] ** 2)).sum() / 12.0
            m[4] += (a * (t[:, 1] ** 2 + p[:, 1] ** 2 + q[:, 1] ** 2 + r[:, 1] ** 2)).sum() / 12.0
            m[5] += (a * (t[:, 0] * t[:, 1] + p[:, 0] * p[:, 1] + q[:, 0] * q[:, 1] + r[:, 0] * r[:, 1])).sum() / 12.0

    cikti = {
        "not": "Üretici: tools/ayrinti_uret.py (Natural Earth 1:50m, kamu malı). Elle düzenlenmez. Diziler: "
               "[bayt sayısı, base64(deflate)].",
        "surum": SURUM,
        "bolgeler": [b["id"] for b in bolgeler],
        "cokgenler": dizi(cokgen_kaydi, "<i4"), "cokgen_kutulari": dizi(cokgen_kutusu, "<f4"),
        "sinirlar": dizi(sinir_kaydi, "<i4"),
        "etiketler": dizi([etiketler[b["id"]] for b in bolgeler], "<f4"),
        "momentler": dizi(momentler, "<f8"),
        "yakin": {"dolgu": dolgu.yaz(), "kara_siniri": kara_siniri.yaz(), "kiyi": kiyi.yaz()},
        "uzak": {"dolgu": u_dolgu.yaz(), "kara_siniri": u_kara.yaz(), "kiyi": u_kiyi.yaz()},
        "goller": {"dolgu": gol_agi.yaz(), "kiyi": gol_kiyisi.yaz()},
        "nehirler": nehir_agi.yaz(),
    }
    with open(CIKTI, "w", encoding="utf-8", newline="\n") as dosya:
        json.dump(cikti, dosya, ensure_ascii=False, separators=(",", ":"))
        dosya.write("\n")

    def say(ag, alan="n"):
        return sum(sum(len(d) for d in p[alan]) for p in ag.parcalar.values())

    print("Bölge %d, çokgen %d, kopuk parça taşındı %d, çizim etiketi taşınan bölge %d" % (
        len(bolgeler), len(cokgenler), tasinan, len(kayan)))
    print("Yakın: dolgu %d köşe / %d üçgen, kara sınırı %d nokta, kıyı %d nokta" % (
        say(dolgu), say(dolgu, "i") // 3, say(kara_siniri) // 2, say(kiyi) // 2))
    print("Uzak : dolgu %d köşe / %d üçgen, kara sınırı %d nokta, kıyı %d nokta" % (
        say(u_dolgu), say(u_dolgu, "i") // 3, say(u_kara) // 2, say(u_kiyi) // 2))
    print("Göl %d (%d köşe), nehir %d çizgi (%d nokta)" % (len(goller), say(gol_agi), len(nehirler), say(nehir_agi) // 2))
    print("Komşuluk: oyunda %d; çizimde fazladan %d (toplam %.0f birim), çizimde değmeyen %d" % (
        len(oyun), len(fazla), sum(fazla.values()), len(eksik_komsu)))
    if "--ayrinti" in sys.argv:
        for k, v in sorted(fazla.items(), key=lambda x: -x[1])[:40]:
            print("  fazla %-16s %-16s %6.1f" % (k[0], k[1], v))
        print("  değmeyen:", sorted(eksik_komsu)[:60])
        print("  etiketi taşınan:", kayan)
    print("Yazıldı: %s (%.1f MB)" % (CIKTI.relative_to(KOK), CIKTI.stat().st_size / 1e6))


if __name__ == "__main__":
    try:
        main()
    except Hata as hata:
        sys.exit("DURDU: %s" % hata)
