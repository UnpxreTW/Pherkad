-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 測試用的假遊戲環境：依 toc 載入插件，每個環境有自己的一張全域表，互不影響，也不碰測試框架的全域。
-- 用法：local environment = dofile("spec/helpers/Environment.lua").new("retail")
--      environment:loadAddOn("Pherkad.toc", "Pherkad")

---@class PherkadTestEnvironment
---@field globals table 插件看到的 _G；載入前可改寫，用來模擬不同的客戶端
---@field buildInformation any[] 假 GetBuildInfo 的回傳
---@field printed string[] print 的輸出，一次一筆
local Environment = {}
Environment.__index = Environment

-- 遊戲內有、測試也用得到的 Lua 標準函式與函式庫。遊戲沒有 io、os、require 等，插件誤用時測試會直接出錯。
local STANDARD_GLOBALS = {
	"assert",
	"error",
	"getmetatable",
	"ipairs",
	"math",
	"next",
	"pairs",
	"pcall",
	"rawequal",
	"rawget",
	"rawset",
	"select",
	"setmetatable",
	"string",
	"table",
	"tonumber",
	"tostring",
	"type",
	"unpack",
	"xpcall",
}

-- 兩個客戶端實際量到的 GetBuildInfo 回傳。
local BUILD_INFORMATION = {
	retail = { "12.1.7", "71586", "Dec 18 2026", 120107, "", " " },
	forever = { "1.60.1", "71619", "Dec 21 2026", 16001, "", " " },
}

-- string、table、math 是表，各環境拿一份複本；插件改到內容時才不會影響其他環境。
-- Note: 以冒號呼叫的字串方法（例 `text:len()`）走 Lua 共用的 string，不走這份複本。
local function copyLibrary(value)
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for key, member in pairs(value) do
		copy[key] = member
	end
	return copy
end

---建立一個假環境。
---@param clientName "retail"|"forever"
---@return PherkadTestEnvironment
function Environment.new(clientName)
	local environment = setmetatable({}, Environment)
	environment.buildInformation = { unpack(BUILD_INFORMATION[clientName]) }
	local globals = {}
	for _, name in ipairs(STANDARD_GLOBALS) do
		globals[name] = copyLibrary(_G[name])
	end
	globals._G = globals
	globals.GetBuildInfo = function()
		return unpack(environment.buildInformation)
	end
	environment.printed = {}
	globals.print = function(message)
		environment.printed[#environment.printed + 1] = message
	end
	environment.globals = globals
	return environment
end

---讀 toc 的檔案清單，依序以 (插件名, 命名空間) 執行；回傳命名空間。
---@param tocPath string
---@param addonName string
---@return table namespace
function Environment:loadAddOn(tocPath, addonName)
	local namespace = {}
	for rawLine in io.lines(tocPath) do
		local line = string.match(rawLine, "^%s*(.-)%s*$")
		if line ~= "" and string.sub(line, 1, 1) ~= "#" then
			local chunk = assert(loadfile(line))
			setfenv(chunk, self.globals)
			chunk(addonName, namespace)
		end
	end
	return namespace
end

return Environment
