# test.sh <package.zip> [test-1.zip] : needs pwsh; each case has its own folder and runs in parallel
Z=$(realpath "$1"); Z1=${2:+$(realpath "$2")}; W=$(mktemp -d); mkdir -p "$W/p & k"; (cd "$W/p & k"; unzip -q "$Z"); P="$W/p & k/civ6-dutch"
case_(){ # name expected-exit expected-text setup actions...
 G="$W/$1/OneDrive/Documenten/My Games/Sid Meier's Civilization VI"; mkdir -p "$G/Saves" "$G/Mods/M"; echo s>"$G/Saves/a.Civ6Save"; echo m>"$G/Mods/M/m.xml"
 h(){ (cd "$G"; find . -path ./Text -prune -o -type f -print0|sort -z|xargs -0 sha256sum|sha256sum); }; b=$(h); T="$G/Text"; PK="$P"
 eval "$4"; for a in $5; do o=$(pwsh -NoProfile -File "$PK/tools/setup.ps1" -Action $a -GameFolder "$G" 2>&1); r=$?; done
 k=ok; [ $r = $2 ] && grep -q "$3" <<<"$o" && [ "$b" = "$(h)" ] && eval "${6:-true}" || k=FAIL; echo "$k  $1"; [ $k = ok ] || echo "$o"; }
same='diff -rq "$PK/Text" "$T" | grep -v civ6-dutch-installed | wc -l | grep -qx 0'
OLD='mkdir "$T"; unzip -q "$Z1" "Text/*" -d "$G"'
case_ fresh 0 DONE '' Install "$same" &
case_ twice 0 DONE '' 'Install Install' "$same" &
case_ remove 0 DONE '' 'Install Uninstall' '[ ! -e "$T" ]' &
case_ remove-none 1 'Nothing was changed' '' Uninstall &
[ -z "$Z1" ] || case_ from-test1 0 DONE "$OLD" Install "$same" &
[ -z "$Z1" ] || case_ from-test1-remove 0 DONE "$OLD" 'Install Uninstall' '[ ! -e "$T" ]' &
wait
case_ other-language 1 'did not put there' 'mkdir -p "$T/da_DK"; echo x>"$T/da_DK/D.xml"' Install '[ "$(find "$T" -type f|wc -l)" = 1 ]' &
case_ other-sql 1 'did not put there' 'mkdir "$T"; echo x>"$T/LocalizationDatabase_Data.sql"' Install 'grep -qx x "$T/LocalizationDatabase_Data.sql"' &
case_ bad-record 1 damaged 'mkdir "$T"; echo "$(printf x|sha256sum|cut -d" " -f1)  nl_NL/../../Saves/a.Civ6Save">"$T/civ6-dutch-installed.txt"' Uninstall &
case_ link 1 'is a link' 'ln -s "$G/Saves" "$T"' Install &
case_ damaged 1 'Changed or damaged' 'cp -r "$P" "$W/dmg"; PK="$W/dmg"; echo>>"$PK/Text/nl_NL/Wars_Text.xml"' Install '[ ! -e "$T" ]' &
case_ incomplete 1 'Missing in the package' 'cp -r "$P" "$W/inc"; PK="$W/inc"; rm "$PK/Text/nl_NL/Wars_Text.xml"' Install '[ ! -e "$T" ]' &
wait; rm -rf "$W"
