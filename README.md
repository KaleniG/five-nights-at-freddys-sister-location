<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Five Nights at Freddy's: Sister Location</h1>

*Five Nights at Freddy's: Sister Location* (2016) by Scott Cawthon is the fifth part of the horror
series: as a technician, you do repairs in an underground workshop. It contains flashing lights,
loud noises and many jump scares. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Five Nights at Freddy's Sister Location.7z`. It is not in the git repository; the
zip version of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Five Nights at Freddy's Sister Location.exe` | `c60e1c7994316426d824b82004aa5c76e3aab06d4e78e0c9391628e0d52b2c73` |

Also about 1.3 GB of disk space. The graphics card needs a driver with Vulkan 1.3; everything from
about the last ten years has one.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/five-nights-at-freddys-sister-location -- install ~/Downloads/"Five Nights at Freddy's Sister Location.7z"
nix run github:KaleniG/five-nights-at-freddys-sister-location
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.five-nights-at-freddys-sister-location = {
  url = "github:KaleniG/five-nights-at-freddys-sister-location";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.five-nights-at-freddys-sister-location.nixosModules.default ];
programs.five-nights-at-freddys-sister-location.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.five-nights-at-freddys-sister-location.homeManagerModules.default ];
programs.five-nights-at-freddys-sister-location.enable = true;
```

Rebuild, then install the game itself once:

```sh
five-nights-at-freddys-sister-location install ~/Downloads/"Five Nights at Freddy's Sister Location.7z"
```

After that, *Five Nights at Freddy's: Sister Location* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.five-nights-at-freddys-sister-location = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/FiveNightsAtFreddysSisterLocation"
                      # null: ~/.local/share/five-nights-at-freddys-sister-location
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.five-nights-at-freddys-sister-location`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc-mingw-w64-i686 mesa-vulkan-drivers:i386 curl
```

Then, in the folder with this README:

```sh
./five-nights-at-freddys-sister-location install    # with the file or a folder behind it, if it is somewhere else
./five-nights-at-freddys-sister-location menu       # adds it to your app menu
./five-nights-at-freddys-sister-location            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool mingw32-gcc mesa-vulkan-drivers.i686 curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool mingw-w64-gcc lib32-vulkan-icd-loader curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `i686-w64-mingw32-gcc`, a 32-bit Vulkan driver. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Five Nights at Freddy's Sister Location.exe`.
Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

It is played with the mouse and a few keys, which the game tells you. Escape or Alt + F4 leaves the
game.

All commands:

```
five-nights-at-freddys-sister-location                  start the game
five-nights-at-freddys-sister-location install [FILE]   set everything up
five-nights-at-freddys-sister-location menu             add the game to the app menu (not needed on NixOS)
five-nights-at-freddys-sister-location status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/five-nights-at-freddys-sister-location`; to
keep it somewhere else, set `FIVENIGHTSATFREDDYSSISTERLOCATION_DIR` to that folder, or `gameFolder`
on [NixOS](#nixos). To remove everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/five-nights-at-freddys-sister-location.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/five-nights-at-freddys-sister-location.png`.

## How it works

The game gets a Wine folder of its own. Only one bit in the installed copy is changed, see the next
paragraph.

**Memory.** Windows gives old programs 2 GB of memory. With Wine, that isn't enough for all the
pictures and sounds of this game, and it would crash in the middle of playing. One bit at the start
of a program says that it can handle 4 GB. The script sets it before the game starts.

**DXVK.** With Wine's own Direct3D 9, the lower half of the picture stays black in games made with
this engine. [DXVK](https://github.com/doitsujin/dxvk) draws it right. The Nix package brings it;
elsewhere, `install` downloads it.

**The mouse.** The engine of this game can draw a mouse pointer of its own. Then it holds the real
mouse in the middle of the screen and moves the pointer by as much as the mouse moves away from
there. With a mouse that only knows places, as in a virtual machine, it doesn't move at all.
`mouse/start.c` starts the game with `mouse/mouse.c` loaded into it, which puts the pointer where
the mouse is. This only changes the game in memory.

**Full screen.** The game makes its window as large as the desktop, but GNOME's bar would stay above
it. The script tells the desktop that the window is meant to be full screen.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/five-nights-at-freddys-sister-location/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- DXVK: [zlib license](https://github.com/doitsujin/dxvk/blob/master/LICENSE), by its authors.

`./make-zip "Five Nights at Freddy's Sister Location.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
