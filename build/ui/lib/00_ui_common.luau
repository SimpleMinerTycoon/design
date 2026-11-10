--[[
  UI 빌드 공용 함수 (T06, 디자인팀). ModuleScript 소스: return function(UIF) -> L
  UIF = Theme와 IconKit이 든 폴더(ReplicatedStorage.Shared.UI). 각 빌드 조각(10_hud ... 60_loading)이 이 L을 받아 쓴다.
  실행 순서와 방법은 build/ui/README.md. 스크립트 0, 외부 에셋 0, 같은 입력이면 늘 같은 트리(재실행 안전).
  작은 이름표: s 크기, p 위치, a 앵커, z ZIndex, rot 회전, lo LayoutOrder, vis Visible, key 속성 StringKey, attr 속성 모음.
  look 이름표: bg 바탕색 이름(Theme.Colors), tr 투명도, r 모서리(dp 또는 "full"), th 외곽선 두께, sc 외곽선 색 이름, stt 외곽선 투명도.
  글자 이름표: text 글자(브랜드 글자만), c 글자색 이름, x/y 정렬(L C R / T C B), wrap, trunc, rich, st 글자 외곽선(false면 끔).
]]

return function(UIF)
  local SG = game:GetService("StarterGui")
  local Theme = require(UIF.Theme)
  local IconKit = require(UIF.IconKit)
  local C, Sh, Ty = Theme.Colors, Theme.Shape, Theme.Type

  local L = { Theme = Theme, IconKit = IconKit, Sh = Sh }
  local U, O, V = UDim2.new, UDim2.fromOffset, Vector2.new
  L.U, L.O, L.V = U, O, V

  local ALIAS = { s = "Size", p = "Position", a = "AnchorPoint", z = "ZIndex", rot = "Rotation", lo = "LayoutOrder", vis = "Visible" }
  local XA = { L = Enum.TextXAlignment.Left, C = Enum.TextXAlignment.Center, R = Enum.TextXAlignment.Right }
  local YA = { T = Enum.TextYAlignment.Top, C = Enum.TextYAlignment.Center, B = Enum.TextYAlignment.Bottom }

  local function take(props, k)
    local v = props[k]
    props[k] = nil
    return v
  end

  local function corner(o, r)
    local k = Instance.new("UICorner")
    k.Name = "Corner"
    k.CornerRadius = (r == "full") and Sh.FullCorner or UDim.new(0, r)
    k.Parent = o
  end

  local function stroke(o, th, color, ctx, trans)
    local s = Instance.new("UIStroke")
    s.Name = "Stroke"
    s.Thickness = th
    s.Color = C[color or "Ink"]
    s.LineJoinMode = Enum.LineJoinMode.Round
    s.ApplyStrokeMode = ctx and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border
    if trans then
      s.Transparency = trans
    end
    s.Parent = o
  end

  local function look(o, props)
    local bg, tr = take(props, "bg"), take(props, "tr")
    if bg then
      o.BackgroundColor3 = C[bg]
      o.BackgroundTransparency = tr or 0
    else
      o.BackgroundTransparency = 1
    end
    local r, th, sc, stt = take(props, "r"), take(props, "th"), take(props, "sc"), take(props, "stt")
    if r then
      corner(o, r)
    end
    if th then
      stroke(o, th, sc, false, stt)
    end
  end

  local function put(o, props)
    for k, v in props do
      if k == "attr" then
        for ak, av in v do
          o:SetAttribute(ak, av)
        end
      elseif k == "key" then
        o:SetAttribute("StringKey", v)
      else
        o[ALIAS[k] or k] = v
      end
    end
  end

  local function fontOf(fmt)
    local t = Ty[fmt]
    if t then
      return t.Font, t.Size, t.Stroke
    end
    local fam, n = string.match(fmt, "^(%a+)(%d+)$")
    return Theme.Font[fam], tonumber(n), nil
  end

  local function textLook(o, name, fmt, props)
    local font, size, dst = fontOf(fmt)
    assert(font and size, "bad text format " .. tostring(fmt))
    o.Name = name
    o.BorderSizePixel = 0
    o.FontFace = font
    o.TextSize = size
    o.Text = take(props, "text") or ""
    o.TextColor3 = C[take(props, "c") or "White"]
    o.TextXAlignment = XA[take(props, "x") or "L"]
    o.TextYAlignment = YA[take(props, "y") or "C"]
    o.RichText = take(props, "rich") or false
    o.TextWrapped = take(props, "wrap") or false
    if take(props, "trunc") then
      o.TextTruncate = Enum.TextTruncate.AtEnd
    end
    o.AutoLocalize = false
    local st = take(props, "st")
    if st == nil then
      st = dst
    end
    if st then
      stroke(o, st, nil, true)
    end
    look(o, props)
  end

  -- 일반 GuiObject 만들기 (Frame, ScrollingFrame, ViewportFrame ...)
  function L.N(cls, parent, name, props)
    props = props or {}
    local o = Instance.new(cls)
    o.Name = name
    o.BorderSizePixel = 0
    look(o, props)
    put(o, props)
    o.Parent = parent
    return o
  end

  function L.F(parent, name, props)
    return L.N("Frame", parent, name, props)
  end

  -- 글자: fmt는 Theme.Type 이름(Label, Caption ...) 또는 글꼴+크기(Bold14, Display24, Body14)
  function L.T(parent, name, fmt, props)
    props = props or {}
    local o = Instance.new("TextLabel")
    textLook(o, name, fmt, props)
    put(o, props)
    o.Parent = parent
    return o
  end

  -- 버튼: 글자 없는 TextButton (히트 영역, 판 바닥). AutoButtonColor 끔, Text 비움
  function L.B(parent, name, props)
    props = props or {}
    local o = Instance.new("TextButton")
    textLook(o, name, "Body", props)
    o.AutoButtonColor = false
    put(o, props)
    o.Parent = parent
    return o
  end

  -- 판 (UI 스펙 3.3): 바닥 Base(립 색) + Face(면 색) [+ Gloss]. 내용은 Face 안에 넣는다. btn이면 Base가 TextButton.
  function L.Plate(parent, name, face, props)
    props = props or {}
    local lip = take(props, "lip") or (face .. "Deep")
    assert(C[lip] and C[face], "bad plate colors " .. face .. "/" .. lip)
    local r = take(props, "r") or Sh.PlateCorner
    local btn, gloss = take(props, "btn"), take(props, "gloss")
    props.bg, props.r = lip, r
    props.th = take(props, "th") or Sh.PlateStroke
    props.sc = take(props, "sc") or "Ink"
    local base = btn and L.B(parent, name, props) or L.F(parent, name, props)
    local f = L.F(base, "Face", { bg = face, r = r, s = U(1, 0, 1, -Sh.Lip) })
    if gloss then
      L.F(f, "Gloss", { bg = "White", tr = 0.8, r = r, s = U(1, 0, 0.4, 0) })
    end
    return base, f
  end

  -- 아이콘: IconKit.build 결과에 이름과 위치를 준다. color는 Theme.Colors 이름 또는 Color3
  function L.Icon(parent, name, icon, size, props, color)
    local o = IconKit.build(icon, size, type(color) == "string" and C[color] or color)
    o.Name = name
    if props then
      put(o, props)
    end
    o.Parent = parent
    return o
  end

  function L.scale(parent, name)
    local s = Instance.new("UIScale")
    s.Name = name
    s.Scale = 1
    s.Parent = parent
    return s
  end

  function L.aspect(parent)
    local a = Instance.new("UIAspectRatioConstraint")
    a.Name = "AspectRatio"
    a.AspectRatio = 1
    a.Parent = parent
    return a
  end

  function L.list(parent, vertical, pad, ha, va)
    local l = Instance.new("UIListLayout")
    l.Name = "List"
    l.FillDirection = vertical and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
    l.Padding = UDim.new(0, pad or 0)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    if ha then
      l.HorizontalAlignment = Enum.HorizontalAlignment[ha]
    end
    if va then
      l.VerticalAlignment = Enum.VerticalAlignment[va]
    end
    l.Parent = parent
    return l
  end

  function L.pad(parent, left, right, top, bottom)
    local p = Instance.new("UIPadding")
    p.Name = "Pad"
    p.PaddingLeft, p.PaddingRight = UDim.new(0, left), UDim.new(0, right)
    p.PaddingTop, p.PaddingBottom = UDim.new(0, top), UDim.new(0, bottom)
    p.Parent = parent
    return p
  end

  function L.gradient(parent, c0, c1, rot)
    local g = Instance.new("UIGradient")
    g.Name = "Gradient"
    g.Color = ColorSequence.new(C[c0], C[c1])
    g.Rotation = rot or 0
    g.Parent = parent
    return g
  end

  -- 스크롤 영역: dirY면 세로, 아니면 가로. 캔버스 크기는 자동
  function L.scroll(parent, name, dirY, props)
    props = props or {}
    props.ScrollingDirection = dirY and Enum.ScrollingDirection.Y or Enum.ScrollingDirection.X
    props.AutomaticCanvasSize = dirY and Enum.AutomaticSize.Y or Enum.AutomaticSize.X
    props.CanvasSize = UDim2.new()
    props.ScrollBarThickness = props.ScrollBarThickness or 0
    return L.N("ScrollingFrame", parent, name, props)
  end

  -- 닫기 버튼: 시각 36x36 빨간 판 + 히트 영역 44x44
  function L.closeButton(parent)
    local cb, cf = L.Plate(parent, "CloseButton", "Red", { s = O(36, 36), p = U(1, -8, 0.5, 0), a = V(1, 0.5), r = Sh.ButtonCorner })
    L.Icon(cf, "Icon", "Close", 20, { p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
    L.B(cb, "HitArea", { s = O(44, 44), p = U(0.5, 0, 0.5, 0), a = V(0.5, 0.5) })
    return cb
  end

  -- ScreenGui 하나: 아직 StarterGui에 붙이지 않는다. 조각 끝에서 L.publish(g)로 옛것과 바꾼다.
  -- bare면 Templates와 Canvas가 없다(ModalDim). Canvas 배율 s = 1 (Canvas = fromScale(1/s, 1/s)).
  function L.gui(name, order, insets, enabled, bare)
    local g = Instance.new("ScreenGui")
    g.Name = name
    g.ResetOnSpawn = false
    g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    g.AutoLocalize = false
    g.DisplayOrder = order
    g.ScreenInsets = (insets == "None") and Enum.ScreenInsets.None or Enum.ScreenInsets.CoreUISafeInsets
    g.Enabled = enabled
    local tpl, canvas
    if not bare then
      tpl = Instance.new("Folder")
      tpl.Name = "Templates"
      tpl.Parent = g
      canvas = L.F(g, "Canvas", { s = U(1, 0, 1, 0) })
      L.scale(canvas, "Scale")
    end
    return g, canvas, tpl
  end

  function L.publish(g)
    local old = SG:FindFirstChild(g.Name)
    if old then
      old:Destroy()
    end
    g.Parent = SG
    return g
  end

  return L
end
