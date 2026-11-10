#!/usr/bin/env python3
"""존 1 '초원 채석장' 광석 배치·구조 지점 검증·생성 도구 (표준 라이브러리만 사용).

docs/zone1-level-design.md 의 숫자(패치 26개, 활성 노드 192개 + 예비 16개, 구역별 평균 거리)를 그대로 다시 만들고 검사한다.
빌드 스크립트(60_ore_spawns, 05_zonedata)가 읽을 Luau 표도 뽑아 준다.

  python zone1_layout_check.py            # 검사 + 요약 (기본)
  python zone1_layout_check.py --csv      # 활성 노드 192개 CSV (id,band,patch,x,z,yaw,variant,walk)
  python zone1_layout_check.py --csv --reserve   # 예비 노드 16개 CSV (E07, E10. TempReserve, 태그 없음)
  python zone1_layout_check.py --patches  # 패치 26개 표 (마크다운, 상태 열 포함)
  python zone1_layout_check.py --rescue   # 활성 구조 지점 CSV 44개 (name,x,z,band. 길 위 20 + 활성 패치 가장자리 24)
  python zone1_layout_check.py --rescue --reserve   # 예비 패치(E07·E10) 가장자리 구조 지점 2개 (복원할 때만 만든다)
  python zone1_layout_check.py --lua      # data/zone1_layout.luau 용 Luau 표 (예비 패치와 구조 지점 포함)
  python zone1_layout_check.py --map      # 위에서 본 ASCII 지도 (전체)
  python zone1_layout_check.py --detail   # 광장·장터 확대 ASCII 지도

좌표계: 원점 = SpawnLocation 중심(0, 0.5, 0), x 동(+), z 남(+) / 북(-), 바닥 윗면 y = 0.
구역 문자열은 계획 2장 그대로 Entrance / Mid / Deep 이다 (옛 이름 Middle 은 쓰지 않는다).
"""
import itertools
import math
import os
import sys

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", newline="\n")

# ---------------------------------------------------------------------------
# 1. 기준값 (문서 §2~§3과 같은 값. 바꾸면 문서도 같이 고친다)
# ---------------------------------------------------------------------------
S = (0.0, -38.0)          # 판매 상인(키오스크) 중심 = ZoneEntrance. 구역 평균 거리의 기준점
PATCH_R = 7.0             # 패치 반지름: 가운데 1 + 고리 7 (고리 이웃 간격 6.07)
RING = 7
SPAWN_Y = 0.52            # OreSpawn 파트 높이 = 흙 원판 윗면
BANDS = ("Entrance", "Mid", "Deep")

# 걸을 수 있는 영역의 경계(절벽 안쪽 면). 시계 방향, 북쪽이 위(-z).
POLY = [(-96, 40), (-96, -44), (-88, -50), (-88, -108), (-26, -114), (-26, -132), (-66, -144), (-70, -192),
        (-28, -202), (-28, -220), (-96, -234), (-102, -290), (-70, -322), (70, -322), (102, -290), (96, -234),
        (28, -220), (28, -202), (70, -192), (66, -144), (26, -132), (26, -114), (88, -108), (88, -50), (96, -44),
        (96, 40)]
NECK1 = (0.0, -123.0)     # 바위 문(중층 시작)
NECK2 = (0.0, -211.0)     # 수정 문(심층 시작)
ROAD = [(0, -50), (0, -112), (0, -132), (3, -150), (-3, -172), (0, -192), (0, -222), (5, -250), (-5, -280),
        (0, -305)]
ROAD_WIDTHS = [14, 14, 12, 12, 12, 12, 12, 12, 12]   # ROAD 선분마다 폭 (§2.4: 장터→바위 문 14, 그 뒤 12)

# 구역별 목표 평균 거리(기획안): 입구 50 / 중층 130 / 심층 240 스터드
TARGET = {"Entrance": 50.0, "Mid": 130.0, "Deep": 240.0}
# 서버 5명 기준 활성 노드 수 (계획 6.4: 입구 80 + 중층 48 + 심층 64 = 192)
COUNTS = {"Entrance": 80, "Mid": 48, "Deep": 64}
# 예비 패치(계획 6.4): 지우지 않고 TempReserve 에 태그 없이 둔다. 번호(idx)와 φ 는 그대로.
RESERVE = ("E07", "E10")
ENTRANCE_MEAN_EXPECT = 49.17   # 제안서 §5: 입구 활성 노드 평균 (허용 ±1.5)

