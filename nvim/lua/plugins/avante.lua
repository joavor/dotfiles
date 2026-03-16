return {
  "yetone/avante.nvim",
  event = "VeryLazy",
  lazy = false,
  version = false, -- bygg fra kilde for de nyeste funksjonene
  opts = {
    provider = "openai", -- Vi bruker 'openai' som mal for Ollama
    auto_suggestions_provider = "openai",
    openai = {
      endpoint = "http://localhost:11434/v1", -- Din Docker Model Runner
      model = "qwen2.5-coder:7b", -- Navnet må matche det du lastet ned i Docker
      timeout = 30000, -- 30 sekunder
      temperature = 0, -- Viktig for koding (forutsigbarhet)
      max_tokens = 8192, -- M4 Pro takler store kontekster fint
    },
    -- Visuelle innstillinger
    behaviour = {
      auto_suggestions = false, -- Sett til true hvis du vil ha "copilot"-stil mens du skriver
      auto_set_highlight_group = true,
      auto_set_keymaps = true,
      auto_apply_diff_after_generation = false,
      support_paste_from_clipboard = false,
    },
  },
  -- Bygg-steg (viktig for rendering av UI)
  build = "make",
  dependencies = {
    "stevearc/dressing.nvim",
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "hrsh7th/nvim-cmp",
    "nvim-tree/nvim-web-devicons",
    {
      "HakonHarnes/img-clip.nvim",
      event = "VeryLazy",
      opts = {
        default = {
          embed_image_as_base64 = false,
          prompt_for_file_name = false,
          drag_and_drop = { insert_mode = true },
        },
      },
    },
  },
}
