-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

local Environment = dofile("spec/helpers/Environment.lua")

-- 代表 secret value 的標記；accessible 是允許存取的那一種。
local SECRET = {}
local ACCESSIBLE_SECRET = {}

local function isSecret(value)
	return value == SECRET or value == ACCESSIBLE_SECRET
end

local function canAccess(value)
	return value ~= SECRET
end

local function loadWith(canAccessFunction, isSecretFunction)
	local environment = Environment.new("retail")
	environment.globals.canaccessvalue = canAccessFunction
	environment.globals.issecretvalue = isSecretFunction
	environment:loadAddOn("Pherkad.toc", "Pherkad")
	return environment.globals.Pherkad.API
end

describe("IsUsableValue", function()
	it("一般的值在各種組合下都可用", function()
		local combinations = {
			loadWith(nil, nil),
			loadWith(canAccess, nil),
			loadWith(nil, isSecret),
			loadWith(canAccess, isSecret),
		}
		for _, api in ipairs(combinations) do
			assert.is_true(api.IsUsableValue(1))
			assert.is_true(api.IsUsableValue(false))
			assert.is_true(api.IsUsableValue(nil))
		end
	end)

	it("兩個判斷函式都沒有時一律可用", function()
		local api = loadWith(nil, nil)
		assert.is_true(api.IsUsableValue(SECRET))
		assert.is_false(api.HasSecretValueSupport())
	end)

	it("有 canaccessvalue 時以它為準", function()
		for _, api in ipairs({ loadWith(canAccess, nil), loadWith(canAccess, isSecret) }) do
			assert.is_false(api.IsUsableValue(SECRET))
			assert.is_true(api.IsUsableValue(ACCESSIBLE_SECRET))
			assert.is_true(api.HasSecretValueSupport())
		end
	end)

	it("只有 issecretvalue 時，secret value 都不可用", function()
		local api = loadWith(nil, isSecret)
		assert.is_false(api.IsUsableValue(SECRET))
		assert.is_false(api.IsUsableValue(ACCESSIBLE_SECRET))
		assert.is_true(api.HasSecretValueSupport())
	end)

	it("同名的全域不是函式時當作沒有", function()
		local api = loadWith(true, {})
		assert.is_true(api.IsUsableValue(SECRET))
		assert.is_false(api.HasSecretValueSupport())
	end)
end)
