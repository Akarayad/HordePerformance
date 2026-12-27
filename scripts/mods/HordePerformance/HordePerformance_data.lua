local mod = get_mod("HordePerformance")

local function numeric(setting_id, default_value, max, decimals)
	return {
		setting_id = setting_id,
		type = "numeric",
		default_value = default_value,
		range = { 0, max },
		decimals_number = decimals or 0,
		tooltip = setting_id .. "_tooltip",
	}
end

local function quality(setting_id)
	return {
		setting_id = setting_id,
		type = "dropdown",
		default_value = "medium",
		tooltip = setting_id .. "_tooltip",
		options = {
			{ text = "option_keep", value = "keep" },
			{ text = "option_low", value = "low" },
			{ text = "option_medium", value = "medium" },
			{ text = "option_high", value = "high" },
		},
	}
end

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = {
			{
				setting_id = "group_cpu",
				type = "group",
				sub_widgets = {
					{
						setting_id = "worker_threads",
						type = "dropdown",
						default_value = "auto",
						tooltip = "worker_threads_tooltip",
						options = {
							{ text = "option_keep", value = "keep" },
							{ text = "option_auto", value = "auto" },
							{ text = "option_threads_6", value = "6" },
							{ text = "option_threads_8", value = "8" },
							{ text = "option_threads_10", value = "10" },
						},
					},
				},
			},
			{
				setting_id = "group_combat",
				type = "group",
				sub_widgets = {
					numeric("max_ragdolls", 5, 50),
					numeric("max_blood_decals", 15, 100),
					numeric("max_impact_decals", 15, 100),
					numeric("max_footstep_decals", 15, 100),
					numeric("decal_lifetime", 10, 60),
				},
			},
			{
				setting_id = "group_render",
				type = "group",
				sub_widgets = {
					numeric("lod_object_multiplier", 1, 5, 1),
					quality("light_quality"),
					quality("volumetric_fog_quality"),
				},
			},
			{
				setting_id = "group_diagnostics",
				type = "group",
				sub_widgets = {
					{
						setting_id = "record_frametimes",
						type = "checkbox",
						default_value = true,
						tooltip = "record_frametimes_tooltip",
					},
				},
			},
		},
	},
}
