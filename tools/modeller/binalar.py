"""Şehir binaları: başkent, fabrika, liman, kale. Ön yüzleri -y'ye (oyunda kameraya) bakar."""
import math, sys
from tezgah import *

PI = math.pi
ASFALT = onalti("#6E727A")
TUGLA = onalti("#B4664C")


def _bayrak(m, x, y, z, boy, en=.42):
    m.boru(METAL, (x, y, z), (x, y, z + boy), .02, 6)
    m.kure(onalti("#E3B34C"), .035, (x, y, z + boy + .02), dilim=7)
    ust, alt = [], []
    for i in range(5):  # dalgalı bez
        t = i / 4
        ust.append((x + .02 + t * en, y + math.sin(t * 5) * .035, z + boy - .02 - t * .03))
        alt.append((x + .02 + t * en, y + math.sin(t * 5) * .035, z + boy - .27 - t * .03))
    for i in range(4):
        d = Vector((0, .012, 0))
        a, b, c, e = map(Vector, (alt[i], alt[i + 1], ust[i + 1], ust[i]))
        m.kat(EKIP(1.05 if i % 2 else .92), [[a - d, b - d, c - d, e - d], [a + d, b + d, c + d, e + d]], pah=0)


def baskent():
    """Kubbeli hükûmet binası: iki kanat, sütunlu alınlık, merdiven."""
    m = Model()
    m.kutu(TAS2, (2.5, 1.6, .08), (0, 0, .04), pah=.015)
    m.kutu(TAS, (2.3, 1.05, .08), (0, .1, .12), pah=.015)
    for i in range(4):
        m.kutu(TAS, (.95, .1, .04), (0, -.76 + i * .085, .1 + i * .035), pah=0)
    # Kanatlar.
    for x in (-.8, .8):
        m.kutu(TAS, (.66, .8, .58), (x, .12, .45), pah=.015)
        m.kutu(TAS2, (.72, .86, .06), (x, .12, .76), pah=.012)
        m.kutu(ASFALT, (.62, .76, .02), (x, .12, .795), pah=0)
        for sx, sy, bx, by in ((0, -.4, .7, .04), (0, .4, .7, .04), (.33, 0, .04, .84), (-.33, 0, .04, .84)):
            m.kutu(TAS, (bx, by, .09), (x + sx, .12 + sy, .82), pah=.008)
        m.kutu(EKIP(1), (.46, .56, .17), (x, .12, .87), pah=.01, ust=(.35, .4))
        m.silindir(CELIK, .05, .05, .06, (x, .12, .98), dilim=8)
        for dx in (-.2, 0, .2):
            m.kutu(CAM, (.09, .02, .15), (x + dx, -.285, .6), pah=0)
            m.kutu(CAM, (.09, .02, .15), (x + dx, -.285, .33), pah=0)
            m.kutu(TAS2, (.12, .035, .02), (x + dx, -.29, .69), pah=0)
        for dy in (-.15, .1, .35):
            m.kutu(CAM, (.02, .1, .15), (math.copysign(1.135, x), dy, .52), pah=0)
    # Orta kütle ve sütunlu giriş.
    m.kutu(TAS, (1.0, .95, .74), (0, .12, .53), pah=.015)
    m.kutu(KOYU, (.22, .02, .4), (0, -.36, .38), pah=0)
    for dx in (-.28, .28):
        m.kutu(CAM, (.11, .02, .3), (dx, -.36, .45), pah=0)
    for i in range(6):
        x = -.42 + i * .168
        m.silindir(TAS, .048, .04, .6, (x, -.52, .5), dilim=9)
        m.kutu(TAS, (.11, .11, .04), (x, -.52, .2), pah=0)
        m.kutu(TAS, (.11, .11, .04), (x, -.52, .81), pah=0)
    m.kutu(TAS, (1.06, .3, .09), (0, -.46, .87), pah=.012)
    m.levha(TAS, [(-.55, .915), (.55, .915), (0, 1.12)], -.6, -.3, pah=.012)
    m.levha(TAS2, [(-.36, .945), (.36, .945), (0, 1.075)], -.612, -.59, pah=0)
    for y in (1, -1):  # alınlığın arkasındaki kırmızı beşik çatı
        m.levha(EKIP(1.02 if y > 0 else .92), [(0, 1.1), (y * .57, .895), (y * .57, .925), (0, 1.14)], -.56, .05, pah=.006)
    m.kutu(TAS2, (1.04, .7, .06), (0, .2, .93), pah=.01)
    # Kasnak, kubbe, fener.
    m.silindir(TAS, .44, .42, .12, (0, .15, 1.0), dilim=16, pah=.01)
    m.silindir(TAS2, .34, .34, .24, (0, .15, 1.16), dilim=16)
    for i in range(12):
        a = i * PI / 6
        m.silindir(TAS, .03, .03, .22, (.375 * math.cos(a), .15 + .375 * math.sin(a), 1.16), dilim=6)
    m.silindir(TAS, .42, .42, .05, (0, .15, 1.3), dilim=16)
    m.kure(EKIP(1.02), .39, (0, .15, 1.32), (1, 1, 1.08), 16, alt=0)
    for i in range(8):
        a = i * PI / 4 + PI / 8
        onc = None
        for j in range(5):
            t = j * PI / 2 / 5
            p = (.4 * math.cos(t) * math.cos(a), .15 + .4 * math.cos(t) * math.sin(a), 1.32 + .43 * math.sin(t))
            if onc:
                m.boru(EKIP(.8), onc, p, .013, 4)
            onc = p
    m.silindir(TAS, .1, .09, .16, (0, .15, 1.8), dilim=8, duz=True)
    m.silindir(TAS2, .12, .12, .03, (0, .15, 1.88), dilim=8, duz=True)
    m.kure(EKIP(1), .1, (0, .15, 1.89), dilim=10, alt=0)
    _bayrak(m, 0, .15, 1.96, .5)
    for x in (-1.05, -.62, .62, 1.05):  # ağaçlar
        m.boru(AHSAP, (x, -.62, .08), (x, -.62, .18), .02, 5)
        m.kure(onalti("#5E8C4A"), .1, (x, -.62, .27), (1, 1, 1.35), 8)
    return m


