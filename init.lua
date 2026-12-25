-- Пробел служит префиксом команд Telescope. Задаём его до загрузки плагинов.
vim.g.mapleader = " "

-- Нумерация строк
vim.opt.number = true
vim.opt.relativenumber = true

-- Подсветка текущей строки
vim.opt.cursorline = true

-- Поддержка полноцветных тем
vim.opt.termguicolors = true

-- Настройки отступов
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Поиск
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true

-- Интерфейс
vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.wrap = false

-- Поддержка мыши
vim.opt.mouse = "a"

-- Установка lazy.nvim описана в README. Путь учитывает NVIM_APPNAME.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if vim.fn.isdirectory(lazypath) == 0 then
    vim.notify("Установи lazy.nvim по инструкции в README. Путь: " .. lazypath, vim.log.levels.ERROR)
    return
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    -- Поиск файлов и текста
    {
        "nvim-telescope/telescope.nvim",
        dependencies = {
            "nvim-lua/plenary.nvim",
        },

        keys = {
            {
                "<leader>ff",
                "<cmd>Telescope find_files<CR>",
                desc = "Поиск файлов",
            },
            {
                "<leader>fg",
                "<cmd>Telescope live_grep<CR>",
                desc = "Поиск текста",
            },
            {
                "<leader>fb",
                "<cmd>Telescope buffers<CR>",
                desc = "Открытые файлы",
            },
            {
                "<leader>fh",
                "<cmd>Telescope help_tags<CR>",
                desc = "Документация",
            },
        },

        opts = {
            defaults = {
                sorting_strategy = "ascending",
                layout_config = {
                    prompt_position = "top",
                },
            },
        },
    },

    -- Автодополнение
    {
        "hrsh7th/nvim-cmp",

        dependencies = {
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
        },

        config = function()
            local cmp = require("cmp")

            cmp.setup({
                snippet = {
                    expand = function(args)
                        vim.snippet.expand(args.body)
                    end,
                },

                window = {
                    completion = cmp.config.window.bordered(),
                    documentation = cmp.config.window.bordered(),
                },

                -- Enter подтверждает только выбранную подсказку.
                mapping = cmp.mapping.preset.insert({
                    ["<C-Space>"] = cmp.mapping.complete(),
                    ["<C-e>"] = cmp.mapping.abort(),
                    ["<CR>"] = cmp.mapping.confirm({
                        select = false,
                    }),
                    ["<C-n>"] = cmp.mapping.select_next_item(),
                    ["<C-p>"] = cmp.mapping.select_prev_item(),
                }),

                sources = {
                    { name = "buffer", keyword_length = 2 },
                    { name = "path" },
                },
            })
        end,
    },

    -- Автоматическая проверка кода
    {
        "mfussenegger/nvim-lint",

        config = function()
            local lint = require("lint")

            lint.linters_by_ft = {
                sh = { "shellcheck" },
                bash = { "shellcheck" },
            }

            -- Проверка несохранённого текста
            lint.linters.shellcheck.stdin = true
            lint.linters.shellcheck.args = {
                "--format",
                "json1",
                "-",
            }
            -- При повторной настройке удаляем только свои обработчики.
            local group = vim.api.nvim_create_augroup("ShellCheckOnEdit", { clear = true })
            vim.api.nvim_create_autocmd(
                {
                    "BufEnter",
                    "BufWritePost",
                    "InsertLeave",
                    "TextChangedI",
                    "TextChangedP",
                    "TextChanged",
                },
                {
                    group = group,
                    pattern = { "*.sh", "*.bash" },
                    callback = function()
                        lint.try_lint()
                    end,
                }
            )

            -- Отображение ошибок
            vim.diagnostic.config({
                virtual_text = true,
                signs = true,
                underline = true,
                severity_sort = true,
                update_in_insert = true,
            })
        end,
    },

    -- Цветные линии отступов
    {
        "lukas-reineke/indent-blankline.nvim",
        main = "ibl",

        opts = {
            indent = {
                char = "│",
                highlight = {
                    "Function",
                    "Keyword",
                    "String",
                    "Number",
                    "Type",
                },
            },

            scope = {
                enabled = false,
            },

            exclude = {
                filetypes = {
                    "neo-tree",
                    "lazy",
                    "help",
                    "terminal",
                },
            },
        },
    },

    -- Файловый менеджер
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",

        dependencies = {
            "nvim-lua/plenary.nvim",
            "MunifTanjim/nui.nvim",
            "nvim-tree/nvim-web-devicons",
        },

        keys = {
            {
                "<F2>",
                "<cmd>Neotree toggle<cr>",
                desc = "Файловый менеджер",
            },
        },

        opts = {
            close_if_last_window = true,
            enable_git_status = true,
            enable_diagnostics = true,

            window = {
                position = "left",
                width = 32,
            },

            filesystem = {
                follow_current_file = {
                    enabled = true,
                },
                filtered_items = {
                    hide_dotfiles = false,
                    hide_gitignored = true,
                },
            },
        },
    },

    -- Цветовая тема Tokyo Night
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,

        config = function()
            require("tokyonight").setup({
                style = "night",
                transparent = true,

                styles = {
                    comments = { italic = true },
                    keywords = { italic = true },
                    sidebars = "transparent",
                    floats = "transparent",
                },

                -- Настройки применяются заново при загрузке темы.
                on_highlights = function(hl)
                    hl.LineNr = { fg = "#C0CAF5", bold = true }
                    hl.LineNrAbove = { fg = "#A9B1D6" }
                    hl.LineNrBelow = { fg = "#A9B1D6" }
                    hl.CursorLineNr = { fg = "#FF9E64", bold = true }
                    hl.CursorLine = { bg = "#292E42" }
                    hl.Comment = { fg = "#9AA5CE", italic = true }
                end,
            })

            vim.cmd.colorscheme("tokyonight")
        end,
    },

    -- Нижняя панель
    {
        "nvim-lualine/lualine.nvim",

        config = function()
            require("lualine").setup({
                options = {
                    theme = "tokyonight",
                    icons_enabled = true,
                    section_separators = "",
                    component_separators = "|",
                    globalstatus = true,
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch", "diff" },
                    lualine_c = { "filename" },
                    lualine_x = { "encoding", "filetype" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            })
        end,
    },
})
