--[[
  StarterGui.Loading 빌드 (T06, 디자인팀). UI 스펙 3.9, 5.10.3, 6.2 + 계획 2장(SlowLabel): 로딩 화면.
  ModuleScript 소스: return function(L). ScreenInsets = None, DisplayOrder 100, 처음부터 Enabled = true(LoadingController가 끈다).
  Backdrop은 Active = true라 로딩 중에는 입력을 받지 않는다. 워드마크 글자 'SIMPLE MINER'와 'TYCOON'은 브랜드 글자라 채워 둔다.
  SubLabel(한글 이름), SlowLabel(10초가 넘으면 loading.slow)은 StringKey로 채운다. TipLabel과 VersionLabel은 컨트롤러가 채운다.
]]

return function(L)
  local U, O, V, F, T, I, Sh = L.U, L.O, L.V, L.F, L.T, L.Icon, L.Sh
  local g, cv = L.gui("Loading", 100, "None", true)
  local bd = F(cv, "Backdrop", { bg = "Navy", Active = true, s = U(1, 0, 1, 0) })
  L.gradient(bd, "Navy", "NavyDeep", 90)

  local wm = F(bd, "Wordmark", { rot = -3, p = U(0.5, 0, 0.34, 0), a = V(0.5, 0.5), s = O(420, 140) })
  T(wm, "Line1", "Display44", { text = "SIMPLE MINER", st = 4, x = "C", s = U(1, 0, 0, 52) })
  T(wm, "Line2", "Display56", { text = "TYCOON", c = "Gold", st = 5, x = "C", p = O(0, 54), s = U(1, 0, 0, 68) })
  T(wm, "SubLabel", "Caption", { c = "Slate", x = "C", p = O(0, 124), s = U(1, 0, 0, 16), key = "loading.brand" })

  I(bd, "Spinner", "Coin", 48, { p = U(0.5, 0, 0.62, 0), a = V(0.5, 0.5) })
  T(bd, "TipLabel", "Body", { c = "Slate", x = "C", wrap = true, p = U(0.5, 0, 0.62, 36), a = V(0.5, 0), s = O(420, 20) })
  T(bd, "SlowLabel", "Body", { c = "Gold", x = "C", wrap = true, vis = false, p = U(0.5, 0, 0.62, 60), a = V(0.5, 0), s = O(420, 20), key = "loading.slow" })
  T(bd, "VersionLabel", "Caption", { c = "Slate", x = "C", p = U(0.5, 0, 1, -12), a = V(0.5, 1), s = O(200, 14) })

  L.publish(g)
end
