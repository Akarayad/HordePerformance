local mod = get_mod("HordePerformance")

-- ############################################################
-- Settings
-- ############################################################

-- "min" is the lowest value the game's own options menu allows.
-- The performance_settings entries are re-read by the game during play, so writing them is enough.
-- "render" entries go through the game's options code, which also sets everything they depend on.
local TWEAKS = {
	{ id = "max_ragdolls", location = "performance_settings", min = 3 },
	{ id = "max_blood_decals", location = "performance_settings", min = 5 },
	{ id = "max_impact_decals", location = "performance_settings", min = 5 },
	{ id = "max_footstep_decals", location = "performance_settings", min = 5 },
	{ id = "decal_lifetime", location = "performance_settings", min = 10 },
	{ id = "lod_object_multiplier", location = "render_settings", min = 0.5, render = true },
	{ id = "light_quality", location = "master_render_settings", render = true },
	{ id = "volumetric_fog_quality", location = "master_render_settings", render = true },
	{ id = "worker_threads", key = "max_worker_threads" },
}

local tweaks_by_id = {}

for i = 1, #TWEAKS do
	tweaks_by_id[TWEAKS[i].id] = TWEAKS[i]
end

local function read_value(tweak)
	if tweak.location then
		return Application.user_setting(tweak.location, tweak.id)
	end

	return Application.user_setting(tweak.key)
end

local function write_value(tweak, value)
	if tweak.render then
		local render_settings = require("scripts/settings/options/render_settings")
		local setting = render_settings.settings_by_id[tweak.id]

		setting.on_activated(value, setting)
	elseif tweak.location then
		Application.set_user_setting(tweak.location, tweak.id, value)
	else
		Application.set_user_setting(tweak.key, value)
	end
end

local function is_same(a, b)
	if type(a) == "number" and type(b) == "number" then
		return math.abs(a - b) < 0.001
	end

	return a == b
end

-- Returns nil when the setting should be left alone.
local function wanted_value(tweak)
	local value = mod:get(tweak.id)

	if value == nil or value == "keep" or value == 0 then
		return nil
	end

	if tweak.id == "worker_threads" then
		local detected = Application.user_setting("detected_user_settings", "max_worker_threads")

		if value == "auto" then
			return detected
		end

		local count = tonumber(value)

		return detected and math.min(count, detected) or count
	end

	return tweak.min and math.max(value, tweak.min) or value
end

local function apply_tweak(tweak, restore)
	local originals = mod:get("originals") or {}
	local current = read_value(tweak)
	local target

	if not restore then
		target = wanted_value(tweak)
	end

	if target == nil then
		target = originals[tweak.id]

		if target == nil then
			return false
		end

		originals[tweak.id] = nil
	elseif is_same(current, target) then
		return false
	elseif originals[tweak.id] == nil then
		originals[tweak.id] = current
	end

	mod:set("originals", originals)

	if is_same(current, target) then
		return true
	end

	write_value(tweak, target)
	mod:info("%s: %s -> %s", tweak.id, tostring(current), tostring(target))

	if tweak.id == "worker_threads" then
		mod:echo(mod:localize("msg_restart", tostring(current), tostring(target)))
	end

	return true
end

-- filter: nil for every tweak, otherwise only those whose "render" flag matches.
local function apply_all(restore, filter)
	local changed = false

	for i = 1, #TWEAKS do
		local tweak = TWEAKS[i]

		if filter == nil or filter == (tweak.render == true) then
			local ok, result = pcall(apply_tweak, tweak, restore)

			if ok then
				changed = result or changed
			else
				mod:error("Could not apply %s: %s", tweak.id, tostring(result))
			end
		end
	end

	if changed then
		-- Writes the backup of the original values together with the new ones.
		get_mod("DMF").save_unsaved_settings_to_file()
	end
end

mod.on_enabled = function(initial_call)
	if initial_call then
		-- Renderer changes wait for the main menu.
		apply_all(false, false)
	else
		apply_all(false)
	end
end

mod.on_disabled = function(initial_call)
	if not initial_call then
		apply_all(true)
	end
end

mod.on_setting_changed = function(setting_id)
	local tweak = tweaks_by_id[setting_id]

	if tweak and mod:is_enabled() and apply_tweak(tweak) then
		get_mod("DMF").save_unsaved_settings_to_file()
	end
