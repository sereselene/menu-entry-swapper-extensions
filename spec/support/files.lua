--[[
Finds and reads the plugin's modules, so specs can check every one.
]]

local lfs = require("lfs")

local Files = {}

Files.PLUGIN_FOLDER = "plugins/menu-entry-swapper-extensions/"

local function collect(folder, modulePaths)
    for name in lfs.dir(Files.PLUGIN_FOLDER .. folder) do
        local path = folder .. "/" .. name
        if name ~= "." and name ~= ".." then
            if lfs.attributes(Files.PLUGIN_FOLDER .. path, "mode") == "directory" then
                collect(path, modulePaths)
            else
                modulePaths[#modulePaths + 1] = string.match(path, "^(.+)%.lua$")
            end
        end
    end
end

---@return string[] modulePaths every module under src as require names it, such as "src/app"
function Files.SourceModules()
    local modulePaths = {}
    collect("src", modulePaths)
    table.sort(modulePaths)
    return modulePaths
end

---@param modulePath string
---@return string source
function Files.ReadModule(modulePath)
    local file = assert(io.open(Files.PLUGIN_FOLDER .. modulePath .. ".lua", "r"))
    local contents = file:read("a")
    file:close()
    return contents
end

return Files
