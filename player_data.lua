--- temporary player data: player data that gets removed when the player leaves

funspec.player_data = setmetatable({}, {
	__call = function(_, ...)
		local player = ...
		local name
		if type(player) == "string" then
			name = player
		elseif type(player) == "table" or type(player) == "userdata" then
			name = player:get_player_name()
		else
			error("funspec.player_data(player): supply an ObjectRef or a string")
		end
		return funspec.player_data[name]
	end,
})

core.register_on_joinplayer(function(ref)
	local name = ref:get_player_name()
	funspec.player_data[name] = {}
end)

core.register_on_leaveplayer(function(ref)
	local name = ref:get_player_name()
	funspec.player_data[name] = nil
end)
