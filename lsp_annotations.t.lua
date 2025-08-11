---@meta _
---@diagnostic disable: unused-local
error("This is for lua_lsp, also serves as documentation")

--- The position, for things like labels
--- {X,Y}
---@class funspec_pos: {[1]:number, [2]:number}

--- Bounds for things like scroll containers or text areas
--- {X,Y,W,H}
---@class funspec_bounds: {[1]:number, [2]:number, [3]:number, [4]:number}

------------------------------
--- # funspec.ctx.* API # ---

--- Think of it as the form
--- Call functions on it to add things to the form
---@class funspec_context
---@field formspec string[]
---@field theming_enabled boolean Change with ctx:allow_theming, feel free to do so multiple times
---@field theme_name string
funspec.ctx = {}
funspec.ctx.metatable = { __index = funspec.ctx }

------------------------------
--- # funspec.layout.* API #

--- TODO: Some auto layouting stuff, see what godot has

--- Autolayouting here works in a strange way
--- It relies on transforming functions from f(bounds, ...) to f(...)(bounds)
--- This definitely isn't the nicest way to do this, but better than nothing i hope

------------------------------

--- # funspec.* API # ---

---@class funspec
funspec = {}

---@type number
funspec.FORMSPEC_VERSION = funspec.FORMSPEC_VERSION

--- Begins creating a formspec
-- Without a theme
---@return funspec_context
function funspec.new() end

--- Begins creating a formspec
--- With the theme specified by `theme_name`
---@param theme_name string
---@return funspec_context
function funspec.new(theme_name) end

--- Begins creating a formspec
--- With the theme specified by user
---@param user table ObjectRef
---@return funspec_context
function funspec.new(user) end

--- Recomendation: `local p = funspec.position`
---@param x number
---@param y number
---@return funspec_pos
function funspec.position(x, y) end

--- Recomendation: `local p = funspec.position`
---@param v {x:number, y:number}
---@return funspec_pos
function funspec.position(v) end

--- Recomendation: `local r = funspec.rect`
--- Returns {x, y, w, h}
---@param x number
---@param y number
---@param w number
---@param h number
---@return funspec_bounds
function funspec.rect(x, y, w, h) end

--- Recomendation: `local r = funspec.rect`
--- Returns {x, y, w, h}
---@param v1 {x:number, y:number}|funspec_pos
---@param v2 {x:number, y:number}|funspec_pos
---@return funspec_bounds
function funspec.rect(v1, v2) end

--- Runs the examples in `examples/`, they will register a bunch of chatcommands
--- Use with //lua funspec.run_examples()
function funspec.run_examples() end

--- Temporary player data, gets created when player joins, clears after player leaves
---@param player table|userdata|string
---@return table
function funspec.player_data(player) end

------------------------------
--- # ELEMENTS # ---

--- WARN: Some functions have the order of arguments swapped, in the order of the ones you are the most likely to use
--- Example: hypertext[x,y;w,h;name;text] -> ctx:hypertext(bounds, text, name)

--- Is funspec not fun?
---@param fs string
function funspec.ctx:add_formspec(fs) end

--- Sets the size of the funspec
---@param size funspec_pos
---@param fixed_size boolean? If you don't know what it does, don't use it, it changes something with positioning
function funspec.ctx:size(size, fixed_size) end

--- LT docs:
---
--- * Must be used after size element.
--- * Defines the position on the game window of the formspec's anchor point.
--- * For X and Y, 0.0 and 1.0 represent opposite edges of the game window, for example:
---   * [0.0, 0.0] sets the position to the top left corner of the game window.
---   * [1.0, 1.0] sets the position to the bottom right of the game window.
--- * Defaults to the center of the game window [0.5, 0.5].
---@param pos funspec_pos
function funspec.ctx:position(pos) end

--- LT docs:
---
--- * Must be used after both size and position (if present) elements.
--- * Defines the location of the anchor point within the formspec.
--- * For X and Y, 0.0 and 1.0 represent opposite edges of the formspec, for example:
---   * [0.0, 1.0] sets the anchor to the bottom left corner of the formspec.
---   * [1.0, 0.0] sets the anchor to the top right of the formspec.
--- * Defaults to the center of the formspec [0.5, 0.5].
--- * position and anchor elements need suitable values to avoid a formspec extending off the game window due to particular game window sizes.
---@param pos funspec_pos
function funspec.ctx:anchor(pos) end

