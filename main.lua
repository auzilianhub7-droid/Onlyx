--[[
    OnlyX - ponto de entrada usando a biblioteca Auzilian UI
    Este arquivo apenas inicializa a interface; adicione aqui as funções
    legítimas do seu próprio projeto/experiência.
]]

local Auzilian = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/auzilianhub7-droid/Onlyx/main/AuzilianUI.lua"
))()

local Window = Auzilian:CreateWindow({
    Name = "OnlyX"
})

local Main = Window:CreateTab("Main")

Main:CreateSection("OnlyX")
Main:CreateLabel("Auzilian UI carregada com sucesso.")

Main:CreateButton({
    Name = "Testar notificacao",
    Callback = function()
        Auzilian:Notify("OnlyX está funcionando!", 3)
    end
})
