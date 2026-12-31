repo="${CAL_NIX_REPO:-$HOME/nix-config}"
file="$repo/home/cxl/packages.json"
system="$repo#nixosConfigurations.main-pc"
action="$1"
shift

if [ "$action" = list ]; then
  jq -r '.packages[]' "$file"
  exit 0
fi

if [ "$#" -eq 0 ]; then
  echo "Usage: cal-nixinst PACKAGE...   for example: cal-nixinst vlc"
  echo "       cal-nixrm PACKAGE...     cal-nixlist"
  echo "Find names at https://search.nixos.org/packages"
  exit 1
fi

backup="$(mktemp)"
cp "$file" "$backup"
undo() {
  cp "$backup" "$file"
  git -C "$repo" add -- "$file"
  echo "Nothing was changed."
  exit 1
}

save() {
  jq "$@" "$backup.new" > "$backup.next" && mv "$backup.next" "$backup.new"
}
cp "$file" "$backup.new"

for name in "$@"; do
  if ! [[ "$name" =~ ^[A-Za-z0-9_][A-Za-z0-9_.+-]*$ ]]; then
    echo "Not a package name: $name"
    exit 1
  fi

  if [ "$action" = remove ]; then
    if ! jq -e --arg n "$name" '.packages | index($n)' "$file" > /dev/null; then
      echo "$name was not installed with cal-nixinst."
      exit 1
    fi
    save --arg n "$name" '.packages -= [$n]'
    continue
  fi

  # Look it up, and check whether the config already has it.
  if ! info="$(nix eval --json "$system" --apply "
    s: let
      p = s.pkgs.lib.getAttrFromPath (s.pkgs.lib.splitString \".\" \"$name\") s.pkgs;
      id = s.pkgs.lib.getName p;
      have = map s.pkgs.lib.getName (s.config.home-manager.users.cxl.home.packages ++ s.config.environment.systemPackages);
    in {
      inherit id;
      unfree = p.meta.unfree or false;
      installed = builtins.elem id have || builtins.elem \"wrapped-\${id}\" have;
    }" 2> /dev/null)"; then
    echo "There is no package called $name. Search: https://search.nixos.org/packages?query=$name"
    exit 1
  fi
  if [ "$(jq -r .installed <<< "$info")" = true ]; then
    echo "$name is already installed."
    continue
  fi
  if [ "$(jq -r .unfree <<< "$info")" = true ]; then
    echo "$name is not open source, so it will be added to the allowed list."
    save --arg n "$(jq -r .id <<< "$info")" '.unfree = (.unfree + [$n] | unique)'
  fi
  save --arg n "$name" '.packages = (.packages + [$n] | unique)'
done

if cmp -s <(jq -S . "$file") <(jq -S . "$backup.new"); then
  exit 0
fi
cp "$backup.new" "$file"
git -C "$repo" add -- "$file"

echo "Building..."
nix build --no-link "$system.config.system.build.toplevel" || undo
[ -z "${CAL_NIX_DRY:-}" ] || { echo "Built. Not activated (CAL_NIX_DRY)."; exit 0; }

echo "Installing. This also applies any other unapplied changes in $repo."
if sudo nixos-rebuild switch --flake "$repo#main-pc"; then
  echo "Done. Saved in $file"
else
  echo "The switch did not finish. $file is saved, so 'rebuild' will try again."
  exit 1
fi
