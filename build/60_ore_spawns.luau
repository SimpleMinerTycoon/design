--!nocheck
-- 60_ore_spawns.luau : 광석 스폰 키트 (디자인팀, 웨이브 1 T05)
-- 만드는 것: Workspace.Zone1.OreSpawns.<Entrance|Mid|Deep>.<패치 id>.OS_<패치 id>_<k> (투명 1x1x1 Part)
--   활성 192개(입구 80 / 중층 48 / 심층 64) = 태그 OreSpawn + 속성 Band(Entrance/Mid/Deep)·Zone·Patch·Variant.
--   RESERVE_E07_E10 = true 이면 E07·E10 은 OreSpawns.TempReserve.<패치 id> 에 태그 없이 둔다(패치 폴더 2개, OS 파트 16, 속성은 활성 스폰과 같게. 흙 원판은 없다).
--   false 이면 E07·E10 도 입구 폴더에 태그를 달아 208개로 만든다(10_ground 도 같이 다시 실행해야 흙 원판이 생긴다).
--   Grade 속성은 달지 않는다(Q24: 자리마다 등급을 고정하지 않고 구역 비율로 굴린다).
-- 위치는 패치에서 산술로 계산한다(난수 없음, 레벨 디자인 §3.2): 노드 바닥 중심 (x, 0.52, z), CFrame 의 y축 회전 = 노드 방향(yaw).
--   패치 회전 φ = 90 + (idx*19 % 51), 가운데 k=0, 고리 k=1..7 = 중심 + 7*(cos, sin)(φ + 360*(k-1)/7)
--   yaw = (idx*53 + k*97 + 구역 오프셋) % 360 (Entrance 0 / Mid 31 / Deep 67), Variant = (idx + k) % 3 + 1
-- DEBUG_VISIBLE = true 로 실행하면 OreSpawn 이 분홍색 반투명으로 보인다(배치를 눈으로 확인). 확인 뒤 false 로 다시 실행해 되돌린다.
-- ARGS.csv = true 이면 태그 OreSpawn 파트의 좌표 CSV(id,band,patch,x,z,yaw,variant)를 돌려준다(도구 --csv 와 0.1 이내 대조).
-- 실행: lib/00_common + data/zone1_layout + 이 파일을 이어 붙여 Edit 모드에서 실행.

local DEBUG_VISIBLE = false
kitBegin("60_ore_spawns", 0)
local zone1 = zone1Root()
local spawns = rebuild(zone1, "OreSpawns", "60_ore_spawns")
local bandFolders = {}
for _, b in ipairs({ "Entrance", "Mid", "Deep" }) do bandFolders[b] = F(spawns, b) end
local reserveFolder = F(spawns, "TempReserve")

local YAW_OFFSET = { Entrance = 0, Mid = 31, Deep = 67 }
local function patchNodes(band, idx, cx, cz)
	local out = { { k = 0, x = cx, z = cz } }
	local phi = 90 + ((idx * 19) % 51)
	for k = 0, LAYOUT.Ring - 1 do
		local a = rad(phi + 360 * k / LAYOUT.Ring)
		out[#out + 1] = { k = k + 1, x = cx + LAYOUT.PatchR * math.cos(a), z = cz + LAYOUT.PatchR * math.sin(a) }
	end
	for _, n in ipairs(out) do
		n.yaw = (idx * 53 + n.k * 97 + YAW_OFFSET[band]) % 360
		n.variant = ((idx + n.k) % 3) + 1
	end
	return out
end

local expect = { Entrance = 0, Mid = 0, Deep = 0 }
local expectReserve = 0
for _, pt in ipairs(LAYOUT.Patches) do
	local pid, band, idx, cx, cz = pt[1], pt[2], pt[3], pt[4], pt[5]
	local isReserve = RESERVE_E07_E10 and LAYOUT.Reserve[pid] == true
	local pf = F(isReserve and reserveFolder or bandFolders[band], pid)
	for _, n in ipairs(patchNodes(band, idx, cx, cz)) do
		marker(pf, string.format("OS_%s_%d", pid, n.k), V(1, 1, 1), at(n.x, LAYOUT.SpawnY, n.z, 0, n.yaw, 0), (not isReserve) and "OreSpawn" or nil,
			{ Band = band, Zone = ZONE.Id, Patch = pid, Variant = n.variant })
	end
	if isReserve then expectReserve += 8 else expect[band] += 8 end
	if (pt[3] % 4) == 0 then task.wait() end
end
if DEBUG_VISIBLE then
	for _, d in ipairs(spawns:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Transparency = 0.5
			d.Color = PAL.FlowerP
		end
	end
end
spawns.Parent = zone1
task.wait()

-- 자체 점검
kitEnd()
local tagged = { Entrance = 0, Mid = 0, Deep = 0 }
local total, missing, reserveParts, reserveTagged = 0, 0, 0, 0
for _, inst in ipairs(CollectionService:GetTagged("OreSpawn")) do
	if inst:IsDescendantOf(spawns) then
		total += 1
		local b = inst:GetAttribute("Band")
		if tagged[b] ~= nil then tagged[b] += 1 end
		for _, a in ipairs({ "Band", "Zone", "Patch", "Variant" }) do
			if inst:GetAttribute(a) == nil then missing += 1 end
		end
	end
end
for _, d in ipairs(reserveFolder:GetDescendants()) do
	if d:IsA("BasePart") then
		reserveParts += 1
		if CollectionService:HasTag(d, "OreSpawn") then reserveTagged += 1 end
	end
end
local ok = tagged.Entrance == expect.Entrance and tagged.Mid == expect.Mid and tagged.Deep == expect.Deep and reserveParts == expectReserve and reserveTagged == 0 and missing == 0
log("OreSpawn 태그 %d (입구 %d / 중층 %d / 심층 %d, 기대 %d/%d/%d), 예비 파트 %d (기대 %d, 태그 %d), 속성 누락 %d -> %s",
	total, tagged.Entrance, tagged.Mid, tagged.Deep, expect.Entrance, expect.Mid, expect.Deep, reserveParts, expectReserve, reserveTagged, missing, ok and "OK" or "불일치")
local bad1 = assertContract(spawns)
local bad2 = assertNoExternalAssets(spawns)
local hash, count = snapshot(spawns)
log("계약 위반 %d, 외부 에셋·허용 밖 클래스 %d, snapshot %s (인스턴스 %d)", #bad1, #bad2, tostring(hash), count)
for i = 1, math.min(#bad1, 8) do log("  계약: %s", bad1[i]) end
for i = 1, math.min(#bad2, 8) do log("  에셋: %s", bad2[i]) end
if ARGS.csv then
	local rows = {}
	for _, inst in ipairs(CollectionService:GetTagged("OreSpawn")) do
		if inst:IsDescendantOf(spawns) then
			local p = inst.Position
			local _, yy = inst.CFrame:ToOrientation()
			local yaw = math.floor(math.deg(yy) + 360.5) % 360
			rows[#rows + 1] = string.format("%s,%s,%s,%.2f,%.2f,%d,%d", string.sub(inst.Name, 4), inst:GetAttribute("Band"), inst:GetAttribute("Patch"), p.X, p.Z, yaw, inst:GetAttribute("Variant"))
		end
	end
	table.sort(rows)
	log("CSV id,band,patch,x,z,yaw,variant")
	for _, r in ipairs(rows) do log(r) end
end
return table.concat(LOG, "\n")
