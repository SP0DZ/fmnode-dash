#!/bin/sh
# Instalator FM Node Dash (https://github.com/SP0DZ/fmnode-dash).
#   sudo sh install.sh            # instalacja albo aktualizacja
#   sudo sh install.sh uninstall  # odinstalowanie
# Zmienne: FMNODE_PORT (domyslnie 80), FMNODE_VERSION (domyslnie latest).
set -eu

REPO="SP0DZ/fmnode-dash"
BIN="/usr/local/bin/fmnode-dash"
CFGDIR="/etc/fmnode-dash"
LIBDIR="/var/lib/fmnode-dash"
PORT="${FMNODE_PORT:-80}"
VER="${FMNODE_VERSION:-latest}"
CMD="${1:-install}"

say() { printf '%s\n' "$*"; }
die() { printf 'BLAD: %s\n' "$*" >&2; exit 1; }
ask() { # tak/nie, domyslnie nie; bez terminala zwraca nie
  [ -t 0 ] || return 1
  printf '%s [t/N] ' "$1"; read -r a || return 1
  case "$a" in [tTyY]*) return 0 ;; *) return 1 ;; esac
}

[ "$(id -u)" = 0 ] || die "uruchom jako root: sudo sh install.sh"

if [ "$VER" = latest ]; then U="https://github.com/$REPO/releases/latest/download"
else U="https://github.com/$REPO/releases/download/$VER"; fi
fetch() { curl -fsSL "$1" -o "$2" || die "nie udalo sie pobrac: $1"; }

uninstall() {
  systemctl disable --now fmnode-dash 2>/dev/null || true
  rm -f "$BIN" /etc/systemd/system/fmnode-dash.service \
        /etc/sudoers.d/fmnode-dash /etc/polkit-1/rules.d/50-fmnode-dash.rules
  systemctl daemon-reload 2>/dev/null || true
  say "Usunieto program i usluge."
  if ask "Usunac takze konfiguracje i ustawienia ($CFGDIR, $LIBDIR)?"; then
    rm -rf "$CFGDIR" "$LIBDIR"; say "Usunieto."
  else say "Zostawiono $CFGDIR i $LIBDIR."; fi
  exit 0
}
[ "$CMD" = uninstall ] && uninstall

command -v curl >/dev/null || die "potrzebny jest curl"
command -v sha256sum >/dev/null || die "potrzebny jest sha256sum"
id svxlink >/dev/null 2>&1 || die "nie znaleziono uzytkownika svxlink. FM Node Dash jest dla nodow svxlink."

case "$(uname -m)" in
  aarch64|arm64) A=linux-arm64 ;;
  armv6l|armv7l|arm) A=linux-armv6 ;;
  x86_64|amd64) A=linux-amd64 ;;
  *) die "nieznany procesor: $(uname -m)" ;;
esac

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
say "Pobieram wersje $VER dla $A ..."
fetch "$U/fmnode-dash-$A" "$tmp/fmnode-dash"
fetch "$U/SHA256SUMS" "$tmp/SHA256SUMS"
sum="$(sha256sum "$tmp/fmnode-dash" | awk '{print $1}')"
want="$(awk -v f="fmnode-dash-$A" '$2=="*"f||$2==f{print $1}' "$tmp/SHA256SUMS")"
[ -n "$want" ] || die "brak sumy dla $A w SHA256SUMS"
[ "$sum" = "$want" ] || die "suma SHA-256 sie nie zgadza - pobranie odrzucone"

# Wyswietlacz OLED na I2C (ustawienie [oled]) wymaga grupy i2c.
if getent group i2c >/dev/null 2>&1; then usermod -aG i2c svxlink || true; fi

# Aktualizacja: binarka i konfiguracja juz sa -> podmien program, nie ruszaj ustawien.
if [ "$CMD" = update ] || { [ -e "$BIN" ] && [ -e "$CFGDIR/config.toml" ]; }; then
  install -m 755 "$tmp/fmnode-dash" "$BIN"
  systemctl restart fmnode-dash 2>/dev/null || true
  say "Zaktualizowano do $VER. Konfiguracja bez zmian."
  exit 0