# 패치 중심 표 (id, band, idx, x, z). 순서가 곧 번호(idx)다.
PATCHES = []
for i, (x, z) in enumerate([(-45, -34), (45, -34), (-55, -54), (-31, -54), (31, -54), (55, -54), (-43, -75),
                            (-19, -75), (19, -75), (43, -75), (-31, -96), (31, -96)], 1):
    PATCHES.append(("E%02d" % i, "Entrance", i, x, z))
for i, (x, z) in enumerate([(-45, -159), (-22, -148), (22, -148), (45, -159), (-22, -170), (22, -170)], 1):
    PATCHES.append(("M%02d" % i, "Mid", i, x, z))
for i, (x, z) in enumerate([(-56, -248), (-28, -248), (28, -248), (56, -248), (-56, -280), (-28, -280), (28, -280),
                            (56, -280)], 1):
    PATCHES.append(("D%02d" % i, "Deep", i, x, z))

YAW_BAND_OFFSET = {"Entrance": 0, "Mid": 31, "Deep": 67}

# 구조물이 차지하는 영역 (x0, x1, z0, z1). 노드는 여기서 2스터드 이상 떨어져야 한다.
KEEP_OUT = {
    "광장 바닥": (-38, 38, -26, 24),
    "장터 바닥": (-22, 22, -50, -26),
    "동쪽 날개 펫 캠프 예약지": (42, 98, -12, 38),
    "서쪽 날개 포탈 자리표시": (-62, -42, -14, 8),
    "귀환 포탈 소켓": (-8, 8, 12, 24),
    "큰 참나무": (-73, -59, -33, -19),
}

# --- 구조 지점 (계획 4.7, PF-52): 길 위 약 20개 + 패치마다 길 쪽 가장자리 1개 --------------------------------
RESCUE_Y = 0.9                 # 투명 파트 중심 높이 (바닥 슬랩 윗면 0.4 위에 1×1×1 로 앉는다)
RESCUE_ROAD_STEP = 12.0        # 길 중심선을 따라 약 12스터드 간격 (문 통로 포함)
RESCUE_MERCHANT_MIN = 20.5     # 상인에서 20스터드 안은 두지 않는다 (여유 0.5)
RESCUE_NODE_MIN = 3.5          # 노드에서 3스터드 이상 (여유 0.5. 예비 패치 노드도 포함)
RESCUE_WALL_MIN = 6.0          # 절벽에서 3스터드 이상 (면 장식이 튀어나온 폭을 고려해 6)
RESCUE_RADIUS = 30.0           # 활성 노드 192개 모두 이 반경 안에 1개 이상 (PF-52)
SPIRE = (0.0, -304.0)          # 수정 첨탑 중심. 이 근처 12스터드 안에는 두지 않는다 (T09 랜드마크 자리)
SPIRE_KEEP = 12.0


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


def nearest_on_seg(p, a, b):
    ax, az = a
    bx, bz = b
    px, pz = p
    dx, dz = bx - ax, bz - az
    l2 = dx * dx + dz * dz
    t = 0 if l2 == 0 else max(0, min(1, ((px - ax) * dx + (pz - az) * dz) / l2))
    return (ax + t * dx, az + t * dz)


def dist_wall(p):
    return min(dseg(p, POLY[i], POLY[(i + 1) % len(POLY)]) for i in range(len(POLY)))


def dist_road(p):
    return min(dseg(p, ROAD[i], ROAD[i + 1]) for i in range(len(ROAD) - 1))


def nearest_road(p):
    best = None
    for i in range(len(ROAD) - 1):
        q = nearest_on_seg(p, ROAD[i], ROAD[i + 1])
        d = eu(p, q)
        if best is None or d < best[0]:
            best = (d, q)
    return best[1]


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


