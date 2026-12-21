--!strict
-- The hub's lighting mood: a warm, soft afternoon (DESIGN.md: warm pastel days).
-- WorldBuilder applies it on start. Placeholder values. Isaac owns the final look.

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
}