def fabrika():
    """Üç beşik çatılı tuğla salon, çizgili bacaları olan yüksek blok, tanklar, kamyon."""
    m = Model()
    m.kutu(TAS2, (2.5, 1.6, .06), (0, 0, .03), pah=.015)
    m.kutu(ASFALT, (2.38, 1.48, .02), (0, 0, .062), pah=0)
    # Salon: önü alınlıklı üç bölme.
    for i in range(3):
        x = -.86 + i * .44
        yuz = [(x - .21, .06), (x + .21, .06), (x + .21, .6), (x, .8), (x - .21, .6)]
        m.levha(TUGLA, yuz, -.36, .58, pah=0)
        for y in (1, -1):  # çatının iki yüzü
            m.levha(EKIP(1.04 if y > 0 else .9), [(x, .79), (x + y * .235, .57), (x + y * .235, .61), (x, .84)], -.42, .63, pah=.008)
        for y in (-.2, .32):
            m.kutu(CAM, (.13, .38, .012), (x + .125, y, .728), (0, .75, 0), pah=0)
        m.kutu(CAM, (.24, .02, .3), (x, -.365, .35), pah=0)
        m.silindir(CAM, .12, .12, .02, (x, -.365, .5), (PI / 2, 0, 0), 12)
        for dx in (-.06, .0, .06):
            m.kutu(METAL, (.014, .03, .4), (x + dx, -.368, .39), pah=0)
        m.kutu(METAL, (.24, .03, .014), (x, -.368, .4), pah=0)
        m.kutu(TAS, (.3, .05, .04), (x, -.375, .19), pah=0)
    for i in range(4):  # taş dikmeler
        m.kutu(TAS, (.06, .07, .56), (-1.08 + i * .44, -.36, .34), pah=.01)
    for y in (-.1, .3):
        m.kutu(CAM, (.02, .2, .2), (-1.075, y, .38), pah=0)
    # Yüksek blok ve bacalar.
    m.kutu(TUGLA, (.62, .86, .98), (.57, .12, .55), pah=.01)
    m.kutu(TAS, (.68, .92, .07), (.57, .12, 1.05), pah=.012)
    m.kutu(METAL, (.58, .82, .02), (.57, .12, 1.08), pah=0)
    for z in (.5, .78):
        for dx in (-.19, 0, .19):
            m.kutu(CAM, (.12, .02, .17), (.57 + dx, -.315, z), pah=0)
            m.kutu(TAS, (.15, .035, .025), (.57 + dx, -.315, z - .1), pah=0)
    m.kutu(METAL, (.24, .02, .22), (.57, -.315, .19), pah=0)
    m.kutu(EKIP(1), (.34, .16, .035), (.57, -.38, .34), (.2, 0, 0), pah=.008)
    m.kutu(CELIK, (.16, .16, .12), (.4, -.12, 1.14), pah=.012)
    for x, y, h in ((.42, .3, .95), (.74, .3, .85)):
        for k in range(5):
            r1, r2 = .125 - k * .008, .117 - k * .008
            m.silindir(EKIP(1) if k % 2 else ACIK, r1, r2, h / 5, (x, y, 1.08 + h * (k + .5) / 5), dilim=12)
        m.silindir(METAL, .105, .105, .06, (x, y, 1.1 + h), dilim=12)
        m.silindir(KOYU, .07, .07, .01, (x, y, 1.135 + h), dilim=10)
    # Yan bina: kepenkli yükleme kapısı.
    m.kutu(TUGLA, (.3, .6, .52), (1.02, .2, .32), pah=.01)
    m.kutu(TAS, (.34, .64, .05), (1.02, .2, .6), pah=.01)
    m.kutu(CELIK, (.2, .02, .26), (1.02, -.105, .2), pah=0)
    m.kutu(CAM, (.18, .02, .1), (1.02, -.105, .45), pah=0)
    # Tanklar ve borular.
    for x, y in ((-1.02, -.6), (-.72, -.6)):
        m.silindir(CELIK, .125, .125, .34, (x, y, .24), dilim=12)
        m.kure(CELIK, .125, (x, y, .41), (1, 1, .4), 12, alt=0)
        for z in (.17, .33):
            m.silindir(EKIP(1), .129, .129, .045, (x, y, z), dilim=12)
    m.boru(CELIK, (-.72, -.6, .45), (-.72, -.38, .5), .025, 6)
    # Kamyon ve sandıklar.
    m.kutu(EKIP(1), (.15, .18, .17), (.98, -.58, .2), pah=.02)
    m.kutu(CAM, (.02, .15, .07), (1.055, -.58, .235), pah=0)
    m.kutu(ACIK, (.34, .2, .22), (.73, -.58, .24), pah=.012)
    for x in (.62, .84, .99):
        m.silindir(LASTIK, .05, .05, .21, (x, -.58, .11), (PI / 2, 0, 0), 8)
    for x, y, z in ((-.2, -.6, .14), (-.05, -.58, .14), (-.13, -.59, .27), (.2, -.62, .14)):
        m.kutu(AHSAP, (.13, .13, .13), (x, y, z), pah=.01)
    return m


