-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

local function sortedKeys(container)
	local keys = {}
	for key in pairs(container) do
		keys[#keys + 1] = key
	end
	table.sort(keys)
	return keys
end

for _, clientName in ipairs({ "retail", "forever" }) do
	describe("載入（" .. clientName .. "）", function()
		it("只建立一個全域 Pherkad", function()
			local environment = Environment.new(clientName)
			local expected = sortedKeys(environment.globals)
			expected[#expected + 1] = "Pherkad"
			table.sort(expected)
			environment:loadAddOn("Pherkad.toc", "Pherkad")
			assert.are.same(expected, sortedKeys(environment.globals))
		end)

		it("Pherkad 表只有 API 與三個版本常數", function()
			local environment = Environment.new(clientName)
			local namespace = environment:loadAddOn("Pherkad.toc", "Pherkad")
			local library = environment.globals.Pherkad
			assert.are.same({ "API", "API_COMPATIBLE_SINCE", "API_VERSION", "VERSION" }, sortedKeys(library))
			assert.are.equal("table", type(library.API))
			assert.are.equal(namespace.VERSION, library.VERSION)
			assert.are.equal(namespace.API_VERSION, library.API_VERSION)
			assert.are.equal(namespace.API_COMPATIBLE_SINCE, library.API_COMPATIBLE_SINCE)
		end)
	end)
end

describe("Pherkad 表", function()
	it("各版本常數取自命名空間的同名欄位", function()
		local environment = Environment.new("retail")
		local chunk = assert(loadfile("API.lua"))
		setfenv(chunk, environment.globals)
		chunk("Pherkad", { VERSION = "1.2.3", API_VERSION = 5, API_COMPATIBLE_SINCE = 3 })
		local library = environment.globals.Pherkad
		assert.are.same({ "1.2.3", 5, 3 }, { library.VERSION, library.API_VERSION, library.API_COMPATIBLE_SINCE })
	end)
end)

describe("toc", function()
	it("版本與程式內的版本常數相同", function()
		local namespace = Environment.new("retail"):loadAddOn("Pherkad.toc", "Pherkad")
		local file = assert(io.open("Pherkad.toc", "r"))
		local content = file:read("*a")
		file:close()
		assert.are.equal(namespace.VERSION, string.match(content, "## Version: (%S+)"))
	end)
end)
