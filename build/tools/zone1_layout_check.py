#!/usr/bin/env python3
"""존 1 '초원 채석장' 광석 배치 검증·생성 도구 (표준 라이브러리만 사용).

docs/zone1-level-design.md 의 숫자(패치 26개, 노드 208개, 구역별 평균 거리)를 그대로 다시 만들고 검사한다.
빌드 스크립트(60_ore_spawns)가 읽을 Luau 표도 뽑아 준다.

  python zone1_layout_check.py            # 검사 + 요약 (기본)
  python zone1_layout_check.py --csv      # 노드 208개 CSV (id,band,patch,x,z,yaw,variant,walk)
  python zone1_layout_check.py --patches  # 패치 26개 표 (마크다운)
  python zone1_layout_check.py --lua      # data/zone1_layout.luau 용 Luau 표
  python zone1_layout_check.py --map      # 위에서 본 ASCII 지도 (전체)
  python zone1_layout_check.py --detail   # 광장·장터 확대 ASCII 지도

좌표계: 원점 = SpawnLocation 중심(0, 0.5, 0), x 동(+), z 남(+) / 북(-), 바닥 윗면 y = 0.
"""
import itertools
import math
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

# ---------------------------------------------------------------------------
# 1. 기준값 (문서 §2~§3과 같은 값. 바꾸면 문서도 같이 고친다)
# ---------------------------------------------------------------------------
S = (0.0, -38.0)          # 판매 상인(키오스크) 중심 = ZoneEntrance. 구역 평균 거리의 기준점
PATCH_R = 7.0             # 패치 반지름: 가운데 1 + 고리 7 (고리 이웃 간격 6.07)
RING = 7
SPAWN_Y = 0.52            # OreSpawn 파트 높이 = 흙 원판 윗면

# 걸을 수 있는 영역의 경계(절벽 안쪽 면). 시계 방향, 북쪽이 위(-z).
POLY = [(-96, 40), (-96, -44), (-88, -50), (-88, -108), (-26, -114), (-26, -132), (-66, -144), (-70, -192),
        (-28, -202), (-28, -220), (-96, -234), (-102, -290), (-70, -322), (70, -322), (102, -290), (96, -234),
        (28, -220), (28, -202), (70, -192), (66, -144), (26, -132), (26, -114), (88, -108), (88, -50), (96, -44),
        (96, 40)]
NECK1 = (0.0, -123.0)     # 바위 문(중층 시작)
NECK2 = (0.0, -211.0)     # 수정 문(심층 시작)
ROAD = [(0, -50), (0, -112), (0, -132), (3, -150), (-3, -172), (0, -192), (0, -222), (5, -250), (-5, -280),
        (0, -305)]
ROAD_W = {"Entrance": 14, "Middle": 12, "Deep": 12}

# 구역별 목표 평균 거리(기획안): 입구 50 / 중층 130 / 심층 240 스터드
TARGET = {"Entrance": 50.0, "Middle": 130.0, "Deep": 240.0}
COUNTS = {"Entrance": 96, "Middle": 48, "Deep": 64}

# 패치 중심 표 (id, band, x, z). 순서가 곧 번호(idx)다.
PATCHES = []
for i, (x, z) in enumerate([(-45, -34), (45, -34), (-55, -54), (-31, -54), (31, -54), (55, -54), (-43, -75),
                            (-19, -75), (19, -75), (43, -75), (-31, -96), (31, -96)], 1):
    PATCHES.append(("E%02d" % i, "Entrance", i, x, z))
for i, (x, z) in enumerate([(-45, -159), (-22, -148), (22, -148), (45, -159), (-22, -170), (22, -170)], 1):
    PATCHES.append(("M%02d" % i, "Middle", i, x, z))
for i, (x, z) in enumerate([(-56, -248), (-28, -248), (28, -248), (56, -248), (-56, -280), (-28, -280), (28, -280),
                            (56, -280)], 1):
    PATCHES.append(("D%02d" % i, "Deep", i, x, z))

YAW_BAND_OFFSET = {"Entrance": 0, "Middle": 31, "Deep": 67}

