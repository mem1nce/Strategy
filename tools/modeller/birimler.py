"""Birim modelleri. Biçim ve ayrıntılar docs/gorsel/modeller/ altındaki referans resimlerden alınmıştır."""
import math, sys
from tezgah import *

PI = math.pi


def zirhli():
    m = Model()
    # Paletler: yuvarlatılmış halka profil, tekerlekler dışarıdan görünür.
    palet = [(-1.0, .42), (-.93, .2), (-.62, .03), (.6, .03), (.93, .22), (1.0, .4), (.9, .52), (-.9, .52)]
    m.levha(LASTIK, palet, .30, .575, pah=.03, ayna=True)
    for i in range(11):  # palet dişleri
        x = -.62 + i * 1.22 / 10
        m.kutu(KOYU, (.045, .28, .03), (x, .4375, .018), pah=0, ayna=True)
    for s in (-1, 1):
        for i in range(4):
            t = (i + .5) / 4
            a = (.62 + t * .33, .03 + t * .2) if s > 0 else (-.62 - t * .33, .03 + t * .18)
            m.kutu(KOYU, (.05, .28, .03), (a[0], .4375, a[1] - .008), (0, -s * .55, 0), pah=0, ayna=True)
    for i in range(5):
        x = -.6 + i * .3
        m.silindir(METAL, .135, .135, .05, (x, .58, .17), (PI / 2, 0, 0), 11, ayna=True)
        m.silindir(CELIK, .085, .07, .03, (x, .61, .17), (-PI / 2, 0, 0), 10, ayna=True)
        m.silindir(KOYU, .03, .03, .02, (x, .63, .17), (PI / 2, 0, 0), 6, ayna=True)
    for x in (-.9, .9):
        m.silindir(CELIK, .1, .1, .05, (x, .58, .33), (PI / 2, 0, 0), 10, ayna=True)
    # Gövde: eğimli ön zırh.
    govde = [(-1.03, .3), (-1.05, .66), (.32, .7), (.98, .52), (1.02, .36), (.8, .2), (-.9, .2)]
    m.levha(EKIP(.94), govde, -.31, .31, pah=.02)
    # Çamurluk ve yan etek panelleri.
    m.levha(EKIP(1), [(-1.05, .5), (-1.05, .66), (.55, .68), (1.03, .47), (1.0, .42), (.86, .48)], .3, .6, pah=.018, ayna=True)
    for i in range(5):
        x = -.79 + i * .345
        z = .27 if i < 4 else .32
        m.kutu(EKIP(.98 if i % 2 else 1.06), (.325, .035, .60 - z), (x, .607, (.62 + z) / 2 - .01), pah=.014, ayna=True)
        for dx in (-.11, .11):
            m.kutu(EKIP(.8), (.025, .02, .025), (x + dx, .628, .55), pah=0, ayna=True)
    m.kutu(METAL, (.07, .29, .16), (1.03, .45, .42), (0, -.5, 0), pah=.012, ayna=True)
    m.kure(ISIK, .045, (.99, .21, .46), dilim=8, ayna=True)
    m.silindir(METAL, .055, .055, .05, (.965, .21, .46), (0, PI / 2, 0), 8, ayna=True)
    m.boru(ACIK, (1.0, .17, .3), (1.07, .17, .26), .02, 5, ayna=True)
    # Motor kapağı, ızgara, egzoz.
    for y in (-.15, .15):
        m.kutu(KOYU, (.34, .25, .02), (-.82, y, .675), pah=0)
        for i in range(5):
            m.kutu(CELIK, (.02, .24, .02), (-.95 + i * .065, y, .69), pah=0)
    m.kutu(METAL, (.06, .5, .16), (-1.06, 0, .5), pah=.01)
    m.kutu(CAM, (.05, .2, .05), (.38, 0, .70), (0, .25, 0), pah=.008)
    # Kule: köşeli, yanakları eğik.
    alt = [(-.6, -.36), (-.6, .36), (-.05, .45), (.3, .4), (.56, .17), (.56, -.17), (.3, -.4), (-.05, -.45)]
    ust = [(-.56, -.27), (-.56, .27), (-.05, .32), (.12, .28), (.3, .13), (.3, -.13), (.12, -.28), (-.05, -.32)]
    m.silindir(KOYU, .4, .4, .08, (-.03, 0, .71), dilim=18)
    m.plan(EKIP(1.04), alt, .74, 1.04, pah=.02, ust=ust)
    m.kutu(EKIP(.92), (.34, .04, .17), (-.33, .375, .87), (-.32, 0, 0.13), pah=.01, ayna=True)
    # Top: kalkan, ısı kılıfı, duman emici, namlu ağzı.
    m.kutu(METAL, (.2, .3, .2), (.5, 0, .87), (0, .15, 0), pah=.02)
    z = .87
    for x0, x1, r in ((.55, .72, .085), (.72, .8, .098), (.8, 1.0, .078), (1.0, 1.14, .1), (1.14, 1.4, .068), (1.4, 1.5, .088)):
        m.silindir(METAL if r < .09 else CELIK if r == .1 else METAL, r, r, x1 - x0, ((x0 + x1) / 2, 0, z), (0, PI / 2, 0), 12)
    m.silindir(KOYU, .05, .05, .01, (1.503, 0, z), (0, PI / 2, 0), 10)
    # Kapaklar, komutan kulesi, makineli.
    m.silindir(EKIP(.9), .15, .14, .07, (-.12, .13, 1.07), dilim=12, pah=.012)
    m.silindir(CAM, .125, .12, .05, (-.12, .13, 1.115), dilim=12)
    m.silindir(EKIP(1.08), .13, .115, .04, (-.12, .13, 1.155), dilim=12, pah=.01)
    m.silindir(EKIP(.9), .12, .12, .04, (-.14, -.16, 1.06), dilim=12, pah=.012)
    m.kutu(METAL, (.05, .05, .1), (.0, .13, 1.2), pah=0)
    m.kutu(METAL, (.2, .06, .07), (.03, .13, 1.26), pah=.008)
    m.boru(METAL, (.1, .13, 1.27), (.38, .13, 1.27), .018)
    m.kutu(onalti("#6B7048"), (.09, .07, .07), (0, .2, 1.25), pah=.006)
    m.kutu(EKIP(.95), (.12, .12, .09), (.1, -.1, 1.07), pah=.012)
    m.kutu(CAM, (.02, .08, .05), (.165, -.1, 1.08), pah=0)
    # Sis atarlar.
    for i, (dx, dz) in enumerate(((0, 0), (.055, .03), (0, .06), (.055, .09))):
        m.silindir(CELIK, .03, .03, .12, (.2 + dx, .43 + .02, .86 + dz), (-.9, .75, 0), 7, ayna=True)
    # Arka sepet.
    for zz in (.8, .9, 1.0):
        m.boru(ACIK, (-.82, -.3, zz), (-.82, .3, zz), .016)
        m.boru(ACIK, (-.6, .32, zz), (-.82, .3, zz), .016, ayna=True)
    for y in (-.3, -.1, .1, .3):
        m.boru(ACIK, (-.82, y, .78), (-.82, y, 1.02), .016)
    m.kutu(onalti("#8B8468"), (.18, .5, .16), (-.7, 0, .87), pah=.03)
    m.boru(KOYU, (-.5, -.22, 1.03), (-.54, -.22, 1.42), .012, 5)
    return m



