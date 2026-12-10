-- Configure LSP servers and their settings
local mason_lspconfig = require("mason-lspconfig")
local cmp_lsp = require("cmp_nvim_lsp")

require("mason").setup({
  ui = { border = "rounded" }
})

-- Get capabilities
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = cmp_lsp.default_capabilities(capabilities)

local configs = {
  basedpyright = {
    settings = {
      basedpyright = {
        analysis = {
          typeCheckingMode = "basic",
          diagnosticSeverityOverrides = {
            reportMissingImports = "warning",
            reportMissingTypeStubs = "none",
            reportUnusedImport = "warning",
            reportUnusedVariable = "warning",
            reportGeneralTypeIssues = "warning",
          },
        },
      },
    },
  },
  lua_ls = {
    settings = {
      Lua = {
        diagnostics = { globals = { "vim" } },
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  -- ols = {
  --   init_options = {
  --     collections = {
  --       { name = "core",   path = vim.fn.expand('~/Downloads/dev_tools/Odin/core') },
  --       { name = "shared", path = vim.fn.expand('~/Downloads/dev_tools/Odin/shared') },
  --       { name = "vendor", path = vim.fn.expand('~/Downloads/dev_tools/Odin/vendor') },
  --       { name = "base",   path = vim.fn.expand('~/Downloads/dev_tools/Odin/base') },
  --     },
  --   },
  -- },
  millet = {
    root_dir = function(bufnr, on_dir)
      local fname = vim.api.nvim_buf_get_name(bufnr)
      local root = vim.fs.root(fname, { "millet.toml", ".git" })
      -- Fall back to the file's own directory if no root marker exists
      on_dir(root or vim.fs.dirname(fname))
    end,
  },
}

-- Mason-LSPconfig setup
mason_lspconfig.setup({
  ensure_installed = { "lua_ls", "jsonls", "cssls", "html", "clangd", "gopls", "ols", "zls", "rust_analyzer", "basedpyright", "ruff" },
  automatic_installation = true,
})

-- config, enable
local all_servers = mason_lspconfig.get_installed_servers()
-- table.insert(all_servers, "anyls")
table.insert(all_servers, "hls")
table.insert(all_servers, "millet")
for _, server in ipairs(all_servers) do
  local config = vim.tbl_deep_extend("force", {
    capabilities = capabilities,
  }, configs[server] or {})
  vim.lsp.config(server, config)
  vim.lsp.enable(server)
end
