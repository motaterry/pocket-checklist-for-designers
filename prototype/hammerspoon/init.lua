-- Floating Pocket Checklist - Hammerspoon Prototype
-- This is a quick MVP implementation using Hammerspoon
-- Install Hammerspoon and place this file in ~/.hammerspoon/init.lua

local checklist = {}
local checklistWindow = nil
local checklistVisible = false
local checklistItems = {}
local currentProfile = "new_feature"

-- Default profiles (matching the Swift app)
local profiles = {
    new_feature = {
        name = "New Feature",
        keywords = {"tooltip", "empty state", "loading", "error", "aria", "tab order"},
        items = {
            {label = "states: empty, loading, error", checked = false},
            {label = "tooltip / inline help", checked = false},
            {label = "focus order + keyboard paths", checked = false}
        }
    },
    existing_feature = {
        name = "Existing Feature", 
        keywords = {"regression", "copy", "i18n", "overflow"},
        items = {
            {label = "check regressions in impacted views", checked = false},
            {label = "i18n/overflow (truncation, long strings)", checked = false}
        }
    },
    handoff = {
        name = "Handoff",
        keywords = {"empty state", "error state", "loading", "copy", "metrics"},
        items = {
            {label = "dev notes: states, copy, metrics, edge cases", checked = false},
            {label = "assets exported + naming ok", checked = false}
        }
    }
}

-- Initialize with default profile
checklistItems = profiles[currentProfile].items

-- Create the floating window
function createChecklistWindow()
    local screen = hs.screen.mainScreen()
    local screenFrame = screen:frame()
    
    -- Window dimensions
    local windowWidth = 300
    local windowHeight = 400
    local windowX = screenFrame.w - windowWidth - 20
    local windowY = screenFrame.h - windowHeight - 100
    
    checklistWindow = hs.canvas.new({
        x = windowX,
        y = windowY,
        w = windowWidth,
        h = windowHeight
    })
    
    -- Window properties
    checklistWindow:level(hs.canvas.windowLevels.floating)
    checklistWindow:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    checklistWindow:hasShadow(true)
    checklistWindow:backgroundColor({red = 0.95, green = 0.95, blue = 0.95, alpha = 0.95})
    
    -- Make it draggable
    checklistWindow:mouseCallback(function(canvas, message, id, x, y)
        if message == "mouseDown" then
            canvas:startDrag()
        end
    end)
    
    updateChecklistDisplay()
end

-- Update the visual display of the checklist
function updateChecklistDisplay()
    if not checklistWindow then return end
    
    local elements = {}
    local yOffset = 20
    
    -- Header
    table.insert(elements, {
        type = "text",
        text = "✓ Pocket Checklist",
        textSize = 16,
        textColor = {red = 0, green = 0.5, blue = 1, alpha = 1},
        frame = {x = 20, y = yOffset, w = 260, h = 30}
    })
    yOffset = yOffset + 40
    
    -- Profile selector (simplified)
    table.insert(elements, {
        type = "text",
        text = "Profile: " .. profiles[currentProfile].name,
        textSize = 12,
        textColor = {red = 0.3, green = 0.3, blue = 0.3, alpha = 1},
        frame = {x = 20, y = yOffset, w = 260, h = 20}
    })
    yOffset = yOffset + 30
    
    -- Checklist items
    for i, item in ipairs(checklistItems) do
        local checkmark = item.checked and "✓" or "○"
        local textColor = item.checked and {red = 0.5, green = 0.5, blue = 0.5, alpha = 1} or {red = 0, green = 0, blue = 0, alpha = 1}
        
        table.insert(elements, {
            type = "text",
            text = checkmark .. " " .. item.label,
            textSize = 11,
            textColor = textColor,
            frame = {x = 20, y = yOffset, w = 260, h = 20}
        })
        yOffset = yOffset + 25
    end
    
    -- Footer buttons
    yOffset = yOffset + 20
    table.insert(elements, {
        type = "text",
        text = "Clear All | Export | Import",
        textSize = 10,
        textColor = {red = 0.4, green = 0.4, blue = 0.4, alpha = 1},
        frame = {x = 20, y = yOffset, w = 260, h = 20}
    })
    
    checklistWindow:replaceElements(elements)
end

-- Toggle checklist visibility
function toggleChecklist()
    if checklistVisible then
        hideChecklist()
    else
        showChecklist()
    end
end

function showChecklist()
    if not checklistWindow then
        createChecklistWindow()
    end
    checklistWindow:show()
    checklistVisible = true
end

function hideChecklist()
    if checklistWindow then
        checklistWindow:hide()
    end
    checklistVisible = false
end

-- Toggle item checked state
function toggleItem(index)
    if checklistItems[index] then
        checklistItems[index].checked = not checklistItems[index].checked
        updateChecklistDisplay()
    end
end

-- Clear all checks
function clearAllChecks()
    for _, item in ipairs(checklistItems) do
        item.checked = false
    end
    updateChecklistDisplay()
end

-- Switch profile
function switchProfile(profileName)
    if profiles[profileName] then
        currentProfile = profileName
        checklistItems = profiles[profileName].items
        updateChecklistDisplay()
    end
end

-- Mouse click handler for toggling items
function handleClick(x, y)
    local itemHeight = 25
    local startY = 90 -- After header and profile
    local itemIndex = math.floor((y - startY) / itemHeight) + 1
    
    if itemIndex >= 1 and itemIndex <= #checklistItems then
        toggleItem(itemIndex)
    end
end

-- Set up mouse callbacks
function setupMouseCallbacks()
    if checklistWindow then
        checklistWindow:mouseCallback(function(canvas, message, id, x, y)
            if message == "mouseDown" then
                if y > 90 then -- Below header area
                    handleClick(x, y)
                else
                    canvas:startDrag() -- Drag window
                end
            end
        end)
    end
end

-- Keyboard shortcuts
hs.hotkey.bind({"alt", "cmd"}, "K", toggleChecklist)
hs.hotkey.bind({"alt", "cmd"}, "C", clearAllChecks)

-- Profile switching shortcuts
hs.hotkey.bind({"alt", "cmd"}, "1", function() switchProfile("new_feature") end)
hs.hotkey.bind({"alt", "cmd"}, "2", function() switchProfile("existing_feature") end)
hs.hotkey.bind({"alt", "cmd"}, "3", function() switchProfile("handoff") end)

-- Initialize
createChecklistWindow()
setupMouseCallbacks()

-- Print instructions
print("Floating Pocket Checklist - Hammerspoon Prototype")
print("Hotkeys:")
print("  ⌥⌘K - Toggle checklist")
print("  ⌥⌘C - Clear all checks")
print("  ⌥⌘1 - New Feature profile")
print("  ⌥⌘2 - Existing Feature profile") 
print("  ⌥⌘3 - Handoff profile")
print("Click items to toggle, drag header to move window")
