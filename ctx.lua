funspec.metatable.__call = function(_, ...)
	return funspec.new(...)
end
--- CTX operations:
--- [x] tostring(ctx) - generates a formspec
--- [x] indexing: Is a class of funspec.ctx
--- concatination (string): adds that formspec to the funspec
--- concatination (ctx): adds that funspec to the funspec

function funspec.new(user_or_theme_name)
	local theme_name = nil
	if type(user_or_theme_name) == "string" then
		theme_name = user_or_theme_name
	elseif type(user_or_theme_name) == "table" then
		theme_name = funspec.theme.get_users_theme(user_or_theme_name)
	elseif type(user_or_theme_name) == "nil" then
		theme_name = "builtin"
	end
	return setmetatable({
		formspec = {
			("formspec_version[%s]"):format(funspec.FORMSPEC_VERSION),
		},
		theming_enabled = theme_name ~= "builtin",
		theme_name = theme_name,
	}, funspec.ctx.metatable)
end

funspec.ctx = {} -- the ctx namespace, so the result of funspec.new's namespace

function funspec.ctx:tostring()
	return table.concat(self.formspec)
end

---@type metatable
funspec.ctx.metatable = {
	__index = funspec.ctx,
	__tostring = funspec.ctx.tostring,
}
