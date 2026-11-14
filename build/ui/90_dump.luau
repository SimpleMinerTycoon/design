--[[
  UI 트리 덤프 (T06, 디자인팀). ModuleScript 소스: return function(L, names, deep) -> string
  names를 생략하면 ScreenGui 7개(Hud, HudFx, ModalDim, Shop, Settings, Toasts, Loading) 전부와 머리 두 줄을 돌려준다.
  형식: 한 줄에 '<2칸 들여쓰기><이름> | <클래스> | <주요 속성>'. UICorner, UIStroke, UIAspectRatioConstraint, UIGradient는 부모 줄의 속성으로 접는다.
  UISizeConstraint는 자기 줄이 있고 min=가로x세로 max=가로x세로(dp, 무한이면 inf)를 적는다(설정 패널 SizeLimit, W2-49). 두께가 0보다 큰 스크롤 막대는 bar=두께/색 이름으로 적는다.
  IconKit 아이콘은 한 줄(icon=이름)로 줄이고 안쪽은 적지 않는다(deep가 true이면 안쪽까지 적는다. 두 번 돌려 같은지 비교할 때 쓴다).
  판(Plate)은 Base(이름 그대로, 립 색)와 자식 Face(면 색)로 보인다.
  S 크기, P 위치(0이면 생략), A 앵커(0,0이면 생략), bg 바탕색 이름(/투명도), r 모서리, str 외곽선 두께/색, tx 글꼴/크기/색, key 속성 StringKey.
]]

