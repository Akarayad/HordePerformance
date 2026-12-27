return {
	mod_name = { en = "Horde Performance" },
	mod_description = {
		en = "Lowers the costs that grow with enemy density. Original settings are backed up: disable this mod in game to restore them before you delete it.",
	},

	group_cpu = { en = "CPU" },
	worker_threads = { en = "Worker threads (needs restart)" },
	worker_threads_tooltip = {
		en = "Auto uses the number the game detected for this CPU. If you get crashes, try 8 or 6.",
	},
	option_auto = { en = "Auto (game-detected)" },
	option_threads_6 = { en = "6" },
	option_threads_8 = { en = "8" },
	option_threads_10 = { en = "10" },

	group_combat = { en = "Bodies and decals (0 = leave alone)" },
	max_ragdolls = { en = "Max ragdolls" },
	max_ragdolls_tooltip = { en = "Physics corpses simulated at once. The game's Low preset is 5, High is 12." },
	max_blood_decals = { en = "Max blood decals" },
	max_blood_decals_tooltip = { en = "Low preset 15, High 50." },
	max_impact_decals = { en = "Max impact decals" },
	max_impact_decals_tooltip = { en = "Low preset 15, High 50." },
	max_footstep_decals = { en = "Max footstep decals" },
	max_footstep_decals_tooltip = { en = "Low preset 15, High 50." },
	decal_lifetime = { en = "Decal lifetime (seconds)" },
	decal_lifetime_tooltip = { en = "Low preset 10, High 40." },

	group_render = { en = "Rendering" },
	lod_object_multiplier = { en = "Object detail distance (0 = leave alone)" },
	lod_object_multiplier_tooltip = {
		en = "How far away objects keep detailed models. Low preset 0.7, Medium 1, High 2.",
	},
	light_quality = { en = "Light and shadow quality" },
	light_quality_tooltip = { en = "Low turns off dynamic sun shadows." },
	volumetric_fog_quality = { en = "Volumetric fog quality" },
	volumetric_fog_quality_tooltip = { en = "Low also turns off light shafts." },
	option_keep = { en = "Leave alone" },
	option_low = { en = "Low" },
	option_medium = { en = "Medium" },
	option_high = { en = "High" },

	group_diagnostics = { en = "Diagnostics" },
	record_frametimes = { en = "Record frame times by enemy count" },
	record_frametimes_tooltip = {
		en = "Type /horde_perf in chat to see results. They are also written to the console log when a mission ends.",
	},

	cmd_horde_perf = { en = "Show frame times grouped by enemy count. Use '/horde_perf reset' to start over." },
	msg_restart = { en = "Worker threads changed from %s to %s. Restart the game for this to take effect." },
	msg_no_data = { en = "No mission frames recorded yet." },
	msg_reset = { en = "Frame time recording reset." },
}
