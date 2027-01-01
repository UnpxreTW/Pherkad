-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

describe("Protect.call", function()
	local environment
	local protect
	local reported

	before_each(function()
		environment = Environment.new("retail")
		protect = environment:loadAddOn("Pherkad.toc", "Pherkad").Protect
		reported = {}
		environment.globals.geterrorhandler = function()
			return function(message)
				reported[#reported + 1] = message
			end
		end
	end)

	it("參數原樣傳入，含中間與結尾的 nil", function()
		local count, first, third
		local succeeded = protect.call("Owner", "EVENT", function(...)
			count = select("#", ...)
			first = select(1, ...)
			third = select(3, ...)
		end, "a", nil, "c", nil)
		assert.is_true(succeeded)
		assert.are.same({ 4, "a", "c" }, { count, first, third })
		assert.are.same({}, reported)
	end)

	it("出錯時不往外拋，回報帶依賴方與來源", function()
		local succeeded = protect.call("Owner", "EVENT", function()
			error("壞了", 0)
		end)
		assert.is_false(succeeded)
		assert.are.same({ "Owner（EVENT）：壞了" }, reported)
		assert.are.same({}, environment.printed)
	end)

	it("錯誤訊息不帶參數內容", function()
		protect.call("Owner", "EVENT", function()
			error("壞了", 0)
		end, "參數內容")
		assert.are.equal(1, #reported)
		assert.is_nil(string.find(reported[1], "參數內容", 1, true))
	end)

	it("拋出的不是字串也能回報", function()
		protect.call("Owner", "EVENT", function()
			error(nil)
		end)
		assert.are.same({ "Owner（EVENT）：nil" }, reported)
	end)

	it("拋出的值轉成字串時再出錯，仍會回報、不往外拋", function()
		local unprintable = setmetatable({}, {
			__tostring = function()
				error("轉字串也壞了")
			end,
		})
		local succeeded = protect.call("Owner", "EVENT", function()
			error(unprintable)
		end)
		assert.is_false(succeeded)
		assert.are.same({ "Owner（EVENT）：錯誤內容無法轉成字串" }, reported)
	end)

	it("拋出的值的 __tostring 回傳的不是字串時，仍會回報、不往外拋", function()
		local unprintable = setmetatable({}, {
			__tostring = function()
				return nil
			end,
		})
		local succeeded = protect.call("Owner", "EVENT", function()
			error(unprintable)
		end)
		assert.is_false(succeeded)
		assert.are.same({ "Owner（EVENT）：錯誤內容無法轉成字串" }, reported)
	end)

	it("沒有錯誤處理函式時改用 print", function()
		environment.globals.geterrorhandler = nil
		protect.call("Owner", "EVENT", function()
			error("壞了", 0)
		end)
		assert.are.same({ "Owner（EVENT）：壞了" }, environment.printed)
	end)

	it("錯誤處理函式自己出錯時改用 print，不往外拋", function()
		environment.globals.geterrorhandler = function()
			return function()
				error("處理函式也壞了")
			end
		end
		local succeeded = protect.call("Owner", "EVENT", function()
			error("壞了", 0)
		end)
		assert.is_false(succeeded)
		assert.are.same({ "Owner（EVENT）：壞了" }, environment.printed)
	end)
end)
