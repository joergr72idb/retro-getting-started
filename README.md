# Welcome to the crazy retro computing world of joergr72idb 👾

> **Made with AI:** most of what you find here was built together with Claude, Anthropic's AI
> assistant: much of the code, the documentation and the texts. The ideas, the hardware, the tests
> on real machines and the decisions about what goes in are mine. If you'd rather not spend your
> time on AI-assisted work, that's completely fine - thanks for stopping by!

Ten computers from the 1980s, all of them back on today's network. You can write a program in C
on a modern Linux or Mac, run it in an emulator that reaches the internet, get a screenshot back
without opening a window - and then run the same program on the real machine. Or let an AI
assistant drive the emulator for you.

This page is the way in: what there is, where to start, and which words you will meet on the way.

## Ten minutes to a first screenshot

On Linux (Debian or Ubuntu), or in WSL2 on Windows:

```sh
curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/get-kits.sh
KITS=c64 sh get-kits.sh            # the C64 kit into ~/retro, at its newest tested version
cd ~/retro/development-kit-c64-and-fujinet
tools/setup-linux.sh               # prints an apt line if packages are missing; run it, start again
make check                         # "the kit is ready"
make && make shot                  # a sample program, run headless: build/shot.png + build/shot.txt
```

The setup builds the compiler and the emulator into the kit's own `opt/` folder, so the first
run takes a while. After that, `make run` opens the emulator in a window. If you prefer VS Code:
`sh get-workbench.sh` gets it with the Retro Workbench, which drives all the kits (see step 7 of
the guide). The whole walk, for any
of the ten machines and for macOS: [GETTING-STARTED.md](GETTING-STARTED.md). It also explains
the two ways to use the kits - each one stand-alone, or all in one retro folder with its own VS
Code (delete the folder and everything is gone) - and how much disk space a full install takes
(about 26 GB).

## Pick your path

