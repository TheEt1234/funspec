--- A paint program
--- Maybe lacking in features
--- Somewhat inspired by mindustry's erekir canvas editor

--- All users edit one image
--- Due to formspec limitations, detecting where the mouse cursor is, 
--- So, important note: formspecs were NOT made for this, but how else am i gonna showcase the colorpicker :(

local padding = { 0.2, 0.2 }
local image_formspec_size = { 16, 16 } -- be aware of floating point limitations when setting this to a value not equal to image_size, the formspec will also be huge if the pixel size cannot be greately represented (example if its 1/3, the formspec will be a huge mess)
local image_size = { 16, 16 }


local image = {}

local function paint_program() end
