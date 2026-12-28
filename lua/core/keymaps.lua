local map = vim.keymap.set
local telescope = require('telescope.builtin')

vim.g.mapleader = " "

local function lsp_jump(method, new_tab)
  local params = vim.lsp.util.make_position_params(0, "utf-16")

  vim.lsp.buf_request(0, "textDocument/" .. method, params, function(err, result)
    if err or not result or vim.tbl_isempty(result) then
      vim.notify("Not found", vim.log.levels.INFO)
      return
    end

    local locations = vim.islist(result) and result or { result }

    -- Only open a new tab when requested
    if new_tab then
      vim.cmd("tab split")
    end

    -- Jump to the first result
    vim.lsp.util.show_document(
      locations[1],
      "utf-16",
      { focus = true }
    )
  end)
end

map("n", "gd", function()
  lsp_jump("definition", false)
end, { desc = "LSP: Go to definition" })

map("n", "gi", function()
  lsp_jump("implementation", false)
end, { desc = "LSP: Go to implementation" })

map("n", "gD", function()
  lsp_jump("definition", true)
end, { desc = "LSP: Go to definition (new tab)" })

map("n", "gI", function()
  lsp_jump("implementation", true)
end, { desc = "LSP: Go to implementation (new tab)" })

map("n", "gr", vim.lsp.buf.references, { desc = "LSP: References" })
map("n", "K", function()
  vim.lsp.buf.hover({
    border = "rounded",
    max_width = 100,
    max_height = 30,
  })
end, { desc = "LSP: Hover" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "LSP: Rename" })
map({ "n", "x" }, "<leader>ca", function()
  require("tiny-code-action").code_action({})
end, {
  desc = "Code Action",
})

-- i <C-Space> removed: shadowed by blink.cmp default preset (show/fallback)
map("n", "<C-a>", "ggVG", { desc = "Select all" })
map("n", "<leader>e", "<CMD>Neotree toggle reveal<CR>", { desc = "Toggle NeoTree" })
map("i", "<C-S-v>", "<C-r>+", { desc = "Paste clipboard" })
map("n", "<C-S-v>", '"+p', { desc = "Paste clipboard" })
map({ "n", "i" }, "<C-s>", function()
  local ok, cmp = pcall(require, "blink.cmp")
  local had_completion = ok and cmp.is_visible()

  vim.cmd("stopinsert")
  if ok then cmp.cancel() end
  vim.cmd("write")
  vim.schedule(function()
    if ok then cmp.hide() end
  end)

  vim.defer_fn(function()
    if had_completion then return end
    vim.diagnostic.open_float(nil, {
      focus = false,
      scope = "line",
      border = "rounded"
    })
  end, 100)
end, { desc = "Save & Validate" })

map('n', '<leader>ff', telescope.find_files, { desc = 'Telescope find files' })
map('n', '<leader>fg', telescope.live_grep, { desc = 'Telescope live grep' })
map('n', '<leader>fb', telescope.buffers, { desc = 'Telescope buffers' })
map('n', '<leader>fh', telescope.help_tags, { desc = 'Telescope help tags' })
map('n', '<leader>fr', telescope.resume, { desc = 'Telescope resume'})

map("i", "<C-h>", vim.lsp.buf.signature_help, { desc = "Signature Help" })

map("n", "<leader>cf", vim.lsp.buf.format, { desc = "LSP: Format" })
map("v", "<leader>cf", vim.lsp.buf.format, { desc = "LSP: Format (range)" })

map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", { desc = "Diagnostics" })
map("n", "<C-w>T", "<cmd>tab split<CR>", { desc = "Window: Open copy in new tab" })

-- Git: blame & history
local function find_git_blame_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "gitsigns-blame" then
      return win
    end
  end
end

local git_blame_opening = false

local function toggle_git_blame()
  local orig_win = vim.api.nvim_get_current_win()
  local blame_win = find_git_blame_win()
  if blame_win then
    vim.api.nvim_win_close(blame_win, true)
    return
  end
  if git_blame_opening then
    return
  end
  git_blame_opening = true
  vim.cmd("Gitsigns blame")

  -- Gitsigns opens the blame split asynchronously and focuses it; keep focus
  -- on the original window once the panel appears.
  local attempts = 0
  local function restore_focus()
    attempts = attempts + 1
    if not vim.api.nvim_win_is_valid(orig_win) or attempts > 200 then
      git_blame_opening = false
      return
    end
    local win = find_git_blame_win()
    if win then
      if vim.api.nvim_get_current_win() == win then
        vim.api.nvim_set_current_win(orig_win)
      end
      git_blame_opening = false
      return
    end
    vim.defer_fn(restore_focus, 10)
  end
  vim.defer_fn(restore_focus, 10)
end

map("n", "<leader>gb", toggle_git_blame, { desc = "Git: Toggle blame panel" })
map("n", "<leader>gB", "<cmd>Gitsigns blame_line<CR>", { desc = "Git: Blame current line" })
map("n", "<leader>gl", telescope.git_bcommits, { desc = "Git: File history" })
map("x", "<leader>gl", telescope.git_bcommits_range, { desc = "Git: Selection history" })
map("n", "<leader>gL", telescope.git_commits, { desc = "Git: Repo history" })

-- Tabs (pairs with tabby.nvim tabline)
map("n", "<leader><Tab><Left>", "<cmd>tabprevious<CR>", { desc = "Tab: Previous" })
map("n", "<leader><Tab><Right>", "<cmd>tabnext<CR>", { desc = "Tab: Next" })
map("n", "<leader><Tab><Up>", "<cmd>tabnew<CR>", { desc = "Tab: New" })
map("n", "<leader><Tab><Down>", "<cmd>tabclose<CR>", { desc = "Tab: Close" })