def band_of_z(z):
    """z 좌표로 본 구역 (바위 문 z -123, 수정 문 z -211 기준)."""
    if z >= NECK1[1]:
        return "Entrance"
    if z >= NECK2[1]:
        return "Mid"
    return "Deep"


def in_keep_out(p, margin=0.0):
    for name, (x0, x1, z0, z1) in KEEP_OUT.items():
        if x0 - margin <= p[0] <= x1 + margin and z0 - margin <= p[1] <= z1 + margin:
            return name
    return None


# ---------------------------------------------------------------------------
# 3. 패치 → 노드 (순수 산술. Luau에서도 똑같이 계산된다)
# ---------------------------------------------------------------------------
def phi_of(idx):
    return 90 + ((idx * 19) % 51)          # 패치 회전(도)


def is_reserve(pid):
    return pid in RESERVE


def nodes_of(pid, band, idx, cx, cz):
    out = [dict(id="%s_0" % pid, k=0, x=float(cx), z=float(cz))]
    phi = phi_of(idx)
    for k in range(RING):
        a = math.radians(phi + 360.0 * k / RING)
        out.append(dict(id="%s_%d" % (pid, k + 1), k=k + 1, x=cx + PATCH_R * math.cos(a), z=cz + PATCH_R * math.sin(a)))
    for n in out:
        n["band"] = band
        n["patch"] = pid
        n["reserve"] = is_reserve(pid)
        n["yaw"] = (idx * 53 + n["k"] * 97 + YAW_BAND_OFFSET[band]) % 360
        n["variant"] = ((idx + n["k"]) % 3) + 1
        n["walk"] = walk((n["x"], n["z"]))
    return out


def all_nodes(include_reserve=True):
    """활성 노드(include_reserve=False) 또는 예비까지 모두."""
    ns = []
    for pid, band, idx, cx, cz in PATCHES:
        if not include_reserve and is_reserve(pid):
            continue
        ns += nodes_of(pid, band, idx, cx, cz)
    return ns


# ---------------------------------------------------------------------------
# 4. 구조 지점 (계획 4.7: 길 위 약 20개 + 패치 가장자리 24개)
# ---------------------------------------------------------------------------
def _road_lengths():
    segs = []
    tot = 0.0
    for i in range(len(ROAD) - 1):
        l = eu(ROAD[i], ROAD[i + 1])
        segs.append((tot, l, ROAD[i], ROAD[i + 1]))
        tot += l
    return segs, tot


def road_point_at(s):
    segs, tot = _road_lengths()
    s = max(0.0, min(tot, s))
    for s0, l, a, b in segs:
        if s <= s0 + l + 1e-9:
            t = 0 if l == 0 else (s - s0) / l
            return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)
    return ROAD[-1]


def rescue_road_points(nodes_all):
    """길 중심선을 따라 약 12스터드 간격. 상인 20.5 안, 첨탑 12 안은 건너뛴다."""
    segs, tot = _road_lengths()
    s = 0.0
    while s < tot and eu(road_point_at(s), S) < RESCUE_MERCHANT_MIN:
        s += 0.25
    pts = []
    while s <= tot + 1e-9:
        p = road_point_at(s)
        if eu(p, SPIRE) >= SPIRE_KEEP:
            pts.append(p)
        s += RESCUE_ROAD_STEP
    counters = {b: 0 for b in BANDS}
    out = []
    for p in pts:
        b = band_of_z(p[1])
        counters[b] += 1
        out.append(dict(name="R_%s_%d" % (b, counters[b]), x=p[0], z=p[1], band=b, kind="road"))
    return out


def _edge_ok(p, nodes_all):
    if not inside(p) or dist_wall(p) < RESCUE_WALL_MIN:
        return False
    if eu(p, S) < RESCUE_MERCHANT_MIN:
        return False
    if in_keep_out(p, 1.5):
        return False
    if min(eu(p, (n["x"], n["z"])) for n in nodes_all) < RESCUE_NODE_MIN:
        return False
    return True


