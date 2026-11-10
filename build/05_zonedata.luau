--!nocheck
-- 05_zonedata.luau : ServerStorage.ZoneData.Zone1 키트 (디자인팀, 웨이브 1 T05)
-- 만드는 것(모두 Anchored·Transparency 1·충돌·질의·접촉 끔·Locked 인 투명 파트. 계획 3장 규칙 4, SB-SV-09: 볼륨·마커·소켓은 Workspace 가 아니라 여기):
--   PlayArea 1 (태그 PlayArea, 레벨 디자인의 ZoneBounds 값: 중심 (0, 30, -143), 크기 212x80x374)
--   Bands 3 (태그 BandZone, 속성 Band = Entrance/Mid/Deep)    Places 1 (태그 PlaceZone, 속성 Place = "Spire")
--   Markers 4 (태그 GuideMarker, 속성 Key = ZoneEntrance/TutorialNode/GuideMid/GuideDeep)
--   Sockets 4 (태그 Socket, 속성 Kind/Phase/Replaces/Index/Phase2Action. CampSlot 은 1주 차에 만들지 않는다)
--   Rescue 44 (길 위 20 + 활성 패치마다 길 쪽 가장자리 24. 예비 복원(RESERVE_E07_E10 = false) 때는 +2 = 46. 투명 Part 1x1x1, 속성 Zone = 1, 태그 없음. 값은 data/zone1_layout.luau 의 LAYOUT.Rescue)
-- 만들지 않는 것: SellZone, ShopZone, ZoneBounds(→ PlayArea), Workspace.Zone1 의 Triggers·Markers·Sockets·OreNodes.
-- 이 키트가 ServerStorage.ZoneData.Zone1 전체를 지우고 다시 만든다(다른 키트는 ZoneData 를 건드리지 않는다). ZoneData 폴더 자체는 공유 폴더라 지우지 않는다.
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행.

kitBegin("05_zonedata", 0)
local zd = ensureFolder(ServerStorage, "ZoneData")
local oldZone = zd:FindFirstChild("Zone1")
if oldZone then oldZone:Destroy() end
local z1 = F(nil, "Zone1", "05_zonedata")

local function mk(parent, name, size, x, y, z, tag, attrs)
	attrs = attrs or {}
	attrs.Zone = ZONE.Id
	return marker(parent, name, V(size[1], size[2], size[3]), at(x, y, z), tag, attrs)
end

-- 1) PlayArea: 서버가 플레이어 루트가 이 상자 밖이면 되돌린다(SB-MV-05). 걸을 수 있는 폴리곤(x -102~102, z 40~-322)을 모두 덮는다
mk(z1, "PlayArea", { 212, 80, 374 }, 0, 30, -143, "PlayArea")

-- 2) 구역 볼륨 (폭 220, 높이 60). 입구는 아치(z -26)부터 바위 문(z -123)까지, 중층은 수정 문(z -211)까지, 심층은 그 뒤
local bands = F(z1, "Bands")
mk(bands, "Entrance", { 220, 60, 97 }, 0, 30, -74.5, "BandZone", { Band = "Entrance" })
mk(bands, "Mid", { 220, 60, 88 }, 0, 30, -167, "BandZone", { Band = "Mid" })
mk(bands, "Deep", { 220, 60, 119 }, 0, 30, -270.5, "BandZone", { Band = "Deep" })

-- 3) 장소 볼륨: 수정 첨탑 앞 30x20x30
local places = F(z1, "Places")
mk(places, "Spire", { 30, 20, 30 }, 0, 10, -304, "PlaceZone", { Place = "Spire" })

-- 4) 안내 마커 (TutorialService 폴백 좌표, 거리 기준점 ZoneEntrance)
local markers = F(z1, "Markers")
mk(markers, "ZoneEntrance", { 1, 1, 1 }, 0, 0.9, -38, "GuideMarker", { Key = "ZoneEntrance" })
mk(markers, "TutorialNode", { 1, 1, 1 }, 31, 0.52, -54, "GuideMarker", { Key = "TutorialNode" })
mk(markers, "GuideMid", { 1, 1, 1 }, 0, 0.52, -159, "GuideMarker", { Key = "GuideMid" })
mk(markers, "GuideDeep", { 1, 1, 1 }, 0, 0.52, -264, "GuideMarker", { Key = "GuideDeep" })

-- 5) 2단계 소켓 (값은 레벨 디자인 §2.7·§2.8). Phase = 소켓의 내용물을 짓는 단계(1 = 1주 차에 자리표시를 이미 지었다, 2 = 2단계 빌드가 짓는다).
--    Replaces = 2단계가 바꾸는 1주 차 오브젝트(Workspace.Zone1 기준 경로, 쉼표로 여럿). Phase2Action 은 여기에만 둔다(Workspace 에 0건).
local sockets = F(z1, "Sockets")
mk(sockets, "Socket_ReturnPortal", { 13, 1, 13 }, 0, 0.7, 18, "Socket",
	{ Kind = "ReturnPortal", Phase = 2, Replaces = "Plaza.ReturnAltar", Index = 1, Phase2Action = "ActivatePad" })
mk(sockets, "Socket_CoinEgg", { 8, 1, 8 }, 15.5, 0.7, -38, "Socket",
	{ Kind = "CoinEgg", Phase = 2, Replaces = "TempPhase1.Stall", Index = 1, Phase2Action = "ReplaceWithCoinEgg" })
mk(sockets, "Socket_PetCampYard", { 56, 1, 50 }, 70, 0.7, 13, "Socket",
	{ Kind = "PetCampYard", Phase = 2, Replaces = "TempPhase1.Fence,Cliffs.Barriers", Index = 1, Phase2Action = "Remove" })
mk(sockets, "Socket_Zone2Portal", { 14, 1, 16 }, -52, 0.9, -4, "Socket",
	{ Kind = "Zone2Portal", Phase = 1, Replaces = "TempPhase1.Portal2", Index = 1, Phase2Action = "MoveToHub" })

-- 6) 구조 지점 (끼임 규칙 4.10, PF-52). 길 위 약 20개 + 패치마다 길 쪽 가장자리 1개. 이름 R_<구간>_<k>, R_<패치 id>_Edge
local rescue = F(z1, "Rescue")
for _, r in ipairs(LAYOUT.Rescue) do
	-- 다섯째 값 true = 예비 패치(E07·E10)의 가장자리 지점: 스위치가 false(208개로 복원)일 때만 만든다
	if not (r[5] and RESERVE_E07_E10) then
		mk(rescue, r[1], { 1, 1, 1 }, r[2], LAYOUT.RescueY, r[3], nil, nil)
	end
end
task.wait()
z1.Parent = zd

-- 자체 점검
kitEnd()
local bad1 = assertContract(z1)
local bad2 = assertNoExternalAssets(z1)
local hash, count = snapshot(z1)
local nTag = {}
for _, t in ipairs({ "PlayArea", "BandZone", "PlaceZone", "GuideMarker", "Socket" }) do
	local n = 0
	for _, inst in ipairs(CollectionService:GetTagged(t)) do
		if inst:IsDescendantOf(z1) then n += 1 end
	end
	nTag[#nTag + 1] = t .. "=" .. n
end
log("태그 %s, Rescue %d, 계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, snapshot %s (인스턴스 %d)", table.concat(nTag, " "), #rescue:GetChildren(), #bad1, #bad2, tostring(hash), count)
for i = 1, math.min(#bad1, 8) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 8) do log("  에셋: %s", bad2[i]) end
return table.concat(LOG, "\n")
