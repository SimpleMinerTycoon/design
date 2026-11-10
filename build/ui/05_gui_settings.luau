--[[
  StarterGui 속성 (T06, 디자인팀). UI 스펙 2.6, 계획 2장: ScreenOrientation = LandscapeSensor, ShowDevelopmentGui = false.
  ModuleScript 소스: return function(L). 첫 단계로 ShowDevelopmentGui를 pcall로 쓰고 다시 읽어 확인한다
  (전체 화면 Loading 판이 같은 Studio의 다른 작업 화면을 가리지 않게). 못 쓰면 우회하지 말고 보고에 [CEO 요청] 줄을 넣는다.
  결과 표 { showDevelopmentGui, orientation, ok, err }를 돌려준다.
]]

return function(L)
  local SG = game:GetService("StarterGui")
  local ok1, err1 = pcall(function()
    SG.ShowDevelopmentGui = false
  end)
  local ok2, err2 = pcall(function()
    SG.ScreenOrientation = Enum.ScreenOrientation.LandscapeSensor
  end)
  return {
    showDevelopmentGui = SG.ShowDevelopmentGui,
    orientation = SG.ScreenOrientation.Name,
    ok = ok1 and ok2,
    err = tostring(err1) .. " / " .. tostring(err2),
  }
end
