#!/usr/bin/env nu
# Apply theme + panel layout to the running Plasma session (after nixos-rebuild).
# Usage: nu home/plasma-apply.nu [light|dark] [--theme-only]
# --theme-only skips the panel rebuild (used by plasma-toggle.nu).
def main [mode: string = "light", --theme-only] {
  let here = ($env.CURRENT_FILE | path dirname)
  let cfg = match $mode {
    "light" => { scheme: "AriaLight", icons: "Colloid-Pink-Light", wall: "wallpaper-light.png" }
    "dark"  => { scheme: "AriaDark",  icons: "Colloid-Pink-Dark", wall: "wallpaper-dark.png" }
    _ => { error make { msg: "usage: plasma-apply.nu [light|dark]" } }
  }

  let schemes = ($env.HOME | path join ".local/share/color-schemes")
  mkdir $schemes
  glob ($here | path join "Aria*.colors") | each { |f| cp $f $schemes }

  # Alacritty: copy the matching theme; alacritty.toml imports ~/.config/alacritty/theme.toml
  let alacritty = ($env.HOME | path join ".config/alacritty")
  mkdir $alacritty
  cp ($here | path join $"alacritty/($mode).toml") ($alacritty | path join "theme.toml")

  plasma-apply-colorscheme $cfg.scheme
  # Custom Plasma theme (rounded task-button backgrounds); everything else falls back to the default theme
  let themes = ($env.HOME | path join ".local/share/plasma/desktoptheme")
  mkdir $themes
  cp --recursive ($here | path join "plasma-theme/Aria") $themes
  plasma-apply-desktoptheme Aria
  plasma-apply-wallpaperimage ($env.HOME | path join "Pictures/wallpapers" $cfg.wall)
  plasma-apply-cursortheme breeze_cursors
  # Firefox: install the matching stylesheets + prefs into the active profile (restart Firefox to see it)
  let ff_root = ($env.HOME | path join ".mozilla/firefox")
  let ff_profile = (
    open --raw ($ff_root | path join "profiles.ini") | lines
    | split list "" | where {|sec| "Default=1" in $sec }
    | each {|sec| $sec | where {|l| $l starts-with "Path=" } | first | str replace "Path=" "" }
    | first
  )
  let ff_dir = ($ff_root | path join $ff_profile)
  mkdir ($ff_dir | path join "chrome")
  cp ($here | path join $"firefox/($mode)-userChrome.css") ($ff_dir | path join "chrome/userChrome.css")
  cp ($here | path join $"firefox/($mode)-userContent.css") ($ff_dir | path join "chrome/userContent.css")
  let theme = if $mode == "dark" { "firefox-compact-dark@mozilla.org" } else { "firefox-compact-light@mozilla.org" }
  let content_scheme = if $mode == "dark" { 0 } else { 1 }
  [
    "// Managed by /config/home/plasma-apply.nu"
    'user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
    ('user_pref("extensions.activeThemeID", "THEME");' | str replace THEME $theme)
    ('user_pref("layout.css.prefers-color-scheme.content-override", SCHEME);' | str replace SCHEME ($content_scheme | into string))
  ] | str join "\n" | save --force ($ff_dir | path join "user.js")

  # The activeThemeID pref is only a hint; Firefox reads the real choice from extensions.json,
  # which it rewrites on exit. So only edit it while Firefox is closed.
  let ext_json = ($ff_dir | path join "extensions.json")
  # The profile's "lock" symlink points at "<ip>:+<pid>" and can be left behind after a
  # crash or unclean exit, so only count Firefox as running if that PID is still alive.
  let lock_pid = (
    do -i { ^readlink ($ff_dir | path join "lock") } | default "" | parse --regex '\+(?<pid>\d+)$'
    | get pid | first | default ""
  )
  if ($lock_pid | is-not-empty) and ($"/proc/($lock_pid)" | path exists) {
    print $"(ansi yellow)Firefox is still running \(pid ($lock_pid)\): close it fully and re-run to switch its theme to ($theme).(ansi reset)"
  } else if ($ext_json | path exists) {
    cp $ext_json $"($ext_json).bak"
    open --raw $ext_json | from json | update addons {|doc|
      $doc.addons | each {|a|
        if ($a.type? == "theme") {
          let on = ($a.id == $theme)
          $a | merge { active: $on, userDisabled: (not $on) }
        } else { $a }
      }
    } | to json --raw | save --force $ext_json
  }

  # Fall back to Breeze (with a warning) if the icon theme name isn't installed
  let icons = if ("/run/current-system/sw/share/icons" | path join $cfg.icons | path exists) {
    $cfg.icons
  } else {
    print $"warning: icon theme ($cfg.icons) not found, using breeze"
    "breeze"
  }
  # plasma-changeicons writes the theme and notifies running apps/the shell (kwriteconfig6 alone doesn't)
  let changeicons = "/run/current-system/sw/libexec/plasma-changeicons"
  if ($changeicons | path exists) { ^$changeicons $icons } else { kwriteconfig6 --file kdeglobals --group Icons --key Theme $icons }
  kwriteconfig6 --file kdeglobals --group KDE --key widgetStyle Breeze
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.breeze
  kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme Breeze
  # Breeze draws a light-to-tint gradient behind titlebars unless this is off
  kwriteconfig6 --file breezerc --group Windeco --key DrawBackgroundGradient false

  # Custom power-menu widget (one button, popup with log out / restart / shut down)
  let plasmoids = ($env.HOME | path join ".local/share/plasma/plasmoids")
  mkdir $plasmoids
  for w in [org.local.aria.powermenu org.local.aria.themetoggle] {
    cp --recursive ($here | path join "plasma-widgets" $w) $plasmoids
  }

  # Frosted glass: KWin's built-in blur behind translucent panels, popups and blur-aware windows
  kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true
  kwriteconfig6 --file kwinrc --group Effect-blur --key BlurStrength 10
  kwriteconfig6 --file kwinrc --group Effect-blur --key NoiseStrength 4

  # Start with an empty session instead of restoring open apps after login/reboot
  kwriteconfig6 --file ksmserverrc --group General --key loginMode emptySession

  # Less sticky screen edges (KWin default is 100; 0 disables the barrier; now 30)
  kwriteconfig6 --file kwinrc --group EdgeBarrier --key EdgeBarrier 30
  kwriteconfig6 --file kwinrc --group EdgeBarrier --key CornerBarrier false

  let qdbus = (which qdbus6 qdbus | get 0.path)
  if not $theme_only {
    ^$qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript (open --raw ($here | path join "plasma-layout.js"))
  }
  do --ignore-errors { ^$qdbus org.kde.KWin /KWin reconfigure }
  print "Done. Log out/in if anything looks half-applied."
}