def liman():
    """L biçimli taş rıhtım, büyük köprülü vinç, renkli konteynerler, ambar ve fener."""
    m = Model()
    rihtim = [(-1.25, -.75), (-.3, -.75), (-.3, -.2), (.72, -.2), (.72, -.6), (1.25, -.6), (1.25, .75), (-1.25, .75)]
    m.plan(TAS2, rihtim, 0, .2, pah=0)
    m.plan(TAS, rihtim, .2, .235, pah=.012)
    m.plan(ASFALT, [(-1.19, -.69), (-.36, -.69), (-.36, -.14), (.78, -.14), (.78, -.54), (1.19, -.54), (1.19, .69), (-1.19, .69)], .235, .245, pah=0)
    for x in (-.1, .16, .42):
        m.silindir(LASTIK, .075, .075, .06, (x, -.23, .12), (PI / 2, 0, 0), 10)
    for x, y in ((-.42, -.66), (-1.12, -.66), (.05, -.14), (.5, -.14), (1.14, -.5)):
        m.silindir(METAL, .03, .042, .08, (x, y, .28), dilim=8)
    # Konteynerler.
    KAH, MAV, SARI = onalti("#A8503C"), onalti("#4A6E92"), onalti("#D2A03F")
    for x, y, k, r in ((-.95, -.42, 0, MAV), (-.95, -.2, 0, SARI), (-.95, -.42, 1, EKIP(1)), (-.95, -.2, 1, MAV),
                       (-.95, -.31, 2, EKIP(.85)), (-.5, -.42, 0, EKIP(1)), (.55, .32, 0, EKIP(.9)), (.55, .32, 1, SARI)):
        z = .35 + k * .205
        kat = (lambda c: EKIP(c.k * .78)) if isinstance(r, EKIP) else (lambda c: tuple(v * .75 for v in c))
        m.kutu(r, (.42, .205, .2), (x, y, z), pah=.01)
        for i in range(4):
            m.kutu(kat(r), (.022, .216, .15), (x - .15 + i * .1, y, z), pah=0)
    # Ambar.
    m.kutu(TAS, (.56, .36, .3), (-.88, .5, .39), pah=.01)
    m.levha(METAL, [(-.2, 0), (.2, 0), (0, .15)], -.31, .31, (-.88, .5, .54), (0, 0, PI / 2), pah=.01)
    for dx in (-.14, .12):
        m.kutu(CELIK, (.17, .02, .2), (-.88 + dx, .315, .35), pah=0)
    # Vinç: ayaklar içe eğik, kol denize (-y) uzanır.
    for x in (-.2, .34):
        for y, uy in ((-.08, .0), (.56, .44)):
            m.kutu(METAL, (.13, .16, .08), (x, y, .285), pah=.012)
            m.boru(EKIP(1), (x, y, .3), (x * .8 + .014, uy, 1.38), .05, 4)
        m.boru(EKIP(.88), (x, -.06, .55), (x * .85, .5, 1.05), .028, 4)
        m.boru(EKIP(.95), (x, -.07, .52), (x, .54, .52), .035, 4)
        m.boru(EKIP(1), (x * .8 + .014, 0, 1.38), (.07, .12, 1.98), .035, 4)
        m.boru(EKIP(.92), (x * .8 + .014, .44, 1.38), (.07, .14, 1.98), .03, 4)
    for y in (0, .44):
        m.kutu(EKIP(1), (.54, .08, .09), (.07, y, 1.36), pah=.01)
    for x in (-.03, .17):
        m.kutu(EKIP(1.06), (.06, 1.62, .1), (x, -.1, 1.46), pah=.01)
        m.boru(EKIP(.95), (x, -.86, 1.5), (.07, .12, 1.98), .016, 4)
        m.boru(EKIP(.95), (x, .68, 1.5), (.07, .14, 1.98), .016, 4)
    for i in range(7):
        m.kutu(EKIP(.85), (.2, .035, .05), (.07, -.86 + i * .25, 1.46), pah=0)
    m.kutu(ACIK, (.3, .34, .2), (.07, .5, 1.6), pah=.015)
    m.kutu(TAS, (.17, .18, .16), (.07, -.38, 1.34), pah=.012)
    m.kutu(CAM, (.175, .09, .07), (.07, -.43, 1.34), pah=0)
    for dx in (-.06, .06):
        m.boru(KOYU, (.07 + dx, -.62, 1.42), (.07 + dx, -.62, .9), .01, 4)
    m.kutu(SARI, (.3, .1, .05), (.07, -.62, .9), pah=.01)
    m.kutu(EKIP(.95), (.44, .21, .2), (.07, -.62, .77), pah=.01)
    for i in range(4):
        m.kutu(EKIP(.74), (.022, .22, .15), (.07 - .15 + i * .1, -.62, .77), pah=0)
    # Deniz feneri.
    x, y = 1.0, -.28
    m.silindir(TAS2, .19, .18, .06, (x, y, .27), dilim=12, duz=True)
    m.silindir(ACIK, .155, .1, .66, (x, y, .62), dilim=12)
    m.silindir(EKIP(1), .134, .124, .12, (x, y, .58), dilim=12)
    m.silindir(METAL, .15, .15, .035, (x, y, .965), dilim=12)
    m.silindir(ISIK, .075, .075, .13, (x, y, 1.05), dilim=8)
    m.kure(EKIP(1), .115, (x, y, 1.11), (1, 1, .95), 12, alt=0)
    m.kutu(AHSAP, (.08, .02, .15), (x, y - .152, .37), pah=0)
    for bx, by, bz in ((-.45, -.05, .3), (-.33, -.02, .3), (-.39, -.03, .42)):
        m.kutu(AHSAP, (.11, .11, .11), (bx, by, bz), pah=.01)
    return m


