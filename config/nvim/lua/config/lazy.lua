-- lazy.nvim bootstrap and plugin manager setup
-- Auto-installs lazy.nvim on first launch; retries on next launch if network fails

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
    local result = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
    if vim.v.shell_error ~= 0 then
        vim.notify(
            "Failed to clone lazy.nvim (network issue?). Will retry on next launch.",
            vim.log.levels.WARN
        )
        return
    end
end

vim.opt.rtp:prepend(lazypath)

-- Configure lazy.nvim
require("lazy").setup("plugins", {
    install = {
        missing = true,
    },
    checker = {
        enabled = false,
    },
    change_detection = {
        notify = false,
    },
})
