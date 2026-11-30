"""Bölgelerin arazisini (düz / dağ / çöl) ve nehirli bölge sınırlarını üretir: data/terrain.json.

Kaynak (Natural Earth, kamu malı; tools/kaynak/ altına indirilir, depoya girmez):
  https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_geography_regions_polys.geojson
  https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_rivers_lake_centerlines.geojson

Kurallar (bkz. TASARIM.md 8c):
- Bölge alanının en az DAG_ORANI'i "Range/mtn" çokgenleriyle örtülüyse "dag"; en az COL_ORANI'i
  "Desert" çokgenleriyle örtülüyse "col"; ikisi de tutarsa oranı büyük olan; değilse düz (yazılmaz).
- İki kara bölgesi arasındaki sınırın en az NEHIR_ORANI'i boyunca (NEHIR_PAYI içinde) bir nehir
  akıyorsa o sınır nehirlidir (nehir sınırı oluşturur).
- Çizim için NEHIR_CIZIM_SIRASI ve altındaki (büyük) nehirlerin sadeleştirilmiş çizgileri.

Doğrulama hatası varsa dosya yazılmaz. Çalıştırmak için: python tools/arazi_uret.py
"""
import json
import sys
from pathlib import Path

from shapely.geometry import LineString, MultiPolygon, Polygon, shape
from shapely.ops import unary_union
from shapely.strtree import STRtree

KOK = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(KOK / "tools"))
import dunya_donustur as donustur  # noqa: E402

BOLGELER = KOK / "data" / "regions.json"
BOLGE_KAYNAGI = KOK / "tools" / "kaynak" / "ne_10m_geography_regions_polys.geojson"
NEHIR_KAYNAGI = KOK / "tools" / "kaynak" / "ne_10m_rivers_lake_centerlines.geojson"
CIKTI = KOK / "data" / "terrain.json"

DAG_ORANI = 0.30
COL_ORANI = 0.50
# Sınır olarak sayılan nehirler: Natural Earth scalerank (küçük = büyük nehir).
NEHIR_SINIR_SIRASI = 6
NEHIR_CIZIM_SIRASI = 5
NEHIR_ORANI = 0.30
NEHIR_PAYI = 2.0
SADELESTIRME = 1.0


def projele(halka):
    return [donustur.duzleme_cevir(boylam, enlem) for boylam, enlem in halka]


def cokgeni_projele(geometri):
    """Boylam/enlem çokgenini harita birimine çevirir (kendini kesen olursa düzeltir)."""
    parcalar = []
    cokgenler = [geometri] if geometri.geom_type == "Polygon" else list(geometri.geoms)
    for cokgen in cokgenler:
        dis = projele(cokgen.exterior.coords)
        # Haritanın doğu-batı kenarından taşan (180. boylamı aşan) parçalar atlanır.
        xler = [x for x, _ in dis]
        if max(xler) - min(xler) > donustur.HARITA_GENISLIGI * 0.5:
            continue
        parcalar.append(Polygon(dis, [projele(ic.coords) for ic in cokgen.interiors]).buffer(0))
    return unary_union(parcalar) if parcalar else None


def cizgiyi_projele(geometri):
    cizgiler = [geometri] if geometri.geom_type == "LineString" else list(geometri.geoms)
    sonuc = []
    for cizgi in cizgiler:
        noktalar = projele(cizgi.coords)
        # Kenardan taşan parçayı böl.
        parca = [noktalar[0]]
        for onceki, nokta in zip(noktalar, noktalar[1:]):
            if abs(nokta[0] - onceki[0]) > donustur.HARITA_GENISLIGI * 0.5:
                if len(parca) >= 2:
                    sonuc.append(LineString(parca))
                parca = [nokta]
            else:
                parca.append(nokta)
        if len(parca) >= 2:
            sonuc.append(LineString(parca))
    return sonuc


