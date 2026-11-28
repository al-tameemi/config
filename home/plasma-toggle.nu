#!/usr/bin/env nu
# Flip between the Aria light and dark themes, based on the colour scheme currently applied.
# Run by the "Theme Toggle" panel widget. Only changes the theme; it doesn't rebuild panels.
def main [] {
  let current = (^kreadconfig6 --file kdeglobals --group General --key ColorScheme | str trim)
  let target = if $current == "AriaDark" { "light" } else { "dark" }
  ^nu ($env.CURRENT_FILE | path dirname | path join "plasma-apply.nu") $target --theme-only
}