def rescue_edge_points(nodes_all):
    """패치마다 길 쪽 가장자리 지면에 1개. 길 중심선에서 가장 가까운 점 쪽으로, 노드에서 3.5 이상 떨어진 자리.
    예비 패치(E07·E10)의 점도 미리 계산해 reserve=True 로 표시한다(스위치 RESERVE_E07_E10 = false 로 복원할 때만 05_zonedata 가 만든다)."""
    out = []
    for pid, band, idx, cx, cz in PATCHES:
        q = nearest_road((cx, cz))
        d0 = eu((cx, cz), q)
        ux, uz = (q[0] - cx) / d0, (q[1] - cz) / d0
        found = None
        for dist in (11.0, 11.5, 12.0, 12.5, 13.0, 13.5, 14.0, 15.0, 16.0):
            for ang in (0, 10, -10, 20, -20, 30, -30, 40, -40, 50, -50, 60, -60, 75, -75, 90, -90):
                a = math.radians(ang)
                vx = ux * math.cos(a) - uz * math.sin(a)
                vz = ux * math.sin(a) + uz * math.cos(a)
                p = (cx + vx * dist, cz + vz * dist)
                if _edge_ok(p, nodes_all):
                    found = p
                    break
            if found:
                break
        if found is None:
            raise RuntimeError("구조 지점 후보 없음: " + pid)
        out.append(dict(name="R_%s_Edge" % pid, x=found[0], z=found[1], band=band, kind="edge", patch=pid, reserve=is_reserve(pid)))
    return out


def rescue_points(nodes_all, include_reserve_edges=False):
    """기본은 활성 구조 지점(길 위 + 활성 패치 가장자리 24 = 44개). include_reserve_edges=True 이면 예비 패치(E07·E10) 가장자리도 더한다."""
    pts = rescue_road_points(nodes_all) + rescue_edge_points(nodes_all)
    return [r for r in pts if include_reserve_edges or not r.get("reserve")]


