--[[
  StarterGui.ModalDim 빌드 (T06, 디자인팀). UI 스펙 6.1, 6.2: 모달 뒤 어둡게 하는 전체 화면 버튼 Dimmer.
  ModuleScript 소스: return function(L). Canvas와 Templates가 없는 ScreenGui(스펙 6.2 그대로). ModalManager가 켜고 끈다.
]]

return function(L)
  local g = L.gui("ModalDim", 39, "None", false, true)
  L.B(g, "Dimmer", { bg = "Ink", tr = L.Sh.DimTransparency, s = L.U(1, 0, 1, 0) })
  L.publish(g)
end
