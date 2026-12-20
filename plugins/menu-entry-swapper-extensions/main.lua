--[[
Starts Menu Entry Swapper Extensions when the plugin loads, and stops it when the plugin unloads.
]]

local App = require("src/app")

App.Start()

function PluginShutdown()
    App.Shutdown()
end

return {}
