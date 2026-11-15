--[[
  StarterGui.Settings 빌드 (T06, 디자인팀). UI 스펙 5.9, 6.2 + 계획 2장, 4.6(Config.Play.Settings): 설정 행 7개 = Names.Setting과 1:1.
  ModuleScript 소스: return function(L). Panel은 판이라 내용이 Panel.Face 안에 들어간다. 행은 Rows(ScrollingFrame) 안에서 LayoutOrder 순서:
  Row_LowFx, Row_Sfx, Row_Language, Row_Guide, Row_UiScale, Row_ButtonScale, Row_Music (Row_ButtonSize 자리에 Row_ButtonScale).
  토글 행: 행 전체가 TextButton(높이 48 히트). 분할 행: 칸 Opt_<값>이 TextButton(폭 78, 높이 48)이고 칸 번호 = 설정 정수 코드.
  칸 수는 Config.Play.Settings 값 개수다: Language 3(0 자동, 1 한국어, 2 English), UiScale 3(0 작게, 1 보통, 2 크게), ButtonScale 2(0 보통, 1 크게).
  Row_Music은 음악이 생길 때까지 Visible = false, Row_ButtonScale은 Edit에서 Visible = true(터치가 아니면 SettingsController가 숨긴다).
  '준비 중' 줄과 왼손 모드 줄은 만들지 않는다(Q27). 켬 상태: Toggle.Face Green + 립 GreenDeep, 끔: Gray + 립 GrayDeep (컨트롤러가 바꾼다).
  패널 치수(W2-49, 웨이브 2d. 여유 2dp는 웨이브 3 W3-52): 폭 420, 높이는 캔버스 높이 - 16(위아래 8씩)이고 UISizeConstraint(SizeLimit)가 415에서 멈춘다. 415 = 머리 44 + 줄 창 338 + 꼬리 28 + 립 5.
  줄 창 336 = 보이는 6줄(Row_Music 숨김) x 48 + 간격 5 x 8 + 위아래 패딩 4 + 4. 여기에 여유 2dp(SLACK)를 더해 Rows 창은 338 = 내용 336 + 2다.
  여유를 두는 까닭(V2d-4): 캔버스 배율이 소수(0.85, 1.05, 1.1, 1.333)이면 계산 오차로 줄 창 안쪽이 내용보다 아주 조금 작아져 스크롤 막대 자리가 잡히고 줄 창 폭이 420 -> 412로 줄었다.
  Rows는 Face 높이 - 72(머리 + 꼬리), Footer는 Face 아래에 붙는다(꼬리 칸 위치 (0, 0, 1, -28)는 그대로, 줄 창만 2dp 길어진다).
  그래서 캔버스 높이 431 이상이면 6줄이 스크롤 없이 다 보이고, 그보다 낮으면 패널이 줄고 줄 창에 스크롤이 남는다(줄 높이 48은 그대로).
  스크롤바는 두께 8, 색 Sky(밝고 바탕 Cream과 색이 달라 눈에 띈다. 막대 그림이 반투명이라 화면에서는 연한 하늘색으로 보인다). 컨트롤러 없이 이 트리만으로 되고, Fit(UIScale)은 1로 둔다(높이가 이미 캔버스 안이라 줄일 일이 없다).
  UISizeConstraint는 상위 UIScale 아래에서 dp(배율 전) 단위다(Studio 실측 2026-11-14: Canvas UIScale 2, MaxSize 150 -> AbsoluteSize 300).
]]