def topcu():
    """Çekili obüs: iki tekerlek, açık kuyruk kolları, kalkan ve kalkık uzun namlu."""
    m = Model()
    e = .42  # namlu yükselişi
    m.silindir(LASTIK, .36, .36, .17, (.02, .47, .36), (PI / 2, 0, 0), 16, pah=.03, ayna=True)
    m.silindir(METAL, .23, .19, .04, (.02, .565, .36), (-PI / 2, 0, 0), 12, ayna=True)
    for i in range(14):
        a = i * PI / 7
        m.kutu(KOYU, (.05, .175, .07), (.02 + .355 * math.cos(a), .47, .36 + .355 * math.sin(a)), (0, -a, 0), pah=0, ayna=True)
    m.silindir(CELIK, .08, .06, .05, (.02, .59, .36), (-PI / 2, 0, 0), 8, ayna=True)
    for i in range(6):
        a = i * PI / 3
        m.kutu(CELIK, (.03, .02, .03), (.02 + .14 * math.cos(a), .59, .36 + .14 * math.sin(a)), pah=0, ayna=True)
    m.boru(METAL, (.02, -.42, .36), (.02, .42, .36), .06, 8)
    m.kutu(EKIP(.9), (.5, .36, .2), (0, 0, .42), pah=.025)
    # Kuyruk kolları ve pabuçlar.
    for y in (1, -1):
        m.kutu(EKIP(1), (1.15, .13, .13), (-.68, y * .36, .25), (0, -.17, -y * .27), pah=.02)
        m.kutu(EKIP(.88), (.12, .24, .26), (-1.24, y * .51, .13), (0, .35, -y * .27), pah=.02)
        m.boru(METAL, (-1.12, y * .48, .3), (-1.12, y * .48, .44), .02, 5)
        m.boru(METAL, (-1.12, y * .48, .44), (-1.24, y * .51, .5), .02, 5)
        m.boru(ACIK, (-.75, y * .42, .33), (-1.05, y * .5, .30), .02, 5)
    # Kalkan: ortası açık, köşeleri kesik iki kanat ve üst parça.
    kanat = [(.13, .42), (.52, .42), (.56, .72), (.44, 1.06), (.13, 1.1)]
    for y in (1, -1):
        h = [[(.27 - (z - .42) * .28 + d, y * p, z) for p, z in kanat] for d in (0, .05)]
        m.kat(EKIP(1.05), h, pah=.012)
        m.kutu(METAL, (.02, .12, .05), (.21, y * .32, .92), (0, -.27, 0), pah=0)
    m.kutu(EKIP(1.05), (.05, .3, .14), (.1, 0, 1.05), (0, -.27, 0), pah=.01)
    # Beşik, geri tepme silindirleri, namlu.
    yon = Vector((math.cos(e), 0, math.sin(e)))
    dik = Vector((-math.sin(e), 0, math.cos(e)))
    o = Vector((-.12, 0, .68))
    n = lambda t, u=0, y=0: tuple(o + yon * t + dik * u + Vector((0, y, 0)))
    m.kutu(EKIP(.92), (.95, .2, .14), n(.18, -.07), (0, -e, 0), pah=.02)
    m.kutu(METAL, (.3, .26, .24), n(-.28, .06), (0, -e, 0), pah=.025)
    m.boru(METAL, n(-.1, .22), n(.78, .2), .055, 8)
    m.boru(CELIK, n(.76, .2), n(.84, .2), .065, 8)
    m.kutu(EKIP(1), (.09, .2, .28), n(.7, .11), (0, -e, 0), pah=.015)
    for a, b, r in ((-.2, .75, .085), (.75, 1.45, .068), (1.4, 1.46, .09), (1.46, 1.54, .065), (1.54, 1.68, .1)):
        m.boru(METAL if r != .098 else CELIK, n(a, .06), n(b, .06), r, 10)
    m.boru(KOYU, n(1.675, .06), n(1.685, .06), .06, 8)
    # Nişangâh, el çarkı, cephane sandığı ve mermiler.
    m.kutu(CELIK, (.1, .08, .14), (-.1, .22, .92), pah=.01)
    m.silindir(CELIK, .09, .09, .02, (-.2, -.25, .7), (PI / 2, 0, 0), 10)
    m.kutu(onalti('#6B7048'), (.34, .26, .16), (-.62, 0, .09), pah=.015)
    for y in (-.07, .0, .07):
        m.silindir(onalti("#C79B4B"), .03, .03, .24, (-.62, y, .2), (0, PI / 2, 0), 7)
        m.silindir(CELIK, .03, .008, .08, (-.46, y, .2), (0, PI / 2, 0), 7)
    return m



