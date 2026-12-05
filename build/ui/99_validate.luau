--[[
  UI 트리 자체 점검 (T06, 디자인팀). ModuleScript 소스: return function(L) -> rows, keys
  rows = { { check, pass, detail } ... }, keys = StarterGui에서 쓴 StringKey 목록(정렬, 중복 없음).
  보는 것: ScreenGui 7개와 속성(스펙 6.1), StarterGui 스크립트 0, 이름 누락 0, 설정 7행, 설정 패널 치수(6줄 스크롤 없음·줄 창 여유 2dp·작은 화면 안·스크롤바, W2-49·W3-52), 상시 GuiObject와 UIStroke 예산(스펙 10.4),
  터치 44dp와 글자 12dp, TextScaled 0, 외부 에셋 0, 템플릿 숨김, ActionButton 구조, 목표 카드 3상태 높이와 Footer 위치, 상점 탭 순서, 상점 카드 강조(외곽선·Halo·NextRibbon) 잘림 경계 계산, 상점 카드 자물쇠 자리(제목·단계·StatA·Action과 안 겹침, W4-58), 640x360 포함 6개 캔버스 겹침(스펙 4.3), Theme와 IconKit의 RT-57 패턴.
  두 번 돌려 같은 트리인지는 이 모듈이 아니라 호출한 쪽이 90_dump(deep)로 비교한다.
]]