# ---------------------------------------------------------------------------
# 5. 검사
# ---------------------------------------------------------------------------
def check(nodes_active, nodes_all):
    ok = True

    def report(name, passed, detail):
        nonlocal ok
        ok = ok and passed
        print("%-4s %-44s %s" % ("PASS" if passed else "FAIL", name, detail))

    print("패치 %d개 (활성 %d + 예비 %d), 활성 노드 %d개 + 예비 노드 %d개\n" % (
        len(PATCHES), len(PATCHES) - len(RESERVE), len(RESERVE), len(nodes_active), len(nodes_all) - len(nodes_active)))

    for b in BANDS:
        ns = [n for n in nodes_active if n["band"] == b]
        ds = [n["walk"] for n in ns]
        m = sum(ds) / len(ds)
        report("%s 노드 수" % b, len(ns) == COUNTS[b], "%d (목표 %d)" % (len(ns), COUNTS[b]))
        report("%s 평균 걷는 거리" % b, abs(m - TARGET[b]) / TARGET[b] <= 0.03,
               "%.2f (목표 %d, 허용 ±3%%) 범위 %.0f~%.0f" % (m, TARGET[b], min(ds), max(ds)))
    me = sum(n["walk"] for n in nodes_active if n["band"] == "Entrance") / COUNTS["Entrance"]
    report("입구 평균 = %.2f ±1.5 (제안서 §5)" % ENTRANCE_MEAN_EXPECT, abs(me - ENTRANCE_MEAN_EXPECT) <= 1.5, "%.2f" % me)
    pos_all = {n["id"]: (n["x"], n["z"]) for n in nodes_all}
    pos = {n["id"]: (n["x"], n["z"]) for n in nodes_active}
    # 간격·거리 검사는 예비까지 포함한 208개로 한다 (복원해도 통과해야 한다)
    mn_in = min(eu(pos_all[a["id"]], pos_all[b["id"]]) for a, b in itertools.combinations(nodes_all, 2) if a["patch"] == b["patch"])
    mn_x = min(eu(pos_all[a["id"]], pos_all[b["id"]]) for a, b in itertools.combinations(nodes_all, 2) if a["patch"] != b["patch"])
    report("패치 안 노드 간격 ≥ 6", mn_in >= 6.0, "최소 %.2f" % mn_in)
    report("패치 사이 노드 간격 ≥ 8", mn_x >= 8.0, "최소 %.2f" % mn_x)
    pc = min(eu((a[3], a[4]), (b[3], b[4])) for a, b in itertools.combinations(PATCHES, 2))
    report("패치 중심 간격 ≥ 21.9", pc >= 21.9, "최소 %.1f" % pc)
    report("모든 노드가 영역 안 (예비 포함)", all(inside(p) for p in pos_all.values()), "")
    report("절벽에서 ≥ 8 (예비 포함)", min(dist_wall(p) for p in pos_all.values()) >= 8.0,
           "최소 %.1f" % min(dist_wall(p) for p in pos_all.values()))
    rc = min(dist_road(p) for p in pos_all.values())
    report("길 중심선에서 ≥ 12 (예비 포함)", rc >= 12.0, "최소 %.1f" % rc)
    dS = min(eu(S, p) for p in pos.values())
    report("상인에서 가장 가까운 활성 노드 ≥ 25 (UI 요청)", dS >= 25.0, "최소 %.1f" % dS)
    for name, (x0, x1, z0, z1) in KEEP_OUT.items():
        bad = [i for i, p in pos_all.items() if x0 - 2 <= p[0] <= x1 + 2 and z0 - 2 <= p[1] <= z1 + 2]
        report("구조물과 안 겹침: %s" % name, not bad, "겹침 %s" % bad[:4] if bad else "")
    # 문 위치가 깊이 칩 경계와 맞는지
    report("바위 문 거리 = 85", abs(eu(S, NECK1) - 85) < 0.5, "%.1f" % eu(S, NECK1))
    report("수정 문 거리 = 173", abs(eu(S, NECK2) - 173) < 0.5, "%.1f" % eu(S, NECK2))
    # 구역 분류(85/173 임계값)가 노드 구역과 맞는지
    wrong = []
    for n in nodes_all:
        d = eu(S, (n["x"], n["z"]))
        cls = "Entrance" if d < 85 else ("Mid" if d < 173 else "Deep")
        if cls != n["band"]:
            wrong.append(n["id"])
    report("깊이 칩 임계값(85/173)과 노드 구역 일치", not wrong, "불일치 %s" % wrong[:4] if wrong else "")
    # 예비 패치는 번호·φ 가 그대로여야 한다 (복원하면 208개 좌표가 옛 표와 같다)
    res_ids = sorted(set(n["patch"] for n in nodes_all if n["reserve"]))
    report("예비 패치 = %s (번호·φ 그대로)" % "·".join(RESERVE), res_ids == sorted(RESERVE),
           ", ".join("%s φ%d" % (p[0], phi_of(p[2])) for p in PATCHES if p[0] in RESERVE))

    # 구조 지점
    rs = rescue_points(nodes_all)
    road = [r for r in rs if r["kind"] == "road"]
    edge = [r for r in rs if r["kind"] == "edge"]
    report("구조 지점: 길 위 약 20개", 18 <= len(road) <= 23, "%d개 (간격 %.0f)" % (len(road), RESCUE_ROAD_STEP))
    report("구조 지점: 패치 가장자리 = 활성 패치 수", len(edge) == len(PATCHES) - len(RESERVE), "%d개" % len(edge))
    names = [r["name"] for r in rs]
    report("구조 지점 이름 중복 없음", len(names) == len(set(names)), "")
    rp = [(r["x"], r["z"]) for r in rs]
    report("구조 지점이 모두 영역 안", all(inside(p) for p in rp), "")
    report("구조 지점 절벽에서 ≥ %.0f" % RESCUE_WALL_MIN, min(dist_wall(p) for p in rp) >= RESCUE_WALL_MIN,
           "최소 %.1f" % min(dist_wall(p) for p in rp))
    report("구조 지점 상인에서 > 20", min(eu(p, S) for p in rp) >= 20.0, "최소 %.1f" % min(eu(p, S) for p in rp))
    dn = min(eu(p, q) for p in rp for q in pos_all.values())
    report("구조 지점 노드에서 ≥ 3 (예비 포함)", dn >= 3.0, "최소 %.2f" % dn)
    report("구조 지점이 구조물 밖", not [r["name"] for r in rs if in_keep_out((r["x"], r["z"]), 0.0)], "")
    zero = []
    cover = []
    for n in nodes_active:
        c = sum(1 for p in rp if eu(p, (n["x"], n["z"])) <= RESCUE_RADIUS)
        cover.append(c)
        if c == 0:
            zero.append(n["id"])
    report("활성 노드 모두 반경 %d 안에 구조 지점 ≥ 1 (PF-52)" % RESCUE_RADIUS, not zero,
           "0인 노드 %d개, 최소 %d / 평균 %.1f" % (len(zero), min(cover), sum(cover) / len(cover)))
    # 스위치 RESERVE_E07_E10 = false 로 복원하면 예비 패치 가장자리 지점 2개가 더해져 208개 노드도 모두 덮여야 한다
    rs_full = rescue_points(nodes_all, include_reserve_edges=True)
    rp_full = [(r["x"], r["z"]) for r in rs_full]
    zero_full = [n["id"] for n in nodes_all if not any(eu(p, (n["x"], n["z"])) <= RESCUE_RADIUS for p in rp_full)]
    report("복원(208개) 때도 모든 노드가 반경 %d 안에 구조 지점 ≥ 1" % RESCUE_RADIUS, not zero_full,
           "구조 지점 %d개(예비 가장자리 +%d), 0인 노드 %d개" % (len(rs_full), len(rs_full) - len(rs), len(zero_full)))
    return ok


