-- Pull in the wezterm API
local wezterm = require("wezterm")

-- Функция определения текущей раскладки для macOS
local function get_keyboard_layout_mac()
	-- Запуск утилиты issw (/opt/homebrew/bin/issw для Apple Silicon)
	local success, stdout, _ = wezterm.run_child_process({ "/usr/local/bin/issw" })

	if success then
		-- Убираем лишние пробелы и переносы строк
		local layout = stdout:gsub("%s+", "")

		-- Проверяем наличие подстроки в ID раскладки
		if string.match(layout, "Russian") then
			return " RU "
		elseif string.match(layout, "US") or string.match(layout, "ABC") then
			return " EN "
		end
	end
	return " -- " -- На случай ошибки или другой раскладки
end

local function get_keyboard_layout_linux()
	-- Обращаемся к демону раскладок KDE через D-Bus
	local success, stdout, _ = wezterm.run_child_process({
		"qdbus6",
		"org.kde.keyboard",
		"/Layouts",
		"org.kde.KeyboardLayouts.getLayout",
	})

	if success and stdout then
		-- Убираем пробелы и приводим к нижнему регистру (вывод обычно: "ru" или "us")
		local layout = stdout:gsub("%s+", ""):lower()

		if layout == "1" then
			return "RU"
		elseif layout == "0" or layout == "en" then
			return "EN"
		end
	end

	return "--"
end

local config = wezterm.config_builder()
-- Проверяем операционную систему
local is_mac = wezterm.target_triple:find("apple") ~= nil
local is_linux = wezterm.target_triple:find("linux") ~= nil

-- COMMON SETTINGS
config.initial_cols = 120
config.initial_rows = 28
config.harfbuzz_features = { "calt=0" }
config.color_scheme = "Tokyo Night Storm"

-- Настройка полей (в пикселях)
config.window_padding = {
	left = 5, -- отступ слева
	right = 5, -- отступ справа
	top = 5, -- отступ сверху
	bottom = 5, -- отступ снизу
}

-- Keyboard settings
-- config.key_map_preference = "Physical"

-- Tabbar config
config.hide_tab_bar_if_only_one_tab = false
config.use_fancy_tab_bar = false

-- MacOS settings
if is_mac then
	config.key_map_preference = "Physical"
	config.window_decorations = "RESIZE"
	config.native_macos_fullscreen_mode = true
	config.font = wezterm.font_with_fallback({ "JetBrains Mono", "Symbols Nerd Font Mono" })
	config.font_size = 20.0
	config.keys = {
		-- Разделить экран вертикально (новая панель справа) по Cmd + D
		{
			key = "d",
			mods = "SUPER",
			action = wezterm.action.SplitHorizontal({ domain = "CurrentPaneDomain" }),
		},
		-- Разделить экран горизонтально (новая панель снизу) по Cmd + Shift + D
		{
			key = "d",
			mods = "SUPER|SHIFT",
			action = wezterm.action.SplitVertical({ domain = "CurrentPaneDomain" }),
		},
	}
-- Linux settings
elseif is_linux then
	config.enable_wayland = false
	config.window_decorations = "RESIZE"
	config.font = wezterm.font("JetBrains Mono")
	config.font_size = 14.0

-- Unknown OS settings
else
	-- Резервный шрифт для других систем (например, Windows)
	config.font = wezterm.font("Fira Code")
	config.font_size = 13.0
end

-- Путь текущей панели для заголовка вкладки (сокращаем длинные пути по сегментам)
local function tab_path(tab)
	local cwd = tab and tab.active_pane and tab.active_pane.current_working_dir
	if not cwd then
		return " "
	end

	local path = cwd.file_path or ""
	if path == "" then
		return " "
	end

	-- /Users/koks/... -> ~/...
	if path == wezterm.home_dir then
		path = "~"
	elseif path:sub(1, #wezterm.home_dir + 1) == wezterm.home_dir .. "/" then
		path = "~" .. path:sub(#wezterm.home_dir + 1)
	end

	local max_len = 24 -- максимальная длина пути внутри вкладки
	if #path <= max_len then
		return " " .. path .. " "
	end

	-- Если не влезает — оставляем хвост по границам сегментов: …/project/src
	local segments = {}
	for seg in path:gmatch("[^/]+") do
		segments[#segments + 1] = seg
	end
	local tail = segments[#segments] or path
	local i = #segments - 1
	while i >= 1 and #(segments[i] .. "/" .. tail) + 2 <= max_len do
		tail = segments[i] .. "/" .. tail
		i = i - 1
	end
	if i >= 1 then
		tail = "…/" .. tail
	end
	return " " .. tail .. " "
end

-- PLUGINS --
-- Tabline plugin
local tabline = wezterm.plugin.require("https://github.com/michaelbrusegard/tabline.wez")

local tabline_config = {
	options = {
		theme = "Tokyo Night", -- Укажите название вашей темы
		icons_enabled = true,
	},
	sections = {
		-- иконка запущенного во вкладке приложения + путь
		tab_active = {
			"index",
			{ "process", icons_only = true, padding = { left = 1, right = 0 } },
			tab_path,
			{ "zoomed", padding = 0 },
		},
		tab_inactive = {
			"index",
			{ "process", icons_only = true, padding = { left = 1, right = 0 } },
			tab_path,
		},
	},
}
if is_mac then
	-- Вставляем функцию как элемент таблицы в секцию Z (правый край)
	tabline_config.sections.tabline_z = { "domain", get_keyboard_layout_mac }
elseif is_linux then
	tabline_config.sections.tabline_z = { "domain", get_keyboard_layout_linux }
end

tabline.setup(tabline_config)
tabline.apply_to_config(config)
-- Путь во вкладке шире дефолтных 32 символов плагина
config.tab_max_width = 44
-- /Tabline plugin

-- Finally, return the configuration to wezterm:
return config
