return {
    'catppuccin/nvim',
    name = 'catppuccin',
    priority = 1000, -- load before all other start plugins
    config = function()
        ---@diagnostic disable-next-line: missing-fields
        require('catppuccin').setup {
            background = { light = 'latte', dark = 'mocha' },
            styles = {
                comments = {}, -- no italics
            },
        }

        -- Nvim sets 'background' from the terminal's colours at startup, and
        -- reloads the colorscheme whenever 'background' changes; catppuccin
        -- then picks latte or mocha to match.
        vim.cmd.colorscheme 'catppuccin'

        -- Ghostty follows the system theme. Re-ask it for its background
        -- colour (OSC 11) so Nvim's built-in handler updates 'background'
        -- when the theme changes while Nvim is open.
        local function query_bg()
            if vim.g.follow_terminal_bg ~= false then
                vim.api.nvim_ui_send '\027]11;?\007'
            end
        end
        vim.api.nvim_create_autocmd('FocusGained', {
            group = vim.api.nvim_create_augroup('follow-terminal-bg', { clear = true }),
            callback = query_bg,
        })
        vim.fn.timer_start(5000, query_bg, { ['repeat'] = -1 })
    end,
}