# 구조물이 차지하는 영역 (x0, x1, z0, z1). 노드는 여기서 2스터드 이상 떨어져야 한다.
KEEP_OUT = {
    "광장 바닥": (-38, 38, -26, 24),
    "장터 바닥": (-22, 22, -50, -26),
    "동쪽 날개 펫 캠프 예약지": (42, 98, -12, 38),
    "서쪽 날개 포탈 자리표시": (-62, -42, -14, 8),
    "귀환 포탈 소켓": (-8, 8, 12, 24),
    "큰 참나무": (-73, -59, -33, -19),
}


# ---------------------------------------------------------------------------
# 2. 기하 도우미
# ---------------------------------------------------------------------------
def eu(a, b):
    return math.hypot(a[0] - b[0], a[1] - b[1])


def inside(pt):
    x, z = pt
    c = False
    n = len(POLY)
    for i in range(n):
        x1, z1 = POLY[i]
        x2, z2 = POLY[(i + 1) % n]
        if (z1 > z) != (z2 > z):
            xi = x1 + (z - z1) * (x2 - x1) / (z2 - z1)
            if xi > x:
                c = not c
    return c


def dseg(p, a, b):
    ax, az = a
    bx, bz = b
    px, pz = p
    dx, dz = bx - ax, bz - az
    l2 = dx * dx + dz * dz
    t = 0 if l2 == 0 else max(0, min(1, ((px - ax) * dx + (pz - az) * dz) / l2))
    return math.hypot(px - (ax + t * dx), pz - (az + t * dz))


def dist_wall(p):
    return min(dseg(p, POLY[i], POLY[(i + 1) % len(POLY)]) for i in range(len(POLY)))


def dist_road(p):
    return min(dseg(p, ROAD[i], ROAD[i + 1]) for i in range(len(ROAD) - 1))


def visible(a, b):
    n = max(2, int(eu(a, b) / 3))
    for i in range(n + 1):
        t = i / n
        p = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
        if not inside(p) or dist_wall(p) < 1.5:
            return False
    return True


def walk(p):
    """S에서 p까지 걸어서 가는 거리. 곧장 보이면 직선, 문(좁은 목)을 지나야 하면 문 중심을 거친다."""
    if visible(S, p):
        return eu(S, p)
    c = []
    if visible(S, NECK1) and visible(NECK1, p):
        c.append(eu(S, NECK1) + eu(NECK1, p))
    if visible(S, NECK1) and visible(NECK1, NECK2) and visible(NECK2, p):
        c.append(eu(S, NECK1) + eu(NECK1, NECK2) + eu(NECK2, p))
    return min(c) if c else float("inf")


# ---------------------------------------------------------------------------
# 3. 패치 → 노드 (순수 산술. Luau에서도 똑같이 계산된다)
# ---------------------------------------------------------------------------
def phi_of(idx):
    return 90 + ((idx * 19) % 51)          # 패치 회전(도)


def nodes_of(pid, band, idx, cx, cz):
    out = [dict(id="%s_0" % pid, k=0, x=float(cx), z=float(cz))]
    phi = phi_of(idx)
    for k in range(RING):
        a = math.radians(phi + 360.0 * k / RING)
        out.append(dict(id="%s_%d" % (pid, k + 1), k=k + 1, x=cx + PATCH_R * math.cos(a), z=cz + PATCH_R * math.sin(a)))
    for n in out:
        n["band"] = band
        n["patch"] = pid
        n["yaw"] = (idx * 53 + n["k"] * 97 + YAW_BAND_OFFSET[band]) % 360
        n["variant"] = ((idx + n["k"]) % 3) + 1
        n["walk"] = walk((n["x"], n["z"]))
    return out


def all_nodes():
    ns = []
    for pid, band, idx, cx, cz in PATCHES:
        ns += nodes_of(pid, band, idx, cx, cz)
    return ns


