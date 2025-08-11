---@diagnostic disable: unused-local
local fmt = string.format
local str = tostring
local ins = table.insert
---@type function
local esc = core.formspec_escape
local function escall(t)
	for k, v in ipairs(t) do
		t[k] = esc(v)
	end
	return t
end

--- If the bounds are a rectangle {x, y, w, h} or a position {x, y}
local function is_rect(bounds)
	return #bounds == 4
end

--- [B]ounds to [s]tring
local function b2s(bounds)
	if not is_rect(bounds) then -- so a position
		return fmt("%s,%s", bounds[1], bounds[2])
	else
		return fmt("%s,%s;%s,%s", bounds[1], bounds[2], bounds[3], bounds[4])
	end
end

function funspec.ctx:add_formspec(fs)
	ins(self.formspec, fs)
end

function funspec.ctx:size(size, fixed_size)
	ins(self.formspec, fmt("size[%s%s]", b2s(size), fixed_size and (";" .. str(fixed_size)) or ""))
end

function funspec.ctx:position(pos)
	ins(self.formspec, fmt("position[%s]", b2s(pos)))
end

function funspec.ctx:anchor(pos)
	ins(self.formspec, fmt("anchor[%s]", b2s(pos)))
end

function funspec.ctx:padding(pos)
	ins(self.formspec, fmt("padding[%s]", b2s(pos)))
end

function funspec.ctx:no_prepend()
	ins(self.formspec, "no_prepend[]")
end

function funspec.ctx:allow_close(bool)
	ins(self.formspec, fmt("allow_close[%s]", str(bool)))
end

function funspec.ctx:container(pos)
	ins(self.formspec, fmt("container[%s]", b2s(pos)))
end

function funspec.ctx:container_end()
	ins(self.formspec, "container_end[]")
end

function funspec.ctx:scroll_container(bounds, name, orientation, factor, content_padding)
	local container = fmt("scroll_container[%s;%s;%s"):format(b2s(bounds), name, orientation)
	if factor then
		container = fmt("%s;%s", container, factor)
	end
	if content_padding then
		content_padding = fmt("%s;%s", container, content_padding)
	end
	container = container .. "]"
	ins(self.formspec, container)
end

function funspec.ctx:scroll_container_end()
	ins(self.formspec, "scroll_container_end[]")
end

function funspec.ctx:list(bounds, location, list_name, starting_item_index)
	ins(
		self.formspec,
		fmt(
			"list[%s;%s;%s%s]",
			esc(location),
			esc(list_name),
			b2s(bounds),
			starting_item_index and (";" .. starting_item_index) or ""
		)
	)
end

function funspec.ctx:listring(location, list_name)
	if location == nil then
		ins(self.formspec, "listring[]")
	else
		ins(self.formspec, fmt("listring[%s;%s", esc(location), esc(list_name)))
	end
end

--- Use theme overrides if you want bgcolor/fontcolor
function funspec.ctx:element_tooltip(name, text)
	ins(self.formspec, fmt("tooltip[%s;%s]", esc(name), esc(text)))
end
function funspec.ctx:area_tooltip(bounds, text)
	ins(self.formspec, fmt("tooltip[%s;%s]", b2s(bounds), esc(text)))
end

function funspec.ctx:image(bounds, texture_name, middle)
	ins(self.formspec, fmt("image[%s;%s%s]", b2s(bounds), esc(texture_name), middle and (";" .. middle) or ""))
end
function funspec.ctx:item_image(bounds, item_name)
	ins(self.formspec, fmt("item_image[%s;%s]", b2s(bounds), esc(item_name)))
end

--- When the horizontal space is running low
--- and the source code starts to grow
--- and the functions that you know
--- seem like fantasy... okay no that is super stupid but "don't forget i am with you in the dark" sounds like a great thing to put in a code comment

function funspec.ctx:animated_image(bounds, texture_name, frame_count, frame_duration, frame_start, middle, event_name)
	ins(
		self.formspec,
		fmt(
			"animated_image[%s;%s;%s;%s;%s;%s%s]",
			bounds,
			event_name or "_animated_image",
			esc(texture_name),
			frame_count,
			frame_duration,
			frame_start or "",
			middle and (";" .. middle) or ""
		)
	)
end

function funspec.ctx:model(
	bounds,
	mesh,
	textures,
	rotation,
	continuous,
	mouse_control,
	frame_loop_range,
	animation_speed,
	styling_name
)
	-- Ah yes....
	-- i love my formspecs
	ins(
		self.formspec,
		fmt(
			"model[%s;%s;%s;%s;%s;%s;%s;%s;%s]",
			b2s(bounds),
			styling_name or "_model",
			esc(mesh),
			table.concat(escall(textures), ","),
			rotation or "",
			str(continuous or false),
			str(mouse_control or true),
			frame_loop_range or "",
			animation_speed or 0
		)
	)
end

