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

---以點分路徑查全域，例 `C_Bank.FetchPurchasedBankTabIDs`、`Enum.BagIndex.ReagentBag`。
---
---Important: 可能只有其中一個客戶端才有的全域，一律經這裡取得；拿到 nil 就改走沒有這項功能的做法。
---@param path string
---@return any value 任一段不存在、中間的段不是表，或讀取時拋錯，都為 nil
function Pherkad.API.ResolveGlobal(path)
	requireArgument(type(path) == "string" and path ~= "", "ResolveGlobal", "path 必須是非空字串")
	return private.Compat.resolveGlobal(path)
end

---目前是哪一版客戶端。
---
---Important: 只用來標示資料與除錯，不要用來決定做法；要不要用某個功能，以 `ResolveGlobal` 查它在不在。
---@return "retail"|"forever"|"unknown" flavor 正式版／永恆版／判不出來
function Pherkad.API.GetFlavor()
	return private.Compat.flavor
end

---客戶端的 Interface 號。
---@return integer|nil interfaceVersion 讀不到時為 nil
function Pherkad.API.GetInterfaceVersion()
	return private.Compat.interfaceVersion
end

---遊戲回傳的值能不能拿來比較、運算或當 table key。
---
---Note: 只判斷目前能不能存取，不檢查型別與範圍；nil 也算可用。可存取的 secret value 回傳 true；
---客戶端只能判斷是不是 secret value 時，secret value 一律回傳 false；沒有提供判斷函式時一律回傳 true。
---@param value any
---@return boolean isUsable
function Pherkad.API.IsUsableValue(value)
	return private.Compat.isUsableValue(value)
end

---客戶端有沒有提供 secret value 的判斷函式；除錯輸出用。
---@return boolean hasSupport
function Pherkad.API.HasSecretValueSupport()
	return private.Compat.hasSecretValueSupport
end
