"""Blender tezgâhı: haritadaki 3B modellerin ortak araçları (TASARIM.md 10d-1).

Modeller +X'e bakar, z yukarıdır, taban z = 0'dadır. Her parçanın bir rengi vardır; EKIP(k) ülke
renginde boyanan yüzeydir (k: açıklık katı). Sonuç, üçgen listesi olarak yazılır; oyundaki .res ağlarını
tools/modeller/agi_kaydet.gd üretir.
"""
import json, math
import bpy  # bmesh ve mathutils bununla gelir
import bmesh
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree


def onalti(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


METAL = onalti("#343B47")
KOYU = onalti("#20252D")
LASTIK = onalti("#2A2C30")
CELIK = onalti("#7C8794")
ACIK = onalti("#C9C4B6")
TAS = onalti("#D6CCB6")
TAS2 = onalti("#B9AC93")
CAM = onalti("#3E6C8C")
ISIK = onalti("#FFF2C4")
TEN = onalti("#D9A77E")
AHSAP = onalti("#8A6440")
CIM = onalti("#7F9A5B")


class EKIP:
    def __init__(self, k=1.0):
        self.k = k


class Model:
    def __init__(self):
        self.ucgen = []  # (noktalar 3x3, normal 3, renk 3, ekip 0/1, golgelenir)

    def _renk(self, renk, kat=1.0):
        if isinstance(renk, EKIP):
            v = renk.k * kat
            return (v, v, v), 1.0
        return tuple(min(1.0, c * kat) for c in renk), 0.0

    def ekle(self, bm, renk, yer=(0, 0, 0), donus=(0, 0, 0), pah=0.0, ayna=False, puruzsuz=False, parca=1):
        """Parçayı yerleştirir; `pah`: kenar pahı (açık renkli, ışığı yakalar); `ayna`: -y eşi de konur."""
        pahli = set()
        if pah > .0125:  # daha incesi oyundaki boyda görünmez
            kenar = [e for e in bm.edges if e.is_manifold and e.calc_face_angle(0) > math.radians(25)]
            son = bmesh.ops.bevel(bm, geom=kenar, offset=pah, segments=parca, affect="EDGES", profile=0.6,
                                  clamp_overlap=True)
            pahli = set(son["faces"])
        m = Matrix.Translation(yer) @ Matrix.Rotation(donus[2], 4, "Z") @ Matrix.Rotation(donus[1], 4, "Y") \
            @ Matrix.Rotation(donus[0], 4, "X")
        genis = [f for f in bm.faces if len(f.verts) > 4]  # içbükey olabilir: yelpaze gibi bölünmez
        if genis:
            bmesh.ops.triangulate(bm, faces=genis)
        bm.normal_update()
        for esi in ((1, -1) if ayna else (1,)):
            for f in bm.faces:
                r, e = self._renk(renk, 1.16 if f in pahli and not puruzsuz else 1.0)
                n = len(f.verts)
                vs = [m @ v.co for v in f.verts]
                ns = [(m.to_3x3() @ (v.normal if puruzsuz else f.normal)).normalized() for v in f.verts]
                if esi < 0:
                    vs = [Vector((v.x, -v.y, v.z)) for v in vs][::-1]
                    ns = [Vector((v.x, -v.y, v.z)) for v in ns][::-1]
                for i in range(1, n - 1):
                    self.ucgen.append(([vs[0], vs[i], vs[i + 1]], [ns[0], ns[i], ns[i + 1]], r, e))
        bm.free()

    # --- şekiller ---
    def kutu(self, renk, boyut, yer, donus=(0, 0, 0), pah=0.015, ayna=False, ust=(1, 1)):
        """`ust`: üst yüzün x ve y daralması."""
        bm = bmesh.new()
        bmesh.ops.create_cube(bm, size=1)
        for v in bm.verts:
            k = ust if v.co.z > 0 else (1, 1)
            v.co = Vector((v.co.x * boyut[0] * k[0], v.co.y * boyut[1] * k[1], v.co.z * boyut[2]))
        self.ekle(bm, renk, yer, donus, pah, ayna)

    def silindir(self, renk, r1, r2, boy, yer, donus=(0, 0, 0), dilim=14, pah=0.0, ayna=False, duz=False):
        """Ekseni z; r1 alt, r2 üst yarıçap."""
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=dilim, radius1=r1, radius2=r2, depth=boy)
        if pah > 0 or duz:
            self.ekle(bm, renk, yer, donus, pah, ayna)
            return
        # Yan yüz yumuşak, kapaklar düz: kapakları ayır.
        kapak = [f for f in bm.faces if abs(f.normal.z) > 0.99 or len(f.verts) > 4]
        bmesh.ops.split(bm, geom=kapak)
        self.ekle(bm, renk, yer, donus, 0, ayna, puruzsuz=True)

    def boru(self, renk, a, b, r, dilim=6, ayna=False, r2=None):
        a, b = Vector(a), Vector(b)
        y = b - a
        e = y.normalized().to_track_quat("Z", "Y").to_euler()
        bm = bmesh.new()
        bmesh.ops.create_cone(bm, cap_ends=True, segments=dilim, radius1=r, radius2=r if r2 is None else r2, depth=y.length)
        bmesh.ops.rotate(bm, verts=bm.verts, cent=(0, 0, 0), matrix=e.to_matrix())
        self.ekle(bm, renk, (a + b) / 2, ayna=ayna)

    def kure(self, renk, r, yer, oran=(1, 1, 1), dilim=14, alt=None, ayna=False, donus=(0, 0, 0)):
        """`alt`: bu yüksekliğin (r katı) altı kesilir (kubbe)."""
        bm = bmesh.new()
        bmesh.ops.create_uvsphere(bm, u_segments=dilim, v_segments=max(6, dilim // 2), radius=r)
        if alt is not None:
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, alt * r),
                                   plane_no=(0, 0, 1), clear_inner=True)
        for v in bm.verts:
            v.co = Vector((v.co.x * oran[0], v.co.y * oran[1], v.co.z * oran[2]))
        self.ekle(bm, renk, yer, donus, ayna=ayna, puruzsuz=True)

    def levha(self, renk, noktalar, y0, y1, yer=(0, 0, 0), donus=(0, 0, 0), pah=0.015, ayna=False):
        """x-z düzlemindeki çokgenin y0'dan y1'e uzatılmışı."""
        self.kat(renk, [[(x, y0, z) for x, z in noktalar], [(x, y1, z) for x, z in noktalar]], yer, donus, pah, ayna)

    def plan(self, renk, noktalar, z0, z1, yer=(0, 0, 0), donus=(0, 0, 0), pah=0.015, ayna=False, ust=None):
        """x-y düzlemindeki çokgenin z0'dan z1'e uzatılmışı; `ust` verilirse üst çokgen farklıdır."""
        u = ust or noktalar
        self.kat(renk, [[(x, y, z0) for x, y in noktalar], [(x, y, z1) for x, y in u]], yer, donus, pah, ayna)

    def kat(self, renk, halkalar, yer=(0, 0, 0), donus=(0, 0, 0), pah=0.015, ayna=False):
        """Art arda eş sayıda noktalı halkalardan kapalı gövde."""
        bm = bmesh.new()
        h = [[bm.verts.new(p) for p in halka] for halka in halkalar]
        n = len(h[0])
        bm.faces.new(h[0]); bm.faces.new(h[-1])
        for a, b in zip(h, h[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-5)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        self.ekle(bm, renk, yer, donus, pah, ayna)

    # --- bitiş ---
    def yaz(self, yol, bol=0.6, ao=0.55, zemin=True):
        """Büyük üçgenleri böler, köşe başına ortam gölgesi (AO) hesaplar, dosyaya yazar."""
        is_ = list(self.ucgen)
        son = []
        while is_:
            p, n, r, e = is_.pop()
            k = [(p[1] - p[2]).length, (p[2] - p[0]).length, (p[0] - p[1]).length]
            i = max(range(3), key=lambda j: k[j])
            if k[i] > bol:
                a, b, c = i, (i + 1) % 3, (i + 2) % 3
                o, on = (p[b] + p[c]) / 2, (n[b] + n[c]).normalized()
                is_.append(([p[a], p[b], o], [n[a], n[b], on], r, e))
                is_.append(([p[a], o, p[c]], [n[a], on, n[c]], r, e))
            else:
                son.append((p, n, r, e))
        kose = [v for u in son for v in u[0]]
        yuz = [(i, i + 1, i + 2) for i in range(0, len(kose), 3)]
        if zemin:
            kose = kose + [Vector((-9, -9, 0)), Vector((9, -9, 0)), Vector((9, 9, 0)), Vector((-9, 9, 0))]
            yuz = yuz + [(len(kose) - 4, len(kose) - 3, len(kose) - 2), (len(kose) - 4, len(kose) - 2, len(kose) - 1)]
        agac = BVHTree.FromPolygons(kose, yuz)
        ORNEK = 40
        yon = []
        for i in range(ORNEK):
            z = (i + 0.5) / ORNEK
            f = i * 2.399963
            s = math.sqrt(1 - z * z)
            yon.append(Vector((s * math.cos(f), s * math.sin(f), z)))
        onb = {}
        def isik(p, n):
            a = (round(p.x, 3), round(p.y, 3), round(p.z, 3), round(n.x, 1), round(n.y, 1), round(n.z, 1))
            if a not in onb:
                t = n.to_track_quat("Z", "Y").to_matrix()
                kap = 0.0
                for d in yon:
                    v = agac.ray_cast(p + n * 0.004, t @ d, 0.55)
                    if v[0] is not None:
                        kap += (1 - v[3] / 0.55) * d.z * 2
                onb[a] = 1 - ao * min(1.0, kap / ORNEK * 1.25)
            return onb[a]
        kon, nor, ren, eki, dis = [], [], [], [], []
        # Kontur için yumuşak normal: aynı noktadaki normallerin ortalaması.
        top = {}
        for p, n, r, e in son:
            for q, m in zip(p, n):
                a = (round(q.x, 3), round(q.y, 3), round(q.z, 3))
                top.setdefault(a, {})[(round(m.x, 1), round(m.y, 1), round(m.z, 1))] = m
        for p, n, r, e in son:
            for q, m in zip(p, n):
                o = isik(q, m)
                kon += [q.x, q.z, -q.y]
                nor += [m.x, m.z, -m.y]
                ren += [r[0] * o, r[1] * o, r[2] * o, e]
                s = sum(top[(round(q.x, 3), round(q.y, 3), round(q.z, 3))].values(), Vector())
                s = s.normalized() if s.length > 1e-4 else m
                dis += [s.x, s.z, -s.y]
        yv = lambda d, b: [round(x, b) for x in d]
        json.dump({"konum": yv(kon, 4), "normal": yv(nor, 3), "renk": yv(ren, 3), "dis": yv(dis, 3)}, open(yol, "w"))
        k = np.array(kon).reshape(-1, 3)
        print(yol, "üçgen", len(son), "alt", k.min(0).round(2), "üst", k.max(0).round(2))