def _asker(egim=0.0):
    """Oyuncak asker: iri kask ve baş, kısa bacak, göğüste çapraz tüfek. Yüzü +x'e bakar, boyu 1."""
    m = Model()
    for y, x in ((.1, .035), (-.1, -.02)):
        # Bot: burnu yuvarlak, kalın tabanlı.
        m.kutu(KOYU, (.17, .11, .03), (x + .025, y, .015), pah=0)
        m.kutu(METAL, (.16, .1, .07), (x + .025, y, .06), pah=.025, ust=(.8, .9))
        m.silindir(METAL, .056, .058, .08, (x, y, .13), dilim=9)
        m.silindir(EKIP(.9), .052, .075, .17, (x * .8, y * .93, .235), dilim=9)
        m.kutu(METAL, (.05, .085, .08), (x + .055, y, .215), pah=.018)
    m.kutu(EKIP(.94), (.17, .27, .08), (0, 0, .31), pah=.025)
    m.kutu(METAL, (.2, .29, .035), (0, 0, .35), pah=0)
    for y in (-.1, 0, .1):
        m.kutu(METAL, (.05, .07, .06), (.095, y, .355), pah=0)
    # Gövde ve yelek.
    m.kutu(EKIP(1), (.19, .29, .22), (0, 0, .47), pah=.04)
    m.kutu(METAL, (.215, .23, .17), (.004, 0, .46), pah=.025)
    for y in (-.06, .06):
        m.kutu(CELIK, (.03, .06, .07), (.11, y, .44), pah=0)
        m.kutu(METAL, (.21, .04, .06), (0, y * 1.35, .56), pah=0)
    # Sırt çantası, rulo mat, anten.
    m.kutu(EKIP(.86), (.13, .24, .22), (-.165, 0, .45), pah=.03)
    m.kutu(EKIP(.98), (.03, .13, .09), (-.235, 0, .41), pah=0)
    m.silindir(ACIK, .06, .06, .29, (-.165, 0, .605), (PI / 2, 0, 0), 11)
    for y in (-.07, .07):
        m.silindir(METAL, .063, .063, .02, (-.165, y, .605), (PI / 2, 0, 0), 11)
    m.boru(KOYU, (-.18, .1, .55), (-.19, .1, .78), .011, 5)
    # Baş, yüz ve kask.
    m.silindir(TEN, .06, .06, .06, (0, 0, .59), dilim=8)
    govde = m
    m = Model()  # Baş ayrı kurulur, sonra hafifçe yukarı bakar: kamera tepeden baktığı için yüz görünsün.
    m.kure(TEN, .148, (.03, 0, .7), (.98, .98, .95), 14)
    m.kutu(TEN, (.03, .032, .026), (.178, 0, .672), pah=0)
    for y in (.055, -.055):
        m.kutu(KOYU, (.014, .028, .046), (.168, y, .705), (0, 0, y * 5), pah=0)
        m.kutu(onalti("#5A3B28"), (.012, .042, .011), (.166, y, .742), (0, 0, y * 5), pah=0)
        m.boru(METAL, (.02, y * 2.62, .72), (.09, y * 1.4, .592), .011, 4)
    m.kutu(onalti("#A8694E"), (.01, .05, .01), (.16, 0, .635), pah=0)
    m.kure(EKIP(1.06), .192, (-.02, 0, .8), (1.0, 1, 1), 16, alt=-.05)
    m.silindir(EKIP(.92), .204, .194, .03, (-.012, 0, .792), dilim=16)
    m.kutu(EKIP(.92), (.2, .32, .11), (-.1, 0, .74), pah=.03)
    m.silindir(METAL, .195, .188, .03, (-.02, 0, .84), dilim=16)
    for y in (.062, -.062):
        m.kutu(METAL, (.05, .13, .085), (.155, y, .862), (0, -.25, y * 4.2), pah=.02)
        m.kutu(CAM, (.02, .095, .055), (.179, y * .98, .867), (0, -.25, y * 4.2), pah=0)
    d = Matrix.Translation((0, 0, .6)) @ Matrix.Rotation(-.42, 4, "Y") @ Matrix.Translation((-.015, 0, -.6))
    r = d.to_3x3()
    govde.ucgen += [([d @ p for p in k], [r @ v for v in n], c, e) for k, n, c, e in m.ucgen]
    m = govde
    # Kollar: sağ el kabzada, sol el namlunun altında.
    sag, sol = (.17, -.11, .4), (.27, .1, .4)
    for omuz, dirsek, el in (((0, -.175, .535), (.03, -.25, .41), sag), ((0, .175, .535), (.11, .235, .41), sol)):
        m.kure(EKIP(1.08), .078, omuz, (1, .9, 1), 9)
        m.boru(EKIP(.98), omuz, dirsek, .055, 8, r2=.05)
        m.boru(EKIP(.98), dirsek, el, .05, 8, r2=.042)
        m.kure(METAL, .055, dirsek, dilim=8)
        m.kure(METAL, .052, el, dilim=8)
    # Tüfek: soldan sağa çapraz.
    g = lambda t, u=0: (.16 + t * .22, -.13 + t * .42, .45 - t * .1 + u + t * egim)
    m.boru(KOYU, g(-.3, .015), g(.1, .005), .034, 6)
    m.boru(METAL, g(.0), g(.55), .042, 6)
    m.boru(CELIK, g(.55), g(.8), .032, 6)
    m.boru(KOYU, g(.8), g(1.2), .013, 5)
    m.boru(KOYU, g(1.1), g(1.22), .021, 6)
    m.boru(KOYU, g(.3, -.02), g(.33, -.13), .024, 5)
    m.boru(KOYU, g(.15, .055), g(.4, .055), .02, 5)
    return m


