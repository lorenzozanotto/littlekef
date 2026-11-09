# LittleKef

Control your KEF wireless speakers straight from the terminal, macOS menu bar, or KDE Plasma 6 panel — no need to reach for the KEF Connect app every time you want to tweak the volume or switch input while working on your computer.

![LittleKef](resources/ui.png)

## CLI

```
kef speaker add living-room 192.168.8.212
kef volume set 30
kef volume up
kef source set bluetooth
kef play toggle
kef status
```

### Install

```
go build -o kef .
sudo ln -sf $(pwd)/kef /usr/local/bin/kef
```

### Commands

| Command | Description |
|---|---|
| `speaker add <name> <host>` | Save a speaker profile |
| `speaker list` | List saved speakers |
| `speaker default <name>` | Set the default speaker |
| `volume get / set / up / down` | Read or adjust volume |
| `source get / set <source>` | Read or switch input source |
| `play toggle / next / previous` | Playback controls |
| `power on / off / status` | Power management |
| `status` | Full snapshot (power, source, volume, now playing) |
| `info` | Device name, model, firmware, MAC address |

Supported sources: `wifi`, `bluetooth`, `tv`, `optic`, `coaxial`, `analog`, `usb`.

## Menu Bar App

A lightweight macOS menu bar companion that wraps the CLI — volume slider, playback controls, source picker, and power toggle without leaving your workflow.

```
cd menubar
make run
```

## KDE Plasma 6 Plasmoid

A native KDE Plasma 6 applet (`org.kde.plasma.littlekef`) with the same classic 1985 Macintosh System 1 aesthetic — panel/system tray icon with live volume bar, scroll-wheel volume control, playback controls, input source selector, and standby toggle.

```
cd plasmoid
make install
```

To preview in a standalone window:

```
cd plasmoid
make run
```

## Compatibility

Tested on KEF LSX II. Should work with any KEF speaker that exposes the same local HTTP API (LS50 Wireless II, LS60, LSX II).

## License

Apache 2.0
