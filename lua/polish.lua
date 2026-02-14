require("lspconfig").omnisharp.setup {
  cmd = {
    "/usr/bin/omnisharp",   -- Correct executable path
    "--languageserver",      -- LSP flag
    "--hostPID", tostring(vim.fn.getpid()),  -- Neovim's process ID
    "--encoding", "utf-8",   -- Encoding flag
    "DotNet:enablePackageRestore=false",  -- DotNet config flag
    "Sdk:IncludePrereleases=true",  -- SDK flag
    "FormattingOptions:EnableEditorConfigSupport=true", -- Formatting options
  },
}

-- This will run last in the setup process.
-- This is just pure lua so anything that doesn't
-- fit in the normal config locations above can go here