def piyade():
    m = Model()
    # Oyundaki duruş açısında yan yana görünürler; yüzleri biraz kameraya dönüktür.
    for x, y, boy, yon in ((.5, .3, 1.72, -.5), (-.46, -.32, 1.72, -.38)):
        o = _asker(.12 if x > 0 else 0)
        d = Matrix.Translation((x, y, 0)) @ Matrix.Rotation(yon, 4, "Z") @ Matrix.Scale(boy, 4)
        r = d.to_3x3().normalized()
        m.ucgen += [([d @ p for p in k], [r @ v for v in n], c, e) for k, n, c, e in o.ucgen]
    return m


def gemi():
    """Fırkateyn: geniş gövde, bordayla bir üst yapı, köprü, konik direk, baca, kıç pisti."""
    m = Model()
    GUV = onalti("#59636F")

    def hal(z, g, bas, kic, yuk=0.0):
        """z yüksekliğindeki gövde kesiti; `yuk`: burna doğru yükseliş."""
        yari = [(kic, .88), (-.7, .97), (-.1, 1), (.4, .93), (.8, .66), (1.08, .3), (bas, .015)]
        return [(x, y * g, z + yuk * max(0, x - .2) ** 1.5) for x, y in yari] + \
               [(x, -y * g, z + yuk * max(0, x - .2) ** 1.5) for x, y in yari[::-1]]
    h = [hal(0, .27, 1.02, -1.2), hal(.1, .33, 1.08, -1.24), hal(.15, .35, 1.12, -1.25), hal(.21, .36, 1.16, -1.26),
         hal(.24, .365, 1.18, -1.265), hal(.42, .41, 1.34, -1.29, .13)]
    m.kat(EKIP(.85), h[:2], pah=0)
    m.kat(EKIP(.92), h[1:3], pah=0)
    m.kat(METAL, h[2:4], pah=0)
    m.kat(ACIK, h[3:5], pah=0)
    m.kat(EKIP(1), h[4:6], pah=.01)
    g = [(x * .975, y * .9, z + .006) for x, y, z in h[5]]
    m.kat(GUV, [[(x, y, z - .03) for x, y, z in g], g], pah=0)
    # Bordayla bir orta üst yapı, köprü ve cam şeridi.
    m.plan(EKIP(1.02), [(-.76, -.4), (.34, -.41), (.5, -.2), (.5, .2), (.34, .41), (-.76, .4)], .41, .62, pah=.018,
           ust=[(-.74, -.36), (.24, -.36), (.36, -.17), (.36, .17), (.24, .36), (-.74, .36)])
    m.kat(GUV, [[(-.72, -.33, .61), (.2, -.33, .61), (.2, .33, .61), (-.72, .33, .61)], [(-.72, -.33, .628), (.2, -.33, .628), (.2, .33, .628), (-.72, .33, .628)]], pah=0)
    kop = [(-.06, -.31), (.18, -.31), (.36, -.14), (.36, .14), (.18, .31), (-.06, .31)]
    kuc = lambda k: [(.1 + (x - .1) * k, y * k) for x, y in kop]
    m.plan(EKIP(1.06), kop, .61, .7, pah=.01)
    m.plan(CAM, kuc(.95), .7, .76, pah=0)
    m.plan(EKIP(1.06), kuc(1.03), .76, .81, pah=.012)
    for y in (.31,):
        m.kutu(ACIK, (.1, .02, .11), (.34, y, .53), (.12, 0, -.75), pah=.006, ayna=True)
    # Konik direk, radar kubbeleri, serenler.
    m.silindir(EKIP(1), .15, .07, .36, (.04, 0, .98), dilim=6, duz=True)
    m.kutu(METAL, (.12, .4, .035), (.04, 0, 1.15), pah=.008)
    m.silindir(METAL, .07, .07, .05, (.04, 0, 1.18), dilim=8)
    m.kure(ACIK, .095, (.05, 0, 1.28), dilim=11)
    m.boru(METAL, (-.04, 0, 1.15), (-.05, 0, 1.5), .014, 5)
    m.boru(METAL, (-.05, -.07, 1.4), (-.05, .07, 1.4), .01, 4)
    for x, y in ((.02, .22), (.24, .12)):
        m.boru(METAL, (x, y, .8), (x, y, .87), .02, 5, ayna=True)
        m.kure(ACIK, .055, (x, y, .9), dilim=8, ayna=True)
    m.boru(KOYU, (-.1, .28, .62), (-.12, .28, 1.12), .01, 4, ayna=True)
    # Baca ve havalandırma.
    m.kutu(EKIP(1), (.25, .3, .24), (-.38, 0, .73), pah=.02, ust=(.82, .82))
    m.kutu(METAL, (.22, .26, .07), (-.385, 0, .87), pah=.012)
    for x in (-.43, -.34):
        for y in (-.055, .055):
            m.silindir(KOYU, .038, .038, .02, (x, y, .91), dilim=8)
    m.kutu(CELIK, (.1, .13, .1), (-.62, 0, .69), pah=.015)
    m.boru(CELIK, (-.6, 0, .73), (-.44, 0, .78), .015, 4)
    # Filikalar.
    m.kat(onalti("#C9B48A"), [[(-.4, .27, .64), (-.12, .27, .64), (-.12, .33, .64), (-.4, .33, .64)],
                             [(-.45, .245, .72), (-.06, .27, .72), (-.06, .33, .72), (-.45, .355, .72)]], pah=.01, ayna=True)
    m.kutu(AHSAP, (.26, .05, .012), (-.27, .3, .722), pah=0, ayna=True)
    # Baş topu, dalgakıran, çapa.
    m.plan(EKIP(1.08), [(.52, -.13), (.76, -.12), (.84, 0), (.76, .12), (.52, .13)], .45, .6, pah=.015,
           ust=[(.56, -.08), (.68, -.07), (.72, 0), (.68, .07), (.56, .08)])
    m.boru(METAL, (.72, 0, .54), (1.06, 0, .57), .024, 7)
    m.boru(KOYU, (1.0, 0, .565), (1.08, 0, .572), .034, 7)
    m.boru(EKIP(.95), (.92, 0, .53), (.82, .2, .5), .022, 4, ayna=True)
    m.kutu(METAL, (.09, .05, .09), (1.1, .125, .4), (0, .3, -.7), pah=.01, ayna=True)
    m.boru(CELIK, (1.28, 0, .55), (1.29, 0, .7), .01, 4)
    # Kıç pisti ve korkuluk.
    m.silindir(ACIK, .2, .2, .006, (-1.02, 0, .432), dilim=18)
    m.silindir(GUV, .165, .165, .006, (-1.02, 0, .435), dilim=18)
    m.silindir(ACIK, .055, .055, .006, (-1.02, 0, .438), dilim=10)
    for y in (-.31, .31):
        m.kutu(ACIK, (.42, .018, .006), (-1.02, y, .432), pah=0)
        m.kutu(CELIK, (.46, .014, .06), (-1.03, y * 1.17, .47), pah=0)
    m.kutu(CELIK, (.014, .66, .06), (-1.275, 0, .47), pah=0)
    m.boru(CELIK, (-1.27, 0, .45), (-1.29, 0, .75), .012, 5)
    m.kutu(EKIP(1.1), (.17, .012, .1), (-1.38, 0, .7), pah=0)
    return m


