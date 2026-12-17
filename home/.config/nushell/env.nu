# env.nu
#
# Installed by:
# version = "0.102.0"
#
# Previously, environment variables were typically configured in `env.nu`.
# In general, most configuration can and should be performed in `config.nu`
# or one of the autoload directories.
#
# This file is generated for backwards compatibility for now.
# It is loaded before config.nu and login.nu
#
# See https://www.nushell.sh/book/configuration.html
#
# Also see `help config env` for more options.
#
# You can remove these comments if you want or leave
# them for future reference.

# macOS: as the login shell, nu starts without the PATH that nix-darwin sets up for POSIX shells.
if $nu.os-info.name == "macos" {
  use std/util "path add"
  # Later entries take precedence.
  path add "/usr/local/bin"
  path add "/nix/var/nix/profiles/default/bin"
  path add "/run/current-system/sw/bin"
  path add $"/etc/profiles/per-user/($env.USER)/bin"
  path add ($env.HOME | path join ".nix-profile/bin")
  $env.EDITOR = "hx"
  $env.NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt"
}
