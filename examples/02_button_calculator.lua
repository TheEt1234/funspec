--- VERY configurable button calculator
--- .... just slightly unusable

--- Some excercises for the viewer:
---     make the calculator larger
---     add more operations
---     make a better display (hint: turn that one display hypertext into two)
---     correctly implement a "." button, in place of the " " button
---     allow the user to customise the calculator

local button_grid = {
	{ "7", "8", "9", "*" },
	{ "4", "5", "6", "/" },
	{ "1", "2", "3", "-" },
	{ " ", "0", "+", "=" },
}

--- CONFIGURATION
local button_spacing = 0.1 -- the space between buttons
local button_size = 0.5

local display_height = 1 -- the height of the "display", that thing with those two numbers
local display_spacing = 0.2 -- spacing between the display and the button grid
local padding = { 0.1, 0.05 } -- the space between the button grid/display and the background border
--- CONFIGURATION end... but feel free to change the rest of this

local true_button_spacing = button_spacing + button_size -- the space that one button occupies
local button_grid_size = {
	#button_grid[1] * true_button_spacing,
	#button_grid * true_button_spacing,
}
-- padding + button grid + display
local size = {
	padding[1] + button_grid_size[1],
	padding[2] + button_grid_size[2] + (display_spacing + display_height),
}

local function get_button_calculator_data(player)
	-- temporary player data that gets erased when the player leaves, accepts both ObjectRef and a name
	-- no need to check for nil here, we assume `player` will always be an online player
	local player_data = funspec.player_data(player)

	if not player_data.button_calculator then -- put our data in another table, inside of that player data, because another mod might share the same names as we do
		player_data.button_calculator = {}

		--- initialize that data
		local data = player_data.button_calculator
		data.current_number = 0
		data.previous_number = 0
		data.operation = ""
	end
	return player_data.button_calculator
end

local function button_calculator(name)
	local data = get_button_calculator_data(name)

	local fs = funspec.new()
	fs:size(size)

	-- the button grid

	--- using containers is nice because it allows us to easily move the button grid wherever we want
	--- also no need for x=0.2+.. y=0.2+..
	fs:container({ padding[1], padding[2] + display_spacing + display_height })
	for y, button_column in ipairs(button_grid) do
		for x, button in ipairs(button_column) do
			--- (x-1) and (y-1) here because lua arrays start at one, and it would be offset
			local button_x, button_y = (x - 1) * true_button_spacing, (y - 1) * true_button_spacing
			--- button label and button name are the same
			fs:button({ button_x, button_y, button_size, button_size }, button, button, false)
		end
	end
	fs:container_end()

	-- the display
	fs:container({ padding[1], padding[2] })
	fs:hypertext(
		{ 0, 0, button_grid_size[1], display_height },
		-- i use string.format here because it looks a LOT nicer than string concatination, you should learn it if you haven't
		("<global valign=bottom><tag name=small size=8><mono><right><small>%s</small>\n%s</mono></right>"):format(
			data.previous_number,
			data.current_number
		)
	)
	fs:container_end()

	local formspec = fs:tostring()
	core.show_formspec(name, "funspec:example_button_calculator", formspec)
end

--- a is the previous number, b is the current number
--- having it like this is better than if/else spam
local operations = {
	["+"] = function(a, b)
		return a + b
	end,
	["-"] = function(a, b)
		return a - b
	end,
	["*"] = function(a, b)
		return a * b
	end,
	["/"] = function(a, b)
		return a / b
	end,
	[""] = function(_, b)
		return b
	end,
}

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "funspec:example_button_calculator" then
		return
	end

	local data = get_button_calculator_data(player)
	for button, _ in pairs(fields) do
		if tonumber(button) or button == "." then
			--- Player can sometimes input invalid stuff like 5..3, so this just turns it into zero
			data.current_number = tonumber(tostring(data.current_number) .. button) or 0
		end
		if operations[button] then
			data.operation = button
			data.previous_number = data.current_number
			data.current_number = 0
		end
	end

	if fields["="] then
		local result = operations[data.operation](data.previous_number or 0, data.current_number or 0)
		data.previous_number = data.current_number
		data.current_number = result
	end

	if not fields.quit then
		--- re-draw the formspec, with the new data, if the user didn't decide to quit
		button_calculator(player:get_player_name())
	end
end)

--- register the chatcommand
core.register_chatcommand("funspec_example_button_calculator", {
	privs = { server = true },
	func = button_calculator,
})