# ---------------------------------------------------------------------------
# 6. 수급 표 (제안서 §5와 같은 모양: 구역마다 상태를 따로 둔다)
# ---------------------------------------------------------------------------
# (구역, 상태 이름, 곡괭이, 가방, 근력·스피드 Lv, 통과 기준에 쓰는가, sim 이 없을 때의 λ)
SUPPLY_STATES = [
    ("Entrance", "시작(곡괭이 1·가방 1·Lv 1)", 1, 1, 1, False, 0.361),
    ("Entrance", "곡괭이 2·가방 3·Lv 8", 2, 3, 8, True, 0.582),
    ("Mid", "석탄 단계(곡괭이 2·가방 2·Lv 3)", 2, 2, 3, True, 0.267),
    ("Mid", "곡괭이 2·가방 3·Lv 8 (이론상 최악)", 2, 3, 8, False, 0.307),
    ("Deep", "곡괭이 2·가방 3·Lv 8", 2, 3, 8, True, 0.176),
]
SUPPLY_PEOPLE = 5            # 서버 5명이 한 구역에 모두 있을 때
SUPPLY_MIN_A = 0.40          # 통과 기준: 세 칸의 a ≥ 40%


def supply_table():
    """리틀의 법칙: 리스폰 중 노드 수 R = 인원 × λ × 평균 리스폰 T, 남는 비율 a = 1 - R/N. 통과 기준은 입구·중층 석탄 단계·심층 세 칸의 a ≥ 40%."""
    B = None
    try:
        here = os.path.dirname(os.path.abspath(__file__))
        for up in ("../../../../sim", "../../../sim", "../../sim"):
            p = os.path.normpath(os.path.join(here, up))
            if os.path.exists(os.path.join(p, "balance.py")):
                sys.path.insert(0, p)
                import balance as B  # noqa: E402
                break
    except Exception as e:  # 시뮬레이터 없이도 돌아가야 한다
        print("(sim 읽기 건너뜀: %s)" % e)
        B = None
    tbar = {"Entrance": 15.0, "Mid": 0.6 * 15 + 0.4 * 30, "Deep": 0.4 * 15 + 0.35 * 30 + 0.25 * 60}
    print("\n수급 (서버 %d명이 한 구역에 모두 있을 때. 리틀의 법칙: 리스폰 중 노드 수 R = 인원 × λ × T, 남는 비율 a = 1 - R/N)" % SUPPLY_PEOPLE)
    print("%-9s %-34s %4s %6s %7s %6s %5s  %s" % ("구역", "상태", "N", "T(s)", "λ/인", "R", "a", "통과 기준"))
    all_ok = True
    for band, name, pick, bag, lv, gate, lam0 in SUPPLY_STATES:
        lam = lam0
        if B is not None:
            try:
                pl = B.P()
                pl.pick, pl.bag, pl.strl, pl.spdl = pick, bag, lv, lv
                r = B.trip(pl, 1, BANDS.index(band), B.bag_cap(bag))
                lam = r[4] / r[1]
            except Exception as e:
                print("(sim 계산 건너뜀: %s)" % e)
        n_count = COUNTS[band]
        R = SUPPLY_PEOPLE * lam * tbar[band]
        a = 1 - R / n_count
        verdict = ""
        if gate:
            good = a >= SUPPLY_MIN_A
            all_ok = all_ok and good
            verdict = "%s (a ≥ %d%%)" % ("PASS" if good else "FAIL", round(SUPPLY_MIN_A * 100))
        else:
            verdict = "참고"
        print("%-9s %-34s %4d %6.1f %7.3f %6.1f %4d%%  %s" % (band, name, n_count, tbar[band], lam, R, round(100 * a), verdict))
    print("(중층 후반 33%는 알려진 이론상 최악이다. 사다리가 5명을 석탄 단계에 2~3분 안에 중층으로 보내고 이후 중층은 지나가는 구역이다.)")
    return all_ok


