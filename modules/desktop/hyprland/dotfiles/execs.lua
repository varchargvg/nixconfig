
hl.on("hyprland.start", function() hl.exec_cmd("sleep 3; waybar > /tmp/waybar.log 2>&1") end)
hl.on("hyprland.start", function() hl.exec_cmd("swaync") end)
hl.on("hyprland.start", function() hl.exec_cmd("awww-daemon") end)
