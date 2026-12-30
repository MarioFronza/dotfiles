// Plasma's default bar, on top, with the clock centered, occupied workspaces in
// place of the pager and no task list. Replaces the existing panels once; later runs leave
// the bar alone. Remove the workspaces widget to have it built again.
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

    var menu = bar.addWidget("org.kde.plasma.kicker");
    menu.currentConfigGroup = ["General"];
    menu.writeConfig("icon", "@LOGO@"); // apply.sh fills it in
    menu.reloadConfig();

    ["local.workspaces.sway", "org.kde.plasma.panelspacer", "org.kde.plasma.digitalclock",
     "org.kde.plasma.panelspacer", "org.kde.plasma.systemtray", "org.kde.plasma.showdesktop"]
        .forEach(function (type) { bar.addWidget(type); });

    old.forEach(function (p) { p.remove(); });
    print("panel created");
}
