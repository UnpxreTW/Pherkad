-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

describe("ResolveGlobal", function()
	local api
	local globals

	before_each(function()
		local environment = Environment.new("retail")
		environment:loadAddOn("Pherkad.toc", "Pherkad")
		globals = environment.globals
		api = globals.Pherkad.API
	end)

	it("查得到單段與多段路徑", function()
		globals.SomeFunction = function() end
		globals.Outer = { Inner = { value = 7 } }
		assert.are.equal(globals.SomeFunction, api.ResolveGlobal("SomeFunction"))
		assert.are.equal(7, api.ResolveGlobal("Outer.Inner.value"))
	end)

	it("值為 false 時原樣回傳", function()
		globals.Outer = { disabled = false }
		assert.is_false(api.ResolveGlobal("Outer.disabled"))
	end)

	it("任一段不存在或中間的段不是表時回傳 nil", function()
		globals.Outer = { text = "abc" }
		assert.is_nil(api.ResolveGlobal("Missing"))
		assert.is_nil(api.ResolveGlobal("Missing.field"))
		assert.is_nil(api.ResolveGlobal("Outer.missing.field"))
		-- 字串有 metatable，不擋的話會查到 string.len。
		assert.is_nil(api.ResolveGlobal("Outer.text.len"))
	end)

	it("路徑有空的段時回傳 nil，不略過空段", function()
		globals.Outer = { field = 1 }
		for _, path in ipairs({ ".Outer", "Outer.", "Outer..field" }) do
			assert.is_nil(api.ResolveGlobal(path))
		end
	end)

	it("查得到由 metatable 提供的欄位", function()
		globals.Derived = setmetatable({}, { __index = { inherited = 3 } })
		assert.are.equal(3, api.ResolveGlobal("Derived.inherited"))
	end)

	it("讀取欄位拋錯時回傳 nil", function()
		globals.Strict = setmetatable({}, {
			__index = function()
				error("沒有這個欄位")
			end,
		})
		assert.is_nil(api.ResolveGlobal("Strict.missing"))
		assert.is_nil(api.ResolveGlobal("Strict.missing.field"))
	end)

	it("不快取：全域換掉後查到新的值", function()
		globals.Changing = 1
		assert.are.equal(1, api.ResolveGlobal("Changing"))
		globals.Changing = 2
		assert.are.equal(2, api.ResolveGlobal("Changing"))
	end)

	it("參數不是非空字串時拋錯，訊息含函式名、位置指向呼叫端", function()
		local function assertRejected(invalid)
			-- 預期會拋錯，用 pcall 取得訊息來檢查。
			local succeeded, message = pcall(function()
				api.ResolveGlobal(invalid)
			end)
			assert.is_false(succeeded)
			assert.is_truthy(string.find(message, "Pherkad.API.ResolveGlobal", 1, true))
			assert.is_truthy(string.find(message, "ResolveGlobal_spec.lua", 1, true))
		end
		for _, invalid in ipairs({ 1, true, {}, "" }) do
			assertRejected(invalid)
		end
		-- ipairs 遇到 nil 會停，所以另外檢查。
		assertRejected(nil)
	end)
end)
