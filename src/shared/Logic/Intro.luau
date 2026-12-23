--!strict
-- The opening cinematic's rules (Data/Intro has the shots). Pure logic: the client's IntroController
-- plays the timeline this builds, and the Lune tests run validate() so a broken shot never ships.

local Intro = {}

Intro.MIN_SECONDS = 45
Intro.MAX_SECONDS = 90 -- docs/STORY.md: 60 to 90 seconds, a little shorter is fine
Intro.MAX_TEXT = 44 -- one big line on a phone
Intro.MAX_WORD = 24 -- the drifting words in the "underside" screen
Intro.STYLES = { slam = true, caption = true, card = true, title = true }
Intro.SCREENS = { underside = true, hollow = true, spark = true }
Intro.WORLD_EDGE = 250 -- cameras stay over the baseplate (512 across)

export type Event = {
	t: number, -- seconds from the start
	shot: number, -- index into the shots
	kind: "shot" | "text" | "sound",
	text: string?,
	style: string?,
	sound: string?,
}

-- Only a brand new player sees it: someone who still has to pick their Echo. Leaving halfway plays it
-- again next time, which is fine (it's skippable).
function Intro.shouldPlay(needsEcho: any): boolean
	return needsEcho == true
end

function Intro.total(shots: { any }): number
	local sum = 0
	for _, shot in shots do
		sum += shot.duration
	end
	return sum
end

-- Every shot start, line and sound in time order (ties keep shot, then cue order).
function Intro.timeline(shots: { any }): { Event }
	local events: { Event } = {}
	local start = 0
	for i, shot in shots do
		table.insert(events, { t = start, shot = i, kind = "shot" })
		for _, cue in shot.cues or {} do
			if cue.text then
				table.insert(
					events,
					{ t = start + cue.at, shot = i, kind = "text", text = cue.text, style = cue.style }
				)
			end
			if cue.sound then
				table.insert(events, { t = start + cue.at, shot = i, kind = "sound", sound = cue.sound })
			end
		end
		start += shot.duration
	end
	-- Stable sort by time: insertion order already follows shot order, so only cues can be out of order.
	for i = 2, #events do
		local e = events[i]
		local j = i - 1
		while j >= 1 and events[j].t > e.t do
			events[j + 1] = events[j]
			j -= 1
		end
		events[j + 1] = e
	end
	return events
end

-- Where the camera is `alpha` (0 to 1) through a shot: position and look-at point.
function Intro.cameraAt(camera: any, alpha: number): ({ number }, { number })
	local a = math.clamp(alpha, 0, 1)
	local e = (1 - math.cos(a * math.pi)) / 2 -- ease in and out
	local function mix(p: { number }, q: { number }?): { number }
		if q == nil then
			return { p[1], p[2], p[3] }
		end
		return { p[1] + (q[1] - p[1]) * e, p[2] + (q[2] - p[2]) * e, p[3] + (q[3] - p[3]) * e }
	end
	return mix(camera.from, camera.to), mix(camera.at, camera.atTo)
end

local function isVec(v: any): boolean
	return type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "number" and type(v[3]) == "number"
end

-- Problems with the shots (empty = good). `sounds` is Data/Sounds.
function Intro.validate(shots: { any }, sounds: { [string]: any }): { string }
	local problems: { string } = {}
	local function problem(fmt: string, ...: any)
		table.insert(problems, string.format(fmt, ...))
	end
	local total = Intro.total(shots)
	if total < Intro.MIN_SECONDS or total > Intro.MAX_SECONDS then
		problem("total %.1fs is outside %d to %d", total, Intro.MIN_SECONDS, Intro.MAX_SECONDS)
	end
	local ids = {}
	local hasCamera = false
	for i, shot in shots do
		local name = tostring(shot.id or i)
		if ids[name] then
			problem("%s: id used twice", name)
		end
		ids[name] = true
		if type(shot.duration) ~= "number" or shot.duration <= 0 then
			problem("%s: needs a duration above 0", name)
		end
		if shot.screen ~= nil and not Intro.SCREENS[shot.screen] then
			problem("%s: unknown screen %s", name, tostring(shot.screen))
		end
		if shot.music ~= nil and shot.music ~= "none" then
			local def = sounds[shot.music]
			if def == nil or def.group ~= "Music" then
				problem("%s: music %s isn't a music loop", name, tostring(shot.music))
			end
		end
		local cam = shot.camera
		if cam then
			hasCamera = true
			for _, key in { "from", "at", "to", "atTo" } do
				local v = cam[key]
				if v ~= nil then
					if not isVec(v) then
						problem("%s: camera.%s isn't a point", name, key)
					elseif
						math.abs(v[1]) > Intro.WORLD_EDGE
						or math.abs(v[3]) > Intro.WORLD_EDGE
						or v[2] < 0.5
					then
						problem("%s: camera.%s is off the map or under the ground", name, key)
					end
				end
			end
			if isVec(cam.from) and isVec(cam.at) then
				local d = (cam.from[1] - cam.at[1]) ^ 2
					+ (cam.from[2] - cam.at[2]) ^ 2
					+ (cam.from[3] - cam.at[3]) ^ 2
				if d < 1 then
					problem("%s: camera looks at itself", name)
				end
			end
		elseif i == 1 and not shot.black and shot.screen == nil then
			problem("%s: the first shot needs a camera, black or a screen", name)
		end
		for _, word in shot.words or {} do
			if type(word) ~= "string" or #word == 0 or #word > Intro.MAX_WORD then
				problem("%s: drifting word '%s' is empty or too long", name, tostring(word))
			end
		end
		for _, cue in shot.cues or {} do
			if type(cue.at) ~= "number" or cue.at < 0 or cue.at >= (shot.duration or 0) then
				problem("%s: a cue's time is outside the shot", name)
			end
			if cue.text == nil and cue.sound == nil then
				problem("%s: a cue with no text and no sound", name)
			end
			if cue.text ~= nil then
				if type(cue.text) ~= "string" or #cue.text == 0 or #cue.text > Intro.MAX_TEXT then
					problem(
						"%s: text '%s' is empty or longer than %d",
						name,
						tostring(cue.text),
						Intro.MAX_TEXT
					)
				end
				if not Intro.STYLES[cue.style or ""] then
					problem("%s: unknown text style %s", name, tostring(cue.style))
				end
			end
			if cue.sound ~= nil and sounds[cue.sound] == nil then
				problem("%s: unknown sound %s", name, tostring(cue.sound))
			end
		end
	end
	if not hasCamera then
		problem("no shot shows the world")
	end
	return problems
end

return Intro
