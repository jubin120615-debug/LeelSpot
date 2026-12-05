-- Leel Spot / Options.lua
-- 단독판 설정 창 · 미니맵 단추 · 미니맵 나침반 목록
--   * 르엘 UI가 있으면: 설정은 르엘 허브의 Leel Spot 칸 (이 창 대신), 미니맵 단추도 르엘 UI가 맡아요
--   * 르엘 UI가 없으면: 이 창 + 르엘 단추(LeelLauncher)

local ADDON, ns = ...
local T = function(s) return ns.T(s) end
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\media\\"
local NUM = MEDIA .. "BarlowCondensed-ExtraBoldItalic.ttf"
local WHITE = "Interface\\Buttons\\WHITE8X8"

local PINK = { 0.949, 0.702, 0.761 }
local SOFT = { 1.0, 0.839, 0.878 }
local CREAM = { 0.965, 0.925, 0.910 }
local DIM = { 0.61, 0.56, 0.54 }
local PLATE = { 0.125, 0.094, 0.086, 0.94 }

local function API() return ns.API end
local function DB() return ns.API and ns.API.DB() end

local function Font(fs, size, flags)
    local L = _G.LeelUI
    -- 글씨 크기는 정수 · 그림자 없음 (작은 한글에 그림자가 붙으면 번져 보여요)
    fs:SetFont((L and L.FONT) or STANDARD_TEXT_FONT or "Fonts\\2002.TTF", math.floor(size + 0.5), flags or "")
    fs:SetShadowOffset(0, 0)
end
local function Slice(t, m) pcall(t.SetTextureSliceMargins, t, m, m, m, m) end

-- 둥근 사각형 (르엘 UI Widgets.lua RoundRect와 같은 방법): 원 그림 4조각 + 사각형 3개
--   square = "BOTTOM" 이면 아래 두 모서리는 각지게 (창 머리), "TOP" 이면 위를 각지게 (창 발)
local function RoundRect(parent, r, color, layer, sub, inset, square)
    layer, sub, inset = layer or "BACKGROUND", sub or 0, inset or 0
    local o = { tex = {} }
    local function add(t) o.tex[#o.tex + 1] = t; return t end
    local corners = {
        TOPLEFT = { 0, 0.5, 0, 0.5 }, TOPRIGHT = { 0.5, 1, 0, 0.5 },
        BOTTOMLEFT = { 0, 0.5, 0.5, 1 }, BOTTOMRIGHT = { 0.5, 1, 0.5, 1 },
    }
    for point, tc in pairs(corners) do
        local c = add(parent:CreateTexture(nil, layer, nil, sub))
        if square and point:find(square) then
            c:SetTexture(WHITE)
        else
            c:SetTexture(MEDIA .. "circle"); c:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
        end
        c:SetSize(r, r)
        c:SetPoint(point, parent, point, point:find("LEFT") and inset or -inset, point:find("TOP") and -inset or inset)
    end
    local mid = add(parent:CreateTexture(nil, layer, nil, sub))
    mid:SetTexture(WHITE)
    mid:SetPoint("TOPLEFT", inset + r, -inset)
    mid:SetPoint("BOTTOMRIGHT", -inset - r, inset)
    local left = add(parent:CreateTexture(nil, layer, nil, sub))
    left:SetTexture(WHITE)
    left:SetPoint("TOPLEFT", inset, -inset - r)
    left:SetPoint("BOTTOMRIGHT", parent, "BOTTOMLEFT", inset + r, inset + r)
    local right = add(parent:CreateTexture(nil, layer, nil, sub))
    right:SetTexture(WHITE)
    right:SetPoint("TOPRIGHT", -inset, -inset - r)
    right:SetPoint("BOTTOMLEFT", parent, "BOTTOMRIGHT", -inset - r, inset + r)
    function o:SetColor(c, a)
        for _, t in ipairs(self.tex) do t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1) end
    end
    if color then o:SetColor(color) end
    return o
end
local RADIUS = 18   -- 창 모서리

local function LeelUIOn()
    local LL = LibStub and LibStub("LeelLauncher-1.0", true)
    if LL and LL.LeelUILoaded then return LL.LeelUILoaded() end
    return _G.LeelUI ~= nil
end

