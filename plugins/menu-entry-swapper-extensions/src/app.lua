--[[
Starts and stops the plugin, saying so when PrettyUI is missing.
]]

local Safe = require("src/core/safe")

local App = {}

local function requirePrettyUi()
    if prettyui == nil then
        error("needs PrettyUI enabled", 0)
    end
end

function App.Start()
    Safe.Call(requirePrettyUi)
end

function App.Shutdown() end

return App
