local map = vim.keymap.set
-- Suppose que vim.g.mapleader = " " est déjà défini avant ce fichier.

----------------------------------------------------------------------
-- Tes bindings existants
----------------------------------------------------------------------
map("i", "jj", "<Esc>", { desc = "Esc to normal mode" })
-- Sortir du mode terminal avec Échap (ou tout autre raccourci de ton choix)
map("t", "jk", "<C-\\><C-n>", { desc = "Quitter le mode terminal" })

-- Move Lines
map("v", "<S-Up>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })
map("n", "<S-Up>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<S-Up>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("n", "<S-Down>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("i", "<S-Down>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("v", "<S-Down>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })

map("n", "<leader>ff", function()
  require("telescope.builtin").find_files({ hidden = true, no_ignore = true })
end, { desc = "Find File (Telescope)" })

map("v", "S", "<Plug>(nvim-surround-visual)", {
  desc = "Add a surrounding pair around a visual selection",
})
map("n", "gx", "<esc>:URLOpenUnderCursor<cr>", { desc = "Open link on line (first to left)" })

map("n", "<leader>t", function()
  require("md-table-align").align_table()
end, { desc = "Align a markdown table" })

----------------------------------------------------------------------
-- Raccourcis globaux (équivalents de la config VS Code)
----------------------------------------------------------------------

-- Ctrl+T : ouvrir (ou revenir sur) le terminal en bas
local function open_terminal()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype == "terminal" then
      local job = vim.b[buf].terminal_job_id
      if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
        local win = vim.fn.bufwinid(buf)
        if win ~= -1 then
          vim.api.nvim_set_current_win(win)
        else
          vim.cmd("botright 15split")
          vim.api.nvim_win_set_buf(0, buf)
        end
        vim.cmd("startinsert")
        return
      end
    end
  end
  vim.cmd("botright 15split | terminal")
  vim.cmd("startinsert")
end
map({ "n", "t" }, "<C-t>", open_terminal, { desc = "Open terminal" })

-- Shift+Échap : fermer (masquer) le terminal
-- NB : beaucoup d'émulateurs de terminal n'envoient pas <S-Esc> distinctement de <Esc>.
local function close_terminal()
  if vim.bo.buftype == "terminal" then
    pcall(vim.cmd, "close")
  end
end
map("t", "<S-Esc>", "<cmd>close<cr>", { desc = "Close terminal" })
map("n", "<S-Esc>", close_terminal, { desc = "Close terminal" })

-- Ctrl+E : explorateur de fichiers (neo-tree si présent, sinon netrw)
map("n", "<C-e>", function()
  if vim.fn.exists(":Neotree") == 2 then
    vim.cmd("Neotree focus")
  else
    vim.cmd("Explore")
  end
end, { desc = "File explorer" })

-- Ctrl+H/J/K/L : naviguer entre les fenêtres
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })
map("t", "<C-h>", "<cmd>wincmd h<cr>", { desc = "Go to left window" })
map("t", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Go to lower window" })
map("t", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Go to upper window" })
map("t", "<C-l>", "<cmd>wincmd l<cr>", { desc = "Go to right window" })

-- Opt+Entrée : quick fix (nécessite "Option comme Meta" dans ton terminal sur Mac)
map({ "n", "i" }, "<M-CR>", vim.lsp.buf.code_action, { desc = "Quick fix / code action" })

-- Shift+H / Shift+L : buffer précédent / suivant (remplace H et L natifs)
map("n", "H", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
map("n", "L", "<cmd>bnext<cr>", { desc = "Next buffer" })

-- Shift+E : problème (diagnostic) suivant (remplace E natif)
map("n", "E", function()
  if vim.diagnostic.jump then
    vim.diagnostic.jump({ count = 1, float = true })
  else
    vim.diagnostic.goto_next({ float = true })
  end
end, { desc = "Next problem" })

----------------------------------------------------------------------
-- Commandes avec leader
----------------------------------------------------------------------

-- Mode visuel
map("v", "<leader>c", "gc", { remap = true, desc = "Comment selection" })
-- Rename avec aperçu en direct (inc-rename.nvim), normal + visuel
map({ "n", "v" }, "<leader>rn", function()
  local esc = vim.fn.mode():match("[vV\22]") and "<Esc>" or ""
  return esc .. ":IncRename " .. vim.fn.expand("<cword>")
end, { expr = true, desc = "Rename symbol (inc-rename)" })

-- Refactoring (refactoring.nvim)
-- Menu de tous les refactorings disponibles pour le contexte (normal ou sélection)
map({ "n", "x" }, "<leader>rr", function()
  require("refactoring").select_refactor()
end, { desc = "Refactor menu" })
-- Raccourcis directs (API récente : fonctions "operator", donc expr = true)
-- En mode visuel : sélectionne puis <leader>re. En mode normal : <leader>re + un mouvement
-- (ex. <leader>reip), ou <leader>ree pour la ligne courante.
map({ "n", "x" }, "<leader>re", function()
  return require("refactoring").extract_func()
end, { expr = true, desc = "Extract function" })
map("n", "<leader>ree", function()
  return require("refactoring").extract_func() .. "_"
end, { expr = true, desc = "Extract function (line)" })
map({ "n", "x" }, "<leader>rE", function()
  return require("refactoring").extract_func_to_file()
end, { expr = true, desc = "Extract function to file" })
map({ "n", "x" }, "<leader>rv", function()
  return require("refactoring").extract_var()
end, { expr = true, desc = "Extract variable" })
map("n", "<leader>rvv", function()
  return require("refactoring").extract_var() .. "_"
end, { expr = true, desc = "Extract variable (line)" })
map({ "n", "x" }, "<leader>ri", function()
  return require("refactoring").inline_var()
end, { expr = true, desc = "Inline variable" })
-- Anciens refactorings proposés par le serveur LSP
map({ "n", "x" }, "<leader>ra", function()
  vim.lsp.buf.code_action({ context = { only = { "refactor" } } })
end, { desc = "LSP refactor actions" })

-- Rollback git d'une partie du fichier (nécessite gitsigns.nvim)
map("v", "<leader>rc", function()
  local s, e = vim.fn.line("."), vim.fn.line("v")
  if s > e then
    s, e = e, s
  end
  require("gitsigns").reset_hunk({ s, e })
end, { desc = "Git: revert selected lines" })
map("n", "<leader>rc", function()
  require("gitsigns").reset_hunk()
end, { desc = "Git: revert hunk under cursor" })

-- Mode normal
-- <leader>ff garde ton find_files Telescope ; la recherche dans le contenu est sur <leader>fg
map("n", "<leader>fg", function()
  require("telescope.builtin").live_grep()
end, { desc = "Search in files (live grep)" })
map("n", "<leader>fu", function()
  require("telescope.builtin").lsp_references()
end, { desc = "Find usages" })
map("n", "<leader>fd", function()
  require("telescope.builtin").lsp_definitions()
end, { desc = "Find definition" })

map("n", "<leader>ca", "<cmd>%bdelete<cr>", { desc = "Close all buffers" })

map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Split vertical" })
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Split horizontal" })
map("n", "<leader>sc", "<cmd>close<cr>", { desc = "Close current split" })
map("n", "<leader>so", "<cmd>only<cr>", { desc = "Unsplit: keep only current window" })

-- Historique git (diffview.nvim + gitsigns.nvim)
map("n", "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git history: current file" })
map("x", "<leader>gf", ":DiffviewFileHistory<CR>", { desc = "Git history: selection" })
map("n", "<leader>gF", "<cmd>DiffviewFileHistory<cr>", { desc = "Git history: whole repo" })
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Git diff: working tree" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" })
map("n", "<leader>gb", "<cmd>Gitsigns blame_line<cr>", { desc = "Git blame: current line" })
map("n", "<leader>gB", "<cmd>Gitsigns blame<cr>", { desc = "Git blame: whole file" })

