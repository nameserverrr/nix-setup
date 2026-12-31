# cal-nixinst, cal-nixrm and cal-nixlist: install packages from the terminal.
# They are saved in home/cxl/packages.json, so they stay after a rebuild.
{ lib, pkgs, ... }:

let
  saved = lib.importJSON ../packages.json;

  cal-nix = pkgs.writeShellApplication {
    name = "cal-nix";
    runtimeInputs = with pkgs; [
      git
      jq
    ];
    excludeShellChecks = [ "SC2016" ]; # $n in the jq filters is jq's own
    text = builtins.readFile ./cal-nix.sh;
  };

  command = name: action: pkgs.writeShellScriptBin name ''exec ${lib.getExe cal-nix} ${action} "$@"'';
in
{
  home.packages = [
    (command "cal-nixinst" "install")
    (command "cal-nixrm" "remove")
    (command "cal-nixlist" "list")
  ]
  ++ map (name: lib.getAttrFromPath (lib.splitString "." name) pkgs) saved.packages;
}
