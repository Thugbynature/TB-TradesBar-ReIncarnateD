function Trades_LoadLocale(locale)
	local L = {
		enUS = {
			TRADES_LOADED_MSG = "loaded, version |cffffd700%s|r. Type |cff00ccff/tb|r for commands.",
			TRADES_TEXT_LOAD_DEFAULT = "Reset all TradesBar settings and reload the UI?",
			TRADES_TEXT_ADD_SPELL = "Add a spell or ability.",
			TRADES_TEXT_SPELL_ADDED = "%s has been added to TradesBar.",
			TRADES_TEXT_ADD_SPELL_TOOLTIP = "Add a Spell, Item, Toy, Mount, Pet or Macro",
			TRADES_TEXT_TOGGLE = "Left-click to toggle: ",
			TRADES_TEXT_DELETE_HINT = "Right-click to delete",
			TRADES_HELP_MESSAGE1 = "Move bar: Ctrl + Right-Click on the bar or type /tb move",
			TRADES_HELP_MESSAGE2 = "Open settings: Shift + Right-Click on the bar or type /tb config",
			TRADES_HELP_MESSAGE3 = "Show/hide bar: type /tb toggle",
			TRADES_ADD_SPELL_BUTTON1 = "Drop Spell, Item",
			TRADES_ADD_SPELL_BUTTON2 = "or Macro here",

			TRADES_CMD_HEADER = "Available commands:",
			TRADES_CMD_CONFIG = "  |cff00ccff/tb config|r — Open settings window",
			TRADES_CMD_MOVE = "  |cff00ccff/tb move|r — Toggle bar move mode",
			TRADES_CMD_TOGGLE = "  |cff00ccff/tb toggle|r — Show or hide the bar",
			TRADES_CMD_MINIMAP = "  |cff00ccff/tb minimap|r — Show or hide minimap button",
			TRADES_CMD_KEYS = "  |cff00ccff/tb keys|r — Open Keybindings settings",
			TRADES_CMD_RESET = "  |cff00ccff/tb reset|r — Reset all settings to default",

			TradesBar_Config = "TradesBar Re:IncarnateD",
			TradesBar_Main_Bar_Setup = "Main Bar Setup",
			TradesBar_Switch_Order = "Reverse Order",
			TradesBar_Direction = "Horizontal",
			TradesBar_Hide_Bar = "Hide Bar",
			TradesBar_Lock_Bar = "Lock Position",
			TradesBar_Custom = "Custom (LMB: Toggle | RMB: Delete)",
			TradesBar_Built_In = "Built-In (LMB: Toggle)",
			TradesBar_Defaults = "Reset to Default",
			TradesBar_Keybindings = "Keybindings",
			TRADES_KEYBINDINGS_TOOLTIP = "Open WoW Keybindings menu for TradesBar",
			TRADES_BINDING_CONFIG = "Open Settings",
			TradesBar_ScaleText = "Bar Scale",
			TRADES_BAR_DROP = "Drag and drop any spell, item, toy, mount, pet or macro onto this slot.",

			TRADES_MINIMAP_TITLE = "|cffffd700[T.H.U.G.]|r |cff00ccff[TB] TradesBar|r |cffff9900Re:IncarnateD|r",
			TRADES_MINIMAP_LMB = "|cff00ff00Left-Click:|r Toggle Bar",
			TRADES_MINIMAP_RMB = "|cff00ff00Right-Click:|r Open Settings",
			TRADES_MINIMAP_MMB = "|cff00ff00Middle-Click:|r Keybindings",
			TRADES_MOVE_ENABLED = "Move mode enabled. Drag the bar, then Ctrl + Right-Click to lock.",
			TRADES_MOVE_DISABLED = "Move mode disabled. Position saved.",
			TRADES_OPEN_SETTINGS_BTN = "Open TradesBar Settings",

			FOOTER_FEEDBACK = "Found a bug, have a feature request, or want to leave feedback? Visit our CurseForge page – we read every comment and keep our addons updated!",
			BTN_CF_PROJECT = "Addon Page",
			BTN_CF_STUDIO = "All Studio Projects",
			COPY_URL_PROMPT = "Press Ctrl+C to copy the link:",
		},
		ruRU = {
			TRADES_LOADED_MSG = "загружен, версия |cffffd700%s|r. Введите |cff00ccff/tb|r для списка команд.",
			TRADES_TEXT_LOAD_DEFAULT = "Сбросить все настройки TradesBar по умолчанию и перезагрузить интерфейс?",
			TRADES_TEXT_ADD_SPELL = "Добавить заклинание или способность.",
			TRADES_TEXT_SPELL_ADDED = "%s добавлено на панель TradesBar.",
			TRADES_TEXT_ADD_SPELL_TOOLTIP = "Добавить заклинание, предмет, игрушку, маунта, питомца или макрос",
			TRADES_TEXT_TOGGLE = "ЛКМ — вкл/выкл: ",
			TRADES_TEXT_DELETE_HINT = "ПКМ — удалить из списка",
			TRADES_HELP_MESSAGE1 = "Перемещение: Ctrl + ПКМ по панели или команда /tb move",
			TRADES_HELP_MESSAGE2 = "Настройки: Shift + ПКМ по панели или команда /tb config",
			TRADES_HELP_MESSAGE3 = "Скрыть/показать панель: команда /tb toggle",
			TRADES_ADD_SPELL_BUTTON1 = "Перетащите сюда",
			TRADES_ADD_SPELL_BUTTON2 = "навык, предмет, макрос",

			TRADES_CMD_HEADER = "Список доступных команд:",
			TRADES_CMD_CONFIG = "  |cff00ccff/tb config|r — Открыть окно настроек",
			TRADES_CMD_MOVE = "  |cff00ccff/tb move|r — Вкл/выкл режим перемещения панели",
			TRADES_CMD_TOGGLE = "  |cff00ccff/tb toggle|r — Скрыть или показать панель",
			TRADES_CMD_MINIMAP = "  |cff00ccff/tb minimap|r — Скрыть или показать кнопку у миникарты",
			TRADES_CMD_KEYS = "  |cff00ccff/tb keys|r — Открыть назначение клавиш",
			TRADES_CMD_RESET = "  |cff00ccff/tb reset|r — Сбросить все настройки по умолчанию",

			TradesBar_Config = "TradesBar Re:IncarnateD",
			TradesBar_Main_Bar_Setup = "Основные настройки панели",
			TradesBar_Switch_Order = "Обратный порядок",
			TradesBar_Direction = "Горизонтально",
			TradesBar_Hide_Bar = "Скрыть панель",
			TradesBar_Lock_Bar = "Закрепить",
			TradesBar_Custom = "Свои (ЛКМ: Вкл/Выкл | ПКМ: Удалить)",
			TradesBar_Built_In = "Встроенные (ЛКМ: Вкл/Выкл)",
			TradesBar_Defaults = "Сбросить настройки",
			TradesBar_Keybindings = "Назначение клавиш",
			TRADES_KEYBINDINGS_TOOLTIP = "Открыть меню назначения клавиш WoW для TradesBar",
			TRADES_BINDING_CONFIG = "Открыть настройки",
			TradesBar_ScaleText = "Масштаб панели",
			TRADES_BAR_DROP = "Перетащите мышью заклинание, предмет, игрушку, маунта, питомца или макрос в эту ячейку.",

			TRADES_MINIMAP_TITLE = "|cffffd700[T.H.U.G.]|r |cff00ccff[TB] TradesBar|r |cffff9900Re:IncarnateD|r",
			TRADES_MINIMAP_LMB = "|cff00ff00ЛКМ:|r Скрыть/показать панель",
			TRADES_MINIMAP_RMB = "|cff00ff00ПКМ:|r Открыть настройки",
			TRADES_MINIMAP_MMB = "|cff00ff00СКМ:|r Назначение клавиш",
			TRADES_MOVE_ENABLED = "Режим перемещения включён. Перетащите панель и нажмите Ctrl + ПКМ для фиксации.",
			TRADES_MOVE_DISABLED = "Режим перемещения выключен. Позиция сохранена.",
			TRADES_OPEN_SETTINGS_BTN = "Открыть окно настроек TradesBar",

			FOOTER_FEEDBACK = "Нашли баг, есть идея или хотите оставить отзыв? Заходите на нашу страницу CurseForge – мы читаем каждый комментарий и регулярно обновляем аддоны!",
			BTN_CF_PROJECT = "Страница аддона",
			BTN_CF_STUDIO = "Все проекты студии",
			COPY_URL_PROMPT = "Нажмите Ctrl+C, чтобы скопировать ссылку:",
		},
	}

	for var, value in pairs(L["enUS"]) do
		_G[var] = value
	end
	if L[locale] then
		for var, value in pairs(L[locale]) do
			_G[var] = value
		end
	end
	Trades_LoadLocale = nil
end