return function(L, names, deep)
  local SG = game:GetService("StarterGui")
  local DEFAULT_BG = Color3.fromRGB(163, 162, 165)
  local hexName = {}
  for k, v in L.Theme.Colors do
    hexName[v:ToHex()] = k
  end
  local FOLD = { UICorner = true, UIStroke = true, UIAspectRatioConstraint = true, UIGradient = true }

  local function num(n)
    if n == math.floor(n) then
      return string.format("%d", n)
    end
    return (string.gsub(string.format("%.4f", n), "0+$", ""))
  end
  local function col(c)
    local h = c:ToHex()
    return hexName[h] or ("#" .. h)
  end
  local function u2(v)
    return "(" .. num(v.X.Scale) .. "," .. num(v.X.Offset) .. "," .. num(v.Y.Scale) .. "," .. num(v.Y.Offset) .. ")"
  end
  local function sz(v)
    if v.X.Scale == 0 and v.Y.Scale == 0 then
      return num(v.X.Offset) .. "x" .. num(v.Y.Offset)
    end
    return u2(v)
  end
  local function fontTok(f)
    local fam = f.Family
    if string.find(fam, "FredokaOne", 1, true) then
      return "Display"
    end
    if string.find(fam, "GothamSSm", 1, true) then
      return f.Weight == Enum.FontWeight.Bold and "Bold" or "Body"
    end
    return fam
  end

  local function props(o)
    local t = {}
    local function add(s)
      t[#t + 1] = s
    end
    if o:IsA("ScreenGui") then
      add("order=" .. o.DisplayOrder)
      add("insets=" .. (o.ScreenInsets == Enum.ScreenInsets.None and "None" or "Core"))
      add("on=" .. (o.Enabled and 1 or 0))
      add("reset=" .. (o.ResetOnSpawn and 1 or 0))
      add("zib=" .. o.ZIndexBehavior.Name)
    elseif o:IsA("UIScale") then
      add("scale=" .. num(o.Scale))
    elseif o:IsA("UIListLayout") then
      add("dir=" .. (o.FillDirection == Enum.FillDirection.Vertical and "V" or "H"))
      add("pad=" .. num(o.Padding.Offset))
      add("ha=" .. o.HorizontalAlignment.Name)
      add("va=" .. o.VerticalAlignment.Name)
    elseif o:IsA("UIPadding") then
      add("L=" .. num(o.PaddingLeft.Offset) .. " R=" .. num(o.PaddingRight.Offset) .. " T=" .. num(o.PaddingTop.Offset) .. " B=" .. num(o.PaddingBottom.Offset))
    elseif o:IsA("UISizeConstraint") then
      local function lim(v)
        return v == math.huge and "inf" or num(v)
      end
      add("min=" .. lim(o.MinSize.X) .. "x" .. lim(o.MinSize.Y))
      add("max=" .. lim(o.MaxSize.X) .. "x" .. lim(o.MaxSize.Y))
    elseif o:IsA("GuiObject") then
      add("S=" .. sz(o.Size))
      if o.Position ~= UDim2.new() then
        add("P=" .. u2(o.Position))
      end
      if o.AnchorPoint ~= Vector2.zero then
        add("A=(" .. num(o.AnchorPoint.X) .. "," .. num(o.AnchorPoint.Y) .. ")")
      end
      if o.Rotation ~= 0 then
        add("rot=" .. num(o.Rotation))
      end
      if o.ZIndex ~= 1 then
        add("z=" .. o.ZIndex)
      end
      if o.LayoutOrder ~= 0 then
        add("lo=" .. o.LayoutOrder)
      end
      if o.BackgroundTransparency < 1 or o.BackgroundColor3 ~= DEFAULT_BG then
        add("bg=" .. col(o.BackgroundColor3) .. (o.BackgroundTransparency > 0 and ("/" .. num(o.BackgroundTransparency)) or ""))
      end
      if not o.Visible then
        add("hide")
      end
      if o.Active then
        add("act")
      end
      if o.ClipsDescendants then
        add("clip")
      end
      if o:IsA("TextButton") and o.Text == "" and not o:GetAttribute("StringKey") then
        add("btn")
      elseif o:IsA("TextLabel") or o:IsA("TextButton") then
        add("tx=" .. fontTok(o.FontFace) .. "/" .. num(o.TextSize) .. "/" .. col(o.TextColor3))
        if o.TextXAlignment ~= Enum.TextXAlignment.Left then
          add("x=" .. o.TextXAlignment.Name)
        end
        if o.TextYAlignment ~= Enum.TextYAlignment.Center then
          add("y=" .. o.TextYAlignment.Name)
        end
        if o.TextWrapped then
          add("wrap")
        end
        if o.TextTruncate == Enum.TextTruncate.AtEnd then
          add("trunc")
        end
        if o.RichText then
          add("rich")
        end
        if o.Text ~= "" then
          add('text="' .. o.Text .. '"')
        end
      elseif o:IsA("ScrollingFrame") then
        add("scroll=" .. o.ScrollingDirection.Name .. " auto=" .. o.AutomaticCanvasSize.Name .. " bar=" .. num(o.ScrollBarThickness) .. (o.ScrollBarThickness > 0 and ("/" .. col(o.ScrollBarImageColor3)) or ""))
      end
      if o.AutomaticSize ~= Enum.AutomaticSize.None then
        add("auto=" .. o.AutomaticSize.Name)
      end
      for _, c in o:GetChildren() do
        if c:IsA("UICorner") then
          local r = c.CornerRadius
          add("r=" .. ((r.Scale == 0.5 and r.Offset == 0) and "full" or (r.Scale ~= 0 and (num(r.Scale) .. "s") or num(r.Offset))))
        elseif c:IsA("UIStroke") then
          local s = "str=" .. num(c.Thickness) .. "/" .. col(c.Color)
          if c.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual then
            s = s .. "/ctx"
          end
          if c.Transparency ~= 0 then
            s = s .. "/t" .. num(c.Transparency)
          end
          add(s)
        elseif c:IsA("UIAspectRatioConstraint") then
          add("ar=" .. num(c.AspectRatio))
        elseif c:IsA("UIGradient") then
          local kp = c.Color.Keypoints
          add("grad=" .. col(kp[1].Value) .. ">" .. col(kp[#kp].Value) .. "/" .. num(c.Rotation))
        end
      end
    end
    local key = o:GetAttribute("StringKey")
    if key then
      add("key=" .. key)
    end
    local icon = o:GetAttribute("IconName")
    if icon then
      add("icon=" .. icon)
    end
    local at = o:GetAttributes()
    local ks = {}
    for k in at do
      if k ~= "StringKey" and k ~= "IconName" then
        ks[#ks + 1] = k
      end
    end
    if #ks > 0 then
      table.sort(ks)
      local parts = {}
      for _, k in ks do
        parts[#parts + 1] = k .. "=" .. (type(at[k]) == "number" and num(at[k]) or tostring(at[k]))
      end
      add("attr{" .. table.concat(parts, ",") .. "}")
    end
    return table.concat(t, " ")
  end

  local lines = {}
  if not names then
    lines[1] = "# ui_tree_dump v1 | Canvas 배율 s = 1 | 형식: <2칸 들여쓰기><이름> | <클래스> | <속성>. 판(Plate)의 내용은 Face 안. 아이콘은 icon=이름 한 줄."
    lines[2] = "# S 크기(dp), P 위치(xScale,xOffset,yScale,yOffset), A 앵커, bg 바탕색(/투명도), r 모서리, str 외곽선 두께/색, tx 글꼴/크기/색, key StringKey, hide 숨김, act Active, btn 글자 없는 TextButton"
  end
  local function walk(o, depth)
    local p = props(o)
    lines[#lines + 1] = string.rep("  ", depth) .. o.Name .. " | " .. o.ClassName .. (p ~= "" and (" | " .. p) or "")
    if o:GetAttribute("IconName") and not deep then
      return
    end
    for _, c in o:GetChildren() do
      if not FOLD[c.ClassName] then
        walk(c, depth + 1)
      end
    end
  end
  for _, n in names or { "Hud", "HudFx", "ModalDim", "Shop", "Settings", "Toasts", "Loading" } do
    local g = SG:FindFirstChild(n)
    if g then
      walk(g, 0)
    else
      lines[#lines + 1] = n .. " | MISSING"
    end
  end
  return table.concat(lines, "\n") .. "\n"
end
