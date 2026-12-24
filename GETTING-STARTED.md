# Getting started with the development kits

From an empty computer to your own program running on an old machine, step by step. Every kit
works the same way, so this guide is the same for all nine. Where a kit has something special,
its own README says so.

## 0. What you need

- **Linux** (Debian or Ubuntu; tested on Ubuntu 26.04): all nine kits.
- **macOS** with [Homebrew](https://brew.sh): the Atari XL, C64, Apple II and CPC kits. The other
  five follow, one by one.
- **Windows**: inside **WSL2**, a real Linux within Windows (`wsl --install -d Ubuntu-26.04` in
  PowerShell as administrator, then restart). Emulator windows come through WSLg. Work in the
  Linux home (`~/`), **never under `/mnt/c/...`**: that is slow, and its file permissions break
  the builds.
- **git**, and some free disk space and time: each kit builds its compiler and emulator from
  source into its own folder. That takes from a minute to about half an hour per kit, once.

The setup scripts never use `sudo` themselves. When a system package is missing they print the
`apt install` (or `brew install`) line for you to run, and stop. Run it, then start the setup again.

## 1. Get the kits

```sh
curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/get-kits.sh
sh get-kits.sh                     # all nine kits into ~/retro
KITS="c64 cpc" sh get-kits.sh      # only some: atari-xl c64 apple2 cpc atari-st pc ql zx-spectrum amiga
sh get-kits.sh ~/somewhere/else    # another folder
PROJECTS=1 sh get-kits.sh          # also Quest of the Four and Retro Game Battle
```

Each kit comes at its newest **tag** (`v1.0`, `v1.1`, ...): a version that was set up from
scratch and tested. Run the script again later to move your kits to newer tags. Kits with your own
changes in them are left alone.

**Please don't download the kits as ZIP files from GitHub.** A ZIP has no tags and no history, so
you can't tell which version you have, and you can't update it: you would download everything
again. `get-kits.sh` (or a plain `git clone`) avoids all of that.

## 2. Set up a kit

```sh
cd ~/retro/development-kit-c64-and-fujinet
tools/setup-linux.sh               # Linux and WSL2
tools/setup-macos.sh               # macOS (Atari XL, C64, Apple II, CPC)
```

Everything is built into the kit's `opt/` folder, logs go to `build/logs/`. Nothing is installed
system-wide except the packages the script asks you for. To get rid of a kit, delete its folder.

## 3. Check it

```sh
make check                         # is everything there? names what is missing and how to fix it
make versions                      # the versions of all tools in this kit, for a bug report
```

## 4. Build, run, screenshot

```sh
make                               # the kit's sample programs, into build/
make run                           # the emulator in a window, with the sample (and the network)
make shot                          # the same without a window: build/shot.png and build/shot.txt
make shot KEYS='wait 2000ms; type hello; key RETURN'     # press keys first, then the screenshot
make run PROGRAM=/path/to/my-program                     # any program, the same in every kit
make disk                          # the program as a disk or tape image for the real machine
```

`make shot` is the heart of the kits: it lets a script - or an AI assistant - run a program and
see what it did, without anybody watching a window. `shot.txt` is the screen as text, so a test
can simply compare words.

## 5. Your own program: `make new`

```sh
make new DIR=~/retro/my-game       # a new project with a shared core/ and platforms/c64/
cd ~/retro/my-game/platforms/c64 && make run
```

The project gets a `core/` folder (your program's logic, plain C) and one folder per machine
under `platforms/` (screen, keys, network). Run `make new DIR=~/retro/my-game` in another kit, for
example the CPC kit, and `platforms/cpc/` joins the same project around the same core. That is how
[Quest of the Four](https://github.com/joergr72idb/quest-of-the-four) runs on nine machines.

## 6. Let an AI agent drive the emulator: `make mcp`

```sh
make mcp                           # the emulator with an MCP server; MCP_HIDDEN=1 without a window
```

Each kit's README shows the few lines that tell your AI assistant (Claude Code, VS Code, ...)
where the server is. Then the assistant can type on the machine, read the screen, look into memory,
set breakpoints and step through your code - on a computer from 1985.

## 7. When something goes wrong

- **`make check` says something is missing:** it names the fix, usually one setup command.
- **The setup stops with an apt line:** run that line in your own terminal, then the setup again.
- **The kit is under `/mnt/c/...` in WSL:** move it into the Linux home (`~/retro`).
- **A setup failed although nothing changed on your side:** sometimes a tool's download source
  changes or disappears. Make sure you are on the newest tag (`sh get-kits.sh` again): fixes come
  as new tags. If that doesn't help, open an issue in the kit's repository with the output of
  `make versions` and the last lines of the log in `build/logs/`.
