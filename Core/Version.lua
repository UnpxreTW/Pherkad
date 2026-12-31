-- SPDX-FileCopyrightText: 2026 Unpxre (GitHub: UnpxreTW)
-- SPDX-License-Identifier: Apache-2.0

-- 版本相容判定：依賴方開發時對照的 API 版本，在目前這一版還能不能用。

---@type string, PherkadPrivate
local _, private = ...

---@class PherkadVersion 版本相容判定模組
local Version = {}
---@type PherkadVersion
private.Version = Version

---@param builtAgainstVersion integer
---@return boolean isCompatible
---@return "tooOld"|"incompatible"|nil reason 相容時為 nil
function Version.isCompatible(builtAgainstVersion)
	if builtAgainstVersion > private.API_VERSION then
		return false, "tooOld"
	end
	if builtAgainstVersion < private.API_COMPATIBLE_SINCE then
		return false, "incompatible"
	end
	return true
end