--- LT DOCS:
--- * Must be used after the size, position, and anchor elements (if present).
--- * Defines how much space is padded around the formspec if the formspec tries to increase past the size of the screen and coordinates have to be shrunk.
--- * For X and Y, 0.0 represents no padding (the formspec can touch the edge of the screen), and 0.5 represents half the screen (which forces the coordinate size to 0). If negative, the formspec can extend off the edge of the screen.
--- * Defaults to [0.05, 0.05].
---@param pos funspec_pos
function funspec.ctx:padding(pos) end

function funspec.ctx:no_prepend() end

--- LT DOCS:
--- * When set to false, the formspec will not close when the user tries to close it with the Escape key or similar. Default true.
--- * The formspec can still be closed with *_exit[] elements and core.close_formspec(), regardless of this setting.
---@param bool boolean
function funspec.ctx:allow_close(bool) end

---@param pos funspec_pos
function funspec.ctx:container(pos) end

function funspec.ctx:container_end() end

-- LT docs:
-- * Start of a scroll_container block. All contained elements will ...
--   * take the scroll_container coordinate as position origin,
--   * be additionally moved by the current value of the scrollbar with the name
--     `scrollbar name` times `scroll factor` along the orientation `orientation` and
--   * be clipped to the rectangle defined by `X`, `Y`, `W` and `H`.
-- * `orientation`: possible values are `vertical` and `horizontal`.
-- * `scroll factor`: optional, defaults to `0.1`.
-- * `content padding`: (optional), in formspec coordinate units
--   * If specified, the scrollbar properties `max` and `thumbsize` are calculated automatically
--     based on the content size plus `content padding` at the end of the container. `min` is set to 0.
--   * Negative `scroll factor` is not supported.
--   * When active, `scrollbaroptions[]` has no effect on the affected properties.
--   * Defaults to empty value (= disabled).
-- * Nesting is possible.
-- * Some elements might work a little different if they are in a scroll_container.
-- * Note: If you want the scroll_container to actually work, you also need to add a
--   scrollbar element with the specified name. Furthermore, it is highly recommended
--   to use a scrollbaroptions element on this scrollbar.
---@param bounds funspec_bounds
---@param name string
---@param orientation "vertical"|"horizontal"
---@param factor number?
---@param content_padding number?
function funspec.ctx:scroll_container(bounds, name, orientation, factor, content_padding) end

function funspec.ctx:scroll_container_end() end

