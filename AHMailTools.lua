local AHMailTools = CreateFrame("Frame", "AHMailToolsFrame", UIParent)
AHMailTools.activeType = nil
AHMailTools.timer = 0
AHMailTools.buttons = {}

-- Create the dock container
local dock = CreateFrame("Frame", "AHMailDock", MailFrame)
dock:SetWidth(90)
dock:SetHeight(125)

local SUBJECTS = {
    MONEY   = { key = "successful", color = "|cffffff00", label = "Money" },
    WON     = { key = "won",        color = "|cff1eff00", label = "Won" },
    CANCEL  = { key = "cancelled",  color = "|cff808080", label = "Cancel" },
    EXPIRED = { key = "expired",    color = "|cffff0000", label = "Expired" }
}

local function TakeNext()
    local numItems = GetInboxNumItems()
    for i = 1, numItems do
        local _, _, _, subject, money, _, _, hasItem = GetInboxHeaderInfo(i)
        if subject and AHMailTools.activeType then
            local sub = string.lower(subject)
            if string.find(sub, SUBJECTS[AHMailTools.activeType].key) then
                if money > 0 then TakeInboxMoney(i); return true
                elseif hasItem then TakeInboxItem(i); return true end
            end
        end
    end
    return false
end

AHMailTools:SetScript("OnUpdate", function()
    if AHMailTools.activeType and GetTime() > AHMailTools.timer then
        if not TakeNext() then AHMailTools.activeType = nil end
        AHMailTools.timer = GetTime() + 0.15
    end
end)

local function CreateAHButton(id, data)
    local btn = CreateFrame("Button", "AHBtn_"..id, dock, "UIPanelButtonTemplate")
    btn:SetWidth(82)
    btn:SetHeight(24)
    btn:SetText(data.color .. data.label)
    btn:SetScript("OnClick", function()
        AHMailTools.activeType = id
        AHMailTools.timer = GetTime()
    end)

    if pfUI and pfUI.api and pfUI.api.SkinButton then pfUI.api.SkinButton(btn) end
    return btn
end

local function RefreshDock()
    -- Use the explicit pfUI panel if it exists, otherwise fallback to standard
    local parent = (pfUI and pfUI.mailbox and pfUI.mailbox.panel) or MailFrame

    dock:SetParent(parent)
    dock:ClearAllPoints()

    -- Aligning to the TOPRIGHT corner of the parent frame
    -- X = 1 (1 pixel gap from the frame)
    -- Y = 0 (Flush with the top edge)
    dock:SetPoint("TOPLEFT", parent, "TOPRIGHT", 1, 0)

    if pfUI and pfUI.api and pfUI.api.CreateBackdrop then
        if not dock.backdrop then pfUI.api.CreateBackdrop(dock) end
    end

    if not AHMailTools.buttons["MONEY"] then
        AHMailTools.buttons["MONEY"]   = CreateAHButton("MONEY",   SUBJECTS.MONEY)
        AHMailTools.buttons["WON"]     = CreateAHButton("WON",     SUBJECTS.WON)
        AHMailTools.buttons["CANCEL"]  = CreateAHButton("CANCEL",  SUBJECTS.CANCEL)
        AHMailTools.buttons["EXPIRED"] = CreateAHButton("EXPIRED", SUBJECTS.EXPIRED)
    end

    local prev = nil
    for _, id in pairs({"MONEY", "WON", "CANCEL", "EXPIRED"}) do
        local b = AHMailTools.buttons[id]
        b:ClearAllPoints()
        if not prev then
            -- Initial padding from the top of the dock
            b:SetPoint("TOP", dock, "TOP", 0, -8)
        else
            b:SetPoint("TOP", prev, "BOTTOM", 0, -4)
        end
        b:Show()
        prev = b
    end
end

AHMailTools:RegisterEvent("MAIL_SHOW")
AHMailTools:SetScript("OnEvent", RefreshDock)
