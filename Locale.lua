-- Leel Spot / Locale.lua
-- 코드에는 한국어를 두고, 영어일 때 화면에 그리는 순간 바꿔요 (르엘 UI와 같은 방식)
--   * 언어: 르엘 UI가 있으면 르엘 UI 설정을 따라가요
--           없으면 Leel Spot 설정 (자동 = 게임 언어)
--   * 번역이 없는 문장은 한국어 그대로

local _, ns = ...

local function GameKo()
    local ok, l = pcall(GetLocale)
    return ok and l == "koKR"
end

-- 지금 언어: "ko" 또는 "en"
function ns.Lang()
    local L = _G.LeelUI
    if L and L.EnOn then
        local ok, en = pcall(L.EnOn)
        if ok then return en and "en" or "ko" end
    end
    local v = LeelSpotDB and LeelSpotDB.lang
    if v == "ko" or v == "en" then return v end
    return GameKo() and "ko" or "en"
end

-- 르엘 UI가 언어를 정하고 있나 (설정 창 언어 단추를 숨길 때)
function ns.LangFromLeelUI()
    local L = _G.LeelUI
    return L and L.EnOn and true or false
end

local E = {}
ns.EN = E

function ns.T(s)
    if type(s) ~= "string" or s == "" then return s end
    if issecretvalue and issecretvalue(s) then return s end
    if ns.Lang() ~= "en" then return s end
    local e = E[s]
    if e then return e end
    local L = _G.LeelUI
    if L and L.L then
        local ok, r = pcall(L.L, s)
        if ok and r then return r end
    end
    return s
end

----------------------------------------------------------------------
-- 채팅 · 명령어 (르엘 UI Locale_en_addons.lua 에서 옮김)
----------------------------------------------------------------------
E["/lspot 또는 /물건"] = "/lspot"
E["  설정  — 설정 창 열기"] = "  config  — open settings"
E["  켜기 · 끄기  — 이름표 켜고 끄기"] = "  on · off  — turn labels on and off"
E["  퀘만  — 퀘스트 물건(진행도 있는 것)에만 표시 / 다시 치면 모든 물건"] = "  quest  — show only on quest objects (with progress) / again for all objects"
E["  크기 0.8~1.6  — 이름표 크기"] = "  size 0.8~1.6  — label size"
E["  선 숫자  — 이름표에서 물건까지 선 길이 (기본 34, 0이면 끔)"] = "  stem number  — line length from label to object (default 34, 0 = off)"
E["  높이 숫자  — 선 끝 위치 위아래 미세 조정 (기본 0)"] = "  y number  — fine-tune the line end up/down (default 0)"
E["  시체  — 주울 시체 위 반짝 상자 켜고 끄기"] = "  loot  — sparkle box over lootable corpses on/off"
E["  여러시체  — 다른 주울 시체에도 작은 상자 켜고 끄기"] = "  multi  — small boxes on other lootable corpses on/off"
E["  시체높이 숫자  — 상자 위아래 (기본 -70, 더 작게 = 더 아래로)"] = "  looty number  — box up/down (default -70, smaller = lower)"
E["  반짝  — 게임 반짝이(테두리 강조 대신) 켜고 끄기"] = "  sparkle  — game sparkle (instead of border highlight) on/off"
E["  점검  — 지금 고른 물건 정보"] = "  debug  — info on the selected object"
E["켰어요."] = "On."
E["껐어요."] = "Off."
E["모든 물건에 표시해요 (퀘스트 물건만 분홍)."] = "Shown on all objects (quest objects in pink)."
E["퀘스트 물건에만 표시해요."] = "Shown only on quest objects."
E["크기 "] = "Size "
E["예: /lspot 크기 1.2"] = "e.g. /lspot size 1.2"
E["높이 "] = "Height "
E["예: /lspot 높이 10"] = "e.g. /lspot y 10"
E["전투 끝나고 해주세요."] = "Please do it after combat."
E["지금 상호작용 키: "] = "Current interact key: "
E["없음"] = "none"
E["  (예: /lspot 키 F)"] = "  (e.g. /lspot key F)"
E[" = 상호작용(줍기)"] = " = interact (loot)"
E["  |cff9d8a86(원래: "] = "  |cff9d8a86(was: "
E["선 길이 "] = "Line length "
E[" (선 끔)"] = " (line off)"
E["예: /lspot 선 40  (0이면 끔)"] = "e.g. /lspot stem 40  (0 = off)"
E["주울 시체에 반짝 상자를 띄워요."] = "Sparkle box on lootable corpses."
E["시체 표시를 껐어요."] = "Corpse marker off."
E["다른 주울 시체에도 작은 상자를 띄워요."] = "Small boxes on other lootable corpses too."
E["가장 가까운 시체 하나만 띄워요."] = "Only the nearest corpse."
E["시체 상자 높이 "] = "Corpse box height "
E["예: /물건 시체높이 -100  (더 작을수록 아래)"] = "e.g. /lspot looty -100  (smaller = lower)"
E["멀리서도 퀘스트 물건이 반짝여요. (처음엔 게임을 껐다 켜야 보일 수 있어요)"] = "Quest objects sparkle from afar. (The first time you may need to restart the game)"
E["반짝이를 끄고 테두리 강조로 돌렸어요. 게임을 껐다 켜야 완전히 돌아가요."] = "Sparkle off, back to border highlight. Restart the game for it to fully revert."
E["키 칩 보여요."] = "Key chip shown."
E["키 칩 숨겨요."] = "Key chip hidden."
E["줍기"] = "Loot"