function funspec.ctx:field(bounds, name, label, params)
	params = params or {}
	local type = "field"
	if params.password_field then
		assert(not params.default, "pwdfield[] does not support default values")
		type = "pwdfield"
	end

	if params.close_on_enter ~= true then
		ins(self.formspec, fmt("field_close_on_enter[%s;false]", name))
	end
	if params.enter_after_edit ~= false then
		ins(self.formspec, fmt("field_close_on_enter[%s;true]", name))
	end
	ins(
		self.formspec,
		fmt(
			"%s[%s;%s;%s%s]",
			type,
			b2s(bounds),
			name,
			esc(label or ""),
			params.default and (";" .. esc(params.default)) or ""
		)
	)
end

function funspec.ctx:textarea(bounds, name, label, default)
	ins(self.formspec, fmt("textarea[%s;%s;%s;%s]", b2s(bounds), name or "", esc(label or ""), esc(default or "")))
end

--- Also is an area label at the same time, HOW COOL IS THAT
function funspec.ctx:label(pos, text)
	ins(self.formspec, fmt("label[%s;%s]", b2s(pos), esc(text)))
end

function funspec.ctx:vertlabel(pos, text)
	ins(self.formspec, fmt("vertlabel[%s;%s]", b2s(pos), esc(text)))
end

function funspec.ctx:hypertext(bounds, text, name)
	ins(self.formspec, fmt("hypertext[%s;%s;%s]", b2s(bounds), name or "", esc(text)))
end

function funspec.ctx:button(bounds, name, label, exit)
	local type = "button"
	if exit then
		type = "button_exit"
	end
	ins(self.formspec, fmt("%s[%s;%s;%s]", type, b2s(bounds), name, esc(label)))
end

function funspec.ctx:url_button(bounds, name, label, url, exit)
	local type = "button_url"
	if exit then
		type = "button_url_exit"
	end
	ins(self.formspec, fmt("%s[%s;%s;%s;%s]", b2s(bounds), name, esc(label), esc(url)))
end

function funspec.ctx:image_button(bounds, texture_name, name, label, exit)
	local type = "image_button"
	if exit then
		type = "image_button_exit"
	end
	ins(self.formspec, fmt("%s[%s;%s;%s;%s]", type, b2s(bounds), esc(texture_name), name, esc(label or "")))
end

function funspec.ctx:item_image_button(bounds, item_name, name, label)
	ins(self.formspec, fmt("%s[%s;%s;%s;%s]", type, b2s(bounds), esc(item_name), name, esc(label or "")))
end

function funspec.ctx:tabheader(bounds, name, tabs, current_tab)
	ins(self.formspec, fmt("tabheader[%s;%s;%s;%s]", b2s(bounds), name, table.concat(escall(tabs), ","), current_tab))
end

function funspec.ctx:box(bounds, color)
	ins(self.formspec, fmt("box[%s;%s]", b2s(bounds), color and esc(color) or ""))
	core.debug(dump(self.formspec[#self.formspec]))
end

function funspec.ctx:dropdown(bounds, name, items, selected_idx, index_event)
	ins(
		self.formspec,
		fmt(
			"dropdown[%s;%s;%s;%s;%s]",
			b2s(bounds),
			name,
			table.concat(escall(items), ","),
			selected_idx,
			str(index_event)
		)
	)
end
function funspec.ctx:checkbox(pos, name, label, selected)
	ins(self.formspec, ("checkbox[%s;%s;%s;%s]"):format(b2s(pos), name, esc(label), selected and str(selected) or ""))
end
function funspec.ctx:scrollbar(bounds, orientation, name, value, options)
	if options then
		local processed_options = {}
		for k, v in pairs(options) do
			ins(processed_options, fmt("%s=%s", k, v))
		end
		ins(self.formspec, fmt("scrollbaroptions[%s]", table.concat(escall(processed_options), ";")))
	end
	ins(self.formspec, fmt("scrollbar[%s;%s;%s;%s]", b2s(bounds), orientation, name, value))
end
function funspec.ctx:table(bounds, name, cells, selected_idx, columns, options)
	if options then
		local options = {}
		for k, v in pairs(options) do
			ins(options, fmt("%s=%s", k, v))
		end
		ins(self.formspec, fmt("tableoptions[%s]", table.concat(escall(options), ";")))
	end
	if columns then
		local columns_builder = {}
		for _, input_column in ipairs(columns) do
			local column = {}
			ins(column, input_column.type)
			for k, v in pairs(input_column.options) do
				ins(column, fmt("%s=%s", k, v))
			end
			ins(columns_builder, table.concat(column, ","))
		end
		ins(self.formspec, fmt("tablecolumns[%s]", table.concat(columns_builder, ";")))
	end
	ins(self.formspec, fmt("table[%s;%s;%s;%s]", b2s(bounds), table.concat(escall(cells), ","), selected_idx))
end
function funspec.ctx:style(by_type, names, properties)
	local type = "style"
	if by_type then
		type = "style_type"
	end

	local options = {}
	for k, v in pairs(properties) do
		ins(options, fmt("%s=%s", k, v))
	end

	ins(self.formspec, fmt("%s[%s;%s]", type, table.concat(escall(names), ","), table.concat(escall(options), ";")))
	core.debug(self.formspec[#self.formspec])
end
function funspec.ctx:focus(name, force)
	ins(self.formspec, fmt("set_focus[%s;%s", name, str(force)))
end
