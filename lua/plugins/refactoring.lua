-- lua/plugins/refactor.lua (lazy.nvim)
-- Si tu as déjà déclaré ces plugins ailleurs, fusionne seulement les champs utiles.
return {
  {
    "ThePrimeagen/refactoring.nvim",
    dependencies = {
      -- Requis sur Neovim 0.12 (inutile sur 0.13). Son absence provoque l'erreur
      -- "loop or previous error loading module 'refactoring'".
      "lewis6991/async.nvim",
    },
    -- Le README officiel charge le plugin au démarrage, sans lazy-loading
    lazy = false,
    -- Aucun setup() requis : le plugin fonctionne sans.
  },
  {
    "smjonas/inc-rename.nvim",
    cmd = "IncRename",
    opts = {
      preview_empty_name = false, -- n'applique pas de nom vide
      show_message = true, -- affiche "N changements dans M fichiers"
      save_in_cmdline_history = true,
    },
  },
}