def ucak():
    """Çift kuyruklu savaş uçağı; gövde ekseni z = 0."""
    m = Model()
    def halka(x, w, h, z=0, u=1.0):
        return [(x, w * math.cos(a), z + h * math.sin(a) * (u if math.sin(a) > 0 else 1)) for a in
                [PI / 8 + i * PI / 4 for i in range(8)]]
    m.kat(EKIP(1), [halka(-.95, .2, .1), halka(-.4, .25, .15), halka(.2, .22, .155), halka(.55, .16, .14), halka(.84, .125, .11)], pah=0)
    m.kat(METAL, [halka(.84, .126, .111), halka(1.02, .085, .075, -.01), halka(1.2, .03, .03, -.02), halka(1.27, .004, .004, -.025)], pah=0)
    # Kokpit.
    m.kure(CAM, .15, (.42, 0, .1), (2.0, .62, .95), 12, alt=-.1)
    m.kutu(EKIP(.85), (.5, .09, .08), (.02, 0, .165), (0, -.05, 0), pah=.02)
    # Hava alıkları ve motorlar.
    m.kutu(EKIP(.93), (.75, .15, .19), (-.08, .23, -.02), pah=.025, ayna=True)
    m.kutu(ACIK, (.05, .165, .205), (.31, .23, -.02), pah=0, ayna=True)
    m.kutu(KOYU, (.02, .12, .15), (.33, .23, -.02), pah=0, ayna=True)
    m.silindir(CELIK, .13, .13, .05, (-.97, .13, 0), (0, PI / 2, 0), 12, ayna=True)
    m.silindir(METAL, .125, .1, .2, (-1.07, .13, 0), (0, -PI / 2, 0), 12, ayna=True)
    m.silindir(onalti("#F0914A"), .065, .065, .01, (-1.173, .13, 0), (0, PI / 2, 0), 10, ayna=True)
    # Kanatlar: geriye ok açılı; uç şeritleri açık renk.
    kanat = [(.28, .2), (-.12, 1.05), (-.34, 1.05), (-.52, .2)]
    m.plan(EKIP(1.04), kanat, -.03, .02, pah=.008, ayna=True)
    m.plan(ACIK, [(-.07, .94), (-.12, 1.06), (-.345, 1.06), (-.355, .94)], -.034, .024, pah=0, ayna=True)
    m.plan(EKIP(1.0), [(.62, .1), (.28, .3), (.2, .2)], .0, .03, pah=.004, ayna=True)
    m.plan(EKIP(.95), [(-.68, .18), (-.95, .62), (-1.12, .62), (-1.05, .18)], -.02, .02, pah=.006, ayna=True)
    m.boru(ACIK, (-.42, 1.07, -.005), (.02, 1.07, -.005), .025, 6, ayna=True)
    m.kutu(METAL, (.02, .17, .15), (.44, 0, .13), pah=0)
    # Dik kuyruklar: dışa yatık.
    m.levha(EKIP(1.06), [(-.5, 0), (-.82, .46), (-1.02, .46), (-.98, 0)], -.018, .018, (0, .19, .08), (-.32, 0, 0), pah=.008, ayna=True)
    m.levha(ACIK, [(-.75, .365), (-.825, .47), (-1.03, .47), (-1.015, .365)], -.021, .021, (0, .19, .08), (-.32, 0, 0), pah=0, ayna=True)
    # Füzeler.
    for y, x in ((.5, -.08), (.78, -.2)):
        m.boru(ACIK, (x - .2, y, -.09), (x + .22, y, -.09), .032, 7, ayna=True)
        m.silindir(METAL, .032, .004, .08, (x + .26, y, -.09), (0, PI / 2, 0), 7, ayna=True)
        m.kutu(METAL, (.1, .15, .012), (x - .16, y, -.09), pah=0, ayna=True)
        m.kutu(METAL, (.15, .02, .06), (x, y, -.045), pah=0, ayna=True)
    return m


if __name__ == "__main__":
    for ad in sys.argv[2:]:
        globals()[ad]().yaz(f"{sys.argv[1]}/{ad}.json")
