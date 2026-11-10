--!nocheck
-- 자동 생성: python build/tools/zone1_layout_check.py --lua (손으로 고치지 않는다)
-- lib/00_common 다음에 이어 붙이는 표다. 맨 끝에 return 이 없다(한 함수 안에 이어 붙인다, 레벨 디자인 §6.3).
local LAYOUT = {}
LAYOUT.SellPoint = Vector3.new(0.0, 0.8, -38.0)
LAYOUT.PatchR, LAYOUT.Ring, LAYOUT.SpawnY = 7.0, 7, 0.52
LAYOUT.Necks = { Vector3.new(0.0, 0, -123.0), Vector3.new(0.0, 0, -211.0) }
LAYOUT.Polygon = {
	{ -96, 40 },
	{ -96, -44 },
	{ -88, -50 },
	{ -88, -108 },
	{ -26, -114 },
	{ -26, -132 },
	{ -66, -144 },
	{ -70, -192 },
	{ -28, -202 },
	{ -28, -220 },
	{ -96, -234 },
	{ -102, -290 },
	{ -70, -322 },
	{ 70, -322 },
	{ 102, -290 },
	{ 96, -234 },
	{ 28, -220 },
	{ 28, -202 },
	{ 70, -192 },
	{ 66, -144 },
	{ 26, -132 },
	{ 26, -114 },
	{ 88, -108 },
	{ 88, -50 },
	{ 96, -44 },
	{ 96, 40 },
}
LAYOUT.Road = {
	{ 0, -50 },
	{ 0, -112 },
	{ 0, -132 },
	{ 3, -150 },
	{ -3, -172 },
	{ 0, -192 },
	{ 0, -222 },
	{ 5, -250 },
	{ -5, -280 },
	{ 0, -305 },
}
-- ROAD 선분마다 폭 (장터→바위 문 14, 그 뒤 12)
LAYOUT.RoadWidths = { 14, 14, 12, 12, 12, 12, 12, 12, 12 }
-- { id, band, idx, cx, cz }  band 는 Entrance / Mid / Deep
LAYOUT.Patches = {
	{ "E01", "Entrance", 1, -45, -34 },
	{ "E02", "Entrance", 2, 45, -34 },
	{ "E03", "Entrance", 3, -55, -54 },
	{ "E04", "Entrance", 4, -31, -54 },
	{ "E05", "Entrance", 5, 31, -54 },
	{ "E06", "Entrance", 6, 55, -54 },
	{ "E07", "Entrance", 7, -43, -75 },
	{ "E08", "Entrance", 8, -19, -75 },
	{ "E09", "Entrance", 9, 19, -75 },
	{ "E10", "Entrance", 10, 43, -75 },
	{ "E11", "Entrance", 11, -31, -96 },
	{ "E12", "Entrance", 12, 31, -96 },
	{ "M01", "Mid", 1, -45, -159 },
	{ "M02", "Mid", 2, -22, -148 },
	{ "M03", "Mid", 3, 22, -148 },
	{ "M04", "Mid", 4, 45, -159 },
	{ "M05", "Mid", 5, -22, -170 },
	{ "M06", "Mid", 6, 22, -170 },
	{ "D01", "Deep", 1, -56, -248 },
	{ "D02", "Deep", 2, -28, -248 },
	{ "D03", "Deep", 3, 28, -248 },
	{ "D04", "Deep", 4, 56, -248 },
	{ "D05", "Deep", 5, -56, -280 },
	{ "D06", "Deep", 6, -28, -280 },
	{ "D07", "Deep", 7, 28, -280 },
	{ "D08", "Deep", 8, 56, -280 },
}
-- 예비 패치(RESERVE_E07_E10 = true 일 때 TempReserve 에 태그 없이 둔다. 번호·φ 는 그대로)
LAYOUT.Reserve = { E07 = true, E10 = true }
LAYOUT.ActiveCounts = { Entrance = 80, Mid = 48, Deep = 64 }
-- 노드는 패치에서 계산한다: 가운데 k=0, 고리 k=1..7 각도 = 90 + (idx*19 % 51) + 360*(k-1)/7
--   yaw = (idx*53 + k*97 + bandOffset) % 360, variant = (idx + k) % 3 + 1, bandOffset = Entrance 0 / Mid 31 / Deep 67
-- 구조 지점(ServerStorage.ZoneData.Zone1.Rescue): { 이름, x, z, 구간, 예비 전용? }  길 위 + 패치마다 길 쪽 가장자리 1개 (PF-52)
--   다섯째 값 true 는 예비 패치(E07·E10)의 가장자리 지점이다. RESERVE_E07_E10 = false 로 복원할 때만 05_zonedata 가 만든다.
LAYOUT.Rescue = {
	{ "R_Entrance_1", 0.0, -58.5, "Entrance" },
	{ "R_Entrance_2", 0.0, -70.5, "Entrance" },
	{ "R_Entrance_3", 0.0, -82.5, "Entrance" },
	{ "R_Entrance_4", 0.0, -94.5, "Entrance" },
	{ "R_Entrance_5", 0.0, -106.5, "Entrance" },
	{ "R_Entrance_6", 0.0, -118.5, "Entrance" },
	{ "R_Mid_1", 0.0, -130.5, "Mid" },
	{ "R_Mid_2", 1.7, -142.4, "Mid" },
	{ "R_Mid_3", 1.9, -154.1, "Mid" },
	{ "R_Mid_4", -1.3, -165.7, "Mid" },
	{ "R_Mid_5", -2.2, -177.4, "Mid" },
	{ "R_Mid_6", -0.4, -189.3, "Mid" },
	{ "R_Mid_7", 0.0, -201.2, "Mid" },
	{ "R_Deep_1", 0.0, -213.2, "Deep" },
	{ "R_Deep_2", 0.6, -225.2, "Deep" },
	{ "R_Deep_3", 2.7, -237.0, "Deep" },
	{ "R_Deep_4", 4.8, -248.8, "Deep" },
	{ "R_Deep_5", 1.6, -260.2, "Deep" },
	{ "R_Deep_6", -2.2, -271.6, "Deep" },
	{ "R_Deep_7", -4.4, -283.1, "Deep" },
	{ "R_E01_Edge", -34.6, -37.7, "Entrance" },
	{ "R_E02_Edge", 34.6, -37.7, "Entrance" },
	{ "R_E03_Edge", -44.0, -54.0, "Entrance" },
	{ "R_E04_Edge", -20.0, -54.0, "Entrance" },
	{ "R_E05_Edge", 20.0, -54.0, "Entrance" },
	{ "R_E06_Edge", 44.0, -54.0, "Entrance" },
	{ "R_E07_Edge", -32.0, -75.0, "Entrance", true },
	{ "R_E08_Edge", -8.0, -75.0, "Entrance" },
	{ "R_E09_Edge", 8.0, -75.0, "Entrance" },
	{ "R_E10_Edge", 32.0, -75.0, "Entrance", true },
	{ "R_E11_Edge", -20.0, -96.0, "Entrance" },
	{ "R_E12_Edge", 20.0, -96.0, "Entrance" },
	{ "R_M01_Edge", -34.4, -161.9, "Mid" },
	{ "R_M02_Edge", -11.1, -146.2, "Mid" },
	{ "R_M03_Edge", 11.1, -149.2, "Mid" },
	{ "R_M04_Edge", 34.2, -156.7, "Mid" },
	{ "R_M05_Edge", -11.1, -171.2, "Mid" },
	{ "R_M06_Edge", 11.4, -167.1, "Mid" },
	{ "R_D01_Edge", -45.6, -251.5, "Deep" },
	{ "R_D02_Edge", -17.6, -251.5, "Deep" },
	{ "R_D03_Edge", 17.0, -249.0, "Deep" },
	{ "R_D04_Edge", 45.0, -248.4, "Deep" },
	{ "R_D05_Edge", -45.0, -280.0, "Deep" },
	{ "R_D06_Edge", -17.0, -280.0, "Deep" },
	{ "R_D07_Edge", 17.6, -276.5, "Deep" },
	{ "R_D08_Edge", 45.6, -276.5, "Deep" },
}
LAYOUT.RescueY = 0.9
LAYOUT.NodeCount = 208
