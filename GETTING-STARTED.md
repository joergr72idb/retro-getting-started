# Getting started with the development kits

From an empty computer to your own program running on an old machine, step by step. Every kit
works the same way, so this guide is the same for all ten. Where a kit has something special,
its own README says so.

## 0. What you need

- **Linux** (Debian or Ubuntu; tested on Ubuntu 26.04): all ten kits.
- **macOS** with [Homebrew](https://brew.sh): all kits but the TI-99/4A's (tested on Apple Silicon).
- **Windows**: inside **WSL2**, a real Linux within Windows (`wsl --install -d Ubuntu-26.04` in
  PowerShell as administrator, then restart). Emulator windows come through WSLg. Work in the
  Linux home (`~/`), **never under `/mnt/c/...`**: that is slow, and its file permissions break
  the builds.
- **git**, free disk space (see below) and some time: each kit builds its compiler and emulator
  from source into its own folder. That takes from a minute to about an hour per kit, once (the
  TI-99/4A's a little more).

The setup scripts never use `sudo` themselves. When a system package is missing they print the
`apt install` (or `brew install`) line for you to run, and stop. Run it, then start the setup again.

## Two ways to use the kits

**Stand-alone.** Every kit is a complete folder of its own. Clone the one you need anywhere
(`git clone https://github.com/joergr72idb/development-kit-c64-and-fujinet`), run its setup and
work in a terminal with `make`. No VS Code, no other kit, no script from here needed. That is how
the kits started, and every kit's README describes this way.

**Pulled by script, all in one retro folder.** `get-kits.sh` puts the kits you want into one
folder, and `get-workbench.sh` adds an own VS Code with the Retro Workbench to the same folder:

```
~/retro/                               (or any folder you choose)
├── development-kit-c64-and-fujinet/   a kit: its tools in opt/, sources in src/, output in build/
├── development-kit-cpc-and-m4/
├── ...
├── vscode/                            the own VS Code, with its own settings and extensions
├── my-first-project/                  your project; the workbench finds the kits next to it
└── start-workbench.sh
```

- **The folder can be anywhere:** give the same folder to both scripts, for example
  `sh get-kits.sh /data/retro` and `sh get-workbench.sh /data/retro`. Not under `/mnt/c/...` in
  WSL, and no spaces in the path.
- **Choose the place before the setup.** Some kits write their own path into the tools they
  build, so a kit that is moved afterwards has to be set up again.
- **Removing the folder removes everything:** the kits, their tools, the VS Code copy with its
  settings and extensions, your projects inside it. Your normal VS Code and the rest of the
  system are not touched. Only what you installed yourself stays: the system packages the setups
  asked for (apt, Homebrew), and on Ubuntu the AppArmor profile from `get-workbench.sh`
  (`sudo rm /etc/apparmor.d/retro-vscode`). Keep your own projects in git, or outside the folder.

## Disk space

Measured on the author's Linux computer, with all ten kits set up and in use for some weeks
(the build folders hold the output of many builds):

| Kit | Size | Kit | Size |
|---|---|---|---|
| Atari XL | 1.1 GB | Atari ST | 3.7 GB |
| C64 | 1.6 GB | IBM PC/AT | 4.2 GB |
| Apple II | 1.2 GB | Sinclair QL | 0.1 GB |
| Schneider CPC | 0.2 GB | ZX Spectrum | 1.2 GB |
| Amiga | 4.6 GB | TI-99/4A | 7.5 GB |
| VS Code with the workbench | 1.0 GB | | |

**All of it together: about 26 GB.** Plan for that if you want everything; one or two kits need
much less. Most of the space is the downloaded sources in each kit's `src/` (kept, so a single
part can be rebuilt; the TI-99/4A's 6 GB can be deleted after its setup) and the build output in `build/`. The system packages
the setups ask for come on top.

## 1. Get the kits

```sh
curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/get-kits.sh
sh get-kits.sh                     # all ten kits into ~/retro
KITS="c64 cpc" sh get-kits.sh      # only some: atari-xl c64 apple2 cpc atari-st pc ql zx-spectrum amiga ti99-4a
sh get-kits.sh ~/somewhere/else    # another folder
PROJECTS=1 sh get-kits.sh          # also Quest of the Four and Retro Game Battle
```

Each kit comes at its newest **tag** (`v1.0`, `v1.1`, ...): a version that was set up from
scratch and tested. Run the script again later to move your kits to newer tags. Kits with your own
changes in them are left alone.

> [!WARNING]
> **Don't download the kits as ZIP files** (GitHub's green *Code* button, *Download ZIP*). A ZIP
> has no tags and no history: you can't tell which version you have and nothing can update it.
> Its folder is called `...-main`, so `get-kits.sh` doesn't know it and clones a second copy
> beside it (the workbench then uses whichever it finds first). On Windows, a ZIP unpacked in Explorer and copied
> into WSL also brings `*:Zone.Identifier` files along. Use `get-kits.sh` or `git clone`.
>
> Already have a ZIP copy? Delete its folder and get the kit again with `get-kits.sh` (or
> `git clone`). Nothing in a fresh kit folder is worth keeping: the setup builds it all again.

## 2. Set up a kit

```sh
cd ~/retro/development-kit-c64-and-fujinet
tools/setup-linux.sh               # Linux and WSL2
tools/setup-macos.sh               # macOS
```

Two kits need ROM files of your own, because those are copyrighted: the IBM PC/AT and the TI-99/4A. Their READMEs say which.

Everything is built into the kit's `opt/` folder, logs go to `build/logs/`. Nothing is installed
system-wide except the packages the script asks you for. To get rid of a kit, delete its folder.

> [!WARNING]
> **Don't run a setup (or `make`) with `sudo`.** Only the `apt install` line the setup prints
> needs `sudo`. A setup run as root leaves files owned by root in the kit, and every later
> `make` or setup run as you fails with "Permission denied". If it happened, give the folder back
> to yourself: `sudo chown -R "$USER": ~/retro/development-kit-c64-and-fujinet` (your kit's folder).
> The setups, `get-kits.sh` and `get-workbench.sh` stop by themselves when they run as root. In
> WSL, check that your prompt ends in `$`, not `#` (`#` = root: `exit`, or set your user as the
> default in PowerShell: `wsl --manage Ubuntu --set-default-user <you>`).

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

## 7. Or all of it in VS Code: the Retro Workbench

The Retro Workbench is a VS Code extension on top of the kits: Get kits, Set up, build, run and
screenshot every machine from one project, with the screenshots side by side. One script gets
VS Code, installs the workbench and starts it:

```sh
curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/get-workbench.sh
sh get-workbench.sh                # VS Code + the workbench into ~/retro, then starts it
~/retro/start-workbench.sh         # later: start it again
```

- **Linux and macOS:** the script puts Microsoft's portable VS Code into `~/retro/vscode`, with
  its own settings and extensions. A VS Code you already have is not touched, no `sudo` is needed,
  and deleting the folder removes it all. The download is checked against Microsoft's checksum.
  Telemetry is switched off in this copy.
- **Ubuntu 24.04 and newer** allow VS Code's sandbox only to programs AppArmor knows. The first
  run prints two `sudo` lines that add a profile for this copy (the same one Ubuntu has for the
  normal VS Code), once. `NO_SANDBOX=1 sh get-workbench.sh` starts it without the sandbox instead.
- **Windows (WSL2):** VS Code belongs on the Windows side (`winget install -e --id
  Microsoft.VisualStudioCode`, then the extension "WSL"). Run the script in WSL: it installs the
  workbench into VS Code's WSL part and opens the project folder.
- The workbench comes from the newest release of its repository, checked against the release's
  `SHA256SUMS`. `VSIX=/path/to/retro-workbench.vsix sh get-workbench.sh` installs a file you
  have instead.

On the first start the workbench's Get Started page opens in `~/retro/my-first-project`. The
kits in `~/retro` are found by themselves (they sit next to the project folder).

VS Code first asks whether you trust the authors of the files in this folder: click **Yes, I trust
the authors** (otherwise the workbench stays switched off and its view offers **Trust this folder**).
Then click the robot head with radio waves in the column of icons on the far left. The **Retro
Workbench** view opens and lists your kits, each with its maker's sign once it is checked. A red
error mark means not set up yet: click the tools button on its row (or right-click it, **Set up the
kit**). No kits listed? Click **Get kits**.
Kits added while VS Code was open? Click **Refresh**.

## 8. When something goes wrong

- **`make check` says something is missing:** it names the fix, usually one setup command.
- **The setup stops with an apt line:** run that line in your own terminal, then the setup again.
- **The kit is under `/mnt/c/...` in WSL:** move it into the Linux home (`~/retro`).
- **"Permission denied" in a kit:** a setup or `make` ran with `sudo` once. Fix it with
  `sudo chown -R "$USER": <kit folder>`, then go on without `sudo`.
- **The kit's folder ends in `-main`, or `make versions` has no `kit:` line:** it came as a ZIP. Delete
  it and get it again with `get-kits.sh` (step 1).
- **A setup failed although nothing changed on your side:** sometimes a tool's download source
  changes or disappears. Make sure you are on the newest tag (`sh get-kits.sh` again): fixes come
  as new tags. If that doesn't help, open an issue in the kit's repository with the output of
  `make versions` and the last lines of the log in `build/logs/`.