# ---------------------------------------------------------------------------
# 4. 검사
# ---------------------------------------------------------------------------
def check(nodes):
    ok = True

    def report(name, passed, detail):
        nonlocal ok
        ok = ok and passed
        print("%-4s %-44s %s" % ("PASS" if passed else "FAIL", name, detail))

    for b in ("Entrance", "Middle", "Deep"):
        ns = [n for n in nodes if n["band"] == b]
        ds = [n["walk"] for n in ns]
        m = sum(ds) / len(ds)
        report("%s 노드 수" % b, len(ns) == COUNTS[b], "%d (목표 %d)" % (len(ns), COUNTS[b]))
        report("%s 평균 걷는 거리" % b, abs(m - TARGET[b]) / TARGET[b] <= 0.03,
               "%.1f (목표 %d, 허용 ±3%%) 범위 %.0f~%.0f" % (m, TARGET[b], min(ds), max(ds)))
    pos = {n["id"]: (n["x"], n["z"]) for n in nodes}
    mn_in = min(eu(pos[a["id"]], pos[b["id"]]) for a, b in itertools.combinations(nodes, 2) if a["patch"] == b["patch"])
    mn_x = min(eu(pos[a["id"]], pos[b["id"]]) for a, b in itertools.combinations(nodes, 2) if a["patch"] != b["patch"])
    report("패치 안 노드 간격 ≥ 6", mn_in >= 6.0, "최소 %.2f" % mn_in)
    report("패치 사이 노드 간격 ≥ 8", mn_x >= 8.0, "최소 %.2f" % mn_x)
    pc = min(eu((a[3], a[4]), (b[3], b[4])) for a, b in itertools.combinations(PATCHES, 2))
    report("패치 중심 간격 ≥ 21.9", pc >= 21.9, "최소 %.1f" % pc)
    report("모든 노드가 영역 안", all(inside(p) for p in pos.values()), "")
    report("절벽에서 ≥ 8", min(dist_wall(p) for p in pos.values()) >= 8.0,
           "최소 %.1f" % min(dist_wall(p) for p in pos.values()))
    rc = min(dist_road(p) for p in pos.values())
    report("길 중심선에서 ≥ 12", rc >= 12.0, "최소 %.1f" % rc)
    dS = min(eu(S, p) for p in pos.values())
    report("상인에서 가장 가까운 노드 ≥ 25 (UI 요청)", dS >= 25.0, "최소 %.1f" % dS)
    for name, (x0, x1, z0, z1) in KEEP_OUT.items():
        bad = [i for i, p in pos.items() if x0 - 2 <= p[0] <= x1 + 2 and z0 - 2 <= p[1] <= z1 + 2]
        report("구조물과 안 겹침: %s" % name, not bad, "겹침 %s" % bad[:4] if bad else "")
    # 문 위치가 깊이 칩 경계와 맞는지
    report("바위 문 거리 = 85", abs(eu(S, NECK1) - 85) < 0.5, "%.1f" % eu(S, NECK1))
    report("수정 문 거리 = 173", abs(eu(S, NECK2) - 173) < 0.5, "%.1f" % eu(S, NECK2))
    # 구역 분류(85/173 임계값)가 노드 구역과 맞는지
    wrong = []
    for n in nodes:
        d = eu(S, (n["x"], n["z"]))
        cls = "Entrance" if d < 85 else ("Middle" if d < 173 else "Deep")
        if cls != n["band"]:
            wrong.append(n["id"])
    report("깊이 칩 임계값(85/173)과 노드 구역 일치", not wrong, "불일치 %s" % wrong[:4] if wrong else "")
    return ok


# ---------------------------------------------------------------------------
# 5. 수급 표 (기획안 수치 + sim/balance.py가 있으면 거기서 읽는다)
# ---------------------------------------------------------------------------
def supply_table():
    # (곡괭이 2, 가방 3 = 16kg) 상태에서 플레이어 1명이 초당 캐는 광석 수 (sim/balance.py trip 모델)
    lam = {"Entrance": 0.572, "Middle": 0.301, "Deep": 0.172}
    try:
        import os
        here = os.path.dirname(os.path.abspath(__file__))
        for up in ("../../../../sim", "../../../sim", "../../sim"):
            p = os.path.normpath(os.path.join(here, up))
            if os.path.exists(os.path.join(p, "balance.py")):
                sys.path.insert(0, p)
                import balance as B
                pl = B.P()
                pl.pick, pl.bag, pl.strl, pl.spdl = 2, 3, 6, 6
                cap = B.bag_cap(3)
                for band, name in enumerate(("Entrance", "Middle", "Deep")):
                    _, t, _, _, n, _ = B.trip(pl, 1, band, cap)
                    lam[name] = n / t
                break
    except Exception as e:  # 시뮬레이터 없이도 돌아가야 한다
        print("(sim 읽기 건너뜀: %s)" % e)
    tbar = {"Entrance": 15.0, "Middle": 0.6 * 15 + 0.4 * 30, "Deep": 0.4 * 15 + 0.35 * 30 + 0.25 * 60}
    print("\n수급 (리틀의 법칙: 리스폰 중 노드 수 R = 초당 소비 λ × 평균 리스폰 T, 남아 있는 비율 a = 1 - R/N)")
    print("%-9s %4s %6s %8s | %-26s" % ("구역", "N", "T(s)", "λ/인", "인원별 a (이상적 플레이어)"))
    for b, plist in (("Entrance", (5, 8)), ("Middle", (2, 4)), ("Deep", (4, 6, 8))):
        N = COUNTS[b]
        cells = []
        for p in plist:
            R = p * lam[b] * tbar[b]
            cells.append("%d명 R=%.1f a=%d%%" % (p, R, round(100 * (1 - R / N))))
        print("%-9s %4d %6.1f %8.3f | %s" % (b, N, tbar[b], lam[b], "  ".join(cells)))


