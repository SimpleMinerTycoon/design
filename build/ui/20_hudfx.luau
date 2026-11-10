--[[
  StarterGui.HudFx 빌드 (T06, 디자인팀). UI 스펙 5.5.2, 6.2: 가장자리 화살표, 날아가는 코인 층, 화면 번쩍임.
  ModuleScript 소스: return function(L). 소유(계획 부록 A-T15, A-T16): EdgeArrow는 GuideController, FlyLayer는 HudController, ScreenFlash는 T15 MiningFeedback.
  Templates의 뿌리는 Visible = false (복제한 뒤 컨트롤러가 켠다).
]]

return function(L)
  local U, O, V, F, T, I = L.U, L.O, L.V, L.F, L.T, L.Icon
  local g, cv, tpl = L.gui("HudFx", 20, "Core", true)

  I(tpl, "FlyingCoin", "Coin", 20, { vis = false })
  I(tpl, "OreChip", "OreChip", 16, { vis = false })

  local ea = F(cv, "EdgeArrow", { s = O(44, 44), a = V(0.5, 0.5), vis = false })
  I(ea, "Pin", "Pin", 44)
  T(ea, "DistLabel", "Caption", { st = L.Sh.TextStroke, x = "C", p = U(0.5, 0, 1, 2), a = V(0.5, 0), s = O(60, 14) })
  F(cv, "FlyLayer", { s = U(1, 0, 1, 0) })
  F(cv, "ScreenFlash", { bg = "White", tr = 1, s = U(1, 0, 1, 0) })

  L.publish(g)
end
