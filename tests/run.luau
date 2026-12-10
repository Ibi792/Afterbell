-- Test runner for pure-logic modules. Run with: lune run tests/run
-- Each *.spec.luau returns a function(t) that registers cases with t.test(name, fn).

local fs = require("@lune/fs")
local process = require("@lune/process")

local passed, failed = 0, 0
local failures = {}

local function makeT(file)
	local t = {}
	function t.test(name, fn)
		local ok, err = pcall(fn)
		if ok then
			passed += 1
		else
			failed += 1
			table.insert(failures, string.format("%s > %s\n    %s", file, name, tostring(err)))
		end
	end
	function t.eq(actual, expected, msg)
		if actual ~= expected then
			error(
				string.format(
					"%sexpected %s, got %s",
					msg and (msg .. ": ") or "",
					tostring(expected),
					tostring(actual)
				),
				2
			)
		end
	end
	function t.ok(value, msg)
		if not value then
			error(msg or "expected truthy value", 2)
		end
	end
	return t
end

local files = fs.readDir("tests")
table.sort(files)
for _, file in files do
	if string.match(file, "%.spec%.luau$") then
		local spec = require("./" .. string.gsub(file, "%.luau$", ""))
		spec(makeT(file))
	end
end

print(string.format("\n%d passed, %d failed", passed, failed))
for _, f in failures do
	print("FAIL " .. f)
end
process.exit(if failed > 0 then 1 else 0)