# ---------------------------------------------------------------------------
# 6. 출력
# ---------------------------------------------------------------------------
def print_csv(nodes):
    print("id,band,patch,x,z,yaw,variant,walk")
    for n in nodes:
        print("%s,%s,%s,%.1f,%.1f,%d,%d,%.1f" % (n["id"], n["band"], n["patch"], n["x"], n["z"], n["yaw"], n["variant"], n["walk"]))


def print_patches():
    print("| 패치 | 구역 | 중심 x | 중심 z | 회전 φ(도) | 중심↔상인 거리 | 노드 수 |")
    print("|---|---|---|---|---|---|---|")
    for pid, band, idx, cx, cz in PATCHES:
        print("| %s | %s | %d | %d | %d | %.1f | 8 |" % (pid, band, cx, cz, phi_of(idx), eu(S, (cx, cz))))


def print_lua(nodes):
    print("--!nocheck\n-- 자동 생성: python build/tools/zone1_layout_check.py --lua (손으로 고치지 않는다)")
    print("local L = {}")
    print("L.SellPoint = Vector3.new(%.1f, 0.8, %.1f)" % (S[0], S[1]))
    print("L.PatchR, L.Ring, L.SpawnY = %.1f, %d, %.2f" % (PATCH_R, RING, SPAWN_Y))
    print("L.Necks = { Vector3.new(%.1f, 0, %.1f), Vector3.new(%.1f, 0, %.1f) }" % (NECK1[0], NECK1[1], NECK2[0], NECK2[1]))
    print("L.Polygon = {")
    for x, z in POLY:
        print("\t{ %d, %d }," % (x, z))
    print("}\nL.Road = {")
    for x, z in ROAD:
        print("\t{ %d, %d }," % (x, z))
    print("}\n-- { id, band, idx, cx, cz }\nL.Patches = {")
    for pid, band, idx, cx, cz in PATCHES:
        print('\t{ "%s", "%s", %d, %d, %d },' % (pid, band, idx, cx, cz))
    print("}\n-- 노드는 패치에서 계산한다: 가운데 k=0, 고리 k=1..7 각도 = 90 + (idx*19 % 51) + 360*(k-1)/7")
    print("--   yaw = (idx*53 + k*97 + bandOffset) % 360, variant = (idx + k) % 3 + 1, bandOffset = Entrance 0 / Middle 31 / Deep 67")
    print("L.NodeCount = %d\nreturn L" % len(nodes))


