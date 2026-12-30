// Top bar laid out like waybar: menu and workspaces, clock, tray.
// Replaces the default panel once; later runs leave the bar alone.
var done = panels().some(function (p) { return p.widgets("local.workspaces.sway").length > 0; });
if (done) {
    print("panel already set up");
} else {
    var old = panels();
    var bar = new Panel;
    bar.location = "top";
    bar.height = 32;
    bar.floating = false;
    bar.lengthMode = "fill";
    ["org.kde.plasma.kicker", "local.workspaces.sway", "org.kde.plasma.panelspacer",
     "org.kde.plasma.digitalclock", "org.kde.plasma.panelspacer", "org.kde.plasma.systemtray"]
        .forEach(function (type) { bar.addWidget(type); });
    old.forEach(function (p) { p.remove(); });
    print("panel created");
}