return function(L)
  local SG = game:GetService("StarterGui")
  local RS = game:GetService("ReplicatedStorage")
  local rows = {}
  local function row(check, pass, detail)
    rows[#rows + 1] = { check = check, pass = pass, detail = detail }
  end
  local function find(path)
    local o = SG
    for part in string.gmatch(path, "[^.]+") do
      o = o and o:FindFirstChild(part)
    end
    return o
  end
  local function inTemplates(d)
    return d:FindFirstAncestor("Templates") ~= nil
  end

  -- 1. ScreenGui 7개와 속성
  local ORDER = { "Hud", "HudFx", "ModalDim", "Shop", "Settings", "Toasts", "Loading" }
  local WANT = {
    Hud = { 10, "CoreUISafeInsets", true }, HudFx = { 20, "CoreUISafeInsets", true }, ModalDim = { 39, "None", false },
    Shop = { 40, "CoreUISafeInsets", false }, Settings = { 50, "CoreUISafeInsets", false },
    Toasts = { 60, "CoreUISafeInsets", true }, Loading = { 100, "None", true },
  }
  local bad = {}
  for _, n in ORDER do
    local g, w = SG:FindFirstChild(n), WANT[n]
    if not (g and g:IsA("ScreenGui")) then
      bad[#bad + 1] = n .. " 없음"
    elseif g.DisplayOrder ~= w[1] or g.ScreenInsets.Name ~= w[2] or g.Enabled ~= w[3] or g.ResetOnSpawn or g.AutoLocalize or g.ZIndexBehavior ~= Enum.ZIndexBehavior.Sibling then
      bad[#bad + 1] = n .. " 속성"
    end
  end
  row("ScreenGui 7개와 속성(스펙 6.1 표, ResetOnSpawn 꺼짐, Sibling, AutoLocalize 꺼짐)", #bad == 0, #bad == 0 and "7개 모두 표대로" or table.concat(bad, "; "))
  row("StarterGui 속성", SG.ScreenOrientation == Enum.ScreenOrientation.LandscapeSensor and SG.ShowDevelopmentGui == false, SG.ScreenOrientation.Name .. ", ShowDevelopmentGui=" .. tostring(SG.ShowDevelopmentGui))
  local scripts = 0
  for _, d in SG:GetDescendants() do
    if d:IsA("LuaSourceContainer") then
      scripts += 1
    end
  end
  row("StarterGui 아래 Script, LocalScript, ModuleScript", scripts == 0, scripts .. "개")

  -- 2. 이름 누락 (경로: 'prefix: 상대경로 ...')
  local REQ = {
    "Hud: Templates Canvas.Scale Canvas.StatusBlock Canvas.MockBadge Canvas.ObjectiveCard Canvas.SideMenu Canvas.ActionButton Canvas.DepthChip Canvas.TouchHint Canvas.KeyHint",
    "Hud.Canvas.StatusBlock: CoinPill.Face.CoinIcon CoinPill.Face.Amount CoinPill.Face.DeltaPop BagBar.Face.BagIcon BagBar.Face.Track.Fill.Gloss BagBar.Face.Track.Label SlowChip.Face.Text",
    "Hud.Canvas.MockBadge: Face.Text",
    "Hud.Canvas.ObjectiveCard.Face: Header.Badge Header.Chevron.Icon Header.Chevron.HitArea StepText Row3.Progress.Track.Fill Row3.Progress.Count Row3.NextPreview SideLine Footer.RewardChip.Face.Icon Footer.RewardChip.Face.Amount Footer.ActionChip.Face.Label Footer.ActionChip.HitArea",
    "Hud.Canvas.SideMenu: List SettingsButton.Face.Icon SettingsButton.Face.Label ShopButton.Face.Icon ShopButton.Face.Label ShopButton.Badge",
    "Hud.Canvas.ActionButton: AspectRatio Base Face.Icon.Pickaxe Face.Icon.Coin Face.Icon.Shop Face.Label Ring AmountTag.Face.Text HitArea",
    "Hud.Canvas.DepthChip: Seg_Entrance.Label Seg_Mid.Label Seg_Deep.Label",
    "Hud.Canvas: TouchHint.Face.Text TouchHint.Pin KeyHint.Face.KeyCap.Face.Key KeyHint.Face.Label",
    "HudFx: Templates.FlyingCoin Templates.OreChip Canvas.Scale Canvas.EdgeArrow.Pin Canvas.EdgeArrow.DistLabel Canvas.FlyLayer Canvas.ScreenFlash",
    "ModalDim: Dimmer",
    "Shop: Templates.TabButton Templates.ItemCard Canvas.Scale Canvas.Panel.Fit",
    "Shop.Canvas.Panel.Face: Header.Title Header.CoinMini.Face.CoinIcon Header.CoinMini.Face.Amount Header.CloseButton.Face.Icon Header.CloseButton.HitArea TabRail.Tab_Pickaxe TabRail.Tab_Bag CardScroller ScrollLeft ScrollRight HintLine",
    "Shop.Templates.ItemCard: Halo NextRibbon Face.Preview.Viewport Face.Preview.IconSlot Face.Preview.EffectChip Face.NameLabel Face.TierLabel Face.StatA Face.StatB Face.StatC Face.Action.BuyButton.Face.PriceRow.Price Face.Action.StatusPlate Face.LockOverlay Face.Stamp Face.CheckBadge",
    "Settings: Templates.RowToggle Templates.RowSegmented Canvas.Scale Canvas.Panel.Fit",
    "Settings.Canvas.Panel.Face: Header.Title Header.CloseButton.HitArea Rows.Row_LowFx Rows.Row_Sfx Rows.Row_Language Rows.Row_Guide Rows.Row_UiScale Rows.Row_ButtonScale Rows.Row_Music Footer.VersionLabel",
    "Toasts: Templates.ToastSmall Templates.ToastBanner Templates.ToastGoal Canvas.Scale Canvas.ToastStack",
    "Loading.Canvas.Backdrop: Wordmark.Line1 Wordmark.Line2 Wordmark.SubLabel Spinner TipLabel SlowLabel VersionLabel",
  }
  local missing, total = {}, 0
  for _, line in REQ do
    local prefix, rest = string.match(line, "^(.-): (.*)$")
    for rel in string.gmatch(rest, "%S+") do
      total += 1
      if not find(prefix .. "." .. rel) then
        missing[#missing + 1] = prefix .. "." .. rel
      end
    end
  end
  row("이름 누락 0 (SideLine, MockBadge, SlowLabel, 설정 7행 포함)", #missing == 0, total .. "개 경로 확인, 누락 " .. #missing .. (#missing > 0 and (": " .. table.concat(missing, ", ")) or ""))

  -- 3. Canvas 규칙
  local cbad = {}
  for _, n in { "Hud", "HudFx", "Shop", "Settings", "Toasts", "Loading" } do
    local c, sc = find(n .. ".Canvas"), find(n .. ".Canvas.Scale")
    if not (c and sc and c.Size == UDim2.new(1, 0, 1, 0) and sc.Scale == 1 and not c.Active and c.BackgroundTransparency == 1) then
      cbad[#cbad + 1] = n
    end
    local kids = {}
    for _, k in find(n):GetChildren() do
      kids[#kids + 1] = k.Name
    end
    table.sort(kids)
    if table.concat(kids, ",") ~= "Canvas,Templates" then
      cbad[#cbad + 1] = n .. "(자식 " .. table.concat(kids, ",") .. ")"
    end
  end
  row("Canvas(s = 1, Active 끔)와 ScreenGui 직계 자식(Canvas, Templates)", #cbad == 0, #cbad == 0 and "6개 맞음, ModalDim은 Dimmer만" or table.concat(cbad, "; "))

  -- 4. 설정 행 7개 = Names.Setting
  local SETTINGS = { "LowFx", "Sfx", "Language", "Guide", "UiScale", "ButtonScale", "Music" }
  local rowsF = find("Settings.Canvas.Panel.Face.Rows")
  local sbad, found = {}, 0
  for i, n in SETTINGS do
    local r = rowsF:FindFirstChild("Row_" .. n)
    if not r then
      sbad[#sbad + 1] = n .. " 없음"
    else
      found += 1
      local opts = 0
      for _, d in r:GetDescendants() do
        if string.match(d.Name, "^Opt_%d+$") then
          opts += 1
        end
      end
      local wantOpts = ({ Language = 3, UiScale = 3, ButtonScale = 2 })[n] or 0
      if opts ~= wantOpts or r.LayoutOrder ~= i or r.Visible ~= (n ~= "Music") then
        sbad[#sbad + 1] = n .. " 칸 " .. opts .. " 순서 " .. r.LayoutOrder .. " Visible " .. tostring(r.Visible)
      end
    end
  end
  local extra = 0
  for _, r in rowsF:GetChildren() do
    if string.match(r.Name, "^Row_") then
      extra += 1
    end
  end
  local namesNote = "Shared.Names 없음(T10 이월)"
  local nm = RS.Shared:FindFirstChild("Names")
  if nm then
    local okN, N = pcall(function()
      return require(nm:Clone())
    end)
    if okN and type(N) == "table" and type(N.Setting) == "table" then
      local cnt = 0
      for k in N.Setting do
        cnt += 1
        if not rowsF:FindFirstChild("Row_" .. k) then
          sbad[#sbad + 1] = "Names.Setting." .. k .. " 행 없음"
        end
      end
      namesNote = "Names.Setting " .. cnt .. "개와 1:1 대조"
    else
      namesNote = "Shared.Names require 실패(T10 이월)"
    end
  end
  row("설정 7행 = Names.Setting 1:1, 칸 수(Language 3, UiScale 3, ButtonScale 2), 순서, Row_Music 숨김", #sbad == 0 and found == 7 and extra == 7, found .. "행, Row_* " .. extra .. "개. " .. namesNote .. (#sbad > 0 and ("; " .. table.concat(sbad, "; ")) or ""))

  -- 4b. 설정 패널 치수(W2-49, 여유 2dp는 W3-52): 6줄(Row_Music 숨김)이 스크롤 없이 보이는 최대 높이 415(= 머리 + 내용 336 + 꼬리 + 립 + 여유 2), 폭 420, 높이는 캔버스 높이 - 16에서 줄어든다.
  --     줄 창은 내용보다 2dp 크다(Rows 창 338 = 내용 336 + 2). 캔버스 배율이 소수(0.85·1.05·1.1·1.333)여도 계산 오차로 스크롤 막대 자리가 잡히지 않게 하려는 여유다(V2d-4).
  --     줄 높이 48(터치 44 이상)은 그대로이고, 스크롤이 남는 화면에서는 스크롤바가 두께 8 이상 + 바탕(Cream)과 다른 밝은 색이다. 컨트롤러 없이 트리 값만으로 본다
  do
    local panelI = find("Settings.Canvas.Panel")
    local lim = panelI and panelI:FindFirstChild("SizeLimit")
    local fitI = panelI and panelI:FindFirstChild("Fit")
    local faceI = find("Settings.Canvas.Panel.Face")
    local rowsI, headI, footI = find("Settings.Canvas.Panel.Face.Rows"), find("Settings.Canvas.Panel.Face.Header"), find("Settings.Canvas.Panel.Face.Footer")
    local lst, pd = rowsI and rowsI:FindFirstChildOfClass("UIListLayout"), rowsI and rowsI:FindFirstChildOfClass("UIPadding")
    local pbad, pnote = {}, "설정 패널 구조 없음"
    if panelI and lim and fitI and faceI and rowsI and headI and footI and lst and pd then
      local HEAD, FOOT, LIP = headI.Size.Y.Offset, footI.Size.Y.Offset, L.Sh.Lip
      local ROWH, GAP, PADY = 48, lst.Padding.Offset, pd.PaddingTop.Offset + pd.PaddingBottom.Offset
      local need = 6 * ROWH + 5 * GAP + PADY
      local SLACK = 2 -- W3-52: 줄 창 여유 2dp
      local maxH = HEAD + need + FOOT + LIP + SLACK
      if panelI.Size ~= UDim2.new(0, 420, 1, -16) then
        pbad[#pbad + 1] = "Panel 크기 " .. tostring(panelI.Size)
      end
      if lim.MaxSize ~= Vector2.new(420, maxH) or lim.MinSize ~= Vector2.zero then
        pbad[#pbad + 1] = "SizeLimit " .. tostring(lim.MinSize) .. " ~ " .. tostring(lim.MaxSize) .. " (기대 최대 420, " .. maxH .. ")"
      end
      if rowsI.Size ~= UDim2.new(1, 0, 1, -(HEAD + FOOT)) or rowsI.Position ~= UDim2.fromOffset(0, HEAD) then
        pbad[#pbad + 1] = "Rows " .. tostring(rowsI.Size) .. " " .. tostring(rowsI.Position)
      end
      if footI.Position ~= UDim2.new(0, 0, 1, -FOOT) or footI.Size ~= UDim2.new(1, 0, 0, FOOT) then
        pbad[#pbad + 1] = "Footer " .. tostring(footI.Size) .. " " .. tostring(footI.Position)
      end
      if fitI.Scale ~= 1 then
        pbad[#pbad + 1] = "Fit 배율 " .. fitI.Scale
      end
      local tallRows = 0
      for _, r in rowsI:GetChildren() do
        if string.match(r.Name, "^Row_") and not (r.Size.Y.Scale == 0 and r.Size.Y.Offset == ROWH) then
          tallRows += 1
        end
      end
      if tallRows > 0 then
        pbad[#pbad + 1] = "높이 48이 아닌 줄 " .. tallRows
      end
      if rowsI.ScrollBarThickness < 8 or rowsI.ScrollBarImageColor3 ~= L.Theme.Colors.Sky or rowsI.ScrollBarImageColor3 == faceI.BackgroundColor3 then
        pbad[#pbad + 1] = "스크롤바 두께 " .. rowsI.ScrollBarThickness .. " 색 " .. tostring(rowsI.ScrollBarImageColor3)
      end
      local parts = {}
      for _, H in { 675, 390, 360 } do
        local ph = math.min(maxH, H - 16)
        local win = ph - LIP - HEAD - FOOT
        local scroll = need > win
        if ph > H - 16 then
          pbad[#pbad + 1] = "H" .. H .. " 패널이 화면 밖"
        end
        if H == 675 and scroll then
          pbad[#pbad + 1] = "H675에서 스크롤이 남음"
        end
        if H == 675 and win < need + SLACK then
          pbad[#pbad + 1] = string.format("H675에서 줄 창 %d < 내용 %d + 여유 %d", win, need, SLACK)
        end
        if H < maxH + 16 and not scroll then
          pbad[#pbad + 1] = "H" .. H .. "에서 스크롤 표시가 필요한데 줄 창이 내용보다 큼"
        end
        parts[#parts + 1] = string.format("H%d 패널 %d·줄 창 %d·내용 %d·스크롤 %s", H, ph, win, need, scroll and "있음" or "없음")
      end
      pnote = table.concat(parts, "; ") .. string.format("; 6줄이 다 보이는 최소 캔버스 높이 %d, 최대 높이 %d", maxH + 16, maxH)
    end
    row("설정 패널 치수(폭 420, 높이 = 캔버스 - 16에서 415까지, 줄 48, 스크롤바 두께 8 이상 + Sky, 675에서 6줄 스크롤 없음·줄 창 >= 내용 + 2, 390·360에서 화면 안)", #pbad == 0 and panelI ~= nil, pnote .. (#pbad > 0 and ("; " .. table.concat(pbad, "; ")) or ""))
  end

  -- 5. 예산 (상시 = Templates 밖. Hud + HudFx + Toasts)
  local gui, strokes, vps = 0, 0, 0
  for _, n in { "Hud", "HudFx", "Toasts" } do
    for _, d in find(n):GetDescendants() do
      if not inTemplates(d) then
        if d:IsA("GuiObject") then
          gui += 1
        end
        if d:IsA("UIStroke") then
          strokes += 1
        end
        if d:IsA("ViewportFrame") then
          vps += 1
        end
      end
    end
  end
  row("상시 GuiObject 300 이하, UIStroke 60 이하, ViewportFrame 4 이하 (Hud + HudFx + Toasts, 템플릿 제외)", gui <= 300 and strokes <= 60 and vps <= 4, "GuiObject " .. gui .. ", UIStroke " .. strokes .. ", ViewportFrame " .. vps)

  -- 6. 터치 44dp, 글자 12dp, TextScaled 0
  local minTouch, tbad = 999, {}
  local btnCount = 0
  for _, d in SG:GetDescendants() do
    if d:IsA("TextButton") and d.Active then
      btnCount += 1
      local hit = d:FindFirstChild("HitArea")
      local w = math.max(d.Size.X.Scale > 0 and 9999 or d.Size.X.Offset, (hit and hit.Size.X.Offset) or 0)
      local h = math.max(d.Size.Y.Scale > 0 and 9999 or d.Size.Y.Offset, (hit and hit.Size.Y.Offset) or 0)
      minTouch = math.min(minTouch, w, h)
      if w < 44 or h < 44 then
        tbad[#tbad + 1] = d:GetFullName() .. " " .. w .. "x" .. h
      end
    end
  end
  row("터치 44dp 이상 (Active 버튼의 Size와 HitArea 중 큰 쪽)", #tbad == 0, "Active 버튼 " .. btnCount .. "개, 가장 작은 변 " .. minTouch .. "dp" .. (#tbad > 0 and (": " .. table.concat(tbad, "; ")) or ""))
  local texts, small, scaled, loc, legacy, filled = 0, {}, 0, 0, 0, {}
  local keys, seen = {}, {}
  for _, d in SG:GetDescendants() do
    if d:IsA("TextLabel") or d:IsA("TextButton") then
      texts += 1
      if d.TextSize < 12 then
        small[#small + 1] = d:GetFullName()
      end
      if d.TextScaled then
        scaled += 1
      end
      if d.AutoLocalize then
        loc += 1
      end
      if not string.find(d.FontFace.Family, "rbxasset://fonts/families/", 1, true) then
        legacy += 1
      end
      if d.Text ~= "" and d.Name ~= "Line1" and d.Name ~= "Line2" then
        filled[#filled + 1] = d:GetFullName()
      end
    end
    local k = d:GetAttribute("StringKey")
    if k and not seen[k] then
      seen[k] = true
      keys[#keys + 1] = k
    end
  end
  table.sort(keys)
  row("글자 12dp 이상, TextScaled 0, AutoLocalize 끔, 내장 글꼴만", #small == 0 and scaled == 0 and loc == 0 and legacy == 0, "글자 요소 " .. texts .. "개" .. (#small > 0 and (" 작음: " .. table.concat(small, "; ")) or ""))
  row("정적 글자는 비움 + StringKey (브랜드 글자 Line1, Line2만 채움)", #filled == 0, "StringKey 종류 " .. #keys .. "개" .. (#filled > 0 and (", 채워진 글자: " .. table.concat(filled, "; ")) or ""))

  -- 7. 외부 에셋 0
  local ext = {}
  for _, d in SG:GetDescendants() do
    if d:IsA("ImageLabel") or d:IsA("ImageButton") or d:IsA("Sound") or d:IsA("Decal") or d:IsA("Texture") or d:IsA("MeshPart") or d:IsA("SpecialMesh") or d:IsA("LuaSourceContainer") then
      ext[#ext + 1] = d:GetFullName()
    end
    for _, v in d:GetAttributes() do
      if type(v) == "string" and string.find(v, "rbxassetid", 1, true) then
        ext[#ext + 1] = d:GetFullName() .. " 속성"
      end
    end
  end
  local UIF = RS.Shared.UI
  for _, m in { UIF.Theme, UIF.IconKit } do
    if string.find(m.Source, "rbxassetid", 1, true) then
      ext[#ext + 1] = m.Name .. " 소스"
    end
  end
  row("외부 에셋 0 (이미지, 소리, 메시, 스크립트 없음, rbxassetid 없음, 글꼴은 rbxasset://fonts)", #ext == 0, #ext == 0 and "0건" or table.concat(ext, "; "))

  -- 8. 템플릿 뿌리 숨김, ActionButton 구조
  local tpl, tbad2 = 0, {}
  for _, n in { "Hud", "HudFx", "Shop", "Settings", "Toasts" } do
    for _, c in find(n .. ".Templates"):GetChildren() do
      tpl += 1
      if not (c:IsA("GuiObject") and not c.Visible) then
        tbad2[#tbad2 + 1] = c:GetFullName()
      end
    end
  end
  row("템플릿 뿌리 Visible = false", #tbad2 == 0, tpl .. "개" .. (#tbad2 > 0 and (": " .. table.concat(tbad2, "; ")) or ""))
  local ab = find("Hud.Canvas.ActionButton")
  local hit = ab and ab:FindFirstChild("HitArea")
  row("ActionButton: HitArea 128x128 TextButton(Active), 시각 104x104, 아이콘 3종(Pickaxe, Coin, Shop)", hit ~= nil and hit:IsA("TextButton") and hit.Active and hit.Size == UDim2.fromOffset(128, 128) and ab.Size == UDim2.fromOffset(104, 104), hit and tostring(hit.Size) or "HitArea 없음")

  -- 8b. 목표 카드 3상태 높이와 Footer 위치(스펙 5.8.1), 상점 탭 순서(스펙 5.7.2)
  do
    local oc = find("Hud.Canvas.ObjectiveCard")
    local ocFace = oc and oc:FindFirstChild("Face")
    local sideL, row3, foot = ocFace and ocFace:FindFirstChild("SideLine"), ocFace and ocFace:FindFirstChild("Row3"), ocFace and ocFace:FindFirstChild("Footer")
    local obad, onote = {}, "ObjectiveCard 구조 없음"
    if oc and sideL and row3 and foot then
      local hc, he, hn = oc:GetAttribute("HeightCollapsed"), oc:GetAttribute("HeightExpanded"), oc:GetAttribute("HeightExpandedNoSide")
      local fy, fyn = oc:GetAttribute("FooterY"), oc:GetAttribute("FooterYNoSide")
      local lip, fh = L.Sh.Lip, foot.Size.Y.Offset
      local sideBottom, row3Bottom = sideL.Position.Y.Offset + sideL.Size.Y.Offset, row3.Position.Y.Offset + row3.Size.Y.Offset
      if hc ~= 36 or he ~= 136 or hn ~= 120 or oc.Size.Y.Offset ~= he then
        obad[#obad + 1] = "높이 속성 " .. tostring(hc) .. "/" .. tostring(he) .. "/" .. tostring(hn) .. " 카드 " .. oc.Size.Y.Offset
      end
      if fy ~= 100 or fyn ~= 84 or foot.Position.Y.Offset ~= fy then
        obad[#obad + 1] = "FooterY " .. tostring(fy) .. "/" .. tostring(fyn) .. " 현재 " .. foot.Position.Y.Offset
      end
      if type(fy) == "number" and type(fyn) == "number" and type(he) == "number" and type(hn) == "number" then
        if sideBottom > fy or row3Bottom > fyn or fy + fh + lip > he or fyn + fh + lip > hn then
          obad[#obad + 1] = "Footer나 줄이 카드 밖이거나 겹침"
        end
        onote = "카드 " .. tostring(hc) .. "/" .. he .. "/" .. hn .. ", Footer Y " .. fy .. "/" .. fyn .. ", Footer 아래 여백 " .. (he - lip - fy - fh) .. "/" .. (hn - lip - fyn - fh) .. "dp"
      end
    end
    row("목표 카드 높이 36/136/120과 Footer Y 100/84(SideLine 없으면 위로), Footer가 Face 안", oc ~= nil and #obad == 0, onote .. (#obad > 0 and ("; " .. table.concat(obad, "; ")) or ""))

    local rail = find("Shop.Canvas.Panel.Face.TabRail")
    local tPick, tBag, tTpl = rail and rail:FindFirstChild("Tab_Pickaxe"), rail and rail:FindFirstChild("Tab_Bag"), find("Shop.Templates.TabButton")
    local lay = rail and rail:FindFirstChildOfClass("UIListLayout")
    local tabOk = lay ~= nil and lay.SortOrder == Enum.SortOrder.LayoutOrder and tPick ~= nil and tBag ~= nil and tTpl ~= nil and tPick.LayoutOrder == 1 and tBag.LayoutOrder == 2 and tTpl.LayoutOrder == 0
    row("상점 탭 순서: TabRail 목록은 LayoutOrder 정렬, Tab_Pickaxe 1, Tab_Bag 2, 템플릿 TabButton 0", tabOk, tabOk and "1, 2, 0" or "순서 어긋남")
  end

  -- 8c. 상점 카드 강조 잘림: 카드 밖으로 그려지는 것(외곽선, Halo, NextRibbon과 그 펄스)이 CardScroller 안에 들어오는지 트리 값으로 경계 계산 (스펙 5.7.2~5.7.4)
  do
    local face = find("Shop.Canvas.Panel.Face")
    local cs = face and face:FindFirstChild("CardScroller")
    local card = find("Shop.Templates.ItemCard")
    local halo, rib = card and card:FindFirstChild("Halo"), card and card:FindFirstChild("NextRibbon")
    local pad, lay = cs and cs:FindFirstChildOfClass("UIPadding"), cs and cs:FindFirstChildOfClass("UIListLayout")
    local header, hint, sl = face and face:FindFirstChild("Header"), face and face:FindFirstChild("HintLine"), face and face:FindFirstChild("ScrollLeft")
    local cbad, cnote = {}, "CardScroller나 ItemCard 구조 없음"
    if cs and card and halo and rib and pad and lay and header and hint and sl then
      local CW, CH = card.Size.X.Offset, card.Size.Y.Offset
      local SW, SH = cs.Size.X.Offset, cs.Size.Y.Offset
      local y0 = cs.Position.Y.Offset
      local pl, pr, pt, pb = pad.PaddingLeft.Offset, pad.PaddingRight.Offset, pad.PaddingTop.Offset, pad.PaddingBottom.Offset
      local top
      if lay.VerticalAlignment == Enum.VerticalAlignment.Top then
        top = pt
      elseif lay.VerticalAlignment == Enum.VerticalAlignment.Bottom then
        top = SH - pb - CH
      else
        top = pt + (SH - pt - pb - CH) / 2
      end
      local margin = { left = pl, right = pr, top = top, bottom = SH - top - CH }
      -- 카드 바로 아래 자식 하나가 카드 가장자리 밖으로 나오는 길이(회전, 외곽선 포함). k배는 UIScale 가정(AnchorPoint 기준으로 커지고 외곽선도 같이 커진다)
      local function reach(inst, k)
        local st = inst:FindFirstChildOfClass("UIStroke")
        local t = (st and st.Enabled and st.ApplyStrokeMode == Enum.ApplyStrokeMode.Border) and st.Thickness or 0
        local sw, sh = (inst.Size.X.Scale * CW + inst.Size.X.Offset) * k, (inst.Size.Y.Scale * CH + inst.Size.Y.Offset) * k
        local px, py = inst.Position.X.Scale * CW + inst.Position.X.Offset, inst.Position.Y.Scale * CH + inst.Position.Y.Offset
        local cx, cy = px - inst.AnchorPoint.X * sw + sw / 2, py - inst.AnchorPoint.Y * sh + sh / 2
        local r = math.rad(inst.Rotation)
        local hw, hh = sw / 2 + t * k, sh / 2 + t * k
        local ex = hw * math.abs(math.cos(r)) + hh * math.abs(math.sin(r))
        local ey = hw * math.abs(math.sin(r)) + hh * math.abs(math.cos(r))
        return { left = ex - cx, top = ey - cy, right = cx + ex - CW, bottom = cy + ey - CH }
      end
      local cst = card:FindFirstChildOfClass("UIStroke")
      local ct = cst and cst.Thickness or 0
      local pulse = L.Theme.Motion.Pulse.Scale
      local items = {
        { "카드 외곽선", { left = ct, top = ct, right = ct, bottom = ct } },
        { "Halo", reach(halo, 1) },
        { "NextRibbon", reach(rib, 1) },
        { "NextRibbon 펄스 " .. pulse .. "배", reach(rib, pulse) },
      }
      local worst, worstName, parts = math.huge, "", {}
      for _, it in items do
        local mx, sp = 0, math.huge
        for side, v in it[2] do
          mx = math.max(mx, v)
          sp = math.min(sp, margin[side] - math.max(0, v))
        end
        parts[#parts + 1] = string.format("%s 밖으로 %.1f 여유 %.1f", it[1], mx, sp)
        if sp < worst then
          worst, worstName = sp, it[1]
        end
      end
      if worst < 0.5 then
        cbad[#cbad + 1] = "잘림: " .. worstName .. " 여유 " .. string.format("%.2f", worst) .. "dp"
      end
      if y0 < header.Size.Y.Offset or y0 + SH > hint.Position.Y.Offset or y0 + SH / 2 ~= sl.Position.Y.Offset then
        cbad[#cbad + 1] = "스크롤러 위치 y " .. y0 .. "~" .. (y0 + SH) .. " (Header 아래 " .. header.Size.Y.Offset .. ", HintLine 위 " .. hint.Position.Y.Offset .. ", 스크롤 버튼 중심 " .. sl.Position.Y.Offset .. ")"
      end
      if not cs:IsA("ScrollingFrame") or not cs.ClipsDescendants then
        cbad[#cbad + 1] = "CardScroller가 자르지 않음?"
      end
      cnote = string.format("스크롤러 %dx%d(y %d~%d), 카드 %dx%d 여백 위 %.0f 아래 %.0f 좌 %d 우 %d; ", SW, SH, y0, y0 + SH, CW, CH, margin.top, margin.bottom, pl, pr) .. table.concat(parts, "; ") .. string.format("; 가장 빡빡한 곳 %s 여유 %.2fdp(Fit 0.95배에서 %.2fdp)", worstName, worst, worst * 0.95)
    end
    row("상점 카드 강조 잘림 0: 외곽선, Halo, NextRibbon(펄스 포함)이 CardScroller 여백 안, 스크롤러가 Header와 HintLine 사이(경계 계산)", #cbad == 0 and halo ~= nil, cnote .. (#cbad > 0 and ("; " .. table.concat(cbad, "; ")) or ""))
  end

  -- 9. 겹침 (스펙 4.3 갱신): 상시 요소끼리 겹침 0, 목표 카드 펼침 136dp
  local cv = find("Hud.Canvas")
  local function rectOf(inst, W, H, hOverride)
    local sx = inst.Size.X.Scale * W + inst.Size.X.Offset
    local sy = hOverride or (inst.Size.Y.Scale * H + inst.Size.Y.Offset)
    local px = inst.Position.X.Scale * W + inst.Position.X.Offset - inst.AnchorPoint.X * sx
    local py = inst.Position.Y.Scale * H + inst.Position.Y.Offset - inst.AnchorPoint.Y * sy
    return { px, py, px + sx, py + sy }
  end
  local function over(a, b)
    local w = math.min(a[3], b[3]) - math.max(a[1], b[1])
    local h = math.min(a[4], b[4]) - math.max(a[2], b[2])
    if w > 1e-6 and h > 1e-6 then
      return string.format("%.0fx%.0f", w, h)
    end
    return nil
  end
  local CANV = {
    { "680x320 설계 최소", 680, 320, 1, false, true }, { "693x351 (640x360, s 0.92)", 693, 351, 0.92, false, true },
    { "750x333 기준 폰", 750, 333, 1, false, true }, { "870x340 와이드", 870, 340, 1, false, true },
    { "683x469 태블릿 s 1.5", 683, 469, 1.5, true, true }, { "1280x684 PC", 1280, 684, 1, false, false },
  }
  for _, c in CANV do
    local name, W, H, s, big, touch = c[1], c[2], c[3], c[4], c[5], c[6]
    local R = {
      StatusBlock = rectOf(cv.StatusBlock, W, H), MockBadge = rectOf(cv.MockBadge, W, H),
      ObjectiveCard = rectOf(cv.ObjectiveCard, W, H), DepthChip = rectOf(cv.DepthChip, W, H),
    }
    local T = { ToastStack = rectOf(find("Toasts.Canvas.ToastStack"), W, H, 160) }
    if touch then
      local js, jx, jy = (big and 120 or 70) / s, W - (big and 170 or 95) / s, H - (big and 210 or 90) / s
      local cx, cy = jx - 12 - 52, jy + js - 6 - 52
      local hs = cv.ActionButton.HitArea.Size.X.Offset / 2
      R.ActionHit = { cx - hs, cy - hs, cx + hs, cy + hs }
      local sm = cv.SideMenu.Size
      R.SideMenu = { W - 12 - sm.X.Offset, jy - 16 - sm.Y.Offset, W - 12, jy - 16 }
      local hh = cv.TouchHint.Size
      T.TouchHint = { cx - hh.X.Offset / 2, cy - hs - 16 - hh.Y.Offset, cx + hh.X.Offset / 2, cy - hs - 16 }
    else
      local sm = cv.SideMenu.Size
      R.SideMenu = { W - 12 - sm.X.Offset, H / 2 - sm.Y.Offset / 2, W - 12, H / 2 + sm.Y.Offset / 2 }
      T.KeyHint = rectOf(cv.KeyHint, W, H)
    end
    local hits, names = {}, {}
    for k in R do
      names[#names + 1] = k
    end
    table.sort(names)
    for i = 1, #names do
      for j = i + 1, #names do
        local o = over(R[names[i]], R[names[j]])
        if o then
          hits[#hits + 1] = names[i] .. "/" .. names[j] .. " " .. o
        end
      end
    end
    local temp, soft = {}, {}
    for tk, tr in T do
      for _, rk in names do
        local o = over(tr, R[rk])
        if o then
          if tk == "ToastStack" and rk == "ActionHit" then
            soft[#soft + 1] = tk .. "/" .. rk .. " " .. o
          else
            temp[#temp + 1] = tk .. "/" .. rk .. " " .. o
          end
        end
      end
    end
    local tt = T.TouchHint and over(T.TouchHint, T.ToastStack)
    local oc = R.ObjectiveCard
    row("겹침 " .. name, #hits == 0 and #temp == 0, string.format("ObjectiveCard(136) x %.0f~%.0f y %.0f~%.0f", oc[1], oc[3], oc[2], oc[4]) .. "; 상시 겹침 " .. #hits .. (#hits > 0 and (" " .. table.concat(hits, ",")) or "") .. "; 일시 요소와 상시 요소 겹침 " .. #temp .. (#temp > 0 and (" " .. table.concat(temp, ",")) or "") .. (#soft > 0 and ("; 히트 영역만 겹침(토스트는 입력을 받지 않음) " .. table.concat(soft, ",")) or "") .. (tt and ("; TouchHint/ToastStack " .. tt) or ""))
  end

  -- 9b. 상점 카드 자물쇠 자리(스펙 5.7.3, W4-58·T18 H-02): 잠긴 카드의 Lock이 제목(NameLabel)·단계(TierLabel)·주 스탯(StatA)·Action과 겹치지 않고
  --     제목 아래, Face 안에 있는지 트리 값으로 경계 계산한다. StatB·StatC와 빈 Reason은 가려도 된다(잠긴 카드의 스탯은 맛보기, 사유는 StatusPlate가 보인다).
  do
    local card = find("Shop.Templates.ItemCard")
    local face = card and card:FindFirstChild("Face")
    local lov = face and face:FindFirstChild("LockOverlay")
    local lock = lov and lov:FindFirstChild("Lock")
    local lbad, lnote = {}, "ItemCard.Face.LockOverlay.Lock 구조 없음"
    if card and face and lov and lock then
      local CW, CH = card.Size.X.Offset, card.Size.Y.Offset
      local FW, FH = face.Size.X.Scale * CW + face.Size.X.Offset, face.Size.Y.Scale * CH + face.Size.Y.Offset
      local ov = rectOf(lov, FW, FH)
      local lr = rectOf(lock, ov[3] - ov[1], ov[4] - ov[2])
      lr = { lr[1] + ov[1], lr[2] + ov[2], lr[3] + ov[1], lr[4] + ov[2] }
      for _, n in { "NameLabel", "TierLabel", "StatA", "Action" } do
        local o = face:FindFirstChild(n)
        local hit = o and over(lr, rectOf(o, FW, FH))
        if o == nil then
          lbad[#lbad + 1] = n .. " 없음"
        elseif hit then
          lbad[#lbad + 1] = n .. " 겹침 " .. hit
        end
      end
      local name = face:FindFirstChild("NameLabel")
      if name and lr[2] < rectOf(name, FW, FH)[4] then
        lbad[#lbad + 1] = "제목 아래가 아님"
      end
      if lr[1] < 0 or lr[2] < 0 or lr[3] > FW or lr[4] > FH then
        lbad[#lbad + 1] = "Face 밖"
      end
      lnote = string.format("Face %.0fx%.0f, 자물쇠 x %.1f~%.1f y %.1f~%.1f", FW, FH, lr[1], lr[3], lr[2], lr[4])
    end
    row("상점 카드 자물쇠: 제목·단계·주 스탯(StatA)·Action과 안 겹침, 제목 아래, Face 안(경계 계산, W4-58)", #lbad == 0 and lock ~= nil, lnote .. (#lbad > 0 and ("; " .. table.concat(lbad, "; ")) or ""))
  end

  -- 10. Theme와 IconKit의 RT-57 패턴 (8장 공통 (7), 주석 -- 뒤는 뗀다)
  local PATS = {
    "%f[%w_]loadstring%f[^%w_]", "%f[%w_]getfenv%f[^%w_]", "%f[%w_]setfenv%f[^%w_]", "require%(%s*%d", "InvokeClient", "ProcessReceipt", "SetNetworkOwner", "HttpService",
    "OnServerEvent:Connect", "OnServerInvoke%s*=", "PivotTo", "%.CFrame%s*=[^=]", "%.WalkSpeed%s*=[^=]", "FloorMaterial", "GetState%(", "Random%.new",
    "%f[%w_]qa%u", "QA_", "DebugBridge", "DevCall", "grantCoins", "%.homePlots%f[^%w_]", "StartSessionAsync", "GetAsync", "SetAsync", "UpdateAsync", "RemoveAsync", "ListKeysAsync", "%f[%w_]Save%(",
  }
  local rt = {}
  for _, m in { UIF.Theme, UIF.IconKit } do
    local ln = 0
    for line in string.gmatch(m.Source .. "\n", "(.-)\n") do
      ln += 1
      local code = string.gsub(line, "%-%-.*$", "")
      for _, p in PATS do
        if string.find(code, p) then
          rt[#rt + 1] = m.Name .. ":" .. ln .. ":" .. p
        end
      end
    end
  end
  row("RT-57 패턴 0건 (Theme, IconKit. 예외 경로 없음)", #rt == 0, #PATS .. "개 패턴" .. (#rt > 0 and (": " .. table.concat(rt, "; ")) or ""))

  return rows, keys
end
