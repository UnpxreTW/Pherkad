-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

describe("假遊戲環境", function()
	it("各環境的全域與標準函式庫互不影響，也不影響測試框架", function()
		local first = Environment.new("retail")
		local second = Environment.new("retail")
		first.globals.Marker = true
		first.globals.string.marker = true
		assert.is_nil(second.globals.Marker)
		assert.is_nil(second.globals.string.marker)
		assert.is_nil(_G.Marker)
		assert.is_nil(string.marker)
	end)

	it("插件的 _G 就是自己環境的全域表", function()
		local environment = Environment.new("retail")
		assert.are.equal(environment.globals, environment.globals._G)
	end)

	it("不提供 io、os、require 等遊戲沒有的函式與函式庫", function()
		local globals = Environment.new("retail").globals
		for _, name in ipairs({ "io", "os", "package", "require", "dofile", "loadfile" }) do
			assert.is_nil(globals[name], name)
		end
	end)

	it("GetBuildInfo 依客戶端回傳，改寫後回傳新的值", function()
		local expected = { retail = 120107, forever = 16001 }
		for clientName, interfaceVersion in pairs(expected) do
			local environment = Environment.new(clientName)
			assert.are.equal(6, select("#", environment.globals.GetBuildInfo()))
			assert.are.equal(interfaceVersion, (select(4, environment.globals.GetBuildInfo())))
			environment.buildInformation[4] = 1
			assert.are.equal(1, (select(4, environment.globals.GetBuildInfo())))
			assert.are.equal(interfaceVersion, (select(4, Environment.new(clientName).globals.GetBuildInfo())))
		end
	end)

	it("把插件名傳給載入的檔", function()
		local namespace = Environment.new("retail"):loadAddOn("Pherkad.toc", "Name")
		assert.are.equal("Name", namespace.addonName)
	end)
end)
