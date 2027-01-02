> **New, still being tested.** Nobody has gone this way on a completely fresh computer yet. Something gets stuck, or isn't clear?
> [Tell us](https://github.com/joergr72idb/retro-getting-started/issues): every hint makes this page better.

*[Deutsche Fassung](ERSTE-SCHRITTE.md)*

# First steps: you know old computers, not Linux

You know what a C64, a CPC or an Atari can do. This page brings you from a normal Windows PC or Mac to **your first own
program on the screen of an old computer**. You don't need to know Linux, and you don't need the old computer: an
emulator takes its place. If you have the real one, your program can go there later.

You copy a few lines, press Enter and wait. What each line does is explained next to it.

| | |
|---|---|
| **Your own work** | about half an hour |
| **The computer's work** | from a few minutes to some hours, depending on the machines you choose. It works alone |
| **You need** | Windows 11, or a Mac with an Apple chip (M1 or newer); the internet; free disk space (see [step 2](#step-2-choose-your-computers)) |
| **It costs** | nothing |

**Can I break something?** No. Everything goes into one folder called `retro`. Your files are not touched, and
when you delete the folder, it is gone. The few system programs it needs are listed before they are installed.

**Already using Linux?** Go straight to [step 2](#step-2-choose-your-computers).

## Step 1: get your computer ready

You do this once.

### On Windows

The tools are made for Linux. Windows can run a small Linux inside itself. It is made by Microsoft and called **WSL**.

1. Click **Start**, type `powershell`, then **right-click** "Windows PowerShell" and choose **Run as administrator**.
   A window with text opens.
2. Copy this line, click into the window, press the **right mouse button** (that pastes), then **Enter**:

   ```
   wsl --install -d Ubuntu-26.04
   ```

3. **Restart the computer** when it says it's done.
4. Click **Start**, type `ubuntu` and open it. The first time, it asks for a **user name** and a **password**. Invent both: small
   letters, no spaces. **While you type the password, nothing appears, not even dots.** That is normal. Write it down, you
   need it again in step 3.
5. Now get the editor in which you will write your programs. Open PowerShell again, this time **without** administrator, and paste:

   ```
   winget install -e --id Microsoft.VisualStudioCode
   ```

6. Start **Visual Studio Code**. Click the symbol with the four squares on the left, type `WSL`, and click **Install** at
   the entry "WSL" by Microsoft.
7. Close the Ubuntu window and open it again. Otherwise it doesn't know about the editor yet.

From now on, "the terminal" means **the Ubuntu window**, not PowerShell.

### On a Mac

1. Press **Cmd + Space**, type `terminal`, press **Enter**. A window with text opens: this is "the terminal".
2. Open [brew.sh](https://brew.sh) in your browser. This is **Homebrew**, the usual way to get free tools onto a Mac. Copy the line under
   "Install Homebrew", paste it into the terminal (**Cmd + V**) and press **Enter**.
3. It asks for your **Mac's password**. **While you type, nothing appears.** That is normal.
4. **Read the end of the text.** Under "Next steps" there are two or three lines to copy and run. Many people miss them, and
   then the Mac can't find Homebrew.

## Step 2: choose your computers

Start with **one or two**. You can add others any time.

| Computer | Windows laptop | Mac | Disk space | Good to know |
|---|---|---|---|---|
| Schneider/Amstrad CPC | 7 min | 1 min | 0.2 GB | quick, a good first one |
| Sinclair QL | about 12 min | about 5 min | 0.1 GB | times are estimates |
| Commodore 64 | 27 min | 5 min | 1.5 GB |  |
| Atari XL/XE | 9 min | a few minutes | 0.9 GB |  |
| Apple II | 11 min | 2 min | 1.3 GB |  |
| ZX Spectrum | 19 min | 6 min | 1.1 GB |  |
| Atari ST | 25 min | 4 min | 3.6 GB |  |
| Amiga | 47 min | 12 min | 2.9 GB |  |
| IBM PC/AT | 70 min | 30 min | 4.1 GB | needs the ROMs of your own IBM AT |
| TI-99/4A | 74 min | 7 min | 7.3 GB | needs the ROMs of your own console |

Measured on a laptop with 8 cores and 8 GB of memory, and on a Mac with an Apple chip, 10 cores and 16 GB. An older computer takes longer. Add 1 GB for the editor.
**All of them together:** about 5 hours and 24 GB on the laptop, a good hour and 19 GB on the Mac.

**Why does it take so long?** The compilers and emulators are built on your computer, from their authors' sources. This
happens once.

**Why do two of them need ROMs, and the others not?** Every old computer has its first program in chips, the ROMs. An
emulator needs that program, too, and it usually still belongs to the maker. So it depends on where it can come from:

| Computer | Where its ROMs come from |
|---|---|
| Atari XL/XE, Atari ST, Amiga, Sinclair QL | **A free replacement**, written by enthusiasts: AltirraOS, EmuTOS, AROS and Minerva. Nothing of the maker's is needed |
| Schneider/Amstrad CPC, ZX Spectrum | **The maker allows it:** Amstrad owns both and lets emulators bring the originals along |
| Commodore 64, Apple II | **The emulator brings them along.** They still belong to their owners. The authors of these emulators have published them this way for many years; our script only gets the emulator |
| IBM PC/AT, TI-99/4A | **None of this.** The emulators come without them, so you need the files from your own computer |

You have these files? The script makes a folder for them, see step 3. You can also add them later.

**You would rather have the original** on the Atari XL, Atari ST or Amiga? They have a folder for your own ROMs, too. That is optional:
the file `PUT-FILES-HERE.txt` in it says how they are used.

## Step 3: start the setup

1. Paste these two lines into the terminal, one after the other. The first gets the script, the second starts it:

   ```sh
   curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/build-all.sh
   bash build-all.sh
   ```

   Pasting in the Ubuntu window: **right mouse button**. On the Mac: **Cmd + V**.

2. It asks **two questions**. The first: which computers do you want? Type their numbers and press **Enter**:

   ```
      1  Schneider/Amstrad CPC   about  7 min   0.2 GB
      2  Sinclair QL             about 12 min   0.1 GB
      3  Apple II                about 11 min   1.1 GB
      ...
   Their numbers, for example 1 3, or all:
   ```

   The second: what do you want with them? Press **Enter** for the **2**, this page goes on with it. With the **3** you also get a course in your
   browser that explains how computers work. You can still change your mind later.

3. Only for the IBM PC/AT and the TI-99/4A: it has made the folders `retro/roms/pc` and `retro/roms/ti99-4a`. **Put your ROM files in
   there.** What belongs in it is written in the file `PUT-FILES-HERE.txt`. On Windows, type `explorer.exe ~/retro/roms` in the Ubuntu window, on the
   Mac `open ~/retro/roms`: the folder opens as you know it. Without the files, the two are built, but can't start. Add them later and
   start the script again.

4. It looks whether everything is there. On Windows it will probably say that **packages are missing**. These are small tools from
   Ubuntu. It shows one long line that begins with `sudo apt`. Copy the line, paste it, press **Enter**, and type the **password from step 1**.
   When it's done, start the script again: press the **arrow up** key until `bash build-all.sh` appears, then **Enter**.

5. Now it builds. You see one line for each computer:

   ```
   20:15  cpc: clone and build ...
          ok, built in 8 min, 0.2 GB
   20:24  c64: clone and build ...
   ```

   **Leave the window open** and keep the computer awake. On a laptop: power supply in, lid open. You can go on using it, or go to bed.

**If you have to stop:** press **Ctrl + C**, or just switch the computer off. Start the script again later: finished computers stay, and
it goes on with the one it was building.

## Step 4: your first program

1. On the Mac, paste `~/retro/start-workbench.sh` into the terminal. On Windows, paste `code ~/retro/my-first-project`.
2. The editor opens and asks **whether you trust the authors** of the files in this folder. Click **Yes**. It's your own folder, and
   without the yes the workbench stays switched off.
3. Click the **robot** in the bar on the far left. You see your computers, each with the word **ready**.
4. At the top of this list, click the three dots **...** and choose **New project**. Choose this folder, tick your computers, and
   answer **No** to the question about a server.
5. Click **Verify all target machines**, the first button above the list.

After a moment you see the screens of your computers side by side. They all run the same program:

![The program on the left, the screens of four computers on the right](https://raw.githubusercontent.com/joergr72idb/retro-workbench/master/docs/images/workbench-verify-all.png)

**Now make it yours.** The file `core/main.c` is open. Find the text with `HELLO`, write your own name there, save with
**Ctrl + S** (Mac: **Cmd + S**), and click **Verify** again. Every computer now greets you.

Click **Run** at one of them: a window opens, and you can type on the old computer yourself.

**Well done. You have just written a program for computers that are 40 years old.**

## What next?

| I want to ... | Look here |
|---|---|
| change more in my program, step by step | [the handbook](https://github.com/joergr72idb/retro-workbench/blob/master/docs/HANDBOOK.md), from chapter 2 |
| see a real game that runs on these computers | [Solder Bugs](https://github.com/joergr72idb/solder-bugs) |
| bring my program to the real computer | [the handbook, chapter 6](https://github.com/joergr72idb/retro-workbench/blob/master/docs/HANDBOOK.md#6-onto-the-real-machine) |
| add another computer | start `bash build-all.sh` again, type `c` and choose it |
| learn how computers really work | the course: `python3 ~/retro/coaching/web/serve.py`. If you don't have it yet: `bash build-all.sh`, `c`, then **3** |
| know more about the tools | [Getting started with the development kits](https://github.com/joergr72idb/retro-getting-started/blob/main/GETTING-STARTED.md) |

The programs are written in **C**. If you only know BASIC: you can change texts and numbers right away, and learn
the rest on the way.

## When something doesn't work

| What you see | What to do |
|---|---|
| `command not found` | Look for a typing mistake: copy the line again, all of it. On the Mac with `brew`: the "Next steps" in step 1 |
| `MISSING ...` | Copy the line it shows, run it, start the script again |
| `TOO LITTLE SPACE` | Choose fewer computers, or make room |
| A computer says `FAILED` | The others go on. Start the script once more; it tries only this one again |
| Nothing seems to happen | The big compilers are silent for up to an hour. Wait |
| The password is "wrong" | On Windows it is the one you invented for **Ubuntu**, not your Windows password |
| The list in the editor is empty | Click **Refresh** in the three dots menu |
| On Windows: WSL doesn't start | "Virtualization" may be switched off in the PC's BIOS. Microsoft [explains it here](https://learn.microsoft.com/windows/wsl/troubleshooting) |

**Still stuck?** The script has put a report into your `retro` folder: what was built, how long it took and the error messages.
It is called `report-...tar.gz`. Your user name and computer name are replaced in its texts, but may be seen in its pictures. **Nothing is sent by itself.** If you want help,
[open an issue](https://github.com/joergr72idb/retro-getting-started/issues) and attach the file.

## How do I get rid of it?

Delete the folder: `rm -r ~/retro` in the terminal. **Your own programs are in there too**, so copy them out first.
The packages from Ubuntu or Homebrew stay; they do no harm. On Windows, `wsl --unregister Ubuntu-26.04` in PowerShell removes the whole
Linux **with everything in it**.

## Words

| Word | What it means |
|---|---|
| **Terminal** | a window where you type commands, like the C64's blue screen |
| **Emulator** | a program that behaves like the old computer |
| **Compiler** | turns the text of your program into something the old computer can run |
| **Kit** | compiler, emulator and tools for one old computer, in one folder |
| **Workbench** | the part in the editor that drives all the kits |
| **Package** | a tool from Ubuntu or Homebrew that the kits need |
| **`sudo`** | "do this as administrator": it asks for your password. Only use it where this page or the script shows it |
