--[[
  StarterGui.Toasts 빌드 (T06, 디자인팀). UI 스펙 5.5.1, 5.10.1, 5.10.2, 6.2: 토스트 템플릿 3종과 ToastStack.
  ModuleScript 소스: return function(L). ToastSmall(240x36), ToastBanner(240x76), ToastGoal(240x56)은 Templates에 있고 뿌리는 Visible = false.
  판의 바탕색(종류)과 아이콘은 ToastController가 정한다. Icon은 아이콘이 들어갈 자리(작은 토스트) 또는 기본 아이콘(배너 Bag, 목표 Check)이다.
  배너 Title은 Bold 20(Theme.Type.Title) + 외곽선 2.5이고 두 줄까지 감싼다. 높이는 40(두 줄) 고정이고 자동 높이와 말줄임은 쓰지 않는다(부제 없는 배너는 ToastController가 제목을 세로 가운데로 옮기는데, 그 자리에서는 자동 높이가 자라지 않는다. 웨이브 4c W4-58·W4-134·H-03).
]]

return function(L)
  local U, O, V, F, T, I, P, Sh = L.U, L.O, L.V, L.F, L.T, L.Icon, L.Plate, L.Sh
  local g, cv, tpl = L.gui("Toasts", 60, "Core", true)

  local _, sf = P(tpl, "ToastSmall", "Navy", { r = Sh.ButtonCorner, vis = false, s = O(240, 36) })
  F(sf, "Icon", { s = O(16, 16), p = U(0, 10, 0.5, 0), a = V(0, 0.5) })
  T(sf, "Text", "Bold14", { trunc = true, p = O(34, 0), s = U(1, -44, 1, 0) })

  local _, bf = P(tpl, "ToastBanner", "Red", { vis = false, s = O(240, 76) })
  I(bf, "Icon", "Bag", 36, { p = U(0, 10, 0.5, 0), a = V(0, 0.5) })
  T(bf, "Title", "Title", { st = Sh.TextStrokeBig, wrap = true, p = O(56, 2), s = U(1, -62, 0, 40), key = "toast.bag_full.title" })
  T(bf, "Sub", "Body", { st = Sh.TextStroke, trunc = true, p = O(56, 42), s = U(1, -62, 0, 18), key = "toast.bag_full.sub" })

  local _, gf = P(tpl, "ToastGoal", "Gold", { r = Sh.ButtonCorner, vis = false, s = O(240, 56) })
  I(gf, "Icon", "Check", 28, { p = U(0, 10, 0.5, 0), a = V(0, 0.5) })
  T(gf, "Title", "Label", { c = "Ink", trunc = true, p = O(46, 0), s = U(1, -126, 1, 0), key = "toast.step_done" })
  local _, rf = P(gf, "RewardChip", "Navy", { r = Sh.ChipCorner, th = Sh.ChipStroke, s = O(64, 24), p = U(1, -10, 0.5, 0), a = V(1, 0.5) })
  I(rf, "Icon", "Coin", 14, { p = U(0, 6, 0.5, 0), a = V(0, 0.5) })
  T(rf, "Amount", "Bold14", { c = "Gold", x = "R", p = O(24, 0), s = U(1, -30, 1, 0) })

  local stack = F(cv, "ToastStack", { p = U(0.5, 0, 0, 122), a = V(0.5, 0), s = U(0, 240, 0, 0), AutomaticSize = Enum.AutomaticSize.Y })
  L.list(stack, true, 6, "Center")

  L.publish(g)
end
