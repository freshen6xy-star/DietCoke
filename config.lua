-- DietCoke Configuration (Red Edition, Flat Root Compatible)
local Config = {
    Brand = "DietCoke",
    Version = "v6.1 RED",
    Discord = "https://discord.gg/AJkXtHgY9v",
    RepoRawBase = "https://raw.githubusercontent.com/freshen6xy-star/DietCoke/main/",
    Prefix = ";",
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = {
        Bg = Color3.fromRGB(13, 9, 11),
        Bar = Color3.fromRGB(22, 12, 16),
        Card = Color3.fromRGB(30, 16, 21),
        Accent = Color3.fromRGB(239, 35, 60),
        Text = Color3.fromRGB(252, 245, 247),
        Muted = Color3.fromRGB(178, 134, 145),
        Border = Color3.fromRGB(128, 28, 46),
    },
    Tabs = {"Home", "Social", "Motion", "UI", "Commands"},
    SubTabs = {
        Home = {"Overview"},
        Social = {"Targets", "CopyActions", "ChatSpam"},
        Motion = {"Motion", "Protection", "FlingGUI"},
        UI = {"Themes", "Visuals"},
        Commands = {"Reference"},
    },
}

return Config
