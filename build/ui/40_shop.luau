--[[
  StarterGui.Shop 빌드 (T06, 디자인팀). UI 스펙 5.7, 6.2 + 계획 2장: 상점 패널 640x320, 탭 2개, 가로 카드 스크롤러, 카드 템플릿(156x228).
  ModuleScript 소스: return function(L). Panel은 판(Plate)이라 내용이 Panel.Face 안에 들어가고, Fit(UIScale)은 Panel 바로 아래에 있다.
  Templates: ItemCard, TabButton (뿌리는 Visible = false, 복제한 뒤 컨트롤러가 켠다). 1주 차 탭 2개(Tab_Pickaxe, Tab_Bag)는 TabRail에 미리 들어 있고
  탭이 늘면 TabButton을 복제해 Tab_<id>로 넣는다. ItemCard.Preview에는 Viewport(곡괭이 3D)와 IconSlot(가방은 IconKit 평면 아이콘 + 단계 색, Q27)이 함께 있다.
  탭 순서는 LayoutOrder다(TabRail의 UIListLayout이 LayoutOrder로 정렬): Tab_Pickaxe 1, Tab_Bag 2, 템플릿 TabButton 0. 복제한 탭은 탭 표(TABS) 순서를 LayoutOrder에 쓴다.
  카드 스크롤러는 520x244다(카드 228 + 위아래 8, 좌우 패딩 8). ScrollingFrame은 자손을 늘 자르므로, 카드 밖으로 그려지는 외곽선(3)·Halo(프레임 +4, 외곽선 3 = 7)·NextRibbon(펄스 때 위 6.6, 왼 5.3)이
  이 여백 8 안에 들어오게 잡았다. 그래서 Next 카드는 키우지 않는다(Pulse는 NextRibbon 하나에만). NextRibbon은 AnchorPoint 0.5라 위치가 중심이고, 펄스 때 가운데를 축으로 커진다. 경계 계산은 99_validate '상점 카드 강조 잘림' 줄.
]]