def _kule(m, x, y, r, h, catili=True):
    m.silindir(TAS2, r * 1.12, r * 1.02, .14, (x, y, .13), dilim=12, pah=.01)
    m.silindir(TAS, r, r * .9, h, (x, y, .06 + h / 2), dilim=12, duz=True)
    m.silindir(TAS2, r * .94, r * 1.16, .09, (x, y, h + .05), dilim=12, duz=True)
    m.silindir(TAS, r * 1.16, r * 1.16, .08, (x, y, h + .135), dilim=12, duz=True)
    for i in range(6):
        a = i * PI / 3 + PI / 6
        m.kutu(TAS, (.07, .11, .1), (x + r * 1.08 * math.cos(a), y + r * 1.08 * math.sin(a), h + .22), (0, 0, a), pah=.01)
    for a in (-PI / 2, -PI / 2 + 1.0, -PI / 2 - 1.0):
        m.kutu(KOYU, (.05, .04, .17), (x + r * .95 * math.cos(a), y + r * .95 * math.sin(a), h * .66), (0, 0, a + PI / 2), pah=0)
    if catili:
        m.silindir(EKIP(1), r * 1.0, .02, .42, (x, y, h + .42), dilim=12, duz=True)
        m.kure(onalti("#E3B34C"), .035, (x, y, h + .645), dilim=7)


