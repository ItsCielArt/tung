<div align="center">

<img width="220" height="220" alt="tung" src="https://github.com/user-attachments/assets/1a68ab84-2d81-49ee-8d16-c520c076fcc3" />

# TUNG

**Tung is a spiritual angel.**

*A small command with a complete experience.*

</div>

---

**TUNG** is a terminal utility that delivers an audiovisual experience with a single command. It combines image display and audio playback in one execution and adapts to the terminal and desktop environment you are using.

It aims to be accessible, adaptable and easy to install, without being tied to a specific GNU/Linux distribution.

## Features

- **One command.** Type `tung` and everything starts. No directories to navigate, no media files to open.
- **Kitty mode.** In [Kitty](https://sw.kovidgoyal.net/kitty/) the image is drawn in the center of the terminal and **pulses with the music**: its size follows the loudness of the audio.
- **Fallback mode.** In any other terminal, the audio plays, the dedication is printed, and the image opens in an external viewer.
- **Clean exit.** When the audio ends, the image disappears, your terminal is restored exactly as it was, and the text is printed.
- **Editable text.** The final text is a plain file you can change at any time.
- **Automated installer.** Detects your distribution, installs missing dependencies and fixes your `PATH` if needed.

## Compatibility

TUNG is developed for **GNU/Linux**, with attention to compatibility across distributions and terminals. Support for other operating systems, including Microsoft Windows, is planned.

| Distribution family | Package manager | Detected automatically |
| --- | --- | --- |
| Arch, Manjaro, EndeavourOS | `pacman` | yes |
| Debian, Ubuntu, Mint | `apt` | yes |
| Fedora, RHEL-like | `dnf` | yes |
| openSUSE | `zypper` | yes |
| Alpine | `apk` | yes |
| Void | `xbps` | yes |

**Dependencies** (the installer takes care of them): `python3`, `ffmpeg`, an audio player (`mpv`, `ffplay`, `mpg123` or `vlc`) and, for the full experience, `kitty`.

> On Fedora, `mpv` usually lives in [RPM Fusion](https://rpmfusion.org/). If the installer cannot find it, enable RPM Fusion and run the installer again.

## Installation

There are two ways to get TUNG.

### Option 1 - Clone with Git

Use this if you want the source code, to follow development, or to get the latest changes.

```bash
git clone https://github.com/<your-username>/tung.git
cd tung
bash install.sh
```

### Option 2 - Download from Releases

Use this if you prefer a published version without cloning the repository. Go to the **Releases** page and download **`tung.zip`**:

```bash
unzip tung.zip
cd tung
bash install.sh
```

### What the installer does

1. Detects your package manager (`pacman`, `apt`, `dnf`, `zypper`, `apk` or `xbps`).
2. Installs only the dependencies that are missing, one by one, so a failure does not block the rest.
3. Copies the command to `~/.local/bin/tung` and its files to `~/.local/share/tung/`.
4. Adds `~/.local/bin` to your `PATH` if it is missing (bash, zsh and fish are supported).
5. Analyzes the loudness of the audio so the image can follow it.

When it finishes, open a new terminal (or run `exec $SHELL`) and type:

```bash
tung
```

Installer options:

| Option | Effect |
| --- | --- |
| `--no-deps` | Do not install any packages |
| `--reset-text` | Restore the original text, discarding your edits |
| `--uninstall` | Remove TUNG and the `PATH` line it added |

## Usage

```bash
tung            # run the experience
tung --edit     # edit the final text in your $EDITOR
tung --rebuild  # re-analyze the audio (needs ffmpeg)
tung --help     # show help
```

Press `Ctrl+C` at any time to stop; the audio stops and your terminal is left clean.

### Customization

The text shown at the end lives in `~/.local/share/tung/tung.txt`. Edit it with `tung --edit`, or open the file in any editor. Re-running the installer will not overwrite your changes.

If the image is slightly ahead of or behind the audio, adjust it with an offset in seconds (positive delays the image):

```bash
TUNG_OFFSET=0.15 tung
```

### Troubleshooting

- **`command not found`**: open a new terminal, or run `exec $SHELL`. Check that `~/.local/bin/tung` exists and that `~/.local/bin` is in your `PATH`.
- **The image does not pulse**: `ffmpeg` was missing when installing. Install it and run `tung --rebuild`.
- **No sound**: install an audio player, for example `mpv`.
- **Image opens in a viewer instead of the terminal**: you are not inside Kitty, or you are inside `tmux`.

## Official website

TUNG will have its own website hosted on **GitHub Pages**, centralizing documentation, installation instructions, releases and development information.

## Philosophy

TUNG aims to show that terminal utilities do not have to be limited to conventional system operations. With a simple and adaptable implementation, it brings an audiovisual experience to different environments, making the most of what each system offers.

Its development prioritizes ease of installation, compatibility, open distribution and a consistent execution experience.

---

<div align="center">

## A SACRED DEDICATION

May the wisdom of Tung Tung Tung Sahur illuminate your terminal.

May his presence bring prosperity to your system, stability to your processes, and harmony to your digital environment.

May every command be executed under his eternal blessing, and may no dependency remain unresolved in his divine presence.

Let his image be displayed, his voice be heard, and his name be remembered across every distribution, every terminal, and every machine.

For he is not merely a sound, nor merely an image.

He is an experience.

**May Tung Tung Tung Sahur bless your system.**

*Amen.*

</div>
