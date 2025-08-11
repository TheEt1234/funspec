--- LSP Annotations will be seperate to the source code files
--- The code should be consistent and super easy to understand

---@diagnostic disable-next-line: lowercase-global
---
---@class funspec
funspec = {}
funspec.FORMSPEC_VERSION = 8

funspec.metatable = {}
setmetatable(funspec, funspec.metatable)

local mp = core.get_modpath(core.get_current_modname()) .. "/"
dofile(mp .. "utils.lua")
dofile(mp .. "player_data.lua")
dofile(mp .. "ctx.lua")
dofile(mp .. "elements.lua")
dofile(mp .. "custom_elements.lua")
dofile(mp .. "theming.lua")
dofile(mp .. "user_theming.lua")
dofile(mp .. "default_themes.lua")

local examples_dir = mp .. "examples/"
function funspec.run_examples()
	local list = core.get_dir_list(examples_dir, false)
	for _, file in pairs(list) do
		if file ~= "README.md" then
			dofile(examples_dir .. file)
		end
	end
end