end

-- ############################################################
-- Frame times by enemy count
-- ############################################################

local BUCKET_SIZE = 20
local NUM_BUCKETS = 6
local MAX_MS = 250
local SAMPLE_INTERVAL = 0.5
local IGNORED_GAME_MODES = {
	hub = true,
	prologue_hub = true,
}

local buckets = {}
local reset_pending = false
local current_bucket = nil
local sample_timer = 0
local last_time = nil

local function reset_buckets()
	for i = 1, NUM_BUCKETS do
		buckets[i] = { frames = 0, total_ms = 0, worst_ms = 0, histogram = {} }
	end
end

reset_buckets()

local function count_enemies()
	local state = Managers.state
	local extension_manager = state and state.extension
	local game_mode_manager = state and state.game_mode

	if not extension_manager or not game_mode_manager or IGNORED_GAME_MODES[game_mode_manager:game_mode_name()] then
		return nil
	end

	local side_system = extension_manager:system("side_system")
	local side = side_system and side_system:get_side_from_name(side_system:get_default_player_side_name())
	local units = side and side:relation_units("enemy")

	if not units then
		return nil
	end

	local count = 0

	for i = 1, #units do
		if HEALTH_ALIVE[units[i]] then
			count = count + 1
		end
	end

	return count
end

local function percentile_ms(bucket, fraction)
	local remaining = bucket.frames * (1 - fraction)

	for ms = MAX_MS, 0, -1 do
		remaining = remaining - (bucket.histogram[ms] or 0)

		if remaining < 0 then
			return ms + 1
		end
	end

	return 0
end

local function summary_lines()
	local lines = {}

	for i = 1, NUM_BUCKETS do
		local bucket = buckets[i]

		if bucket.frames > 0 then
			local low = (i - 1) * BUCKET_SIZE
			local range = i == NUM_BUCKETS and low .. "+" or low .. "-" .. low + BUCKET_SIZE - 1

			lines[#lines + 1] = string.format(
				"%s enemies: %.0f fps avg, 99%% of frames under %d ms, worst %.0f ms (%.0f s)",
				range,
				bucket.frames * 1000 / bucket.total_ms,
				percentile_ms(bucket, 0.99),
				bucket.worst_ms,
				bucket.total_ms / 1000
			)
		end
	end

	return lines
end

mod.update = function(dt)
	local now = Application.time_since_launch()
	local frame_ms = last_time and (now - last_time) * 1000

	last_time = now

	if not mod:is_enabled() or not mod:get("record_frametimes") then
		current_bucket = nil

		return
	end

	if current_bucket and frame_ms and frame_ms > 0 then
		local bucket = buckets[current_bucket]
		local bin = math.min(math.floor(frame_ms), MAX_MS)

		bucket.frames = bucket.frames + 1
		bucket.total_ms = bucket.total_ms + frame_ms
		bucket.worst_ms = math.max(bucket.worst_ms, frame_ms)
		bucket.histogram[bin] = (bucket.histogram[bin] or 0) + 1
	end

	sample_timer = sample_timer - dt

	if sample_timer <= 0 then
		sample_timer = SAMPLE_INTERVAL

		local count = count_enemies()

		if count and reset_pending then
			-- Kept until the next mission starts, so results can still be read in the hub.
			reset_pending = false

			reset_buckets()
		end

		current_bucket = count and math.min(math.floor(count / BUCKET_SIZE) + 1, NUM_BUCKETS)
	end
end

mod.on_game_state_changed = function(status, state_name)
	if state_name == "StateMainMenu" and status == "enter" then
		if mod:is_enabled() then
			apply_all(false, true)
		end
	elseif state_name == "StateGameplay" then
		current_bucket = nil
		sample_timer = 0

		if status == "enter" then
			reset_pending = true
		elseif not reset_pending then
			local lines = summary_lines()

			for i = 1, #lines do
				mod:info("%s", lines[i])
			end
		end
	end
end

mod:command("horde_perf", mod:localize("cmd_horde_perf"), function(argument)
	if argument == "reset" then
		reset_buckets()
		mod:echo(mod:localize("msg_reset"))

		return
	end

	local lines = summary_lines()

	if #lines == 0 then
		mod:echo(mod:localize("msg_no_data"))
	end

	for i = 1, #lines do
		mod:echo("%s", lines[i])
	end
end)
