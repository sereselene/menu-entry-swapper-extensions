--[[
Runs client and PrettyUI calls in pcall, printing each distinct error once with the plugin's name.
]]

local PluginDetails = require("src/plugin")

local Safe = {}

local PREFIX = PluginDetails.NAME .. ": "

local printed = {}

local function finish(succeeded, ...)
    if succeeded then
        return ...
    end
    local message = tostring((...))
    if not printed[message] then
        printed[message] = true
        print(PREFIX .. message)
    end
end

---@param action function
---@param ... any
---@return any ... nothing when the action failed
function Safe.Call(action, ...)
    return finish(pcall(action, ...))
end

return Safe
