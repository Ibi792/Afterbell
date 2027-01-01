--!strict
-- The hub's lighting mood: a warm, soft afternoon (DESIGN.md: warm pastel days).
-- WorldBuilder applies the day mood on start; MoodController swaps in the Underside moods on the client.

return {
	lighting = {
		ClockTime = 14.6,
		GeographicLatitude = 28,
		Brightness = 2.4,
		Ambient = { 118, 108, 104 },
		OutdoorAmbient = { 150, 142, 140 },
		EnvironmentDiffuseScale = 0.6,
		EnvironmentSpecularScale = 0.35,
		ShadowSoftness = 0.35,
	},
	atmosphere = {
		Density = 0.22,
		Offset = 0.15,
		Color = { 222, 214, 236 },
		Decay = { 210, 176, 160 },
		Glare = 0.15,
		Haze = 1,
	},
	bloom = { Intensity = 0.35, Size = 22, Threshold = 1.7 },
	color = { Brightness = 0.02, Contrast = 0.06, Saturation = 0.1, TintColor = { 255, 248, 238 } },
	sunRays = { Intensity = 0.04, Spread = 0.6 },

	-- The Underside at night, one mood per world (Data/Worlds ids). MoodController switches to it on the
	-- client while you're down there, and back to the day mood above when you leave.
	underside = {
		-- The After-Party: purple dark, pink haze.
		[1] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 110, 70, 140 },
				OutdoorAmbient = { 90, 60, 130 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.6,
				ShadowSoftness = 0.2,
			},
			atmosphere = {
				Density = 0.42,
				Offset = 0,
				Color = { 120, 50, 140 },
				Decay = { 60, 20, 90 },
				Glare = 0,
				Haze = 2.4,
			},
			bloom = { Intensity = 0.9, Size = 30, Threshold = 0.9 },
			color = { Brightness = 0, Contrast = 0.2, Saturation = 0.25, TintColor = { 255, 225, 250 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Endless Exam: green chalk dust and a gold glow.
		[2] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 80, 120, 95 },
				OutdoorAmbient = { 70, 100, 80 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.5,
				ShadowSoftness = 0.3,
			},
			atmosphere = {
				Density = 0.4,
				Offset = 0,
				Color = { 70, 110, 80 },
				Decay = { 30, 60, 40 },
				Glare = 0,
				Haze = 2,
			},
			bloom = { Intensity = 0.8, Size = 26, Threshold = 0.95 },
			color = { Brightness = 0, Contrast = 0.18, Saturation = 0.1, TintColor = { 240, 255, 230 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Big Stage: velvet red dark and warm spotlights.
		[3] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 130, 60, 60 },
				OutdoorAmbient = { 110, 50, 55 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.6,
				ShadowSoftness = 0.15,
			},
			atmosphere = {
				Density = 0.45,
				Offset = 0,
				Color = { 120, 40, 50 },
				Decay = { 60, 15, 25 },
				Glare = 0,
				Haze = 2.2,
			},
			bloom = { Intensity = 0.9, Size = 28, Threshold = 0.9 },
			color = { Brightness = 0, Contrast = 0.22, Saturation = 0.2, TintColor = { 255, 235, 220 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Dark Arcade: a power cut. Deep navy, cold screen glow, amber where a coin slot still lights.
		[4] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 60, 70, 130 },
				OutdoorAmbient = { 50, 60, 110 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.7,
				ShadowSoftness = 0.15,
			},
			atmosphere = {
				Density = 0.44,
				Offset = 0,
				Color = { 40, 50, 100 },
				Decay = { 20, 25, 60 },
				Glare = 0,
				Haze = 2.2,
			},
			bloom = { Intensity = 1, Size = 30, Threshold = 0.88 },
			color = { Brightness = 0, Contrast = 0.22, Saturation = 0.15, TintColor = { 230, 238, 255 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Library Archive: after hours in the stacks. Warm brass lamp light in a dusty plum haze.
		[5] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 110, 80, 100 },
				OutdoorAmbient = { 90, 64, 84 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.6,
				ShadowSoftness = 0.2,
			},
			atmosphere = {
				Density = 0.46,
				Offset = 0,
				Color = { 90, 60, 80 },
				Decay = { 50, 30, 50 },
				Glare = 0,
				Haze = 2.4,
			},
			bloom = { Intensity = 0.9, Size = 28, Threshold = 0.9 },
			color = { Brightness = 0, Contrast = 0.2, Saturation = 0.1, TintColor = { 255, 238, 222 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Still Lake: midnight on water flat as glass. Cool teal mist, a few warm lanterns.
		[6] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1,
				Ambient = { 80, 104, 112 },
				OutdoorAmbient = { 64, 90, 100 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.9,
				ShadowSoftness = 0.25,
			},
			atmosphere = {
				Density = 0.42,
				Offset = 0,
				Color = { 70, 100, 110 },
				Decay = { 30, 50, 60 },
				Glare = 0,
				Haze = 2.2,
			},
			bloom = { Intensity = 1, Size = 30, Threshold = 0.85 },
			color = { Brightness = 0, Contrast = 0.18, Saturation = 0.05, TintColor = { 225, 245, 250 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Blank Canvas: an office after hours. Flat grey light, almost no color, one teal glow.
		[7] = {
			lighting = {
				ClockTime = 0,
				Brightness = 1.1,
				Ambient = { 104, 106, 112 },
				OutdoorAmbient = { 90, 92, 100 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.5,
				ShadowSoftness = 0.4,
			},
			atmosphere = {
				Density = 0.36,
				Offset = 0,
				Color = { 100, 102, 110 },
				Decay = { 60, 62, 70 },
				Glare = 0,
				Haze = 1.8,
			},
			bloom = { Intensity = 0.9, Size = 26, Threshold = 0.88 },
			color = { Brightness = 0, Contrast = 0.15, Saturation = -0.25, TintColor = { 236, 240, 244 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
		-- The Silent City: night under the lake. Cool grey-blue, thick still fog, warm lit windows glowing.
		[8] = {
			lighting = {
				ClockTime = 0,
				Brightness = 0.9,
				Ambient = { 86, 92, 108 },
				OutdoorAmbient = { 70, 78, 96 },
				EnvironmentDiffuseScale = 0.3,
				EnvironmentSpecularScale = 0.4,
				ShadowSoftness = 0.5,
			},
			atmosphere = {
				Density = 0.42,
				Offset = 0,
				Color = { 90, 98, 116 },
				Decay = { 50, 56, 72 },
				Glare = 0,
				Haze = 2.2,
			},
			bloom = { Intensity = 1.1, Size = 28, Threshold = 0.85 },
			color = { Brightness = 0, Contrast = 0.16, Saturation = -0.3, TintColor = { 226, 234, 246 } },
			sunRays = { Intensity = 0, Spread = 0 },
		},
	},
}
