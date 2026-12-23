--!strict
-- Holds back the screens that come after the opening cinematic (the Echo pick and the how-to-play
-- cards) until it's over. IntroController calls finish(); others call wait() before showing.
-- If no intro plays (an old save), IntroController finishes it right away.

local IntroGate = {}

local done = false
local event = Instance.new("BindableEvent")

function IntroGate.isDone(): boolean
	return done
end

-- Yields until the intro is over (returns at once if it already is).
function IntroGate.wait()
	if not done then
		event.Event:Wait()
	end
end

function IntroGate.finish()
	if not done then
		done = true
		event:Fire()
	end
end

return IntroGate
