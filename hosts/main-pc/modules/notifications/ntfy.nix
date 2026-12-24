{ pkgs, ... }:

let
  ntfyScript = pkgs.writeShellScriptBin "ntfy-send" ''
    set -euo pipefail

    if [ "$#" -lt 1 ]; then
      echo "Usage: ntfy-send MESSAGE [TITLE] [PRIORITY]"
      exit 1
    fi

    MESSAGE="$1"
    TITLE="NixOS Alert"
    PRIORITY="default"

    if [ "$#" -ge 2 ]; then
      TITLE="$2"
    fi

    if [ "$#" -ge 3 ]; then
      PRIORITY="$3"
    fi

    ${pkgs.curl}/bin/curl \
      --fail \
      --silent \
      --show-error \
      --retry 2 \
      -H "Title: $TITLE" \
      -H "Priority: $PRIORITY" \
      -d "$MESSAGE" \
      "$NTFY_URL"
  '';
in
{
  environment.systemPackages = [
    ntfyScript
  ];
}