return function(L)
  local U, O, V, F, T, B, P, I, Sh = L.U, L.O, L.V, L.F, L.T, L.B, L.Plate, L.Icon, L.Sh
  local g, cv, tpl = L.gui("Shop", 40, "Core", false)
  local panel, pf = P(cv, "Panel", "Cream", { lip = "CreamDeep", s = O(640, 320), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
  L.scale(panel, "Fit")

  local hd = F(pf, "Header", { s = O(640, 44) })
  T(hd, "Title", "Title", { c = "Ink", p = O(16, 0), s = U(0.5, 0, 1, 0), key = "shop.title" })
  local _, mf = P(hd, "CoinMini", "Navy", { r = Sh.ChipCorner, th = Sh.ChipStroke, s = O(120, 28), p = U(1, -64, 0.5, 0), a = V(1, 0.5) })
  I(mf, "CoinIcon", "Coin", 18, { p = U(0, 8, 0.5, 0), a = V(0, 0.5) })
  T(mf, "Amount", "Display16", { c = "Gold", x = "R", trunc = true, p = O(32, 0), s = U(1, -40, 1, 0) })
  L.closeButton(hd)

  local function tab(parent, name, icon, key, on, order)
    local b, f = P(parent, name, on and "Cream" or "CreamDeep", { btn = true, lip = on and "CreamDeep" or "GrayDeep", sc = on and "Gold" or "Ink", r = Sh.ButtonCorner, lo = order or 0, s = O(84, 56) })
    I(f, "Icon", icon, 28, { p = U(0.5, 0, 0, 4), a = V(0.5, 0) })
    T(f, "Label", "Bold12", { c = "Ink", x = "C", p = O(0, 34), s = U(1, 0, 0, 14), key = key })
    return b
  end
  tab(tpl, "TabButton", "Pickaxe", "shop.tab.pickaxe", false).Visible = false
  local rail = F(pf, "TabRail", { p = O(12, 52), s = O(88, 256) })
  L.list(rail, true, 8)
  tab(rail, "Tab_Pickaxe", "Pickaxe", "shop.tab.pickaxe", true, 1)
  tab(rail, "Tab_Bag", "Bag", "shop.tab.bag", false, 2)

  local cs = L.scroll(pf, "CardScroller", false, { p = O(108, 48), s = O(520, 244) })
  L.list(cs, false, 12, nil, "Center")
  L.pad(cs, 8, 8, 8, 8)
  local function scrollBtn(name, rot, pos, anchor)
    local _, f = P(pf, name, "Navy", { btn = true, r = Sh.ButtonCorner, th = Sh.ChipStroke, vis = false, s = O(44, 56), p = pos, a = anchor })
    I(f, "Icon", "Chevron", 28, { p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5), rot = rot })
  end
  scrollBtn("ScrollLeft", 90, U(0, 108, 0, 170), V(0, 0.5))
  scrollBtn("ScrollRight", -90, U(0, 628, 0, 170), V(1, 0.5))
  T(pf, "HintLine", "Caption", { c = "GrayDeep", trunc = true, p = O(108, 292), s = O(520, 22) })

  -- 카드 템플릿 156x228: 면 White, 립 CreamDeep. 안쪽 좌표는 Face 기준(Face 높이 223, 안쪽 여백 8).
  local card, cf = P(tpl, "ItemCard", "White", { lip = "CreamDeep", r = Sh.CardCorner, vis = false, Selectable = true, s = O(156, 228) })
  F(card, "Halo", { r = Sh.CardCorner + Sh.HaloGrow, th = Sh.HaloStroke, sc = "Gold", vis = false, p = O(-4, -4), s = U(1, 8, 1, 8) })
  local _, nf = P(card, "NextRibbon", "Gold", { r = 6, th = Sh.ChipStroke, vis = false, rot = -8, p = O(32, 10), a = V(0.5, 0.5), s = O(64, 18) })
  T(nf, "Label", "Bold12", { c = "Ink", x = "C", s = U(1, 0, 1, 0), key = "shop.state.next" })
  local pv = F(cf, "Preview", { bg = "CreamDeep", r = 8, p = O(8, 8), s = O(140, 64) })
  L.N("ViewportFrame", pv, "Viewport", { s = U(1, 0, 1, 0) })
  F(pv, "IconSlot", { s = O(48, 48), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
  local _, ef = P(pv, "EffectChip", "Gold", { r = 6, th = Sh.ChipStroke, vis = false, rot = 3, p = U(1, -4, 1, -4), a = V(1, 1), s = O(84, 18) })
  T(ef, "Label", "Bold12", { c = "Ink", x = "C", s = U(1, 0, 1, 0), key = "shop.one_hit" })
  T(cf, "NameLabel", "Label", { c = "Ink", x = "C", trunc = true, p = O(8, 76), s = O(140, 20) })
  T(cf, "TierLabel", "Caption", { c = "GrayDeep", x = "C", p = O(8, 96), s = O(140, 14), key = "shop.tier" })
  for i, n in ipairs({ "StatA", "StatB", "StatC" }) do
    T(cf, n, "Body", { c = "Ink", rich = true, trunc = true, p = O(8, 114 + (i - 1) * 16), s = O(140, 16) })
  end
  local act = F(cf, "Action", { p = O(8, 171), s = O(140, 44) })
  local _, bbf = P(act, "BuyButton", "Green", { btn = true, gloss = true, r = Sh.ButtonCorner, s = O(140, 44) })
  T(bbf, "Label", "Label", { c = "Ink", p = O(12, 0), s = U(0.5, 0, 1, 0), key = "shop.buy" })
  local row = F(bbf, "PriceRow", { p = U(1, -12, 0.5, 0), a = V(1, 0.5), s = O(78, 24) })
  L.list(row, false, 4, "Right", "Center")
  I(row, "CoinIcon", "Coin", 18, { lo = 1 })
  T(row, "Price", "Display16", { c = "Ink", x = "R", lo = 2, s = O(56, 24) })
  local _, spf = P(act, "StatusPlate", "Green", { r = Sh.ButtonCorner, vis = false, s = O(140, 44) })
  I(spf, "Icon", "Check", 20, { p = U(0, 14, 0.5, 0), a = V(0, 0.5) })
  T(spf, "Label", "Bold14", { c = "Ink", x = "C", wrap = true, trunc = true, p = O(38, 0), s = U(1, -46, 1, 0) })
  local lov = F(cf, "LockOverlay", { bg = "Ink", tr = 0.35, r = Sh.CardCorner, vis = false, s = U(1, 0, 1, 0) })
  -- 자물쇠는 제목·단계·주 스탯(StatA) 아래, Action 위에 둔다: Face y 132~164(W4-58, T18 H-02). StatB·StatC 가운데는 가려도 된다. Reason은 비워 둔다(사유는 StatusPlate가 보인다)
  I(lov, "Lock", "Lock", 32, { p = U(0.5, 0, 0, 148), a = V(0.5, 0.5) })
  T(lov, "Reason", "Caption", { x = "C", wrap = true, trunc = true, p = U(0, 8, 0.62, 0), s = U(1, -16, 0, 32) })
  T(cf, "Stamp", "Title", { c = "GreenInk", x = "C", rot = -4, vis = false, p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5), s = O(140, 28), key = "shop.bought" })
  local badge = F(cf, "CheckBadge", { bg = "Green", r = "full", th = Sh.ChipStroke, vis = false, s = O(22, 22), p = U(1, -6, 0, 6), a = V(1, 0) })
  I(badge, "Icon", "Check", 14, { p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) }, "White")

  L.publish(g)
end
