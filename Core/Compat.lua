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

-- 各版客戶端的 Interface 號範圍，含兩端；上限為 nil 表示沒有上限。
local FLAVOR_RANGES = {
	{ flavor = "retail", minimum = 120000 },
	{ flavor = "forever", minimum = 16000, maximum = 16999 },
}

local function flavorOf(interfaceVersion)
	if not interfaceVersion then
		return "unknown"
	end
	for _, range in ipairs(FLAVOR_RANGES) do
		if interfaceVersion >= range.minimum and (not range.maximum or interfaceVersion <= range.maximum) then
			return range.flavor
		end
	end
	return "unknown"
end

local function readInterfaceVersion()
	local interfaceVersion = select(4, GetBuildInfo())
	if type(interfaceVersion) ~= "number" then
		return nil
	end
	return interfaceVersion
end

---@type integer|nil
---客戶端的 Interface 號；讀不到時為 nil。載入時讀一次，之後不變。
Compat.interfaceVersion = readInterfaceVersion()
---@type "retail"|"forever"|"unknown"
Compat.flavor = flavorOf(Compat.interfaceVersion)

local function resolveFunction(path)
	local value = Compat.resolveGlobal(path)
	if type(value) == "function" then
		return value
	end
	return nil
end

-- 遊戲在戰鬥等情境會回傳 secret value：不允許存取時，插件拿來比較、運算或當 table key 都會拋錯。
-- 這兩個是客戶端提供的判斷函式，不保證每一版都有。
local canAccessValue = resolveFunction("canaccessvalue")
local isSecretValue = resolveFunction("issecretvalue")

---@type boolean
---客戶端有沒有提供判斷函式。
Compat.hasSecretValueSupport = canAccessValue ~= nil or isSecretValue ~= nil

---@param value any
---@return boolean isUsable
function Compat.isUsableValue(value)
	-- 先問能不能存取：secret value 在允許存取的情境仍可使用。
	if canAccessValue then
		return canAccessValue(value) == true
	end
	if isSecretValue then
		return isSecretValue(value) ~= true
	end
	return true
end