# ---------------------------------------------------------------------------
# 7. 출력
# ---------------------------------------------------------------------------
def print_csv(nodes, reserve_only=False):
    print("id,band,patch,x,z,yaw,variant,walk")
    for n in nodes:
        if n["reserve"] != reserve_only:
            continue
        print("%s,%s,%s,%.1f,%.1f,%d,%d,%.1f" % (n["id"], n["band"], n["patch"], n["x"], n["z"], n["yaw"], n["variant"], n["walk"]))


def print_patches():
    print("| 패치 | 구역 | 중심 x | 중심 z | 회전 φ(도) | 중심↔상인 거리 | 노드 수 | 상태 |")
    print("|---|---|---|---|---|---|---|---|")
    for pid, band, idx, cx, cz in PATCHES:
        state = "예비(TempReserve, 태그 없음)" if is_reserve(pid) else "활성"
        print("| %s | %s | %d | %d | %d | %.1f | 8 | %s |" % (pid, band, cx, cz, phi_of(idx), eu(S, (cx, cz)), state))


def print_rescue(nodes_all, reserve_only=False):
    print("name,x,z,band")
    for r in rescue_points(nodes_all, include_reserve_edges=True):
        if bool(r.get("reserve")) == reserve_only:
            print("%s,%.1f,%.1f,%s" % (r["name"], r["x"], r["z"], r["band"]))


