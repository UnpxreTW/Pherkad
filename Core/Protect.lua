-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 錯誤隔離：呼叫依賴方提供的函式時，一個出錯不影響其他依賴方，錯誤照樣回報給遊戲。

---@type string, PherkadPrivate
local _, private = ...

---@class PherkadProtect 錯誤隔離模組
local Protect = {}
---@type PherkadProtect
private.Protect = Protect

local function describe(message)
	-- pcall：拋出的可以是任何值，帶 __tostring 的表轉成字串時可能再出錯，也可能回傳不是字串的值。
	local succeeded, text = pcall(tostring, message)
	if succeeded and type(text) == "string" then
		return text
	end
	return "錯誤內容無法轉成字串"
end

local function report(message)
	local getErrorHandler = private.Compat.resolveGlobal("geterrorhandler")
	if type(getErrorHandler) == "function" then
		-- pcall：錯誤處理函式可能被別的插件換掉，它出錯時仍要把原本的錯誤印出來。
		local succeeded = pcall(function()
			getErrorHandler()(message)
		end)
		if succeeded then
			return
		end
	end
	print(message)
end

---執行依賴方的函式；出錯時回報錯誤並繼續，不往外拋。
---
---Important: 回報只帶依賴方名稱、錯誤來源與錯誤內容，不附參數；參數可能是 secret value。
---@param owner string 依賴方的名稱
---@param source string 錯誤來源，例如事件名
---@param callback function
---@param ... any 原樣傳給 callback
---@return boolean succeeded
function Protect.call(owner, source, callback, ...)
	-- pcall：依賴方的錯誤不可中斷其他依賴方；錯誤交給 report，不吞掉。
	local succeeded, message = pcall(callback, ...)
	if not succeeded then
		report(owner .. "（" .. source .. "）：" .. describe(message))
	end
	return succeeded
end
