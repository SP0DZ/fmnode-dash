# FM Node Dash

**Dashboard dla noda FM (svxlink) — jeden program w Go, bez Apache, PHP i npm.**
_Dashboard for an FM (svxlink) node — a single Go program, no Apache, PHP or npm._

![Dashboard](docs/dash.png)

## Co to jest / What it is

**PL:** Lekki panel noda radiowego opartego na svxlinku. Pokazuje, kto nadaje i na jakiej
grupie, statystyki i stan reflektora, a po zalogowaniu pozwala wybierać grupy, sterować
nodem, sprawdzać problemy z łączem i zmieniać ustawienia — wszystko ze strony, bez SSH. Panel aktualności bierze wiadomości
z portalu Twojej sieci. Potrafi też obsłużyć mały wyświetlacz OLED przy nodzie (SSD1306), a położenie noda wskazujesz na mapie. Responsywny, działa
na telefonie i dużym ekranie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:** A lightweight dashboard for an svxlink-based radio node. It shows who is transmitting
and on which talkgroup, statistics and reflector status, and — once you sign in — lets you
pick groups, control the node, check connection problems and change settings, all from the page, without SSH.
The news panel shows posts from the website
of your network. It can also drive a small OLED display on the node (SSD1306), and you set the position of the node on a map. Responsive, works on a phone and on a large screen. Four languages: Polish, English, German, Swedish.

| Grupy / Groups | Statystyki / Statistics |
|---|---|
| ![Grupy](docs/groups.png) | ![Statystyki](docs/stats.png) |

| Problemy z łączem / Connection problems |
|---|
| ![Problemy](docs/problems.png) |

**Pełny opis i zrzuty wszystkich ekranów: [wiki](https://github.com/SP0DZ/fmnode-dash/wiki).**
_Full guide with screenshots of every screen: [wiki](https://github.com/SP0DZ/fmnode-dash/wiki/Home-EN)._

## Wymagania / Requirements

- Node z svxlinkiem na Linuksie (arm64, armv6 lub amd64), `systemd`, `curl`.
- An svxlink node on Linux (arm64, armv6 or amd64), `systemd`, `curl`.

## Instalacja / Install

```sh
curl -fsSLO https://github.com/SP0DZ/fmnode-dash/releases/latest/download/install.sh
less install.sh          # przejrzyj zanim uruchomisz / review before running
sudo sh install.sh
```

**PL:** Instalator rozpoznaje procesor, sprawdza sumę SHA-256, losuje hasło do sterowania,
nie nadpisuje istniejącego `config.toml` i pyta, zanim zmieni cokolwiek na Twoim nodzie
(np. zajęty port 80 albo właściciela `/etc/svxlink`). Na końcu podaje adres i hasło.
Dalej prowadzi **Szybki start** na ekranie Pomoc.

**EN:** The installer detects the CPU, verifies the SHA-256 sum, generates a random control
password, never overwrites an existing `config.toml`, and asks before changing anything on
your node (e.g. a busy port 80 or the owner of `/etc/svxlink`). At the end it prints the
address and password. The **Quick start** on the Help screen takes it from there.

Inny port / a different port: `sudo FMNODE_PORT=8080 sh install.sh`

## Podgląd dla gości i logowanie / Guest view and sign-in

**PL:**
- `http://adres-noda/public` to podgląd dla każdego, bez hasła i bez sterowania. Ten link możesz rozdawać.
- Sam adres noda też pokazuje niezalogowanym ten podgląd. Logujesz się pod `http://adres-noda/login`; strona nigdzie nie podaje tego adresu, więc dodaj go do zakładek.
- Problemy, Ustawienia i Log widać dopiero po zalogowaniu.
- W Ustawieniach, w zakładce Dashboard, wybierasz, skąd można się logować: z każdego miejsca albo tylko
  z sieci lokalnej (Tailscale też się liczy). Możesz też zmienić adres strony logowania, np. na `/shack`.
- Strona działa po HTTP, bez szyfrowania. Jeśli node jest widoczny z internetu, ustaw logowanie tylko
  z sieci lokalnej, a z daleka łącz się przez Tailscale.

**EN:**
- `http://node-address/public` is a view for everyone, with no password and no controls. This is the link to share.
- The node address alone also shows this view until you sign in. Sign in at `http://node-address/login`; the page never shows this address, so bookmark it.
- Problems, Settings and Log are visible only after signing in.
- In Settings, on the Dashboard tab, you choose where signing in is allowed from: anywhere, or only the local
  network (Tailscale counts too). You can also change the sign-in address, e.g. to `/shack`.
- The page uses plain HTTP, without encryption. If your node is reachable from the internet, allow sign-in only
  from the local network and use Tailscale when you are away.

## Aktualizacja i odinstalowanie / Update and uninstall

```sh
sudo sh install.sh            # aktualizuje, zachowuje config.toml / updates, keeps config.toml
sudo sh install.sh uninstall  # usuwa program; pyta o konfigurację / removes the program; asks about config
```

## Demo

Chcesz tylko zobaczyć, jak wygląda? / Just want to see it?

- **Windows:** pobierz `fmnode-dash-windows-amd64.exe` z [wydań](https://github.com/SP0DZ/fmnode-dash/releases/latest) i uruchom dwuklikiem — sam włączy tryb demo. / download the Windows `.exe` and double-click it; it starts in demo mode.
- **Linux:** `./fmnode-dash-linux-amd64 -demo` (albo wersja dla Twojego systemu / or your build).

Podgląd dla gości / guest view: `http://localhost:8080`. Logowanie / sign-in: `http://localhost:8080/login`, hasło / password `demodemo`. Dane są zmyślone / the data is made up.

> Binarka Windows służy **tylko** do podglądu demo — prawdziwy node svxlink działa na Linuksie. / The Windows binary is **demo only**; a real svxlink node runs on Linux.

## Licencja / License

Program darmowy do użytku na własnym nodzie; bez rozpowszechniania i przeróbek. Zobacz [LICENSE](LICENSE).
Free to use on your own node; no redistribution or modification. See [LICENSE](LICENSE).

---

Część sieci **[FM Poland](https://fm-poland.pl)**. / Part of the **[FM Poland](https://fm-poland.pl)** network.