def print_lua(nodes_all):
    print("--!nocheck")
    print("-- 자동 생성: python build/tools/zone1_layout_check.py --lua (손으로 고치지 않는다)")
    print("-- lib/00_common 다음에 이어 붙이는 표다. 맨 끝에 return 이 없다(한 함수 안에 이어 붙인다, 레벨 디자인 §6.3).")
    print("local LAYOUT = {}")
    print("LAYOUT.SellPoint = Vector3.new(%.1f, 0.8, %.1f)" % (S[0], S[1]))
    print("LAYOUT.PatchR, LAYOUT.Ring, LAYOUT.SpawnY = %.1f, %d, %.2f" % (PATCH_R, RING, SPAWN_Y))
    print("LAYOUT.Necks = { Vector3.new(%.1f, 0, %.1f), Vector3.new(%.1f, 0, %.1f) }" % (NECK1[0], NECK1[1], NECK2[0], NECK2[1]))
    print("LAYOUT.Polygon = {")
    for x, z in POLY:
        print("\t{ %d, %d }," % (x, z))
    print("}\nLAYOUT.Road = {")
    for x, z in ROAD:
        print("\t{ %d, %d }," % (x, z))
    print("}\n-- ROAD 선분마다 폭 (장터→바위 문 14, 그 뒤 12)\nLAYOUT.RoadWidths = { %s }" % ", ".join(str(w) for w in ROAD_WIDTHS))
    print("-- { id, band, idx, cx, cz }  band 는 Entrance / Mid / Deep")
    print("LAYOUT.Patches = {")
    for pid, band, idx, cx, cz in PATCHES:
        print('\t{ "%s", "%s", %d, %d, %d },' % (pid, band, idx, cx, cz))
    print("}")
    print("-- 예비 패치(RESERVE_E07_E10 = true 일 때 TempReserve 에 태그 없이 둔다. 번호·φ 는 그대로)")
    print("LAYOUT.Reserve = { %s }" % ", ".join('%s = true' % p for p in RESERVE))
    print("LAYOUT.ActiveCounts = { Entrance = %d, Mid = %d, Deep = %d }" % (COUNTS["Entrance"], COUNTS["Mid"], COUNTS["Deep"]))
    print("-- 노드는 패치에서 계산한다: 가운데 k=0, 고리 k=1..7 각도 = 90 + (idx*19 % 51) + 360*(k-1)/7")
    print("--   yaw = (idx*53 + k*97 + bandOffset) % 360, variant = (idx + k) % 3 + 1, bandOffset = Entrance 0 / Mid 31 / Deep 67")
    print("-- 구조 지점(ServerStorage.ZoneData.Zone1.Rescue): { 이름, x, z, 구간, 예비 전용? }  길 위 + 패치마다 길 쪽 가장자리 1개 (PF-52)")
    print("--   다섯째 값 true 는 예비 패치(E07·E10)의 가장자리 지점이다. RESERVE_E07_E10 = false 로 복원할 때만 05_zonedata 가 만든다.")
    print("LAYOUT.Rescue = {")
    for r in rescue_points(nodes_all, include_reserve_edges=True):
        print('\t{ "%s", %.1f, %.1f, "%s"%s },' % (r["name"], r["x"], r["z"], r["band"], ", true" if r.get("reserve") else ""))
    print("}\nLAYOUT.RescueY = %.1f" % RESCUE_Y)
    print("LAYOUT.NodeCount = %d" % len(nodes_all))


def _grid(cx, cz, x0, x1, zn, zs):
    cols, rows = int((x1 - x0) / cx), int((zs - zn) / cz)
    g = [[" "] * cols for _ in range(rows)]

    def cc(r, c):
        return x0 + (c + .5) * cx, zn + (r + .5) * cz

    for r in range(rows):
        for c in range(cols):
            g[r][c] = "." if inside(cc(r, c)) else "#"
    return cols, rows, g, cc


def print_map():
    cx, cz = 4.0, 8.0
    x0, x1, zn, zs = -112.0, 112.0, -328.0, 48.0
    cols, rows, g, cc = _grid(cx, cz, x0, x1, zn, zs)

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
        put(x, z, "r" if is_reserve(pid) else "o", 17, 17)
    for pid, band, idx, x, z in PATCHES:
        put(x, z, "r" if is_reserve(pid) else {"Entrance": "1", "Mid": "2", "Deep": "3"}[band])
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
    cols, rows, g, cc = _grid(cx, cz, x0, x1, zn, zs)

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
            put(x, z, "r" if is_reserve(pid) else "o", 17, 17)
    for pid, band, idx, x, z in PATCHES:
        if z > -66:
            put(x, z, "r" if is_reserve(pid) else "1")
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
    nodes_all = all_nodes(True)
    nodes_active = [n for n in nodes_all if not n["reserve"]]
    if "--csv" in args:
        print_csv(nodes_all, reserve_only=("--reserve" in args))
    elif "--patches" in args:
        print_patches()
    elif "--rescue" in args:
        print_rescue(nodes_all, reserve_only=("--reserve" in args))
    elif "--lua" in args:
        print_lua(nodes_all)
    elif "--map" in args:
        print_map()
    elif "--detail" in args:
        print_detail()
    else:
        good = check(nodes_active, nodes_all)
        good_supply = supply_table()
        good = good and good_supply
        print("\n결과:", "모두 통과" if good else "실패 항목 있음")
        sys.exit(0 if good else 1)
