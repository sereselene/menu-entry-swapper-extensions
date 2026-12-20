local Files = require("spec/support/files")

describe("modules", function()
    before_each(function()
        stub(_G, "print")
    end)

    after_each(function()
        _G.print:revert()
        _G.PluginShutdown = nil
    end)

    it("finds source modules to check", function()
        assert.is_true(#Files.SourceModules() > 0)
    end)

    for _, modulePath in ipairs(Files.SourceModules()) do
        it(modulePath .. " returns a table, as the client requires", function()
            assert.is_table(require(modulePath))
        end)
    end

    it("main returns a table and defines PluginShutdown", function()
        local main = assert(loadfile(Files.PLUGIN_FOLDER .. "main.lua"))
        assert.is_table(main())
        assert.is_function(_G.PluginShutdown)
        assert.has_no.errors(_G.PluginShutdown)
    end)
end)
