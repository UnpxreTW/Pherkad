-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 對外的全域表 Pherkad：只放 API 與版本常數，內部模組掛在命名空間上、不公開。
--
-- Important: 本檔在 toc 中必須排最後。全域表存在表示前面的檔都已輪到執行，不代表都沒有出錯。

---@type string, PherkadPrivate
local _, private = ...

---@class PherkadGlobal
---@field API table 所有對外函式
---@field VERSION string 插件版本字串
---@field API_VERSION integer 對外 API 的版本序號
---@field API_COMPATIBLE_SINCE integer 目前仍相容的最舊序號
Pherkad = {}
Pherkad.VERSION = private.VERSION
Pherkad.API_VERSION = private.API_VERSION
Pherkad.API_COMPATIBLE_SINCE = private.API_COMPATIBLE_SINCE
Pherkad.API = {}

-- 參數不合要求屬呼叫端的程式錯誤：直接拋錯，錯誤位置指向呼叫 API 的那一行。
local function requireArgument(isValid, functionName, requirement)
	if not isValid then
		-- 層級 3：1 是這裡，2 是 API 函式，3 是呼叫端。
		error("Pherkad.API." .. functionName .. "：" .. requirement, 3)
	end
end

local function isInteger(value)
	return type(value) == "number" and value % 1 == 0
end

---詢問目前載入的 Pherkad 能不能用。依賴方在自己的第一個檔案呼叫一次，傳入開發時對照的 `Pherkad.API_VERSION`。
---@param builtAgainstVersion integer
---@return boolean isCompatible 為 false 時，依賴方不應初始化或登記任何事件
---@return "tooOld"|"incompatible"|nil reason "tooOld"＝Pherkad 比依賴方需要的舊；"incompatible"＝Pherkad 已有不相容的變更
function Pherkad.API.IsCompatible(builtAgainstVersion)
	requireArgument(isInteger(builtAgainstVersion), "IsCompatible", "builtAgainstVersion 必須是整數")
	return private.Version.isCompatible(builtAgainstVersion)
end