----------------------------------------------------------------------
-- 번역되는 글자들: 언어를 바꾸면 한 번에 다시 써요
----------------------------------------------------------------------
local texts = {}
local function Tx(fs, ko)
    texts[#texts + 1] = { fs, ko }
    fs:SetText(T(ko))
    return fs
end
local function RetextAll()
    for _, t in ipairs(texts) do t[1]:SetText(T(t[2])) end
end

local win
local refreshers = {}
local function RefreshAll()
    for _, fn in ipairs(refreshers) do pcall(fn) end
end

----------------------------------------------------------------------
-- 작은 부품: 켜기/끄기 스위치 · 밀대 · 알약 단추
----------------------------------------------------------------------
local COL_W = 290

local function Toggle(parent, y, ko, hint, get, set, enabled)
    local h = hint and 46 or 32
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(COL_W, h)
    b:SetPoint("TOPLEFT", 0, y)
    local line = b:CreateTexture(nil, "BACKGROUND")
    line:SetColorTexture(1, 1, 1, 0.05); line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT")

    b.label = b:CreateFontString(nil, "OVERLAY"); Font(b.label, 14)
    b.label:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
    b.label:SetPoint("TOPLEFT", 2, hint and -6 or -8)
    Tx(b.label, ko)
    if hint then
        b.hint = b:CreateFontString(nil, "OVERLAY"); Font(b.hint, 12)
        b.hint:SetTextColor(DIM[1], DIM[2], DIM[3])
        b.hint:SetPoint("TOPLEFT", b.label, "BOTTOMLEFT", 0, -3)
        b.hint:SetWidth(COL_W - 50); b.hint:SetJustifyH("LEFT"); b.hint:SetWordWrap(false)
        Tx(b.hint, hint)
    end

    local tr = CreateFrame("Frame", nil, b)
    tr:SetSize(34, 18); tr:SetPoint("RIGHT", -2, 0)
    tr.bg = tr:CreateTexture(nil, "ARTWORK")
    tr.bg:SetTexture(MEDIA .. "pill22"); Slice(tr.bg, 9); tr.bg:SetAllPoints()
    tr.knob = tr:CreateTexture(nil, "OVERLAY")
    tr.knob:SetTexture(MEDIA .. "circle"); tr.knob:SetSize(14, 14)

    local function Paint()
        local on = get() and true or false
        local en = (enabled == nil) or enabled()
        tr.knob:ClearAllPoints()
        if on then
            tr.bg:SetVertexColor(PINK[1], PINK[2], PINK[3], 1)
            tr.knob:SetVertexColor(0.165, 0.106, 0.125, 1)
            tr.knob:SetPoint("RIGHT", -2, 0)
        else
            tr.bg:SetVertexColor(0.227, 0.176, 0.192, 1)
            tr.knob:SetVertexColor(DIM[1], DIM[2], DIM[3], 1)
            tr.knob:SetPoint("LEFT", 2, 0)
        end
        b:SetAlpha(en and 1 or 0.4)
        b:EnableMouse(en and true or false)
    end
    b:SetScript("OnClick", function()
        set(not get())
        PlaySound(SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or 856)
        RefreshAll()
    end)
    b:SetScript("OnEnter", function() line:SetColorTexture(PINK[1], PINK[2], PINK[3], 0.25) end)
    b:SetScript("OnLeave", function() line:SetColorTexture(1, 1, 1, 0.05) end)
    refreshers[#refreshers + 1] = Paint
    return b, h
end

local function Slider(parent, y, ko, lo, hi, step, fmt, get, set, child, enabled)
    local h = 32
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(COL_W, h); f:SetPoint("TOPLEFT", 0, y)
    local line = f:CreateTexture(nil, "BACKGROUND")
    line:SetColorTexture(1, 1, 1, 0.05); line:SetHeight(1)
    line:SetPoint("BOTTOMLEFT"); line:SetPoint("BOTTOMRIGHT")
    f.label = f:CreateFontString(nil, "OVERLAY"); Font(f.label, 14)
    f.label:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
    f.label:SetPoint("LEFT", child and 16 or 2, 0)
    Tx(f.label, ko)

    f.val = f:CreateFontString(nil, "OVERLAY")
    f.val:SetFont(NUM, 16, ""); f.val:SetTextColor(SOFT[1], SOFT[2], SOFT[3])
    f.val:SetPoint("RIGHT", -2, 0); f.val:SetWidth(42); f.val:SetJustifyH("RIGHT")

    local s = CreateFrame("Slider", nil, f)
    s:SetOrientation("HORIZONTAL")
    s:SetSize(112, 16); s:SetPoint("RIGHT", f.val, "LEFT", -8, 0)
    s:SetMinMaxValues(lo, hi); s:SetValueStep(step)
    if s.SetObeyStepOnDrag then s:SetObeyStepOnDrag(true) end
    s:EnableMouseWheel(true)
    local track = s:CreateTexture(nil, "BACKGROUND")
    track:SetColorTexture(0.227, 0.176, 0.192, 1); track:SetHeight(4)
    track:SetPoint("LEFT"); track:SetPoint("RIGHT")
    local fill = s:CreateTexture(nil, "ARTWORK")
    fill:SetColorTexture(PINK[1], PINK[2], PINK[3], 1); fill:SetHeight(4)
    fill:SetPoint("LEFT")
    s:SetThumbTexture(MEDIA .. "circle")
    local th = s:GetThumbTexture()
    th:SetSize(14, 14); th:SetVertexColor(SOFT[1], SOFT[2], SOFT[3], 1)

    local quiet = false
    local function Show(v)
        f.val:SetText(fmt and string.format(fmt, v) or tostring(v))
        local w = s:GetWidth() * ((v - lo) / (hi - lo))
        fill:SetWidth(math.max(1, w))
    end
    s:SetScript("OnValueChanged", function(_, v)
        v = math.floor(v / step + 0.5) * step
        Show(v)
        if not quiet then set(v); if win and win.Preview then win.Preview() end end
    end)
    s:SetScript("OnMouseWheel", function(self, d)
        self:SetValue(math.max(lo, math.min(hi, self:GetValue() + d * step)))
    end)
    refreshers[#refreshers + 1] = function()
        quiet = true
        local v = get()
        s:SetValue(v); Show(v)
        quiet = false
        local en = (enabled == nil) or enabled()
        f:SetAlpha(en and 1 or 0.4)
        s:EnableMouse(en and true or false)
    end
    return f, h
end

local function PillButton(parent, ko, primary, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetHeight(26)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetTexture(MEDIA .. "pill22"); Slice(b.bg, 9); b.bg:SetAllPoints()
    b.text = b:CreateFontString(nil, "OVERLAY"); Font(b.text, 13)
    b.text:SetPoint("CENTER")
    local function Paint(hover)
        if primary then
            b.bg:SetVertexColor(PINK[1], PINK[2], PINK[3], hover and 1 or 0.92)
            b.text:SetTextColor(0.165, 0.106, 0.125)
        else
            b.bg:SetVertexColor(0.227, 0.176, 0.192, hover and 1 or 0.85)
            b.text:SetTextColor(CREAM[1], CREAM[2], CREAM[3])
        end
    end
    Paint(false)
    Tx(b.text, ko)
    b.Fit = function() b:SetWidth(b.text:GetStringWidth() + 28) end
    b:SetScript("OnEnter", function() Paint(true) end)
    b:SetScript("OnLeave", function() Paint(false) end)
    b:SetScript("OnClick", onClick)
    return b
end

local function Header(parent, y, ko)
    local fs = parent:CreateFontString(nil, "OVERLAY"); Font(fs, 13, "")
    fs:SetTextColor(PINK[1], PINK[2], PINK[3])
    fs:SetPoint("TOPLEFT", 2, y - 4)
    Tx(fs, ko)
    return 22
end

----------------------------------------------------------------------
-- 미리 보기: 게임 속 이름표 · 상자와 같은 그림으로
----------------------------------------------------------------------
local function BuildPreview(w)
    -- 둥근 카드: 하늘 + 아래 풀밭 (두 색)
    local pv = CreateFrame("Frame", nil, w)
    pv:SetPoint("TOPLEFT", 14, -60); pv:SetPoint("TOPRIGHT", -14, -60)
    pv:SetHeight(104)
    -- 배경: 분홍 노을 언덕 (A안) · 1024×256 그림의 위쪽 174줄에 모서리까지 둥글게 그려 둠
    local art = pv:CreateTexture(nil, "BACKGROUND")
    art:SetTexture(MEDIA .. "preview_bg"); art:SetTexCoord(0, 1, 0, 174 / 256); art:SetAllPoints()
    -- 그림(알약 · 선 · 상자)은 배경보다 위 층에 (프레임 층을 직접 정해요)
    local base = pv:GetFrameLevel()
    local fx = CreateFrame("Frame", nil, pv)
    fx:SetFrameLevel(base + 3); fx:SetAllPoints()

    -- 이름표 알약
    local holder = CreateFrame("Frame", nil, pv)
    holder:SetSize(10, 10); holder:SetPoint("BOTTOM", pv, "BOTTOM", -60, 14)   -- 물건 자리 (선 끝)
    local pill = CreateFrame("Frame", nil, pv)
    pill:SetFrameLevel(base + 4)
    pill:SetHeight(30)
    local bg = pill:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture(MEDIA .. "pill22"); Slice(bg, 11); bg:SetAllPoints()
    bg:SetVertexColor(PLATE[1], PLATE[2], PLATE[3], PLATE[4])
    local rim = pill:CreateTexture(nil, "BORDER")
    rim:SetTexture(MEDIA .. "pill22rim"); Slice(rim, 11); rim:SetAllPoints()
    rim:SetVertexColor(PINK[1], PINK[2], PINK[3], 0.85)
    local halo = pill:CreateTexture(nil, "BACKGROUND", nil, -2)
    -- 게임에선 더하기(ADD) 빛이지만, 미리 보기 하늘에선 하얗게 떠서 그냥 분홍 빛으로
    halo:SetTexture(MEDIA .. "glow"); halo:SetSize(46, 46)
    halo:SetVertexColor(PINK[1], PINK[2], PINK[3], 0.5)
    local icon = pill:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(MEDIA .. "bunny"); icon:SetSize(26, 26); icon:SetPoint("LEFT", 2, 0)
    halo:SetPoint("CENTER", icon, "CENTER")
    local name = pill:CreateFontString(nil, "OVERLAY"); Font(name, 13)
    name:SetTextColor(CREAM[1], CREAM[2], CREAM[3]); name:SetPoint("LEFT", icon, "RIGHT", 6, 0)
    Tx(name, "낡은 보급품 상자")
    local prog = pill:CreateFontString(nil, "OVERLAY")
    prog:SetFont(NUM, 15, ""); prog:SetTextColor(SOFT[1], SOFT[2], SOFT[3])
    prog:SetPoint("LEFT", name, "RIGHT", 6, 0); prog:SetText("3/8")
    local stem = fx:CreateTexture(nil, "ARTWORK")
    stem:SetColorTexture(PINK[1], PINK[2], PINK[3], 0.8); stem:SetWidth(2)
    local dot = fx:CreateTexture(nil, "OVERLAY")
    dot:SetTexture(MEDIA .. "circle"); dot:SetSize(8, 8)
    dot:SetVertexColor(PINK[1], PINK[2], PINK[3], 1); dot:SetPoint("CENTER", holder, "CENTER")
    local ag = halo:CreateAnimationGroup(); ag:SetLooping("BOUNCE")
    local a1 = ag:CreateAnimation("Alpha"); a1:SetFromAlpha(0.4); a1:SetToAlpha(1); a1:SetDuration(0.8)

    -- 주울 시체 상자
    local box = CreateFrame("Frame", nil, pv)
    box:SetFrameLevel(base + 4)
    box:SetSize(28, 28); box:SetPoint("CENTER", pv, "BOTTOMRIGHT", -170, 28)
    local bglow = box:CreateTexture(nil, "BACKGROUND")
    bglow:SetTexture(MEDIA .. "circle"); bglow:SetPoint("CENTER"); bglow:SetSize(36, 36)
    bglow:SetVertexColor(PINK[1], PINK[2], PINK[3], 0.3)
    local btex = box:CreateTexture(nil, "ARTWORK")
    btex:SetTexture(MEDIA .. "loot_box"); btex:SetAllPoints()
    local bob = btex:CreateAnimationGroup(); bob:SetLooping("BOUNCE")
    local bt = bob:CreateAnimation("Translation"); bt:SetOffset(0, 3); bt:SetDuration(0.7)
    local mini = fx:CreateTexture(nil, "ARTWORK")
    mini:SetTexture(MEDIA .. "loot_box"); mini:SetSize(16, 16); mini:SetAlpha(0.6)
    mini:SetPoint("CENTER", pv, "BOTTOMRIGHT", -95, 20)

    local cap = fx:CreateFontString(nil, "OVERLAY"); Font(cap, 11)
    cap:SetTextColor(1, 1, 1, 0.65); cap:SetPoint("TOPRIGHT", -10, -7)
    Tx(cap, "미리 보기 · 설정을 바꾸면 바로")

    return function()
        local db = DB(); if not db then return end
        local on = db.on ~= false
        -- 크기: 미리 보기 칸을 넘지 않게 조금만 따라가요
        local sc = math.max(0.7, math.min(1.2, db.size or 1))
        pill:SetScale(sc)
        local showProg = db.prog ~= false
        prog:SetShown(showProg)
        local nw = name:GetStringWidth() or 100
        local okP, pw = pcall(function() return prog:GetUnboundedStringWidth() + 0 end)
        if not okP or type(pw) ~= "number" or pw < 18 then pw = 26 end
        local okN, nw2 = pcall(function() return name:GetUnboundedStringWidth() + 0 end)
        if okN and type(nw2) == "number" and nw2 > nw then nw = nw2 end
        pill:SetWidth(2 + 26 + 6 + nw + (showProg and (6 + pw) or 0) + 16)
        local L = db.stem or 34
        local len = (L > 0) and math.max(8, math.min(30, L * 0.6)) or 0
        pill:ClearAllPoints()
        pill:SetPoint("BOTTOM", holder, "CENTER", 0, (len + 4 + math.max(-6, math.min(8, (db.y or 0) * 0.2))) / sc)
        stem:ClearAllPoints()
        stem:SetPoint("BOTTOM", holder, "CENTER", 0, 0)
        stem:SetHeight(math.max(1, len))
        stem:SetShown(len > 0); dot:SetShown(len > 0)
        if db.halo ~= false then halo:Show(); ag:Play() else halo:Hide(); ag:Stop() end
        pill:SetAlpha(on and 1 or 0.3); stem:SetAlpha(on and 1 or 0.3); dot:SetAlpha(on and 1 or 0.3)

        local loot = on and db.loot ~= false
        box:SetShown(loot)
        box:SetScale(math.max(0.7, math.min(1.4, db.lootSize or 1)))
        if loot and db.lootBob ~= false then bob:Play() else bob:Stop() end
        mini:SetShown(loot and db.lootMulti ~= false)
    end
end

----------------------------------------------------------------------
-- 또렷하게: 창 한 칸 = 화면 픽셀 정수 개가 되게 크기를 맞추고, 자리도 픽셀에 맞춰요
--   (UI 크기가 0.64처럼 애매하면 1칸 = 1.2픽셀이 돼서 글씨 가장자리가 번져요)
----------------------------------------------------------------------
local function PixelScale()
    local ok, _, ph = pcall(GetPhysicalScreenSize)
    if not ok or not ph or ph <= 0 then return 1 end
    local parent = UIParent:GetEffectiveScale()
    local cur = (ph / 768) * parent          -- 지금 1칸이 몇 픽셀인지
    if cur <= 0 then return 1 end
    local want = math.max(1, math.floor(cur + 0.5))
    return want / cur
end

local function SnapToPixels(f)
    local l, t = f:GetLeft(), f:GetTop()
    if not (l and t) then return end
    local ok, _, ph = pcall(GetPhysicalScreenSize)
    local px = (ok and ph and ph > 0) and ((ph / 768) * f:GetEffectiveScale()) or 1   -- 1칸 = px 픽셀
    l = math.floor(l * px + 0.5) / px
    t = math.floor(t * px + 0.5) / px
    f:ClearAllPoints()
    f:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", l, t)   -- GetLeft와 같은 단위(이 창의 칸)
end

----------------------------------------------------------------------
-- 설정 창
----------------------------------------------------------------------
local function Build()
    local W, H = 640, 588
    local w = CreateFrame("Frame", "LeelSpotOptions", UIParent)
    w:SetSize(W, H)
    w:SetPoint("CENTER", 0, 40)
    w:SetFrameStrata("HIGH")
    w:SetClampedToScreen(true)
    w:SetMovable(true); w:EnableMouse(true)
    -- 둥근 판: 바깥 1px = 분홍 테두리, 안 = 바탕 (르엘 UI RoundPlate와 같은 모양)
    RoundRect(w, RADIUS, { PINK[1], PINK[2], PINK[3], 0.55 }, "BACKGROUND", 0, 0)
    RoundRect(w, RADIUS - 1, { 0.106, 0.078, 0.086, 0.97 }, "BACKGROUND", 1, 1)
    w:Hide()
    tinsert(UISpecialFrames, "LeelSpotOptions")

    -- 머리 (끌어서 옮기기)
    local head = CreateFrame("Frame", nil, w)
    head:SetPoint("TOPLEFT", 1, -1); head:SetPoint("TOPRIGHT", -1, -1); head:SetHeight(55)
    head:EnableMouse(true); head:RegisterForDrag("LeftButton")
    head:SetScript("OnDragStart", function() w:StartMoving() end)
    head:SetScript("OnDragStop", function() w:StopMovingOrSizing(); SnapToPixels(w) end)
    RoundRect(head, RADIUS - 1, { 0.149, 0.110, 0.125, 1 }, "BACKGROUND", 2, 0, "BOTTOM")
    local ic = head:CreateTexture(nil, "ARTWORK")
    ic:SetTexture(MEDIA .. "icon"); ic:SetSize(34, 34); ic:SetPoint("LEFT", 12, 0)
    local title = head:CreateFontString(nil, "OVERLAY"); Font(title, 18)
    title:SetTextColor(PINK[1], PINK[2], PINK[3]); title:SetPoint("TOPLEFT", ic, "TOPRIGHT", 10, -1)
    title:SetText("Leel Spot")
    local sub = head:CreateFontString(nil, "OVERLAY"); Font(sub, 12)
    sub:SetTextColor(DIM[1], DIM[2], DIM[3]); sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
    Tx(sub, "퀘스트 물건 이름표 · 주울 시체 상자")

    -- 닫기: 르엘 색 동그라미 + 가는 X (블리자드 빨간 단추 대신)
    local close = CreateFrame("Button", nil, head)
    close:SetSize(22, 22); close:SetPoint("RIGHT", -12, 0)
    local cbg = close:CreateTexture(nil, "BACKGROUND")
    cbg:SetTexture(MEDIA .. "circle"); cbg:SetAllPoints()
    cbg:SetVertexColor(0.227, 0.176, 0.192, 1)
    local bars = {}
    for i, rot in ipairs({ 45, -45 }) do
        local t = close:CreateTexture(nil, "ARTWORK")
        t:SetColorTexture(1, 1, 1, 1); t:SetSize(10, 1.6); t:SetPoint("CENTER")
        pcall(t.SetRotation, t, math.rad(rot))
        t:SetVertexColor(CREAM[1], CREAM[2], CREAM[3], 0.85)
        bars[i] = t
    end
    close:SetScript("OnEnter", function()
        cbg:SetVertexColor(PINK[1], PINK[2], PINK[3], 1)
        for _, t in ipairs(bars) do t:SetVertexColor(0.165, 0.106, 0.125, 1) end
    end)
    close:SetScript("OnLeave", function()
        cbg:SetVertexColor(0.227, 0.176, 0.192, 1)
        for _, t in ipairs(bars) do t:SetVertexColor(CREAM[1], CREAM[2], CREAM[3], 0.85) end
    end)
    close:SetScript("OnClick", function() w:Hide() end)

    -- 언어: 한국어 · English (르엘 UI가 있으면 르엘 UI를 따라가요)
    local seg = CreateFrame("Frame", nil, head)
    seg:SetSize(150, 22); seg:SetPoint("RIGHT", close, "LEFT", -10, 0)
    local sbg = seg:CreateTexture(nil, "BACKGROUND")
    sbg:SetTexture(MEDIA .. "pill22"); Slice(sbg, 9); sbg:SetAllPoints()
    sbg:SetVertexColor(0.078, 0.059, 0.067, 1)
    local langBtns = {}
    for i, def in ipairs({ { "ko", "한국어" }, { "en", "English" } }) do
        local b = CreateFrame("Button", nil, seg)
        b:SetSize(73, 18); b:SetPoint("LEFT", 2 + (i - 1) * 73, 0)
        b.bg = b:CreateTexture(nil, "ARTWORK")
        b.bg:SetTexture(MEDIA .. "pill22"); Slice(b.bg, 9); b.bg:SetAllPoints()
        b.text = b:CreateFontString(nil, "OVERLAY"); Font(b.text, 12); b.text:SetPoint("CENTER")
        b.text:SetText(def[2])   -- 언어 이름은 늘 그 언어로
        b:SetScript("OnClick", function()
            local db = DB(); if not db then return end
            db.lang = def[1]
            RetextAll(); RefreshAll()
            local LL = LibStub and LibStub("LeelLauncher-1.0", true)
            if LL then LL:Update() end
        end)
        langBtns[i] = { b, def[1] }
    end
    local follow = head:CreateFontString(nil, "OVERLAY"); Font(follow, 11)
    follow:SetTextColor(DIM[1], DIM[2], DIM[3]); follow:SetPoint("RIGHT", close, "LEFT", -8, 0)
    Tx(follow, "르엘 UI 언어를 따라가요")
    refreshers[#refreshers + 1] = function()
        local fromLeel = ns.LangFromLeelUI()
        seg:SetShown(not fromLeel); follow:SetShown(fromLeel)
        local cur = ns.Lang()
        for _, lb in ipairs(langBtns) do
            local on = lb[2] == cur
            lb[1].bg:SetShown(on)
            lb[1].bg:SetVertexColor(PINK[1], PINK[2], PINK[3], 1)
            if on then lb[1].text:SetTextColor(0.165, 0.106, 0.125) else lb[1].text:SetTextColor(DIM[1], DIM[2], DIM[3]) end
        end
    end

    w.Preview = BuildPreview(w)
    refreshers[#refreshers + 1] = w.Preview

    -- 두 칸
    local top = -60 - 104 - 12
    local left = CreateFrame("Frame", nil, w)
    left:SetPoint("TOPLEFT", 18, top); left:SetSize(COL_W, 400)
    local right = CreateFrame("Frame", nil, w)
    right:SetPoint("TOPLEFT", 18 + COL_W + 28, top); right:SetSize(COL_W, 400)
    local divider = w:CreateTexture(nil, "BORDER")
    divider:SetColorTexture(1, 1, 1, 0.06); divider:SetWidth(1)
    divider:SetPoint("TOP", w, "TOPLEFT", 18 + COL_W + 14, top)
    divider:SetHeight(340)

    local api = API()
    local function D() return DB() or {} end
    local function Set(k, v) local db = DB(); if db then db[k] = v; api.Refresh() end end
    local function OnOn() return D().on ~= false end

    -- 왼쪽: 이름표 · 멀리서 / 오른쪽: 모양 · 주울 시체 (두 칸 길이를 맞춰요)
    local y = 0
    y = y - Header(left, y, "이름표")
    local _, h
    _, h = Toggle(left, y, "이름표 켜기", nil, function() return D().on ~= false end, function(v) api.SetOn(v) end); y = y - h
    _, h = Toggle(left, y, "퀘스트 물건만", "끄면 모든 물건 (퀘스트 아니면 회색)", function() return not D().all end, function(v) Set("all", not v) end, OnOn); y = y - h
    _, h = Toggle(left, y, "진행도 숫자", "알약 오른쪽 \"3/8\"", function() return D().prog ~= false end, function(v) Set("prog", v and true or false) end, OnOn); y = y - h
    _, h = Toggle(left, y, "숨쉬는 빛", "퀘스트 물건이면 토끼 둘레 분홍 빛", function() return D().halo ~= false end, function(v) Set("halo", v and true or false) end, OnOn); y = y - h
    y = y - 12
    y = y - Header(left, y, "멀리서")
    _, h = Toggle(left, y, "멀리서도 반짝이", "게임 반짝이로 (테두리 강조 대신)", function() return D().sparkle ~= false end, function(v) api.Sparkle(v) end); y = y - h
    _, h = Toggle(left, y, "미니맵 단추", nil, function() return D().button ~= false end, function(v)
        local db = DB(); if not db then return end
        db.button = v and true or false
        local LL = LibStub and LibStub("LeelLauncher-1.0", true)
        if LL then LL:Update() end
    end, function() return not LeelUIOn() end); y = y - h


    -- 오른쪽: 모양
    y = 0
    y = y - Header(right, y, "모양")
    _, h = Slider(right, y, "크기", 60, 200, 10, "%d%%", function() return math.floor((D().size or 1) * 100 + 0.5) end, function(v) Set("size", v / 100) end, false, OnOn); y = y - h
    _, h = Slider(right, y, "높이", -40, 80, 5, "%d", function() return D().y or 0 end, function(v) Set("y", v) end, false, OnOn); y = y - h
    _, h = Toggle(right, y, "가리키는 선", nil, function() return (D().stem or 34) > 0 end, function(v)
        local db = DB(); if not db then return end
        if v then db.stem = db.stemLen or 34
        else db.stemLen = (db.stem or 34) > 0 and db.stem or db.stemLen; db.stem = 0 end
        api.Refresh()
    end, OnOn); y = y - h
    _, h = Slider(right, y, "선 길이", 10, 150, 2, "%d", function()
        local n = D().stem or 34; return n > 0 and n or (D().stemLen or 34)
    end, function(v)
        local db = DB(); if not db then return end
        if (db.stem or 34) > 0 then db.stem = v else db.stemLen = v end
        api.Refresh()
    end, true, function() return OnOn() and (D().stem or 34) > 0 end); y = y - h
    y = y - 12
    y = y - Header(right, y, "주울 시체")
    local function LootOn() return OnOn() and D().loot ~= false end
    _, h = Toggle(right, y, "반짝 상자 띄우기", nil, function() return D().loot ~= false end, function(v) Set("loot", v and true or false) end, OnOn); y = y - h
    _, h = Toggle(right, y, "다른 시체에도 작은 상자", nil, function() return D().lootMulti ~= false end, function(v) Set("lootMulti", v and true or false) end, LootOn); y = y - h
    _, h = Toggle(right, y, "둥실둥실", nil, function() return D().lootBob ~= false end, function(v) Set("lootBob", v and true or false) end, LootOn); y = y - h
    _, h = Slider(right, y, "상자 크기", 60, 200, 10, "%d%%", function() return math.floor((D().lootSize or 1) * 100 + 0.5) end, function(v) Set("lootSize", v / 100) end, false, LootOn); y = y - h
    _, h = Slider(right, y, "상자 높이", -300, 100, 5, "%d", function() return D().lootY or -70 end, function(v) Set("lootY", v) end, false, LootOn); y = y - h

    -- 아래 단추
    local foot = CreateFrame("Frame", nil, w)
    foot:SetPoint("BOTTOMLEFT", 1, 1); foot:SetPoint("BOTTOMRIGHT", -1, 1); foot:SetHeight(44)
    RoundRect(foot, RADIUS - 1, { 0.129, 0.102, 0.114, 1 }, "BACKGROUND", 2, 0, "TOP")
    local b1 = PillButton(foot, "점검", true, function() api.Debug() end)
    b1:SetPoint("LEFT", 16, 0)
    local b2 = PillButton(foot, "상자 미리 보기", false, function() api.Preview(5) end)
    b2:SetPoint("LEFT", b1, "RIGHT", 8, 0)
    local b3 = PillButton(foot, "기본값으로", false, function() StaticPopup_Show("LEELSPOT_RESET") end)
    b3:SetPoint("RIGHT", -16, 0)
    refreshers[#refreshers + 1] = function() b1.Fit(); b2.Fit(); b3.Fit() end

    w:SetScript("OnShow", function()
        w:SetScale(PixelScale())
        SnapToPixels(w)
        RefreshAll()
    end)
    w:RegisterEvent("UI_SCALE_CHANGED"); w:RegisterEvent("DISPLAY_SIZE_CHANGED")
    w:SetScript("OnEvent", function() if w:IsShown() then w:SetScale(PixelScale()); SnapToPixels(w) end end)
    return w
end

StaticPopupDialogs["LEELSPOT_RESET"] = {
    text = "Leel Spot 설정을 처음대로 돌릴까요?",
    button1 = YES, button2 = NO,
    OnShow = function(self)
        local t = self.text or self.Text
        if t and t.SetText then t:SetText(T("Leel Spot 설정을 처음대로 돌릴까요?")) end
    end,
    OnAccept = function()
        local db = DB(); if not db then return end
        local keep = { lang = db.lang, minimap = db.minimap, v2 = db.v2 }
        for k in pairs(db) do db[k] = nil end
        for k, v in pairs(keep) do db[k] = v end
        for k, v in pairs(ns.DEFAULTS) do db[k] = v end
        db.button = true
        API().Sparkle(true)
        API().Refresh()
        local LL = LibStub and LibStub("LeelLauncher-1.0", true)
        if LL then LL:Update() end
        RefreshAll()
        print("|cfff2b3c2[Leel Spot]|r " .. T("처음대로 돌렸어요."))
    end,
    timeout = 0, whileDead = true, hideOnEscape = true, preferredIndex = 3,
}

-- 설정 열기: 르엘 UI가 있으면 르엘 허브의 Leel Spot 칸
function ns.OpenOptions()
    local L = _G.LeelUI
    if LeelUIOn() and L and L.ToggleHub then
        local ok = pcall(L.ToggleHub, L, "LeelSpot")
        if ok then return end
    end
    if not win then win = Build() end
    win:SetShown(not win:IsShown())
end

----------------------------------------------------------------------
-- 미니맵 단추 · 나침반 목록
----------------------------------------------------------------------
local function ToggleOn()
    local db = DB(); if not db then return end
    API().SetOn(db.on == false)
    if win and win:IsShown() then RefreshAll() end
    local LL = LibStub and LibStub("LeelLauncher-1.0", true)
    if LL then LL:Update() end
end

function ns.OnReady()
    local db = DB(); if not db then return end
    local LL = LibStub and LibStub("LeelLauncher-1.0", true)
    if not LL then return end
    LL:Register({
        id = "LeelSpot", title = "Leel Spot",
        icon = MEDIA .. "icon", groupIcon = MEDIA .. "leel", circle = MEDIA .. "circle", pill = MEDIA .. "pill22",
        db = db.minimap,
        T = ns.T,
        desc = function() return T("퀘스트 물건 이름표 · 주울 시체 상자") end,
        state = function() local d = DB(); return d and d.on ~= false end,
        wantButton = function() local d = DB(); return d and d.button ~= false end,
        tipLeft = function() local d = DB(); return (d and d.on ~= false) and T("끄기") or T("켜기") end,
        tipRight = function() return T("설정") end,
        onLeft = ToggleOn,
        onRight = ns.OpenOptions,
    })
end