return function(L)
  local U, O, V, F, T, B, P, Sh = L.U, L.O, L.V, L.F, L.T, L.B, L.Plate, L.Sh
  local g, cv, tpl = L.gui("Settings", 50, "Core", false)
  -- 치수(W2-49, W3-52): 줄 창 336 = 6줄 x 48 + 간격 5 x 8 + 위아래 패딩 8, 여유 SLACK 2dp를 더해 338. 패널 최대 높이 415 = 머리 + 줄 창 336 + 꼬리 + 립 + 여유
  local HEAD_H, FOOT_H, ROWS_H = 44, 28, 6 * 48 + 5 * 8 + 2 * 4
  local SLACK = 2
  local PANEL_MAX_H = HEAD_H + ROWS_H + FOOT_H + Sh.Lip + SLACK
  local panel, pf = P(cv, "Panel", "Cream", { lip = "CreamDeep", s = U(0, 420, 1, -16), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
  L.scale(panel, "Fit")
  local limit = Instance.new("UISizeConstraint")
  limit.Name = "SizeLimit"
  limit.MaxSize = Vector2.new(420, PANEL_MAX_H)
  limit.Parent = panel

  local hd = F(pf, "Header", { s = O(420, HEAD_H) })
  T(hd, "Title", "Title", { c = "Ink", p = O(16, 0), s = U(0.6, 0, 1, 0), key = "settings.title" })
  L.closeButton(hd)
  local rows = L.scroll(pf, "Rows", true, { p = O(0, HEAD_H), s = U(1, 0, 1, -(HEAD_H + FOOT_H)), ScrollBarThickness = 8, ScrollBarImageColor3 = L.Theme.Colors.Sky })
  L.list(rows, true, 8)
  L.pad(rows, 12, 12, 4, 4)
  local ft = F(pf, "Footer", { p = U(0, 0, 1, -FOOT_H), s = U(1, 0, 0, FOOT_H) })
  T(ft, "VersionLabel", "Caption", { c = "GrayDeep", x = "C", s = U(1, 0, 1, 0), key = "settings.version" })

  local function rowBase(parent, name, lo, button)
    return P(parent, name, "White", { btn = button, lip = "CreamDeep", r = Sh.ButtonCorner, th = Sh.ChipStroke, lo = lo, s = U(1, 0, 0, 48) })
  end

  local function toggle(parent, name, key, descKey, lo)
    local row, rf = rowBase(parent, name, lo, true)
    T(rf, "Title", "Label", { c = "Ink", trunc = true, p = O(12, descKey and 3 or 0), s = U(1, -84, descKey and 0 or 1, descKey and 22 or 0), key = key })
    if descKey then
      T(rf, "Desc", "Caption", { c = "GrayDeep", trunc = true, p = O(12, 25), s = U(1, -84, 0, 14), key = descKey })
    end
    local _, tf = P(rf, "Toggle", "Gray", { lip = "GrayDeep", r = "full", th = Sh.ChipStroke, s = O(56, 28), p = U(1, -12, 0.5, 0), a = V(1, 0.5) })
    L.aspect(F(tf, "Knob", { bg = "White", r = "full", th = Sh.ChipStroke, s = O(20, 20), p = U(0, 4, 0.5, 0), a = V(0, 0.5) }))
    return row
  end

  local function seg(parent, name, key, opts, sel, lo)
    local row, rf = rowBase(parent, name, lo, false)
    T(rf, "Title", "Label", { c = "Ink", trunc = true, p = O(12, 0), s = U(1, -252, 1, 0), key = key })
    local n = #opts
    local sg = F(rf, "Seg", { s = O(78 * n, 48), p = U(1, -8, 0.5, 0), a = V(1, 0.5) })
    F(sg, "Track", { bg = "CreamDeep", r = "full", th = Sh.ChipStroke, s = O(78 * n, 36), p = U(0, 0, 0.5, 0), a = V(0, 0.5) })
    for i, k in ipairs(opts) do
      local cell = B(sg, "Opt_" .. (i - 1), { s = O(78, 48), p = O(78 * (i - 1), 0) })
      local face = F(cell, "Face", { bg = (i - 1 == sel) and "Gold" or nil, r = "full", s = U(1, -4, 0, 30), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
      T(face, "Label", "Bold14", { c = "Ink", x = "C", s = U(1, 0, 1, 0), key = k or nil })
    end
    return row
  end

  toggle(rows, "Row_LowFx", "settings.lowfx", "settings.lowfx.desc", 1)
  toggle(rows, "Row_Sfx", "settings.sfx", nil, 2)
  seg(rows, "Row_Language", "settings.language", { "settings.language.auto", "settings.language.ko", "settings.language.en" }, 0, 3)
  toggle(rows, "Row_Guide", "settings.guide", nil, 4)
  seg(rows, "Row_UiScale", "settings.ui_scale", { "settings.opt.small", "settings.opt.normal", "settings.opt.large" }, 1, 5)
  seg(rows, "Row_ButtonScale", "settings.button_size", { "settings.opt.normal", "settings.opt.large" }, 0, 6)
  toggle(rows, "Row_Music", "settings.music", nil, 7).Visible = false

  toggle(tpl, "RowToggle", nil, nil, 1).Visible = false
  seg(tpl, "RowSegmented", nil, { false, false, false }, 0, 1).Visible = false

  L.publish(g)
end