def _kale(seviye):
    m = Model()
    m.kutu(AHSAP, (2.5, 1.62, .05), (0, 0, .025), pah=.012)
    m.kutu(CIM, (2.44, 1.56, .05), (0, 0, .06), pah=.015)
    # Surlar: ön duvar kapılı, mazgallı.
    h = .52
    for a, b in (((-.82, -.42), (-.2, -.42)), ((.2, -.42), (.82, -.42)), ((-.82, -.42), (-.6, .46)), ((.82, -.42), (.6, .46)), ((-.6, .46), (.6, .46))):
        a, b = Vector((*a, 0)), Vector((*b, 0))
        u = b - a
        d = math.atan2(u.y, u.x)
        o = (a + b) / 2
        m.kutu(TAS, (u.length, .15, h), (o.x, o.y, .06 + h / 2), (0, 0, d), pah=.01)
        m.kutu(TAS2, (u.length, .18, .05), (o.x, o.y, .1), (0, 0, d), pah=0)
        n = max(2, int(u.length / .17))
        for i in range(n):
            p = a + u * ((i + .5) / n)
            m.kutu(TAS, (.09, .15, .1), (p.x, p.y, .06 + h + .05), (0, 0, d), pah=.01)
    # Kapı binası.
    m.kutu(TAS, (.46, .3, .72), (0, -.46, .42), pah=.015)
    for dx in (-.17, 0, .17):
        m.kutu(TAS, (.1, .32, .1), (dx, -.46, .83), pah=.01)
    m.kutu(AHSAP, (.22, .02, .3), (0, -.615, .23), pah=0)
    m.silindir(AHSAP, .11, .11, .02, (0, -.615, .38), (PI / 2, 0, 0), 12)
    for dx in (-.055, .055):
        m.kutu(METAL, (.02, .03, .36), (dx, -.62, .26), pah=0)
    m.kutu(EKIP(1), (.12, .015, .22), (.0, -.618, .66), pah=0)
    m.kutu(AHSAP, (.24, .2, .03), (0, -.72, .09), pah=.005)
    # Köşe kuleleri; seviye arttıkça çoğalır ve iç kale büyür.
    _kule(m, -.84, -.42, .2, .86)
    if seviye >= 2:
        _kule(m, .84, -.42, .2, .86)
        _kule(m, -.6, .48, .17, .8, False)
    else:
        m.kutu(TAS, (.24, .24, .66), (.84, -.42, .39), pah=.02)
    m.kutu(TAS, (.24, .24, .66), (.62, .46, .39), pah=.02) if seviye < 3 else _kule(m, .6, .48, .17, .8, False)
    ic = (.62, .86, 1.12)[seviye - 1]
    m.kutu(TAS, (.56, .42, ic), (0, .12, .06 + ic / 2), pah=.015)
    m.kutu(TAS2, (.62, .48, .06), (0, .12, .06 + ic), pah=.01)
    for dx in (-.24, -.08, .08, .24):
        for y in (-.09, .33):
            m.kutu(TAS, (.08, .06, .09), (dx, y, .12 + ic), pah=.008)
    for dx in (-.14, .14):
        m.kutu(CAM, (.07, .02, .14), (dx, -.095, ic - .1), pah=0)
    if seviye >= 2:  # avludaki kırmızı çatılı ev
        x = -.44
        m.kutu(TAS, (.26, .4, .5), (x, .1, .3), pah=.01)
        for y in (1, -1):
            m.levha(EKIP(1.04 if y > 0 else .9), [(x, .74), (x + y * .17, .53), (x + y * .17, .565), (x, .79)], -.13, .33, pah=.006)
        m.levha(TAS, [(x - .13, .54), (x + .13, .54), (x, .72)], -.095, .295, pah=0)
        m.kutu(CAM, (.07, .02, .11), (x, -.105, .48), pah=0)
    if seviye == 3:  # iç kaleye yaslanan sivri kule
        m.silindir(TAS, .13, .12, 1.0, (.34, .3, .56), dilim=10, duz=True)
        m.silindir(EKIP(1), .17, .02, .34, (.34, .3, 1.22), dilim=10, duz=True)
    _bayrak(m, 0, .12, .08 + ic, .6)
    return m


def kale_1():
    return _kale(1)


def kale_2():
    return _kale(2)


def kale_3():
    return _kale(3)


if __name__ == "__main__":
    for ad in sys.argv[2:]:
        globals()[ad]().yaz(f"{sys.argv[1]}/{ad}.json")
