# config.nu
#
# Installed by:
# version = "0.102.0"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# This file is loaded after env.nu and before login.nu
#
# You can open this file in your default editor using:
# config nu
#
# See `help config nu` for more options
#
# You can remove these comments if you want or leave
# them for future reference.
use std/config *

# NixOS ships a command-not-found program. Elsewhere (macOS) fall back to nix-locate, if installed.
if (which command-not-found | is-not-empty) {
  $env.config.hooks.command_not_found = {
    |command_name|
    print (command-not-found $command_name | str trim)
  }
} else if (which nix-locate | is-not-empty) {
  $env.config.hooks.command_not_found = {
    |command_name|
    let hits = (
      ^nix-locate --minimal --at-root --whole-name $"/bin/($command_name)"
      | lines
      | each { str replace --regex '\.out$' '' }
      | uniq
      | first 5
    )
    if ($hits | is-not-empty) {
      print $"($command_name) is not installed. Try one of:"
      for pkg in $hits { print $"  nix shell nixpkgs#($pkg)" }
    }
  }
}

$env.config.buffer_editor = "hx"

# Initialize the PWD hook as an empty list if it doesn't exist
$env.config.hooks.env_change.PWD = $env.config.hooks.env_change.PWD? | default []

# Generated per machine into nushell's autoload dir (git-ignored), so it never shows up as a
# change. Autoload runs after this file, so a brand-new setup gets the hook from the second shell on.
let autoload = $nu.user-autoload-dirs | first
mkdir $autoload
let devenv_hook = $autoload | path join devenv-hook.nu
if (which devenv | is-not-empty) {
  devenv hook nu | save --force $devenv_hook
} else {
  # Don't keep loading a hook for a devenv that is no longer installed.
  rm --force $devenv_hook
}

# $env.config.hooks.env_change.PWD ++= [{||
#   if (which direnv | is-empty) {
#     # If direnv isn't installed, do nothing
#     return
#   }

#   direnv export json | from json | default {} | load-env
#   # If direnv changes the PATH, it will become a string and we need to re-convert it to a list
#   $env.PATH = do (env-conversions).path.from_string $env.PATH
# }]

alias watts = print $"((cat /sys/class/power_supply/BAT1/current_now | into int ) * (cat /sys/class/power_supply/BAT1/voltage_now | into int) / 1e12 | into string --decimals 2)W";

# Rebuild and activate the nix-darwin config. Extra flags are passed on, e.g. --show-trace.
# Assumes the repo is checked out at ~/config, the default of modules.dotfiles.dir.
def --wrapped macos-rebuild [...args] {
  if $nu.os-info.name != "macos" {
    print -e $"macos-rebuild only works on macOS; this is ($nu.os-info.name). On NixOS use: sudo nixos-rebuild switch --flake /config#<host>"
    return
  }
  sudo darwin-rebuild switch --flake $"($env.HOME)/config#macbook" ...$args
}

def sconf [pattern: string] {
  # /config on NixOS, ~/config on macOS
  let dir = if ("/config" | path exists) { "/config" } else { $env.HOME | path join config }
  rg $pattern $dir --glob "*.nix"
}

def watch-cmd [cmd: closure, --interval (-n): duration] {
  let wait = ($interval | default 1sec)
  loop {
    let out = (do $cmd | table)
    clear
    print $out
    sleep $wait
  }
}

def ll [
    ...args
    --all (-a)
    --du (-d)
    --full-paths (-f)
    --mime-type (-m)
    --short-names (-s)
    --threads (-t)
] {
  if ($args | is-empty) {
    ls -l --all=$all --du=$du --full-paths=$full_paths --mime-type=$mime_type --short-names=$short_names --threads=$threads
  } else {
    ls -l ...$args --all=$all --du=$du --full-paths=$full_paths --mime-type=$mime_type --short-names=$short_names --threads=$threads
  }
}