fi

# Swieza instalacja.
for f in fmnode-dash.service fmnode-dash.sudoers config.example.toml; do fetch "$U/$f" "$tmp/$f"; done

if command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ":$PORT "; then
  say "Uwaga: cos juz nasluchuje na porcie $PORT (moze stary dashboard albo Apache)."
  ask "Instalowac mimo to na porcie $PORT?" || die "Przerwano. Wybierz inny port: sudo FMNODE_PORT=8080 sh install.sh"
fi

install -m 755 "$tmp/fmnode-dash" "$BIN"

install -d -m 755 "$CFGDIR"
newpass=""
if [ -e "$CFGDIR/config.toml" ]; then
  say "Zachowuje istniejacy $CFGDIR/config.toml."
else
  newpass="$(tr -dc 'a-z0-9' </dev/urandom | head -c 16)"
  awk -v pass="$newpass" -v port="$PORT" '
    /^\[/{sec=$0}
    /^listen = ":80"/{sub(/:80/, ":" port)}
    sec=="[control]" && /^password = ""/{sub(/""/, "\"" pass "\"")}
    {print}' "$tmp/config.example.toml" > "$CFGDIR/config.toml"
fi

# Dashboard dziala jako svxlink i aby zapisywac ustawienia, musi miec /etc/svxlink na wlasnosc svxlink.
if [ -d /etc/svxlink ] && [ "$(stat -c %U /etc/svxlink 2>/dev/null || echo '?')" != svxlink ]; then
  say "Zakladka ustawien zapisuje do /etc/svxlink, wiec katalog musi nalezec do uzytkownika svxlink."
  if ask "Zmienic wlasciciela /etc/svxlink na svxlink?"; then chown -R svxlink:svxlink /etc/svxlink
  else say "Pominieto. Ustawienia beda tylko do odczytu, dopoki nie zrobisz: chown -R svxlink:svxlink /etc/svxlink"; fi
fi
chown -R svxlink:svxlink "$CFGDIR"; chmod 640 "$CFGDIR/config.toml"

visudo -cqf "$tmp/fmnode-dash.sudoers" || die "blad skladni w pliku sudoers"
install -m 440 -o root -g root "$tmp/fmnode-dash.sudoers" /etc/sudoers.d/fmnode-dash
if [ -d /etc/polkit-1/rules.d ] && command -v nmcli >/dev/null 2>&1; then
  fetch "$U/fmnode-dash.rules" "$tmp/fmnode-dash.rules"
  install -m 644 "$tmp/fmnode-dash.rules" /etc/polkit-1/rules.d/50-fmnode-dash.rules
fi
install -m 644 "$tmp/fmnode-dash.service" /etc/systemd/system/fmnode-dash.service
systemctl daemon-reload
systemctl enable --now fmnode-dash

i=0; while [ $i -lt 6 ]; do systemctl is-active --quiet fmnode-dash && break; sleep 1; i=$((i+1)); done
systemctl is-active --quiet fmnode-dash || die "usluga nie wstala. Sprawdz: journalctl -u fmnode-dash"

ip="$(hostname -I 2>/dev/null | awk '{print $1}')"; [ -n "$ip" ] || ip="ADRES-NODA"
host="http://$ip"; [ "$PORT" = 80 ] || host="$host:$PORT"
say ""
loginpage="$(sed -n 's/^[[:space:]]*login_path[[:space:]]*=[[:space:]]*"\/*\([A-Za-z0-9-]*\)".*/\1/p' "$CFGDIR/config.toml" 2>/dev/null | head -n 1)"
say "Gotowe. Dashboard dziala na: $host   (podglad dla gosci)"
say "Logowanie: $host/${loginpage:-login}   (sama strona nigdzie nie podaje tego adresu, zapisz go)"
[ -n "$newpass" ] && say "Haslo do sterowania: $newpass   (jest tez w $CFGDIR/config.toml)"
say "Co dalej: zaloguj sie i przejdz Szybki start na ekranie Pomoc."
