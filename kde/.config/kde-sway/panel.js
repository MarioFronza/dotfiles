// Top bar in waybar's order. Replaces the existing panels once; later runs
// leave the bar alone. Remove the workspaces widget to have it built again.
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

    var add = function (type, group, config) {
        var widget = bar.addWidget(type);
        widget.currentConfigGroup = [group];
        for (var key in config) widget.writeConfig(key, config[key]);
        widget.reloadConfig();
    };

    add("org.kde.plasma.kicker", "General", { icon: "@LOGO@" }); // apply.sh fills it in
    add("local.workspaces.sway", "General", {});
    add("org.kde.plasma.panelspacer", "General", {});
    add("org.kde.plasma.digitalclock", "Appearance", {
        dateFormat: "custom", customDateFormat: "dd/MM", dateDisplayFormat: 1, use24hFormat: 2,
        autoFontAndSize: false, fontFamily: "AdwaitaMono Nerd Font Propo", fontSize: 11, fontWeight: 400
    });
    add("org.kde.plasma.panelspacer", "General", {});

    // The tray stays only as its arrow: notifications, clipboard and apps
    // such as Steam live behind it.
    var gone = ["battery", "bluetooth", "networkmanagement", "volume", "keyboardindicator",
                "keyboardlayout", "printmanager", "vault", "weather"];
    var kept = ["brightness", "cameraindicator", "clipboard", "devicenotifier",
                "manage-inputmethod", "mediacontroller", "notifications"];
    var id = function (name) { return "org.kde.plasma." + name; };
    var tray = kept.map(id).concat("org.kde.kdeconnect", "org.kde.kscreen");
    add("org.kde.plasma.systemtray", "General", {
        extraItems: tray, knownItems: tray.concat(gone.map(id)),
        hiddenItems: tray.concat("steam", "ibus-ui-gtk3"), shownItems: []
    });

    add("org.kde.plasma.volume", "General", {});
    add("org.kde.plasma.bluetooth", "General", {});
    add("org.kde.plasma.networkmanagement", "General", {});
    add("org.kde.plasma.battery", "General", {});
    add("org.kde.plasma.lock_logout", "General", { show_lockScreen: false, show_requestLogoutScreen: true });

    old.forEach(function (p) { p.remove(); });
    print("panel created");
}