| You want to ... | Start with |
|---|---|
| write a program for an old computer | a development kit: [GETTING-STARTED.md](GETTING-STARTED.md) |
| play something with friends over the network | [Quest of the Four](https://github.com/joergr72idb/quest-of-the-four) (9 machines), [Retro Game Battle](https://github.com/joergr72idb/retro-game-battle), [NEON GRID](https://github.com/joergr72idb/neon-grid) (browser) |
| put your own real machine on the network | the network hardware under "Words you will meet"; then the kit for your machine: `make disk` writes your program as a disk or tape image for it (`.atr`, `.d64`, `.dsk`, `.tap`, ...) |
| call a mailbox like in 1987 | [Berlin Blues BBS](https://github.com/joergr72idb/atari-fujinet-berlin-blues-bbs), with [cpc-telnet](https://github.com/joergr72idb/cpc-telnet) on a Schneider CPC |
| let an AI assistant drive the emulator | `make mcp` in any kit: see "AI agents" in [GETTING-STARTED.md](GETTING-STARTED.md#6-let-an-ai-agent-drive-the-emulator-make-mcp) |
| learn how computers really work | [Coaching](https://github.com/joergr72idb/coaching), a course for trainees built on all of this (English and German, in the browser) |

## The ten machines

| Machine | Kit | Language | Emulator | Network | Kit on macOS |
|---|---|---|---|---|---|
| Atari 400/800/XL/XE | [atari-xl-and-fujinet](https://github.com/joergr72idb/development-kit-atari-xl-and-fujinet) | C (cc65), assembler, FastBasic | atari800 | FujiNet | yes |
| Commodore 64 | [c64-and-fujinet](https://github.com/joergr72idb/development-kit-c64-and-fujinet) | C (cc65), assembler, BASIC | VICE | FujiNet (IEC) | yes |
| Apple II | [apple2-and-fujinet](https://github.com/joergr72idb/development-kit-apple2-and-fujinet) | C (cc65), assembler | FujiNet Go | FujiNet | yes |
| Schneider/Amstrad CPC | [cpc-and-m4](https://github.com/joergr72idb/development-kit-cpc-and-m4) | C (SDCC), assembler (RASM) | CPCSyntaxError | M4 board | yes |
| Atari ST | [atari-st-and-sting](https://github.com/joergr72idb/development-kit-atari-st-and-sting) | C (GCC 13) | Hatari + EmuTOS | STinG (next step) | yes |
| IBM PC/AT | [pc-and-fujinet](https://github.com/joergr72idb/development-kit-pc-and-fujinet) | C (Open Watcom) | 86Box + FreeDOS | FujiNet (RS-232) | yes |
| Sinclair QL | [ql-and-fujinet](https://github.com/joergr72idb/development-kit-ql-and-fujinet) | C (C68), assembler (GNU as) | sQLux | FujiNet, emulator only ([fujinet-ql](https://github.com/joergr72idb/fujinet-ql), unofficial) | yes |
| ZX Spectrum | [zx-spectrum-and-spectranet](https://github.com/joergr72idb/development-kit-zx-spectrum-and-spectranet) | C (z88dk) | Fuse | Spectranet | yes |
| Commodore Amiga | [amiga-and-fujinet](https://github.com/joergr72idb/development-kit-amiga-and-fujinet) | C (GCC 6.5; vbcc optional on Linux) | FS-UAE + AROS | FujiNet (serial) | yes |
| Texas Instruments TI-99/4A | [ti99-4a-and-tipi](https://github.com/joergr72idb/development-kit-ti99-4a-and-tipi) | C (GCC 14) | MAME | TIPI | not yet |

All ten run on Linux and on Windows inside WSL2, and all but the TI-99/4A on macOS. The TI-99/4A is the newest: tried in the
emulator only, and it needs the ROM files of your own console. Every kit can do the same few things with the
same commands (`make`, `make run`, `make shot`, `make mcp`, `make new`), so once you know one kit,
you know them all.

## Words you will meet

- **FujiNet** - a small board that connects an 8-bit computer to WiFi: network, disk images from
  the internet, a clock. Open hardware by the FujiNet community: [fujinet.online](https://fujinet.online).
  **FujiNet-PC** is the same firmware as a program on your computer; the kits connect their
  emulators to it, so a program talks to the network in the emulator just as on the real machine.
- **M4 board** - the CPC's WiFi and SD card expansion. **Spectranet** - the ZX Spectrum's
  Ethernet interface. **Meatloaf** - a disk drive for the C64 that loads from the internet.
  **STinG** - the Atari ST's TCP/IP stack.
- **fujinet-lib** - the C library for FujiNet's network calls. The same calls run on the CPC's M4
  through [fujinet-network-cpc](https://github.com/joergr72idb/fujinet-network-cpc), so one program
  can talk to the network on many machines.
- **TNFS** - the small file protocol FujiNet loads disk images with.
- **`make shot`** - runs a program in the emulator without a window, presses keys if you ask it
  to, and saves the screen as a picture (`shot.png`) and as text (`shot.txt`). That is how the
  kits test themselves, and how an AI assistant can see what a program did.
- **MCP** - the Model Context Protocol: the way AI assistants call tools. Each kit's `make mcp`
  starts its emulator with an MCP server, so the assistant can type, read the screen, look at
  memory and set breakpoints.
- **Tags** (`v1.0`, `v1.1`) - a tested set of a kit: set up from scratch, checked, screenshot OK.
  `get-kits.sh` always takes the newest tag, not the newest commit.

## How it fits together

```
  people             a course for trainees, built on these projects (coaching)
  things on the net  games, a mailbox, a telnet client, MQTT, demos
  the connection     FujiNet, Meatloaf, M4, Spectranet
  the workbench      development kits for 10 machines: compiler, emulator, network emulation,
                     headless screenshots and an MCP server for AI agents
```

Each layer gives the one above it a reason to exist: the kits build the games, the games prove
the connections work, and the course explains all of it. More on the profile page:
[github.com/joergr72idb](https://github.com/joergr72idb).

## Questions, problems, ideas

Open an issue in the repository it is about (a kit, a game), or here if you don't know where it
belongs. Reports from macOS and Windows (WSL2) are especially welcome: most testing so far
happened on Linux.

## Thanks

- [Visual Studio Code](https://code.visualstudio.com/) (Microsoft): `get-workbench.sh` installs its portable
  version, straight from Microsoft's download server.
- [FujiNet](https://fujinet.online/) - Thomas Cherryhomes and the whole FujiNet community -,
  [Meatloaf](https://github.com/idolpx/meatloaf), Duke's [M4 board](https://github.com/M4Duke/M4examples) and
  Dylan Smith's [Spectranet](https://github.com/spectrumero/spectranet): the connections the whole project
  stands on.
- Everyone behind the compilers, emulators and tools in the kits: each kit's README thanks them by name, in
  its section "Built on the work of others".

## Licence

The scripts and texts here: MIT (see [LICENSE](LICENSE)). The kits, the games and the workbench
have their own licences, each in its repository.
