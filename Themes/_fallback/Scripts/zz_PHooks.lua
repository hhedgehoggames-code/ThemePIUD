local ENABLE_FLAG_FILE = "Save/ProfileHooks.on"

ProfileHooksState = ProfileHooksState or {
	active = false,
	thresholdMs = 1,
	originals = {},
}

local state = ProfileHooksState

local hooks = {
	{ Sprite, "Load", "Sprite:Load" },
	{ Banner, "LoadFromCachedBanner", "Banner:LoadFromCached" },
	{ MessageManager, "Broadcast", "Broadcast" },
	{ Actor, "playcommand", "playcommand" },
	{ RageFileManager, "GetDirListing", "GetDirListing" },
}

local function Report(label, ms, detail)
	if ms >= state.thresholdMs then
		Trace(("[HOOK] %-22s %7.2f ms  %s"):format(label, ms, tostring(detail)))
	end
end

local function MakeWrapper(original, label)
	return function(self, firstArg, ...)
		local t0 = GetTimeSinceStart()
		local result = original(self, firstArg, ...)
		Report(label, (GetTimeSinceStart() - t0) * 1000, firstArg)
		return result
	end
end

function SetProfileHooks(enabled, thresholdMs)
	if thresholdMs ~= nil then
		state.thresholdMs = thresholdMs
	end

	if enabled == state.active then
		return
	end

	for i, hook in ipairs(hooks) do
		local class, name, label = hook[1], hook[2], hook[3]
		if class ~= nil and class[name] ~= nil then
			if enabled then
				state.originals[i] = class[name]
				class[name] = MakeWrapper(state.originals[i], label)
			elseif state.originals[i] ~= nil then
				class[name] = state.originals[i]
				state.originals[i] = nil
			end
		end
	end

	state.active = enabled
	Trace("[HOOK] profile hooks " .. (enabled and "ON" or "OFF") .. " (threshold " .. state.thresholdMs .. " ms)")
end

function IsProfileHooksEnabled()
	return state.active
end

if FILEMAN:DoesFileExist(ENABLE_FLAG_FILE) then
	SetProfileHooks(true)
end
