-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

local function loadWithInterfaceVersion(interfaceVersion)
	local environment = Environment.new("retail")
	environment.buildInformation[4] = interfaceVersion
	environment:loadAddOn("Pherkad.toc", "Pherkad")
	return environment.globals.Pherkad.API, environment
end

describe("版別", function()
	it("兩個客戶端各自的版別與 Interface 號", function()
		local expected = { retail = 120107, forever = 16001 }
		for clientName, interfaceVersion in pairs(expected) do
			local environment = Environment.new(clientName)
			environment:loadAddOn("Pherkad.toc", "Pherkad")
			assert.are.equal(clientName, environment.globals.Pherkad.API.GetFlavor())
			assert.are.equal(interfaceVersion, environment.globals.Pherkad.API.GetInterfaceVersion())
		end
	end)

	it("依 Interface 號的範圍判定，範圍外為 unknown", function()
		local expected = {
			[15999] = "unknown",
			[16000] = "forever",
			[16999] = "forever",
			[17000] = "unknown",
			[119999] = "unknown",
			[120000] = "retail",
			[130000] = "retail",
		}
		for interfaceVersion, flavor in pairs(expected) do
			local api = loadWithInterfaceVersion(interfaceVersion)
			assert.are.equal(flavor, api.GetFlavor(), "Interface " .. interfaceVersion)
			assert.are.equal(interfaceVersion, api.GetInterfaceVersion())
		end
	end)

	it("Interface 號讀不到或不是數字時，版別為 unknown、號碼為 nil", function()
		for _, invalid in ipairs({ "120107", false }) do
			local api = loadWithInterfaceVersion(invalid)
			assert.are.equal("unknown", api.GetFlavor())
			assert.is_nil(api.GetInterfaceVersion())
		end
		local environment = Environment.new("retail")
		environment.buildInformation = { "12.1.7" }
		environment:loadAddOn("Pherkad.toc", "Pherkad")
		assert.are.equal("unknown", environment.globals.Pherkad.API.GetFlavor())
		assert.is_nil(environment.globals.Pherkad.API.GetInterfaceVersion())
	end)

	it("載入後不再變動", function()
		local api, environment = loadWithInterfaceVersion(120107)
		environment.buildInformation[4] = 16001
		assert.are.equal("retail", api.GetFlavor())
		assert.are.equal(120107, api.GetInterfaceVersion())
	end)
end)
