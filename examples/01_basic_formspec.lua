--- i don't think i need to explain this one

local function basic_formspec(name)
	local fs = funspec.new()
	fs:size({ 10, 10 })
	fs:label({ 0.2, 0.2 }, "Hello world")

	local formspec = fs:tostring()
	core.show_formspec(name, "funspec:basic_formspec", formspec)
end

core.register_chatcommand("funspec_example_basic_formspec", {
	privs = { server = true },
	func = basic_formspec,
})
