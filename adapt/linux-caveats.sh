# shellcheck shell=bash
# Loaded into every bash step on macOS and Windows when written_for is linux. GNU tools already cover ordinary
# commands; this only covers what differs between operating systems themselves. Works with bash 3.2.
# RUNNER_FAILOVER_DRY_RUN=1 prints package installs instead of running them.

_rf_install() {
  local pm
  if command -v brew >/dev/null 2>&1; then pm=brew
  elif command -v choco >/dev/null 2>&1; then pm="choco"
  elif command -v scoop >/dev/null 2>&1; then pm=scoop
  else echo "runner-failover: no package manager (Homebrew, Chocolatey or Scoop) on this runner" >&2; return 1
  fi
  if [ "$pm" = choco ]; then set -- -y "$@"; fi
  if [ "${RUNNER_FAILOVER_DRY_RUN:-}" = 1 ]; then echo "$pm install $*"; else "$pm" install "$@"; fi
}

# apt-get install maps to the machine's package manager; housekeeping subcommands do nothing.
apt-get() {
  local sub="" pkgs=() arg
  for arg in "$@"; do
    case "$arg" in
      -*) ;;
      *) if [ -z "$sub" ]; then sub="$arg"; else pkgs+=("$arg"); fi ;;
    esac
  done
  case "$sub" in
    install) _rf_install "${pkgs[@]}" ;;
    update | upgrade | clean | autoremove) return 0 ;;
    *) echo "runner-failover: 'apt-get $sub' has no translation" >&2; return 127 ;;
  esac
}
apt() { apt-get "$@"; }

# Linux system services have no equivalent; fail clearly instead of half-working.
systemctl() { echo "runner-failover: 'systemctl' has no translation" >&2; return 127; }
service() { echo "runner-failover: 'service' has no translation" >&2; return 127; }

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*)
    # A Windows runner already runs with the runner's rights; there is no sudo.
    command -v sudo >/dev/null 2>&1 || sudo() { "$@"; }
    # python3 is often missing or a Microsoft Store stub on Windows, while python works.
    if ! command python3 --version >/dev/null 2>&1 && command -v python >/dev/null 2>&1; then
      python3() { python "$@"; }
    fi ;;
esac
