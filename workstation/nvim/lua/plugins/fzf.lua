return {
  {
    "ibhagwan/fzf-lua",
    config = function()
      local actions = require("fzf-lua.actions")
      require("fzf-lua").setup({
        actions = {
          files = {
            ["default"] = actions.file_edit,
          },
        },
      })
    end,
  },
}
