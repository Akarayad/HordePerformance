return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`HordePerformance` encountered an error loading the Darktide Mod Framework.")

		new_mod("HordePerformance", {
			mod_script       = "HordePerformance/scripts/mods/HordePerformance/HordePerformance",
			mod_data         = "HordePerformance/scripts/mods/HordePerformance/HordePerformance_data",
			mod_localization = "HordePerformance/scripts/mods/HordePerformance/HordePerformance_localization",
		})
	end,
	packages = {},
}
