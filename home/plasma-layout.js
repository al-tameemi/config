// Rebuilds Plasma panels: slim top bar + floating bottom dock, on every screen.
// Run via home/plasma-apply.nu
// Remember the pinned apps already in each bottom dock, so rebuilding the panels keeps them.
var savedLaunchers = {};
var anySavedLaunchers = "";
panels().forEach(function (p) {
  if (p.location !== "bottom") return;
  p.widgetIds.forEach(function (id) {
    var w = p.widgetById(id);
    if (w && w.type === "org.kde.plasma.icontasks") {
      w.currentConfigGroup = ["General"];
      var l = String(w.readConfig("launchers", ""));
      if (l.length > 0) {
        savedLaunchers[p.screen] = l;
        if (!anySavedLaunchers) anySavedLaunchers = l;
      }
    }
  });
});

panels().forEach(function (p) { p.remove(); });

for (var s = 0; s < screenCount; s++) {
  // ---- Top bar ----
  var top = new Panel();
  top.location = "top";
  top.screen = s;
  top.height = 36;
  top.floating = false;
  top.lengthMode = "fill";
  top.hiding = "none";
  top.opacity = "translucent";

  var pager = top.addWidget("org.kde.plasma.pager"); // virtual desktops
  pager.currentConfigGroup = ["General"];
  pager.writeConfig("showOnlyCurrentScreen", true);
  pager.writeConfig("showWindowIcons", false);
  top.addWidget("org.kde.plasma.appmenu");
  top.addWidget("org.kde.plasma.panelspacer");
  var clock = top.addWidget("org.kde.plasma.digitalclock");
  clock.currentConfigGroup = ["Appearance"];
  clock.writeConfig("showDate", true);
  clock.writeConfig("dateFormat", "isoDate"); // 2026-11-27 instead of the short locale format
  top.addWidget("org.kde.plasma.panelspacer");
  var tray = top.addWidget("org.kde.plasma.systemtray");
  {
    // The tray widget stores its item lists in its own [General] group (verified in appletsrc).
    var trayContainment = tray;
    trayContainment.currentConfigGroup = ["General"];
    // Enabled extras. Contacts (org.kde.merkuro.contact.applet) is left out, i.e. disabled.
    var extras = [
      "org.kde.plasma.cameraindicator", "org.kde.plasma.clipboard",
      "org.kde.plasma.manage-inputmethod", "org.kde.plasma.keyboardlayout",
      "org.kde.plasma.bluetooth", "org.kde.plasma.notifications",
      "org.kde.plasma.devicenotifier", "org.kde.plasma.mediacontroller",
      "org.kde.plasma.battery", "org.kde.plasma.networkmanagement",
      "org.kde.plasma.weather", "org.kde.plasma.volume",
      "org.kde.plasma.printmanager", "org.kde.kscreen",
      "org.kde.plasma.keyboardindicator", "org.kde.plasma.brightness",
      "org.kde.plasma.dwellclicker"
    ];
    trayContainment.writeConfig("extraItems", extras.join(","));
    // Everything Plasma has seen, so the disabled contacts applet is not re-enabled automatically.
    trayContainment.writeConfig("knownItems", extras.concat(["org.kde.merkuro.contact.applet"]).join(","));
    // "Show only in popup": input method (ibus) and updates (Discover).
    trayContainment.writeConfig("hiddenItems", [
      "org.kde.plasma.manage-inputmethod",
      "ibus-ui-gtk3",
      "org.kde.DiscoverNotifier",
      "Discover Notifier_org.kde.DiscoverNotifier"
    ].join(","));
  }

  // Power menu, far right after the tray: one button that opens Log out / Restart / Shut down.
  // Custom widget from home/plasma-widgets (installed by plasma-apply.nu).
  top.addWidget("org.local.aria.themetoggle");
  top.addWidget("org.local.aria.powermenu");

  // ---- Bottom dock (macOS style) ----
  // [ launcher (far left) ][ apps: pinned + running, one icon per app ], sized to fit
  var dock = new Panel();
  dock.location = "bottom";
  dock.screen = s;
  dock.height = 60;
  dock.floating = true;
  dock.lengthMode = "fit"; // just wide enough for the launcher and the apps
  dock.alignment = "center";
  dock.hiding = "dodgewindows";
  dock.opacity = "translucent";

  var launcher = dock.addWidget("org.kde.plasma.kickoff"); // application launcher, far left
  launcher.currentConfigGroup = ["General"];
  launcher.writeConfig("icon", "view-app-grid"); // 3x3 dot grid

  var apps = dock.addWidget("org.kde.plasma.icontasks");
  apps.currentConfigGroup = ["General"];
  // Every screen gets the primary screen's pins so the docks match; the list below is only the first-run default.
  apps.writeConfig("launchers", savedLaunchers[0] || anySavedLaunchers || [
    "applications:org.kde.dolphin.desktop",
    "applications:firefox.desktop",
    "applications:Alacritty.desktop",
    "applications:systemsettings.desktop"
  ].join(","));
  apps.writeConfig("showOnlyCurrentDesktop", false); // show windows from every virtual desktop; click jumps to it
  apps.writeConfig("groupingStrategy", 1);       // one icon per app, not per window
  apps.writeConfig("separateLaunchers", false);  // pinned app and its running windows share one icon
  apps.writeConfig("groupedTaskVisualization", 0);
  apps.writeConfig("middleClickAction", 1);      // middle click = new window
  apps.writeConfig("iconSpacing", 1);
  apps.writeConfig("indicateAudioStreams", true);
  apps.writeConfig("unhideOnAttention", true);
  apps.writeConfig("maxStripes", 1);
  apps.writeConfig("fill", false);
  apps.writeConfig("wheelEnabled", false);

}