----------------------------------------------------------------------
-- 설정 창 · 미니맵 단추
----------------------------------------------------------------------
E["퀘스트 물건 이름표 · 주울 시체 상자"] = "Quest object labels · loot boxes"
E["이름표"] = "Labels"
E["이름표 켜기"] = "Show labels"
E["퀘스트 물건만"] = "Quest objects only"
E["끄면 모든 물건 (퀘스트 아니면 회색)"] = "Off: all objects (non-quest in grey)"
E["진행도 숫자"] = "Progress numbers"
E["알약 오른쪽 \"3/8\""] = "\"3/8\" on the right of the label"
E["숨쉬는 빛"] = "Breathing glow"
E["퀘스트 물건이면 토끼 둘레 분홍 빛"] = "Pink glow around the bunny on quest objects"
E["모양"] = "Look"
E["크기"] = "Size"
E["높이"] = "Height"
E["가리키는 선"] = "Pointer line"
E["선 길이"] = "Line length"
E["주울 시체"] = "Lootable corpses"
E["반짝 상자 띄우기"] = "Show sparkle box"
E["다른 시체에도 작은 상자"] = "Small boxes on other corpses"
E["둥실둥실"] = "Bobbing"
E["상자 크기"] = "Box size"
E["상자 높이"] = "Box height"
E["멀리서"] = "From afar"
E["멀리서도 반짝이"] = "Sparkle from afar"
E["게임 반짝이로 (테두리 강조 대신)"] = "Game sparkle (instead of outline)"
E["미니맵 단추"] = "Minimap button"
E["점검"] = "Debug"
E["상자 미리 보기"] = "Preview box"
E["기본값으로"] = "Reset"
E["미리 보기 · 설정을 바꾸면 바로"] = "Preview · updates as you change settings"
E["낡은 보급품 상자"] = "Old Supply Crate"
E["르엘 UI 언어를 따라가요"] = "Follows Leel UI language"
E["Leel Spot 설정을 처음대로 돌릴까요?"] = "Reset Leel Spot settings to defaults?"
E["처음대로 돌렸어요."] = "Settings reset."
E["르엘"] = "Leel"
E["켜짐"] = "On"
E["꺼짐"] = "Off"
E["왼쪽 클릭"] = "Left-click"
E["오른쪽 클릭"] = "Right-click"
E["끄기"] = "Turn off"
E["켜기"] = "Turn on"
E["설정"] = "Settings"
E["설정은 르엘 허브에 있어요"] = "Settings are in the Leel hub"