-- LT docs:
-- * Show an inventory list if it has been sent to the client.
-- * If the inventory list changes (eg. it didn't exist before, it's resized, or its items
--   are moved) while the formspec is open, the formspec element may (but is not guaranteed
--   to) adapt to the new inventory list.
-- * Item slots are drawn in a grid from left to right, then up to down, ordered
--   according to the slot index.
-- * `W` and `H` are in inventory slots, not in coordinates.
-- * `starting item index` (Optional): The index of the first (upper-left) item to draw.
--   Indices start at `0`. Default is `0`.
-- * The number of shown slots is the minimum of `W*H` and the inventory list's size minus
--   `starting item index`.
-- * **Note**: With the new coordinate system, the spacing between inventory
--   slots is one-fourth the size of an inventory slot by default. Also see
--   [Styling Formspecs](#styling-formspecs) for changing the size of slots and spacing.
---@param bounds funspec_bounds
---@param location "context"|"current_player"|"player:<name>"|"nodemeta:<X>,<Y>,<Z>"|"detached:<name>"|string
---@param list_name "main"|"craft"|"craftpreview"|"craftresult"|"hand"|string
---@param starting_item_index integer?
function funspec.ctx:list(bounds, location, list_name, starting_item_index) end

--- LT Docs:
-- * Appends to an internal ring of inventory lists.
-- * Shift-clicking on items in one element of the ring
--   will send them to the next inventory list inside the ring
-- * The first occurrence of an element inside the ring will
-- determine the inventory where items will be sent to
---@param location? "context"|"current_player"|"player:<name>"|"nodemeta:<X>,<Y>,<Z>"|"detached:<name>"|string
---@param list_name? "main"|"craft"|"craftpreview"|"craftresult"|"hand"|string
function funspec.ctx:listring(location, list_name) end

---@param name string
---@param text string
function funspec.ctx:element_tooltip(name, text) end

---@param bounds funspec_bounds
---@param text string
function funspec.ctx:area_tooltip(bounds, text) end

---@param bounds funspec_bounds
---@param texture_name string
---@param middle number?
function funspec.ctx:image(bounds, texture_name, middle) end

---@param bounds funspec_bounds
---@param item_name string
function funspec.ctx:item_image(bounds, item_name) end

--- LT docs:
-- * Show an animated image. The image is drawn like a "vertical_frames" tile
--   animation (See [Tile animation definition](#tile-animation-definition)), but uses a frame count/duration for simplicity
-- * `name`: Element name to send when an event occurs. The event value is the index of the current frame.
-- * `texture name`: The image to use.
-- * `frame count`: The number of frames animating the image.
-- * `frame duration`: Milliseconds between each frame. `0` means the frames don't advance.
-- * `frame start` (optional): The index of the frame to start on. Default `1`.
-- * `middle` (optional): Makes the image render in 9-sliced mode and defines the middle rect.
--     * Requires formspec version >= 6.
--     * See `background9[]` documentation for more information.
---@param bounds funspec_bounds
---@param texture_name string
---@param frame_count integer
---@param frame_duration integer miliseconds, 0 means frames don't advance
---@param frame_start integer?
---@param middle number?
---@param event_name string? Sends events? the event value is the index of the current frame, i am unsure what this does, but if omitted it is _animated_image_<garbage>
function funspec.ctx:animated_image(
	bounds,
	texture_name,
	frame_count,
	frame_duration,
	frame_start,
	middle,
	event_name
)
end

--- The amount of arguments that are needed here is beautiful
--- Really shows you the amount of care that was put into making the formspec memorable
--- anyway... LT DOCS:
-- * Show a mesh model.
-- * `name`: Element name that can be used for styling
-- * `mesh`: The mesh model to use.
-- * `textures`: The mesh textures to use according to the mesh materials.
--    Texture names must be separated by commas.
-- * `rotation` (Optional): Initial rotation of the camera, format `x,y`.
--   The axes are euler angles in degrees.
-- * `continuous` (Optional): Whether the rotation is continuous. Default `false`.
-- * `mouse control` (Optional): Whether the model can be controlled with the mouse. Default `true`.
-- * `frame loop range` (Optional): Range of the animation frames.
--     * Defaults to the full range of all available frames.
--     * Syntax: `<begin>,<end>`
-- * `animation speed` (Optional): Sets the animation speed. Default 0 FPS.
---@param bounds funspec_bounds
---@param mesh string
---@param textures string[]
---@param rotation "x,y"|string?
---@param continuous boolean?
---@param mouse_control boolean?
---@param frame_loop_range "<begin>,<end>"|string?
---@param animation_speed number?
---@param styling_name string? a name used for styling, by default _model_<garbage>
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
end

---@class funspec_field_params
---@field default? string Password fields don't have this
---@field password_field? boolean Becomes pwdfield instead of field
---@field enter_after_edit? boolean On android, being done with editing a field simulates an `enter` keypress, FUNSPEC CHANGES THE DEFAULT TO `true`
---@field close_on_enter? boolean FUNSPEC CHANGES THIS DEFAULT TO `false`

---@see funspec_field_params
--- field[]/pwdfield[]
--- field_close_on_enter defaults to false here
--- field_enter_after_edit defaults to true here
---@param bounds funspec_bounds
---@param name string
---@param label string?
---@param extra_parameters funspec_field_params?
function funspec.ctx:field(bounds, name, label, extra_parameters) end

--- LT Docs:
-- * Same as fields above, but with multi-line input
-- * Text is wrapped to fit within the given bounds.
-- * If the text overflows, a vertical scrollbar is added.
-- * If the name is empty, the textarea is read-only and
--   the background is not shown, which corresponds to a multi-line label.
--   See also `label[<X>,<Y>;<W>,<H>;<label>]` for an alternative.
---@param bounds funspec_bounds
---@param label string?
---@param default string?
---@param name string? If left nil, textarea is read-only
function funspec.ctx:textarea(bounds, name, label, default) end

---@param pos funspec_pos
---@param text string
function funspec.ctx:label(pos, text) end

---@param pos funspec_pos
---@param text string
function funspec.ctx:vertlabel(pos, text) end

--- LT Docs:
-- * The "area label" formspec element displays the text set in `label`
--   at the specified position and size.
-- * Text is wrapped to fit within the given bounds.
-- * If the text overflows, it is currently simply truncated, but this behavior is
--   subject to change. There is no scrollbar.
-- * See also `textarea` for an alternative.
-- * Only available with the new coordinate system.
---@param bounds funspec_bounds
---@param text string
function funspec.ctx:label(bounds, text) end

---@param bounds funspec_bounds
---@param text string
---@param name string?
function funspec.ctx:hypertext(bounds, text, name) end

---@param bounds funspec_bounds
---@param name string
---@param label string
---@param exit boolean? exits after clicking
function funspec.ctx:button(bounds, name, label, exit) end

---@param bounds funspec_bounds
---@param name string
---@param label string
---@param url "http://"|"https://"|string
---@param exit boolean? exits after clicking
function funspec.ctx:url_button(bounds, name, label, url, exit) end

--- Consider icon_button instead, as that has theming support
--- Use this only if you must
---@param bounds funspec_bounds
---@param name string
---@param texture_name string
---@param label string?
---@param exit boolean?
function funspec.ctx:image_button(bounds, texture_name, name, label, exit) end

---@param bounds funspec_bounds
---@param item_name string
---@param name string
---@param label string?
function funspec.ctx:item_image_button(bounds, item_name, name, label) end

--- `transparent` is reserved for theming
---@param bounds funspec_bounds
---@param name string
---@param elements string[]
---@param selected_idx number?
function funspec.ctx:textlist(bounds, name, elements, selected_idx) end

--- `transparent` and `draw_border` are reserved for theming
---@param bounds funspec_pos|funspec_bounds
---@param name string
---@param tabs string[]
---@param current_tab integer
function funspec.ctx:tabheader(bounds, name, tabs, current_tab) end

---@param bounds funspec_bounds
---@param color string? If unspecified, box styling will be used
function funspec.ctx:box(bounds, color) end

---@param bounds funspec_bounds
---@param name string
---@param items string[]
---@param selected_idx integer
---@param index_event boolean? if true, the event becomes the selected item index, if false (default) it's the selected item value
function funspec.ctx:dropdown(bounds, name, items, selected_idx, index_event) end

--- They are positioned from the center for some reason, have fun, also no way to set width/height
---@param pos funspec_pos
---@param name string
---@param label string
---@param selected boolean?
function funspec.ctx:checkbox(pos, name, label, selected) end

-- * Sets options for all following `scrollbar[]` elements
---@class scrollbar_options
-- * Sets scrollbar minimum value, defaults to `0`.
---@field min? integer
-- * Sets scrollbar maximum value, defaults to `1000`.
--   If the max is equal to the min, the scrollbar will be disabled.
---@field max? integer
--     * Sets scrollbar step value when the arrows are clicked or the mouse wheel is
--       scrolled.
--     * If this is set to a negative number, the value will be reset to `10`.
---@field smallstep? integer
-- * Sets scrollbar step value used by page up and page down.
-- * If this is set to a negative number, the value will be reset to `100`.
---@field largestep? integer
-- * Sets size of the thumb on the scrollbar. Size is calculated in the number of
--   units the thumb spans out of the range of the scrollbar values.
-- * Example: If a scrollbar has a `min` of 1 and a `max` of 100, a thumbsize of 10
--   would span a tenth of the scrollbar space.
-- * If this is set to zero or less, the value will be reset to `1`.
---@field thumbsize? integer
-- * Whether to show the arrow buttons on the scrollbar. `default` hides the arrows
--   when the scrollbar gets too small, but shows them otherwise.
---@field arrows? "show"|"hide"|"default"

--- Also includes scrollbaroptions[]
--- LT DOCS:
-- * Show a scrollbar using options defined by the previous `scrollbaroptions[]`
-- * There are two ways to use it:
--     1. handle the changed event (only changed scrollbar is available)
--     2. read the value on pressing a button (all scrollbars are available)
-- * `orientation`: `vertical`/`horizontal`. Default horizontal.
-- * Fieldname data is transferred to Lua
-- * Value of this trackbar is set to (`0`-`1000`) by default
-- * See also `core.explode_scrollbar_event`
---@param bounds funspec_bounds
---@param orientation "vertical"|"horizontal"
---@param name string
---@param value number?
---@param options scrollbar_options?
function funspec.ctx:scrollbar(bounds, orientation, name, value, options) end

---@class tableoptions
-- * default text color (`ColorString`), defaults to `#FFFFFF`
---@field color? string
-- * table background color (`ColorString`), defaults to `#000000`
---@field background? string
-- * should the table be drawn with a border? (default: `true`)
-- Themes may (and should) force this to be false
---@field border? boolean
-- * highlight background color (`ColorString`), defaults to `#466432`
---@field highlight? string
-- * highlight text color (`ColorString`), defaults to `#FFFFFF`
---@field highlight_text? string
-- * all subtrees up to `depth < value` are open (default value = `0`)
-- * only useful when there is a column of type "tree"
---@field opendepth? integer

---@class tablecolumn_option
-- * for `text` and `image`: content alignment within cells.
--   Available values: `left` (default), `center`, `right`, `inline`
---@field align? "left"|"right"|"center"|"inline"
-- * for `text` and `image`: minimum width in em (default: `0`)
-- * for `indent` and `tree`: indent width in em (default: `1.5`)
---@field width? number
-- * `padding=<value>`: padding left of the column, in em (default `0.5`).
--   Exception: defaults to 0 for indent columns
---@field padding? number
---* `tooltip=<value>`: tooltip text (default: empty)
---@field tooltip? string
-- * `image` column options:
--     * `0=<value>` sets image for image index 0
--     * `1=<value>` sets image for image index 1
--     * `2=<value>` sets image for image index 2
--     * and so on; defined indices need not be contiguous. empty or
--       non-numeric cells are treated as `0`.
---@field images? table<integer, string>
-- * `color` column options:
--     * `span=<value>`: number of following columns to affect
--       (default: infinite).
---@field span? number

--- Themes may mess with table options
---@param bounds funspec_bounds
---@param name string
---@param cells string[]
---@param selected_idx integer
---@param columns {type:"text"|"image"|"color"|"indent"|"tree", options:tablecolumn_option}[]
---@param options tableoptions
function funspec.ctx:table(bounds, name, cells, selected_idx, columns, options) end

--- write-only code xDDDD
---@class style_properties:{[string]:any}
---@field noclip? boolean
---@field borderwidths? string
---@field bordercolors? string
---@field colors? string
---@field alpha? boolean
---@field bgimg_middle? string
---@field bgimg? string
---@field bgcolor? string
---@field font? "normal"|"mono"|"normal,italic"|"mono,italic"|"normal,bold"|"mono,bold"
---@field font_size? string|number
---@field border? boolean
---@field content_offset? string
---@field padding? string
---@field sound? string
---@field textcolor? string
---@field spacing? string
---@field fgimg? string
---@field fgimg_middle? string

--- how amazing, at least they are slightly powerful
--- Still better than CSS (lie)
---@param by_type boolean use style_type[] instead of style[]
---@param names string[] can do name:hovered+pressed for example
---@param properties style_properties
function funspec.ctx:style(by_type, names, properties) end

-- * Sets the focus to the element with the same `name` parameter.
-- * **Note**: This element must be placed before the element it focuses.
-- * `force` (optional, default `false`): By default, focus is not applied for
--   re-sent formspecs with the same name so that player-set focus is kept.
--   `true` sets the focus to the specified element for every sent formspec.
-- * The following elements have the ability to be focused:
--     * checkbox
--     * button
--     * button_exit
--     * image_button
--     * image_button_exit
--     * item_image_button
--     * table
--     * textlist
--     * dropdown
--     * field
--     * pwdfield
--     * textarea
--     * scrollbar
---@param name string
---@param force boolean
function funspec.ctx:focus(name, force) end

------------------------------
--- # Custom elements # ---

--- Enables/disables funspec theming
---@param bool boolean
function funspec.ctx:enable_theming(bool) end

------------------------------
--- # TODO for theming # ---

--- tooltip bgcolor/fontcolor
--- listcolors[]
--- bgcolor[]
--- background/9[]
--- ctx:icon_button ctx:icon and icons
