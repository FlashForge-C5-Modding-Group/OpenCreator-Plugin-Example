-- Example HappyPlugin: a tile and a page on the touchscreen, in Lua. It uses this
-- plugin's other two parts: [oc_hello] in Klipper and /server/oc_hello in Moonraker.
-- Everything Lua can do: https://opencreatorcfw.github.io/happyscreen/plugins/
local page = ui.page {title = "Hello"}

-- Bound to the printer: HappyScreen keeps these up to date, no code runs for it.
-- That is a Klipper object, its field and a format. oc_hello's come from get_status().
page:text {bind = {text = {"oc_hello", "greeting", "%s"}}}
page:text {size = 24, colour = "accent", bind = {text = {"oc_hello", "count", "Hellos so far: %.0f"}}}

local answer = page:text {text = "Tap a button", colour = "dim"}
local buttons = page:row()

buttons:button {
  text = "Say hello",
  colour = "accent",
  on_tap = function()
    -- G-code: the command from klippy/oc_hello.py, which answers in the console
    printer.gcode('OC_HELLO NAME="the touchscreen"', function(_, error)
      answer:set("text", error or "Klipper said it in the console")
    end)
  end,
}

buttons:button {
  text = "Ask Moonraker",
  on_tap = function()
    -- GET /server/oc_hello, the endpoint from moonraker/oc_hello.py
    printer.call("server.oc_hello", {}, function(result, error)
      answer:set("text", error or "Moonraker: " .. result.message)
    end)
  end,
}

-- Kept over a restart
page:switch {
  text = "Say it under the bell too",
  value = storage.get("bell", false),
  on_change = function(_, on) storage.set("bell", on) end,
}

-- Called when the count changes, whoever said hello
local before
printer.watch("oc_hello", "count", function(now)
  if before and now.count > before and storage.get("bell", false) then
    ui.notify("Hello number " .. now.count)
  end
  before = now.count
end)

-- For the home screen: hold a widget there to edit the page, then add this one
ui.tile {
  id = "hello",
  title = "Hello",
  icon = "plugin",
  page = page,
  bind = {value = {"oc_hello", "count", "%.0f"}},
}
