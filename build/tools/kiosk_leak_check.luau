--!nocheck
-- kiosk_leak_check.luau : 키오스크 투명 벽이 새는지 계산으로 본다 (디자인팀, 웨이브 2d, W2-51). 읽기만 한다(아무것도 고치지 않는다). Edit 모드에서 execute_luau 로 그대로 돌린다.
--   lib 이나 data 를 이어 붙이지 않는다(이 파일 하나로 돈다). 시간 한 번에 약 7초(마감 22초, 넘으면 error("watchdog: leakTest")).
-- 하는 일: 지름 2*rho 인 공이 바깥에서 키오스크 안(상인 자리)으로 들어갈 길이 있는지 격자 채우기(26방향 이웃)로 본다.
--   막힌 칸 = 공이 충돌 파트(Plaza.Kiosk.Booth 의 Base·Counter·Barrier_*, CanCollide true)와 겹치는 칸. 바닥은 장터 바닥 윗면 y 0.7 평면이다.
--   투명 벽은 CanQuery 가 꺼져 있어 엔진 질의(GetPartBoundsInBox 같은 것)에 안 잡히므로 파트의 CFrame·Size 에서 부호 있는 거리를 직접 계산한다(블록과 세운 원기둥).
--   공이 못 들어가면 그보다 큰 캐릭터(폭 2, 깊이 1, 키 5)도 못 들어간다. 안 = 키오스크 중심 반지름 2.4 안, 높이 1.2 + rho ~ 7.4.
-- 기대 결과: [실제 ...] 안으로 들어간 칸 0 두 줄, [대조 뚜껑 뺌]·[대조 벽 뺌]은 안으로 들어간 칸이 0보다 크다(새야 한다. 시험이 새는 곳을 알아본다).
--   웨이브 2d 끝(벽 윗면 8.15, YTOP 12.5)에서는 대조 둘이 12,992칸이었다. 웨이브 3(W3-51, 벽 윗면 13.2, YTOP 15.0)의 값은 build/README.md 웨이브 3 절에 있다.
--   벽이 없던 웨이브 2c 모양에서는 카운터 위로 들어간다(웨이브 2d 시작 때 확인: 안으로 들어가는 칸이 12,000개가 넘었다).
local t0 = os.clock()
local deadline = t0 + 22
local booth = workspace.Zone1.Plaza.Kiosk.Booth
local center = booth.Base.Position
local function leakTest(rho, h, keep)
	local S = {}
	for _, d in ipairs(booth:GetChildren()) do
		if d:IsA("BasePart") and d.CanCollide and keep(d.Name) then
			local inv = d.CFrame:Inverse()
			local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = inv:GetComponents()
			S[#S + 1] = { m = { x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 }, hx = d.Size.X / 2, hy = d.Size.Y / 2, hz = d.Size.Z / 2,
				cyl = d:IsA("Part") and d.Shape == Enum.PartType.Cylinder, cx = d.Position.X, cy = d.Position.Y, cz = d.Position.Z, rb = d.Size.Magnitude / 2 }
		end
	end
	local nS = #S
	local function blocked(px, py, pz)
		if py - 0.7 < rho then return true end
		for i = 1, nS do
			local s = S[i]
			local dx, dy, dz = px - s.cx, py - s.cy, pz - s.cz
			local rr = s.rb + rho
			if dx * dx + dy * dy + dz * dz < rr * rr then
				local m = s.m
				local lx = m[4] * px + m[5] * py + m[6] * pz + m[1]
				local ly = m[7] * px + m[8] * py + m[9] * pz + m[2]
				local lz = m[10] * px + m[11] * py + m[12] * pz + m[3]
				local d
				if s.cyl then
					local ax = math.abs(lx) - s.hx
					local rd = math.sqrt(ly * ly + lz * lz) - s.hy
					if ax <= 0 and rd <= 0 then d = math.max(ax, rd) else d = math.sqrt(math.max(ax, 0) ^ 2 + math.max(rd, 0) ^ 2) end
				else
					local qx, qy, qz = math.abs(lx) - s.hx, math.abs(ly) - s.hy, math.abs(lz) - s.hz
					if qx <= 0 and qy <= 0 and qz <= 0 then d = math.max(qx, qy, qz)
					else
						local ox, oy, oz = math.max(qx, 0), math.max(qy, 0), math.max(qz, 0)
						d = math.sqrt(ox * ox + oy * oy + oz * oz)
					end
				end
				if d < rho then return true end
			end
		end
		return false
	end
	local R, YTOP = 5.5, 15.0 -- 웨이브 3(W3-51): 벽 윗면이 13.2라 격자 윗면을 벽 윗면 + 공 반지름 위인 15.0까지 올린다(12.5였을 때는 벽 위로 넘는 길을 못 봤다)
	local n = math.floor(2 * R / h + 0.5) + 1
	local y0 = 0.7 + rho
	local ny = math.floor((YTOP - y0) / h) + 1
	local total = n * n * ny
	local state = table.create(total, 0)
	local queue, qh, qt = table.create(60000), 1, 0
	local nFree, evaluated = 0, 0
	local function visit(iu, iw, iy)
		local k = (iy * n + iw) * n + iu + 1
		if state[k] ~= 0 then return end
		evaluated += 1
		local px, py, pz = center.X - R + iu * h, y0 + iy * h, center.Z - R + iw * h
		if blocked(px, py, pz) then state[k] = 2 return end
		state[k] = 1
		nFree += 1
		qt += 1
		queue[qt] = k
	end
	for iy = 0, ny - 1 do
		for iu = 0, n - 1 do
			visit(iu, 0, iy) visit(iu, n - 1, iy) visit(0, iu, iy) visit(n - 1, iu, iy)
		end
	end
	for iw = 0, n - 1 do
		for iu = 0, n - 1 do visit(iu, iw, ny - 1) end
	end
	local interior, firstIn, steps = 0, nil, 0
	while qh <= qt do
		steps += 1
		if steps % 4000 == 0 then
			if os.clock() > deadline then error("watchdog: leakTest") end
			task.wait()
		end
		local k = queue[qh]
		qh += 1
		local km = k - 1
		local iu = km % n
		local iw = (km // n) % n
		local iy = km // (n * n)
		local px, py, pz = center.X - R + iu * h, y0 + iy * h, center.Z - R + iw * h
		local rr = math.sqrt((px - center.X) ^ 2 + (pz - center.Z) ^ 2)
		if rr < 2.4 and py > 1.2 + rho and py < 7.4 then
			interior += 1
			if not firstIn then firstIn = string.format("(%.2f, %.2f, %.2f)", px, py, pz) end
		end
		for diy = -1, 1 do
			local jy = iy + diy
			if jy >= 0 and jy < ny then
				for diw = -1, 1 do
					local jw = iw + diw
					if jw >= 0 and jw < n then
						for diu = -1, 1 do
							local ju = iu + diu
							if ju >= 0 and ju < n and (diy ~= 0 or diw ~= 0 or diu ~= 0) then visit(ju, jw, jy) end
						end
					end
				end
			end
		end
	end
	return string.format("충돌 파트 %d, 공 지름 %.2f, 격자 %.2f, 칸 %d, 빈 칸 %d, 안으로 들어간 칸 %d, 처음 %s", nS, 2 * rho, h, total, nFree, interior, tostring(firstIn))
end
local all = function() return true end
local noLid = function(nm) return nm ~= "Barrier_Lid" end
local noWalls = function(nm) return string.sub(nm, 1, 12) ~= "Barrier_Wall" end
local out = {}
out[#out + 1] = "[실제 / 지름 1.0 = 가장 작은 캐릭터 변] " .. leakTest(0.5, 0.25, all)
out[#out + 1] = "[대조 뚜껑 뺌 -> 새야 한다] " .. leakTest(0.3, 0.2, noLid)
out[#out + 1] = "[대조 벽 뺌 -> 새야 한다] " .. leakTest(0.3, 0.2, noWalls)
out[#out + 1] = "[실제 / 지름 0.3, 격자 0.1] " .. leakTest(0.15, 0.1, all)
out[#out + 1] = string.format("(%.1f초)", os.clock() - t0)
return table.concat(out, "\n")