def main():
    for kaynak in (BOLGE_KAYNAGI, NEHIR_KAYNAGI):
        if not kaynak.exists():
            sys.exit("Kaynak yok: %s (adres için dosyanın başına bak)" % kaynak)
    with open(BOLGELER, encoding="utf-8") as dosya:
        veri = json.load(dosya)
    bolgeler = veri["bolgeler"]

    with open(BOLGE_KAYNAGI, encoding="utf-8") as dosya:
        cografya = json.load(dosya)["features"]
    daglar, coller = [], []
    for ozellik in cografya:
        sinif = ozellik["properties"].get("FEATURECLA")
        if sinif not in ("Range/mtn", "Desert"):
            continue
        cokgen = cokgeni_projele(shape(ozellik["geometry"]))
        if cokgen is None or cokgen.is_empty:
            continue
        (daglar if sinif == "Range/mtn" else coller).append(cokgen)
    dag_birlesik = unary_union(daglar)
    col_birlesik = unary_union(coller)

    arazi = {}
    for bolge in bolgeler:
        cokgen = unary_union([Polygon(c).buffer(0) for c in bolge["cokgenler"] if len(c) >= 3])
        if cokgen.is_empty or cokgen.area <= 0:
            continue
        dag = cokgen.intersection(dag_birlesik).area / cokgen.area
        col = cokgen.intersection(col_birlesik).area / cokgen.area
        if dag >= DAG_ORANI and (dag >= col or col < COL_ORANI):
            arazi[bolge["id"]] = "dag"
        elif col >= COL_ORANI:
            arazi[bolge["id"]] = "col"

    with open(NEHIR_KAYNAGI, encoding="utf-8") as dosya:
        nehir_verisi = json.load(dosya)["features"]
    sinir_nehirleri, cizim_nehirleri = [], []
    for ozellik in nehir_verisi:
        ozellikler = ozellik["properties"]
        if ozellikler.get("featurecla") != "River" or ozellik["geometry"] is None:
            continue
        sira = float(ozellikler.get("scalerank") or 99)
        if sira > NEHIR_SINIR_SIRASI:
            continue
        cizgiler = cizgiyi_projele(shape(ozellik["geometry"]))
        sinir_nehirleri.extend(cizgiler)
        if sira <= NEHIR_CIZIM_SIRASI:
            cizim_nehirleri.extend(cizgiler)
    nehir_alani = unary_union([c.buffer(NEHIR_PAYI) for c in sinir_nehirleri])
    agac = STRtree([nehir_alani] if not isinstance(nehir_alani, MultiPolygon) else list(nehir_alani.geoms))

    kara = {b["id"] for b in bolgeler}
    nehirli = set()
    for sinir in veri["sinirlar"]:
        a, b = sinir.get("a", ""), sinir.get("b", "")
        if a not in kara or b not in kara or len(sinir["noktalar"]) < 2:
            continue
        cizgi = LineString(sinir["noktalar"])
        if cizgi.length <= 0:
            continue
        ortusen = 0.0
        for aday in agac.query(cizgi):
            parca = agac.geometries[aday] if hasattr(agac, "geometries") else aday
            ortusen += cizgi.intersection(parca).length
        if ortusen / cizgi.length >= NEHIR_ORANI:
            nehirli.add(tuple(sorted((a, b))))

    nehirler = []
    for cizgi in cizim_nehirleri:
        sade = cizgi.simplify(SADELESTIRME)
        nehirler.append([[round(x, 1), round(y, 1)] for x, y in sade.coords])

    # Doğrulama.
    hatalar = []
    if not any(t == "dag" for t in arazi.values()):
        hatalar.append("hiç dağlık bölge yok")
    if not any(t == "col" for t in arazi.values()):
        hatalar.append("hiç çöl bölge yok")
    if not nehirli:
        hatalar.append("hiç nehirli sınır yok")
    kara_komsuluk = {tuple(sorted((b["id"], k))) for b in bolgeler for k in b["kara_komsulari"]}
    for cift in nehirli:
        if cift not in kara_komsuluk:
            hatalar.append("nehirli sınır kara komşusu değil: %s" % (cift,))
    if hatalar:
        sys.exit("Doğrulama hatası:\n  " + "\n  ".join(hatalar))

    sonuc = {
        "not": "tools/arazi_uret.py ile Natural Earth'ten üretilir; elle düzenlenmez. Düz bölgeler yazılmaz.",
        "arazi": dict(sorted(arazi.items())),
        "nehirli_sinirlar": sorted([list(c) for c in nehirli]),
        "nehirler": nehirler,
    }
    with open(CIKTI, "w", encoding="utf-8", newline="\n") as dosya:
        json.dump(sonuc, dosya, ensure_ascii=False, separators=(",", ":"))
    dag_sayisi = sum(1 for t in arazi.values() if t == "dag")
    print("Dağ %d, çöl %d bölge; nehirli sınır %d; çizim için %d nehir çizgisi -> %s" % (
        dag_sayisi, len(arazi) - dag_sayisi, len(nehirli), len(nehirler), CIKTI.relative_to(KOK)))


if __name__ == "__main__":
    main()
