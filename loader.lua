-- Optional Local Bundle Loader (Executes all modules in memory without GitHub calls)
DietCoke_Modules = {
    ["config.lua"] = function()
        local f = assert(loadstring([[
]] .. [==[
-- inline fallback
]==] .. [[
]]))
        return f()
    end,
}

-- Recommended: upload the DietCoke_Hub folder to GitHub and run:
loadstring(game:HttpGet("https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/main.lua"))()
