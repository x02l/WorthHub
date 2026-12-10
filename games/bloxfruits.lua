-- games/bloxfruits.lua
return {
  Name = "Blox Fruits",
  Tabs = {
    { Name = "STATUS",  Icon = "◈" },
    { Name = "FARM",    Icon = "▷" },
    { Name = "RAID",    Icon = "◆" },
    { Name = "MIRAGE",  Icon = "◉" },
    { Name = "TRAVEL",  Icon = "✲" },
    { Name = "PLAYER",  Icon = "℗" },
  },
  Pages = {
    STATUS = { { Title="LIVE STATUS", Icon="◈", Rows={ {type="info",name="Location"}, ... } } },
    FARM   = { { Title="CURSED CAPTAIN", ... }, { Title="AUTO FARM", ... } },
    -- ...
  },
  Start = function(UI)
    return function() Shutdown() end
  end,
}