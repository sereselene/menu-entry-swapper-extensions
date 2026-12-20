local Files = require("spec/support/files")

local FOLDER_RANKS = { ui = 2, swapper = 3, core = 4, data = 5 }
local ROOT_FILE_RANKS = { ["src/app"] = 1, ["src/plugin"] = 6, ["src/state"] = 6 }

local function rankOf(modulePath)
    local folder = string.match(modulePath, "^src/([^/]+)/")
    if folder ~= nil then
        return FOLDER_RANKS[folder]
    end
    return ROOT_FILE_RANKS[modulePath]
end

local function upstreamRequires(modulePath, source)
    local found = {}
    for target in string.gmatch(source, 'require%(%s*"(src/[^"]+)"%s*%)') do
        local targetRank = rankOf(target)
        if targetRank == nil or targetRank < rankOf(modulePath) then
            found[#found + 1] = modulePath .. " uses " .. target
        end
    end
    return found
end

describe("folder rule", function()
    it("finds source files to check", function()
        assert.is_true(#Files.SourceModules() > 0)
    end)

    it("puts every file in a known folder", function()
        local unplaced = {}
        for _, modulePath in ipairs(Files.SourceModules()) do
            if rankOf(modulePath) == nil then
                unplaced[#unplaced + 1] = modulePath
            end
        end
        assert.are.same({}, unplaced)
    end)

    it("never uses anything upstream", function()
        for _, modulePath in ipairs(Files.SourceModules()) do
            assert.are.same({}, upstreamRequires(modulePath, Files.ReadModule(modulePath)))
        end
    end)

    it("allows the ui to use core", function()
        assert.are.same(
            {},
            upstreamRequires("src/ui/settings_page", 'local Safe = require("src/core/safe")')
        )
    end)

    it("catches core using the ui", function()
        assert.are.same(
            { "src/core/safe uses src/ui/settings_page" },
            upstreamRequires("src/core/safe", 'local Page = require("src/ui/settings_page")')
        )
    end)

    it("catches a file in an unknown folder", function()
        assert.are.same(
            { "src/core/safe uses src/elsewhere/thing" },
            upstreamRequires("src/core/safe", 'local Thing = require("src/elsewhere/thing")')
        )
    end)
end)
