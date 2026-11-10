--[[
  StarterGui.Hud 빌드 (T06, 디자인팀). UI 스펙 4.1, 5.1~5.3, 5.7.7, 5.8.1, 6.2 + 계획 2장(ObjectiveCard.SideLine 펼침 136dp, MockBadge).
  ModuleScript 소스: return function(L). 판(Plate)의 내용은 Face 안에 들어간다. 경로의 원본은 ui_tree_dump.txt.
  위치는 기준 폰 캔버스 750x333dp 기준이다. ActionButton과 SideMenu의 실제 위치는 TouchLayout(T16)이 점프 버튼 기준으로 다시 놓는다.
  정적 글자는 비워 두고 속성 StringKey를 단다(컨트롤러가 Strings로 채운다). 숫자 같은 동적 글자는 비워 둔다.
]]

return function(L)
  local U, O, V, F, T, B, P, I, Sh = L.U, L.O, L.V, L.F, L.T, L.B, L.Plate, L.Icon, L.Sh
  local function chipP(t)
    t.r, t.th = Sh.ChipCorner, Sh.ChipStroke
    return t
  end
  local g, cv = L.gui("Hud", 10, "Core", true)

  -- 상태 블록: 코인 알약 + 가방 바 + 느려짐 칩
  local sb = F(cv, "StatusBlock", { s = O(232, 106), p = U(0.5, 0, 0, 8), a = V(0.5, 0) })
  local _, pf = P(sb, "CoinPill", "Navy", { s = O(232, 40) })
  I(pf, "CoinIcon", "Coin", 28, { p = U(0, 8, 0.5, 0), a = V(0, 0.5) })
  T(pf, "Amount", "Display24", { c = "Gold", x = "R", trunc = true, p = O(44, 0), s = U(1, -56, 1, 0) })
  T(pf, "DeltaPop", "Display18", { c = "Gold", st = Sh.TextStroke, x = "R", vis = false, p = U(1, -12, 0, 0), a = V(1, 1), s = O(96, 22) })
  local _, bf = P(sb, "BagBar", "Navy", { s = O(232, 34), p = O(0, 46) })
  I(bf, "BagIcon", "Bag", 28, { p = U(0, 8, 0.5, 0), a = V(0, 0.5) })
  local track = F(bf, "Track", { bg = "NavyDeep", r = "full", th = Sh.ChipStroke, p = U(0, 42, 0.5, 0), a = V(0, 0.5), s = U(1, -50, 0, 20) })
  local fill = F(track, "Fill", { bg = "Green", r = "full", s = U(0, 0, 1, 0) })
  F(fill, "Gloss", { bg = "White", tr = 0.8, r = "full", s = U(1, 0, 0.4, 0) })
  T(track, "Label", "Bold14", { st = Sh.TextStroke, x = "C", z = 2, s = U(1, 0, 1, 0) })
  local _, sf = P(sb, "SlowChip", "Navy", chipP({ s = O(128, 20), p = U(0.5, 0, 0, 86), a = V(0.5, 0), vis = false }))
  T(sf, "Text", "Bold12", { x = "C", s = U(1, 0, 1, 0), key = "bag.slow" })

  -- 저장 안 됨(Mock) 배지: StatusBlock 바로 오른쪽, 기본 숨김. HudController가 Mock일 때만 켠다.
  local _, mf = P(cv, "MockBadge", "Navy", chipP({ s = O(96, 20), p = U(0.5, 124, 0, 8), a = V(0, 0), vis = false }))
  T(mf, "Text", "Caption", { x = "C", s = U(1, 0, 1, 0), key = "hud.mock" })

  -- 목표 카드: 펼침 136dp (SideLine 포함), 높이 값은 속성으로 둔다.
  -- SideLine이 숨으면 ObjectiveController가 카드를 HeightExpandedNoSide(120)로 줄이고 Footer를 FooterYNoSide(84)로 올린다(스펙 5.8.1). 켜지면 136 / 100.
  local FOOTER_Y, FOOTER_Y_NOSIDE = 100, 84
  local _, of = P(cv, "ObjectiveCard", "Navy", { s = O(208, 136), p = U(0, 12, 0.28, 0), attr = { HeightCollapsed = 36, HeightExpanded = 136, HeightExpandedNoSide = 120, FooterY = FOOTER_Y, FooterYNoSide = FOOTER_Y_NOSIDE } })
  local hd = F(of, "Header", { p = O(8, 8), s = U(1, -16, 0, 22) })
  T(hd, "Badge", "Bold12", { c = "Gold", s = U(1, -48, 1, 0), key = "obj.header" })
  local chev = F(hd, "Chevron", { s = O(28, 28), p = U(1, 0, 0.5, 0), a = V(1, 0.5) })
  I(chev, "Icon", "Chevron", 28)
  B(chev, "HitArea", { s = O(44, 44), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
  T(of, "StepText", "Label", { wrap = true, trunc = true, y = "T", p = O(8, 32), s = U(1, -16, 0, 34) })
  local r3 = F(of, "Row3", { p = O(8, 68), s = U(1, -16, 0, 14) })
  local pg = F(r3, "Progress", { s = U(1, 0, 1, 0) })
  local ptrack = F(pg, "Track", { bg = "NavyDeep", r = "full", th = Sh.ChipStroke, p = U(0, 0, 0.5, 0), a = V(0, 0.5), s = U(1, -40, 0, 12) })
  F(ptrack, "Fill", { bg = "Green", r = "full", s = U(0, 0, 1, 0) })
  T(pg, "Count", "Caption", { x = "R", p = U(1, 0, 0, 0), a = V(1, 0), s = U(0, 36, 1, 0) })
  T(r3, "NextPreview", "Caption", { c = "Slate", trunc = true, vis = false, s = U(1, 0, 1, 0), key = "obj.next" })
  T(of, "SideLine", "Caption", { c = "Sky", trunc = true, vis = false, p = O(8, 84), s = U(1, -16, 0, 14) })
  local ft = F(of, "Footer", { p = O(8, FOOTER_Y), s = U(1, -16, 0, 28) })
  local _, rf = P(ft, "RewardChip", "Gold", chipP({ s = O(64, 24), p = U(0, 0, 0.5, 0), a = V(0, 0.5) }))
  I(rf, "Icon", "Coin", 14, { p = U(0, 6, 0.5, 0), a = V(0, 0.5) })
  T(rf, "Amount", "Bold14", { c = "Ink", x = "R", p = O(24, 0), s = U(1, -30, 1, 0) })
  local ac, af = P(ft, "ActionChip", "Sky", chipP({ s = O(88, 28), p = U(1, 0, 0.5, 0), a = V(1, 0.5) }))
  T(af, "Label", "Bold12", { c = "Ink", x = "C", trunc = true, s = U(1, 0, 1, 0), key = "guide.toggle" })
  B(ac, "HitArea", { s = O(104, 44), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })

  -- 사이드 메뉴: 설정(위), 상점(아래)
  local sm = F(cv, "SideMenu", { s = O(56, 132), p = U(1, -12, 0, 227), a = V(1, 1) })
  L.list(sm, true, 8, "Center", "Bottom")
  local _, stf = P(sm, "SettingsButton", "Navy", { btn = true, gloss = true, lo = 1, s = O(56, 62), r = Sh.ButtonCorner })
  I(stf, "Icon", "Gear", 36, { p = U(0.5, 0, 0, 5), a = V(0.5, 0) })
  T(stf, "Label", "Bold12", { x = "C", p = O(0, 41), s = U(1, 0, 0, 14), key = "hud.settings" })
  local shb, shf = P(sm, "ShopButton", "Gold", { btn = true, gloss = true, lo = 2, s = O(56, 62), r = Sh.ButtonCorner })
  I(shf, "Icon", "Shop", 36, { p = U(0.5, 0, 0, 5), a = V(0.5, 0) })
  T(shf, "Label", "Bold12", { c = "Ink", x = "C", p = O(0, 41), s = U(1, 0, 0, 14), key = "hud.shop" })
  local badge = F(shb, "Badge", { bg = "Red", r = "full", th = Sh.ChipStroke, vis = false, s = O(18, 18), p = U(1, 2, 0, -2), a = V(1, 0) })
  F(badge, "Bar", { bg = "White", r = "full", s = O(3, 8), p = U(0.5, 0, 0.45, 0), a = V(0.5, 0.5) })
  F(badge, "Dot", { bg = "White", r = "full", s = O(3, 3), p = U(0.5, 0, 0.78, 0), a = V(0.5, 0.5) })

  -- 행동 버튼 (터치 전용): 채굴 / 판매 / 상점 / 가득. 입력은 HitArea(128dp)에서만 받는다.
  local ab = F(cv, "ActionButton", { s = O(104, 104), p = O(591, 255), a = V(0.5, 0.5) })
  L.aspect(ab)
  F(ab, "Base", { bg = "OrangeDeep", r = "full", th = Sh.PlateStroke, s = U(1, 0, 1, 0) })
  local fc = F(ab, "Face", { bg = "Orange", r = "full", s = U(1, 0, 1, -6) })
  local ic = F(fc, "Icon", { s = O(44, 44), p = U(0.5, 0, 0.38, 0), a = V(0.5, 0.5) })
  I(ic, "Pickaxe", "Pickaxe", 44)
  I(ic, "Coin", "Coin", 44, { vis = false })
  I(ic, "Shop", "Shop", 44, { vis = false })
  T(fc, "Label", "Label", { st = Sh.TextStroke, x = "C", p = U(0.5, 0, 0.72, 0), a = V(0.5, 0.5), s = U(0.9, 0, 0, 20), key = "hud.mine" })
  F(ab, "Ring", { r = "full", th = 4, sc = "White", stt = 0.6, vis = false, s = U(1, 0, 1, 0) })
  local _, atf = P(ab, "AmountTag", "Navy", chipP({ s = O(56, 22), p = U(0.5, 0, 0, -4), a = V(0.5, 1), vis = false }))
  T(atf, "Text", "Display14", { c = "Gold", x = "C", s = U(1, 0, 1, 0) })
  B(ab, "HitArea", { s = O(128, 128), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })

  -- 깊이 칩 (입구 / 중층 / 심층)
  local dc = F(cv, "DepthChip", { bg = "NavyDeep", r = "full", th = Sh.ChipStroke, s = O(200, 24), p = U(0.5, 0, 1, -10), a = V(0.5, 1) })
  for i, d in ipairs({ { "Seg_Entrance", "hud.depth.entrance" }, { "Seg_Mid", "hud.depth.mid" }, { "Seg_Deep", "hud.depth.deep" } }) do
    local cur = (i == 1)
    local seg = F(dc, d[1], { bg = cur and "Gold" or "NavyDeep", r = "full", s = O(66, 20), p = O(1 + (i - 1) * 66, 2) })
    T(seg, "Label", "Bold12", { c = cur and "Ink" or "Slate", x = "C", s = U(1, 0, 1, 0), key = d[2] })
  end

  -- 입력 힌트: 터치(말풍선 + 아래를 가리키는 핀), PC와 패드(키캡 칩)
  local hint, hf = P(cv, "TouchHint", "Navy", chipP({ s = O(130, 30), p = O(591, 175), a = V(0.5, 1), vis = false }))
  T(hf, "Text", "Bold12", { x = "C", wrap = true, trunc = true, p = O(4, 0), s = U(1, -8, 1, 0), key = "mine.hint.touch" })
  I(hint, "Pin", "Pin", 20, { p = U(0.5, 0, 1, 10), a = V(0.5, 0.5), rot = 180 })
  local _, kf = P(cv, "KeyHint", "Navy", chipP({ s = O(200, 28), p = U(0.5, 0, 1, -40), a = V(0.5, 1), vis = false }))
  local _, kcf = P(kf, "KeyCap", "Cream", { lip = "CreamDeep", r = 6, th = Sh.ChipStroke, s = O(44, 20), p = U(0, 8, 0.5, 0), a = V(0, 0.5) })
  T(kcf, "Key", "Bold12", { c = "Ink", x = "C", s = U(1, 0, 1, 0) })
  T(kf, "Label", "Bold14", { trunc = true, p = O(60, 0), s = U(1, -68, 1, 0) })

  L.publish(g)
end
