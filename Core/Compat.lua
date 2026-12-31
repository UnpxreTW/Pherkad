-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 版本相容層：查詢目前客戶端有什麼，讓依賴方依功能在不在決定做法。

---@type string, PherkadPrivate
local _, private = ...

---@class PherkadCompat 版本相容層模組
local Compat = {}
---@type PherkadCompat
private.Compat = Compat

local function indexTable(container, key)
	return container[key]
end

---每次都重新查，不快取：別的插件可能在兩次查詢之間換掉全域。
---@param path string 點分路徑
---@return any value 任一段不存在、中間的段不是表，或讀取時拋錯，都為 nil
function Compat.resolveGlobal(path)
	local value = _G
	for segment in string.gmatch(path .. ".", "([^%.]*)%.") do
		if type(value) ~= "table" then
			return nil
		end
		-- pcall：帶 metatable 的表在讀取不存在的欄位時可能拋錯，讀不到一律當作不存在。
		local succeeded, child = pcall(indexTable, value, segment)
		if not succeeded then
			return nil
		end
		value = child
	end
	return value
end