----------------------------------------------------------------------
-- Debug (nvim-dap)
----------------------------------------------------------------------
-- Breakpoints
map("n", "<leader>db", function()
  require("dap").toggle_breakpoint()
end, { desc = "Debug: toggle breakpoint" })
map("n", "<leader>dB", function()
  require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: "))
end, { desc = "Debug: conditional breakpoint" })
map("n", "<leader>dL", function()
  require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: "))
end, { desc = "Debug: log point" })
map("n", "<leader>dC", function()
  require("dap").clear_breakpoints()
end, { desc = "Debug: clear all breakpoints" })

-- Exécution
map("n", "<leader>dc", function()
  require("dap").continue()
end, { desc = "Debug: start / continue" })
map("n", "<leader>dl", function()
  require("dap").run_last()
end, { desc = "Debug: run last" })
map("n", "<leader>dr", function()
  require("dap").run_to_cursor()
end, { desc = "Debug: run to cursor" })
map("n", "<leader>dp", function()
  require("dap").pause()
end, { desc = "Debug: pause" })
map("n", "<leader>dt", function()
  require("dap").terminate()
end, { desc = "Debug: terminate" })

-- Pas à pas
map("n", "<leader>dn", function()
  require("dap").step_over()
end, { desc = "Debug: step over" })
map("n", "<leader>di", function()
  require("dap").step_into()
end, { desc = "Debug: step into" })
map("n", "<leader>do", function()
  require("dap").step_out()
end, { desc = "Debug: step out" })

-- Même chose sur les touches de fonction (sur Mac, peut demander fn)
map("n", "<F5>", function()
  require("dap").continue()
end, { desc = "Debug: start / continue" })
map("n", "<F10>", function()
  require("dap").step_over()
end, { desc = "Debug: step over" })
map("n", "<F11>", function()
  require("dap").step_into()
end, { desc = "Debug: step into" })
map("n", "<S-F11>", function()
  require("dap").step_out()
end, { desc = "Debug: step out" })

-- Pile d'appels
map("n", "<leader>dk", function()
  require("dap").up()
end, { desc = "Debug: stack frame up" })
map("n", "<leader>dj", function()
  require("dap").down()
end, { desc = "Debug: stack frame down" })

-- Interface et inspection
map("n", "<leader>dR", function()
  require("dap").repl.toggle()
end, { desc = "Debug: toggle REPL" })
map("n", "<leader>du", function()
  local ok, ui = pcall(require, "dapui")
  if ok then
    ui.toggle()
  else
    vim.notify("nvim-dap-ui n'est pas installé", vim.log.levels.WARN)
  end
end, { desc = "Debug: toggle UI" })
-- Évaluer l'expression sous le curseur (ou la sélection)
map({ "n", "v" }, "<leader>de", function()
  local ok, ui = pcall(require, "dapui")
  if ok then
    ui.eval()
  else
    require("dap.ui.widgets").hover()
  end
end, { desc = "Debug: evaluate expression" })
map("n", "<leader>dw", function()
  require("dap.ui.widgets").hover()
end, { desc = "Debug: hover variable" })
