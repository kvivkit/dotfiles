vim.g.loaded_python3_provider = 0

local opt = vim.opt

-- Отступы и табуляция
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true
opt.smarttab = true

-- Текст
opt.textwidth = 120
opt.colorcolumn = "120"
opt.wrap = true -- Перенос длинных строк
-- Настройки невидимых символов
--opt.list = true
--opt.listchars = "eol:.,tab:>-,trail:~,extends:>,precedes:<"

-- Отображение
opt.number = true
opt.relativenumber = true
opt.numberwidth = 2
opt.fillchars = { eob = " " }
opt.termguicolors = true
opt.mouse = "a"
opt.cursorline = true
opt.signcolumn = "yes:1" -- Всегда показывать колонку знаков (для Git/ошибок) без скачков
opt.scrolloff = 8

-- Файлы и буферы
opt.undofile = true
opt.swapfile = false
opt.undodir = vim.fn.stdpath("cache") .. "/undo/"
opt.clipboard = "unnamedplus"

-- Поиск
opt.hlsearch = true
opt.incsearch = true
opt.ignorecase = true
opt.smartcase = true

-- Отключение автоматического добавления комментариев на новой строке
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function() vim.opt.formatoptions:remove({ "c", "r", "o" }) end,
})

local sysname = vim.uv.os_uname().sysname

if sysname == "Darwin" then
  -- Настройки для macOS
  local macos_issw_group = vim.api.nvim_create_augroup("MacosIsswSelect", { clear = true })

  vim.api.nvim_create_autocmd({ "InsertLeave", "CmdlineLeave" }, {
    group = macos_issw_group,
    callback = function()
      -- Подставьте сюда ID вашей английской раскладки, полученный из команды issw
      vim.fn.jobstart({ "issw", "com.apple.keylayout.ABC" })
    end,
  })
elseif sysname == "Linux" then
  -- Настройки для Linux
  -- Проверяем, что мы в KDE (есть утилита qdbus или qdbus6)
  local qdbus_cmd = vim.fn.executable("qdbus6") == 1 and "qdbus6"
    or (vim.fn.executable("qdbus") == 1 and "qdbus" or nil)

  if qdbus_cmd then
    local kde_group = vim.api.nvim_create_augroup("KdeLayoutSwitch", { clear = true })
    vim.api.nvim_create_autocmd({ "InsertLeave", "CmdlineLeave" }, {
      group = kde_group,
      callback = function()
        -- Индекс 0 переключает на первую раскладку в списке (обычно English)
        vim.fn.jobstart({
          qdbus_cmd,
          "org.kde.keyboard",
          "/Layouts",
          "org.kde.KeyboardLayouts.setLayout",
          "0",
        })
      end,
    })
  end
end
