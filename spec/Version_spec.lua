-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

describe("IsCompatible", function()
	local api
	local namespace

	before_each(function()
		local environment = Environment.new("retail")
		namespace = environment:loadAddOn("Pherkad.toc", "Pherkad")
		api = environment.globals.Pherkad.API
	end)

	it("尚未發佈時，對照 0 開發判定為相容", function()
		assert.are.same({ true }, { api.IsCompatible(0) })
	end)

	it("相容範圍含兩端，範圍外回傳原因", function()
		namespace.API_VERSION = 5
		namespace.API_COMPATIBLE_SINCE = 3
		assert.are.same({ false, "incompatible" }, { api.IsCompatible(2) })
		assert.are.same({ true }, { api.IsCompatible(3) })
		assert.are.same({ true }, { api.IsCompatible(5) })
		assert.are.same({ false, "tooOld" }, { api.IsCompatible(6) })
	end)

	it("參數不是整數時拋錯，訊息含函式名、位置指向呼叫端", function()
		local function assertRejected(invalid)
			-- 預期會拋錯，用 pcall 取得訊息來檢查。
			local succeeded, message = pcall(function()
				api.IsCompatible(invalid)
			end)
			assert.is_false(succeeded)
			assert.is_truthy(string.find(message, "Pherkad.API.IsCompatible", 1, true))
			assert.is_truthy(string.find(message, "Version_spec.lua", 1, true))
		end
		for _, invalid in ipairs({ "1", 1.5, true, {} }) do
			assertRejected(invalid)
		end
		-- ipairs 遇到 nil 會停，所以另外檢查。
		assertRejected(nil)
	end)
end)