def print_map():
    cx, cz = 4.0, 8.0
    x0, x1, zn, zs = -112.0, 112.0, -328.0, 48.0
    cols, rows = int((x1 - x0) / cx), int((zs - zn) / cz)
    g = [[" "] * cols for _ in range(rows)]

    def cc(r, c):
        return x0 + (c + .5) * cx, zn + (r + .5) * cz

    for r in range(rows):
        for c in range(cols):
            g[r][c] = "." if inside(cc(r, c)) else "#"

    def put(x, z, ch, w=0, h=0):
        for r in range(rows):
            for c in range(cols):
                px, pz = cc(r, c)
                if x - w / 2 - cx / 2 < px <= x + w / 2 + cx / 2 and z - h / 2 - cz / 2 < pz <= z + h / 2 + cz / 2:
                    g[r][c] = ch

    put(0, -1, "=", 76, 50)
    put(0, -38, "=", 44, 24)
    for i in range(len(ROAD) - 1):
        a, b = ROAD[i], ROAD[i + 1]
        n = max(2, int(eu(a, b) / 2))
        for k in range(n + 1):
            t = k / n
            put(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, ":", 8, 0)
    put(70, 13, "c", 50, 48)
    for pid, band, idx, x, z in PATCHES:
        put(x, z, "o", 17, 17)
    for pid, band, idx, x, z in PATCHES:
        put(x, z, {"Entrance": "1", "Middle": "2", "Deep": "3"}[band])
    put(0, -38, "$", 14, 14)
    put(0, -38, "K")
    put(15.5, -38, "S", 8, 8)
    put(-15.5, -38, "B", 3, 8)
    put(-14, -26, "A")
    put(14, -26, "T")
    put(0, 0, "@", 12, 12)
    put(-52, -4, "P", 14, 16)
    put(0, 18, "R", 10, 10)
    put(-66, -26, "O", 9, 9)
    put(-16, -123, "G")
    put(16, -123, "G")
    put(-18, -211, "G")
    put(18, -211, "G")
    put(0, -304, "Y", 8, 8)
    for r in range(rows):
        print("".join(g[r]) + "  z=%5d" % round(cc(r, 0)[1]))


def print_detail():
    """광장·장터 확대 지도 (가로 2스터드, 세로 4스터드 한 칸)."""
    cx, cz = 2.0, 4.0
    x0, x1, zn, zs = -100.0, 100.0, -64.0, 44.0
    cols, rows = int((x1 - x0) / cx), int((zs - zn) / cz)
    g = [[" "] * cols for _ in range(rows)]

    def cc(r, c):
        return x0 + (c + .5) * cx, zn + (r + .5) * cz

    for r in range(rows):
        for c in range(cols):
            g[r][c] = "." if inside(cc(r, c)) else "#"

    def put(x, z, ch, w=0, h=0):
        for r in range(rows):
            for c in range(cols):
                px, pz = cc(r, c)
                if x - w / 2 <= px <= x + w / 2 and z - h / 2 <= pz <= z + h / 2:
                    g[r][c] = ch

    put(0, -1, "=", 76, 50)
    put(0, -38, "=", 44, 24)
    put(0, -57, ":", 14, 14)
    put(70, 13, "c", 52, 48)
    for pid, band, idx, x, z in PATCHES:
        if z > -66:
            put(x, z, "o", 17, 17)
    for pid, band, idx, x, z in PATCHES:
        if z > -66:
            put(x, z, "1")
    put(0, -38, "$", 14, 14)
    put(0, -38, "K", 6, 6)
    put(15.5, -38, "S", 8, 8)
    put(-15.5, -38, "B", 2, 8)
    put(-14, -26, "A", 4, 4)
    put(14, -26, "T", 7, 7)
    put(0, 0, "@", 12, 12)
    put(-52, -4, "P", 14, 16)
    put(0, 18, "R", 13, 13)
    put(-66, -26, "O", 9, 9)
    for r in range(rows):
        print("".join(g[r]) + " z=%4d" % round(cc(r, 0)[1]))
    ruler = [" "] * cols
    for xv in range(-100, 101, 20):
        c = int((xv - x0) / cx)
        for i, chh in enumerate(str(xv)):
            if 0 <= c + i < cols:
                ruler[c + i] = chh
    print("".join(ruler))


if __name__ == "__main__":
    args = set(sys.argv[1:])
    nodes = all_nodes()
    if "--csv" in args:
        print_csv(nodes)
    elif "--patches" in args:
        print_patches()
    elif "--lua" in args:
        print_lua(nodes)
    elif "--map" in args:
        print_map()
    elif "--detail" in args:
        print_detail()
    else:
        print("패치 %d개, 노드 %d개\n" % (len(PATCHES), len(nodes)))
        good = check(nodes)
        supply_table()
        print("\n결과:", "모두 통과" if good else "실패 항목 있음")
        sys.exit(0 if good else 1)
