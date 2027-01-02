#!/bin/bash
# build-all.sh - Retro Workbench from nothing: the kits for the computers you choose, and if you like the workbench
# (VS Code) and the Coaching, a course in your browser. For macOS, and for Ubuntu on its own or in Windows (WSL2).
#
#   bash build-all.sh             asks two questions (which computers, and what with them), then works alone
#   bash build-all.sh             again: goes on after a break, adds a computer or goes one way further
#   bash build-all.sh --check     only look: packages, disk space, memory, network (half a minute)
#
# It never uses sudo: if packages are missing, it prints the line for you to run. Everything goes into ~/retro.
#
# Without questions:
#   KITS="cpc c64" WAY=2 bash build-all.sh       KITS: cpc ql apple2 atari-xl c64 zx-spectrum pc atari-st amiga ti99-4a, or all
#                                                WAY: 1 the kits, 2 also the workbench (if not given), 3 also the Coaching
#   DIR=~/other bash build-all.sh                another folder than ~/retro
#   ROMS=~/files bash build-all.sh               your ROM files are in another folder than ~/retro/roms
#   AGAIN=1 bash build-all.sh                    tests the finished kits again
#   TESTS=1 bash build-all.sh                    macOS: afterwards the workbench's own tests (windows open and close)
#
# The PC and the TI-99/4A need ROM files of your own: the script makes the folders ~/retro/roms/pc and roms/ti99-4a for
# them. They may come later, too: start the script again, and it finishes these two. Atari XL, Amiga and Atari ST have a
# folder as well, but need nothing: they run with free replacements.
set -u
ALL="cpc ql apple2 atari-xl c64 zx-spectrum pc atari-st amiga ti99-4a"     # the quick ones first
DIR=${DIR:-$HOME/retro}
ROMS=${ROMS:-$DIR/roms}
LIMIT=${LIMIT:-14400}                   # seconds one setup may take, then it is stopped (4 hours)
GH=https://github.com/joergr72idb

die() { echo "$*" >&2; exit 2; }
say() { printf '%s\n' "$*"; }
[ "$(id -u)" != 0 ] || die "Please run this as your normal user, not with sudo."
case "$DIR" in /mnt/*) die "$DIR is on a Windows drive: too slow, and the setups break there. Use ~/retro." ;;
               *' '*) die "please use a folder without spaces in its path" ;; esac
OS=$(uname -s); WSL=
if [ "$OS" = Linux ] && grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then WSL=1; fi
case "$OS" in Darwin) SYS=macos ;; Linux) SYS=linux ;; *) die "only macOS, Linux and WSL2" ;; esac
NAME=$SYS; [ -z "$WSL" ] || NAME=wsl2

PCROMS="BIOS_5170_15NOV85_U27.BIN BIOS_5170_15NOV85_U47.BIN mda.rom"
folder() {
    case "$1" in
        cpc) echo development-kit-cpc-and-m4 ;;
        atari-st) echo development-kit-atari-st-and-sting ;;
        zx-spectrum) echo development-kit-zx-spectrum-and-spectranet ;;
        ti99-4a) echo development-kit-ti99-4a-and-tipi ;;
        atari-xl|c64|apple2|ql|pc|amiga) echo "development-kit-$1-and-fujinet" ;;
        *) return 1 ;;
    esac
}
# name | minutes and GB on the Windows laptop (WSL2, 8 cores, 8 GB) | the same on the Mac (Apple chip, 10 cores, 16 GB); January 2027
facts() {
    case "$1" in
        cpc) echo "Schneider/Amstrad CPC|7|0.2|1|0.1" ;;            ql) echo "Sinclair QL|12|0.1|5|0.1" ;;
        apple2) echo "Apple II|11|1.1|2|1.3" ;;                      atari-xl) echo "Atari XL/XE|9|0.9|3|0.9" ;;
        c64) echo "Commodore 64|27|1.5|5|1.3" ;;                     zx-spectrum) echo "ZX Spectrum|19|1.1|6|0.9" ;;
        pc) echo "IBM PC/AT|70|4.1|30|3.4" ;;                        atari-st) echo "Atari ST|25|3.6|4|2.6" ;;
        amiga) echo "Commodore Amiga|47|2.9|12|2.7" ;;               ti99-4a) echo "TI-99/4A|74|7.3|7|4.6" ;;
    esac
}
fact() { facts "$1" | cut -d'|' -f"$2"; }
COL=2; [ $SYS != macos ] || COL=4               # where this system's minutes are, the GB follow
OFFER=$ALL
STATE=$DIR/.build-all; CHOICE=$STATE/choice; LOCK=$DIR/.build-all.pid
ready() { [ -f "$STATE/$1.ok" ]; }
way_name() { case "$1" in 1) echo "the kits" ;; 2) echo "the kits and the workbench" ;; 3) echo "the kits, the workbench and the Coaching" ;; esac; }
names() { n=; for k in "$@"; do n="${n:+$n, }$(fact "$k" 1)"; done; echo "$n"; }
chosen() { for k in $ALL; do case " $1 " in *" $k "*) printf '%s ' "$k" ;; esac; done; }        # in our order, each once
ask() { printf '%s' "$1"; IFS= read -r REPLY || { echo; die "No answer. Nothing was started."; }; }
ask_kits() {
    say; say "1. Which computers do you want? One or two are a good start, you can add others any time."; say
    i=0; for k in $OFFER; do
        i=$((i + 1)); note=; case $k in pc|ti99-4a) note="needs the ROMs of your own computer" ;; esac
        ! ready "$k" || note="ready"
        printf '  %2d  %-23s about %2d min  %4s GB   %s\n' $i "$(fact "$k" 1)" "$(fact "$k" $COL)" "$(fact "$k" $((COL + 1)))" "$note"
    done
    say
    while :; do
        ask "Their numbers, for example 1 3, or all: "
        want=; wrong=
        for a in $(printf '%s' "$REPLY" | tr 'A-Z,;' 'a-z  ' | tr -cd 'a-z0-9 -'); do
            if [ "$a" = all ]; then want=$OFFER; continue; fi
            i=0 hit=; for k in $OFFER; do i=$((i + 1)); if [ "$a" = "$i" ] || [ "$a" = "$k" ]; then hit=$k; fi; done
            if [ -n "$hit" ]; then want="$want $hit"; else wrong="$wrong $a"; fi
        done
        if [ -n "$wrong" ]; then say "Not in the list:$wrong"; elif [ -n "$want" ]; then break; fi
    done
    for k in $ALL; do ! ready "$k" || want="$want $k"; done          # what is there stays
    KITS=$(chosen "$want")
}
ask_way() {
    say; say "2. What do you want with them?"; say
    say "   1  the kits only: compilers and emulators, for the terminal (or for an AI assistant working there)"
    say "   2  also the workbench: an own VS Code that drives all kits with a click (not sure? take this)"
    say "   3  also the Coaching: a course in your browser, English and German, about how it all works"
    say
    while :; do ask "1, 2 or 3 (Enter: 2): "; case $(printf '%s' "$REPLY" | tr -d ' ') in '') WAY=2; break ;; 1|2|3) WAY=$(printf '%s' "$REPLY" | tr -d ' '); break ;; esac; done
}
choose() {          # from KITS= and WAY=, from the last time, or by asking
    old_kits= old_way=
    if [ -f "$CHOICE" ]; then old_kits=$(chosen "$(sed -n 's/^kits=//p' "$CHOICE")"); old_way=$(sed -n 's/^way=\([123]\)$/\1/p' "$CHOICE"); fi
    case "${WAY:-}" in ''|1|2|3) ;; *) die "WAY is 1, 2 or 3" ;; esac
    if [ -n "${KITS:-}" ]; then
        [ "$KITS" != all ] || KITS=$OFFER
        for k in $KITS; do folder "$k" >/dev/null || die "unknown kit: $k (known: $ALL)"; done
        WAY=${WAY:-${old_way:-2}}; return
    fi
    if [ "$MODE" = check ]; then KITS=${old_kits:-$OFFER}; WAY=${WAY:-${old_way:-2}}; return; fi
    if [ ! -t 0 ]; then
        [ -n "$old_kits" ] || die 'Nobody here to ask. Say what you want: KITS="cpc c64" WAY=2 bash build-all.sh'
        KITS=$old_kits; WAY=${WAY:-${old_way:-2}}; return
    fi
    if [ -n "$old_kits" ]; then
        say; say "Your choice: $(names $old_kits)"; say "With it:     $(way_name "${WAY:-${old_way:-2}}")"; say
        ask "Enter: go on with it.  c and Enter: add a computer or change it. "
        case $REPLY in c*|C*) ;; *) KITS=$old_kits; WAY=${WAY:-${old_way:-2}}; return ;; esac
    fi
    ask_kits; [ -n "${WAY:-}" ] || ask_way
    t=0; for k in $KITS; do ready "$k" || t=$((t + $(fact "$k" $COL))); done
    say; say "Good: $(names $KITS)."; say "With it: $(way_name "$WAY")."
    if [ $t = 0 ]; then say "These computers are ready already."; else say "The building takes about $t minutes, longer on a slow computer."; fi; say
}
case "${1:-}" in '') MODE=run ;; --check) MODE=check ;; *) die "unknown option $1 (see the top of this file)" ;; esac
if [ -f "$LOCK" ] && kill -0 "$(cat "$LOCK")" 2>/dev/null; then die "build-all.sh runs already in $DIR (process $(cat "$LOCK"))"; fi
choose

# ---- what has to be there before the long part ------------------------------------------------------------------
CORES=$(if [ "$(uname -s)" = Darwin ]; then sysctl -n hw.ncpu; else nproc; fi)
cores() { echo "$CORES"; }
memory() { if [ $SYS = macos ]; then echo $(($(sysctl -n hw.memsize) / 1073741824)); else awk '/MemTotal/ {print int($2 / 1048576 + 0.5)}' /proc/meminfo; fi; }
free_gb() { d=$1; while [ ! -d "$d" ]; do d=$(dirname "$d"); done; df -Pk "$d" | awk 'NR == 2 {print int($4 / 1048576)}'; }
packages() {        # the apt packages of a kit, as its setup checks them
    case "$1" in
        cpc) echo cmake ninja-build libsdl2-dev libgl-dev sdcc ;;
        ql) echo cmake ninja-build pkg-config python3-venv libsdl2-dev unzip binutils-m68k-linux-gnu libmbedtls-dev libssl-dev libexpat1-dev ;;
        apple2) echo cmake ninja-build libsdl3-dev libboost-dev zlib1g-dev libgtk-4-dev libadwaita-1-dev libssl-dev unzip ;;
        atari-xl) echo autoconf automake cmake pkg-config libsdl2-dev libmbedtls-dev python3-venv libssl-dev unzip ffmpeg ;;
        c64) echo autoconf automake cmake pkg-config libsdl2-dev libsdl2-image-dev libmbedtls-dev python3-venv libssl-dev libcurl4-openssl-dev unzip xa65 dos2unix bison flex texinfo ;;
        zx-spectrum) echo libmodern-perl-perl libpath-tiny-perl libtext-table-perl libobject-tiny-perl libtemplate-perl libyaml-perl libcapture-tiny-perl \
            libfile-slurp-perl libregexp-common-perl libdata-hexdump-perl libclone-perl libdata-dump-perl libgtk-3-dev libsdl2-dev libpng-dev zlib1g-dev libbz2-dev \
            libglib2.0-dev bison flex m4 dos2unix ;;
        pc) echo python3-venv libmbedtls-dev libssl-dev libexpat1-dev unzip mtools cmake ninja-build pkg-config python-is-python3 libsdl3-dev libfreetype-dev libpng-dev libopenal-dev libsndfile1-dev libslirp-dev \
            libserialport-dev libevdev-dev libxkbcommon-dev ;;
        atari-st) echo bison flex texinfo unzip hatari libslirp-dev pkg-config ;;
        amiga) echo cmake python3-venv libmbedtls-dev libssl-dev libexpat1-dev pkg-config 7zip python3-pil libsdl2-dev libglib2.0-dev libopenal-dev libpng-dev libsamplerate0-dev libxi-dev zlib1g-dev libgl-dev gettext \
            make wget lhasa libgmp-dev libmpfr-dev libmpc-dev flex bison texinfo libncurses-dev autoconf rsync libreadline-dev ;;
        ti99-4a) echo libgmp-dev libmpfr-dev libmpc-dev libsdl2-dev libsdl2-ttf-dev libfontconfig-dev libpulse-dev libasound2-dev libx11-dev libxinerama-dev \
            libxext-dev libxi-dev libgl-dev patch bzip2 pkg-config bison flex python3-venv python3-dev libcurl4-openssl-dev ;;
    esac
}
missing() {
    { echo build-essential git curl python3; [ "$WAY" != 3 ] || echo python3-venv; for k in $KITS; do packages "$k"; done; } | tr ' ' '\n' | sort -u | while read -r p; do
        dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || printf ' %s' "$p"
    done
}
rom_folders() {     # in our own folder only: a place for each kind, with a note what belongs there
    [ "$ROMS" = "$DIR/roms" ] || return 0
    for k in $KITS; do case $k in
        pc) mkdir -p "$ROMS/pc"; printf '%s\n' "The IBM AT's ROMs, from your own computer. Three files with exactly these names:" "" $PCROMS > "$ROMS/pc/PUT-FILES-HERE.txt" ;;
        ti99-4a) mkdir -p "$ROMS/ti99-4a"; printf '%s\n' "The TI-99/4A's console ROM and GROMs, from your own console. The names do not matter, the kit knows the files by" \
            "their contents: single chips, one ROM and one GROM file, or a zip (ti99_4a.zip)." > "$ROMS/ti99-4a/PUT-FILES-HERE.txt" ;;
        atari-xl) mkdir -p "$ROMS/atari-xl"; printf '%s\n' "OPTIONAL: the kit runs without, with the free AltirraOS. For the original system of your own Atari put its" \
            "ROMs here, with these names: REV02.ROM (800XL), REVC.ROM (BASIC C). The script copies them into the kit." > "$ROMS/atari-xl/PUT-FILES-HERE.txt" ;;
        amiga) mkdir -p "$ROMS/amiga"; printf '%s\n' "OPTIONAL: the kit runs without, with the free AROS. The Kickstart of your own Amiga can lie here, any name." \
            "It is used when you name it, in the kit's folder:" "" "make run KICKSTART=$ROMS/amiga/kick.rom" > "$ROMS/amiga/PUT-FILES-HERE.txt" ;;
        atari-st) mkdir -p "$ROMS/atari-st"; printf '%s\n' "OPTIONAL: the kit runs without, with the free EmuTOS. The TOS of your own Atari ST can lie here, any name." \
            "It is used when you name it, in the kit's folder:" "" "make run TOS=$ROMS/atari-st/tos.img" > "$ROMS/atari-st/PUT-FILES-HERE.txt" ;;
    esac; done
}
romdir() { if [ -d "$ROMS/$1" ]; then echo "$ROMS/$1"; else echo "$ROMS"; fi; }        # its own folder, or one for all (ROMS=)
xl_roms() {     # Atari XL: original ROMs, when there are some
    [ -d "$ROMS/atari-xl" ] && [ -d "$DIR/$(folder atari-xl)" ] || return 0
    for x in "$ROMS"/atari-xl/*; do
        n=$(basename "$x" | tr a-z A-Z); case $n in REV*.ROM) mkdir -p "$DIR/$(folder atari-xl)/rom"; cp "$x" "$DIR/$(folder atari-xl)/rom/$n" ;; esac
    done
}
rom_ti() { d=$(romdir ti99-4a); [ -d "$d" ] && find "$d" -type f ! -name PUT-FILES-HERE.txt ! -iname 'BIOS_5170*' ! -iname mda.rom ! -name '.*' 2>/dev/null | head -1 | grep . ; }
check() {
    bad=0; rom_folders
    say "$(date '+%Y-%m-%d %H:%M')  $NAME, $(cores) cores, $(memory) GB memory, $(free_gb "$DIR") GB free for $DIR"
    for t in git curl make python3; do command -v $t >/dev/null || { say "MISSING: $t"; bad=1; }; done
    if [ $SYS = macos ]; then
        xcode-select -p >/dev/null 2>&1 || { say "MISSING: Apple's command line tools: xcode-select --install"; bad=1; }
        command -v brew >/dev/null || { say "MISSING: Homebrew, https://brew.sh"; bad=1; }
    elif command -v dpkg-query >/dev/null; then
        m=$(missing)
        if [ -n "$m" ]; then say "MISSING packages. Run this yourself, then start again:"; say "  sudo apt update && sudo apt install$m"; bad=1; fi
    fi
    need=$({ [ "$WAY" = 1 ] || [ -d "$DIR/vscode" ] || echo 1; for k in $KITS; do ready "$k" || fact "$k" $((COL + 1)); done; } | awk '{n += $1} END {print int(n + 2.9)}')
    [ "$(free_gb "$DIR")" -ge "$need" ] || { say "TOO LITTLE SPACE: this needs about $need GB. Choose fewer computers, or make room"; bad=1; }
    [ "$(memory)" -ge 7 ] || say "note: less than 8 GB memory, the big compilers build with fewer jobs and it takes longer"
    curl -fsSI -m 20 https://github.com >/dev/null 2>&1 || { say "NO NETWORK: github.com does not answer"; bad=1; }
    for k in $KITS; do case $k in
        pc) rom_pc >/dev/null || [ -f "$DIR/$(folder pc)/roms/mda.rom" ] || say "note: PC: no ROMs yet, so it is built but cannot run. Put the files into $ROMS/pc (which: PUT-FILES-HERE.txt there)" ;;
        ti99-4a) rom_ti >/dev/null || [ -f "$DIR/$(folder ti99-4a)/roms/ti99_4a.zip" ] || say "note: TI-99/4A: no ROMs yet, so it is built but cannot run. Put the files into $ROMS/ti99-4a" ;;
    esac; done
    return $bad
}
rom_pc() { [ -d "$ROMS" ] || return 1; for f in $PCROMS; do find "$ROMS" -type f -iname "$f" 2>/dev/null | head -1 | grep . || return 1; done; }

if [ "$MODE" = check ]; then check && say "All there: start with  bash build-all.sh"; exit; fi
mkdir -p "$STATE" || die "cannot make $DIR"
keep=$KITS; for k in $ALL; do ! ready "$k" || keep="$keep $k"; done
printf 'kits=%s\nway=%s\n' "$(chosen "$keep")" "$WAY" > "$CHOICE"          # for the next start, also when something is missing now
say "Checking first ..."
check || die "Nothing was started. Your choice is kept."

# ---- the run -----------------------------------------------------------------------------------------------------
mkdir -p "$DIR" && DIR=$(cd "$DIR" && pwd) || die "cannot make $DIR"
LOCK=$DIR/.build-all.pid; STATE=$DIR/.build-all
echo $$ > "$LOCK"
OUT=$DIR/report-$NAME
mkdir -p "$STATE" "$OUT"
JOBS=$(cores); m=$(($(memory) / 2)); [ "$m" -ge 1 ] || m=1; [ "$JOBS" -le "$m" ] || JOBS=$m      # a big C++ file takes up to 2 GB
export JOBS NONINTERACTIVE=1 HOMEBREW_NO_ENV_HINTS=1 GIT_TERMINAL_PROMPT=0
# the setups ask nproc how many jobs they may run: with little memory they get a smaller answer
if [ $SYS = linux ]; then mkdir -p "$STATE/bin"; printf '#!/bin/sh\necho %s\n' "$JOBS" > "$STATE/bin/nproc"; chmod +x "$STATE/bin/nproc"; PATH=$STATE/bin:$PATH; export PATH; fi
AWAKE=
if [ $SYS = macos ]; then caffeinate -is -w $$ & AWAKE=$!; fi
CHILD=
K=
emulators() { [ -z "$K" ] || pkill -f "$K/opt/" 2>/dev/null; }       # only the kit that is being built: you may be using the others
stop() { trap - INT TERM; [ -z "$CHILD" ] || kill -TERM -- "-$CHILD" 2>/dev/null; emulators; say; say "Stopped. Start it again any time: finished kits are kept."; report; rm -f "$LOCK"; exit 130; }

# limited SECONDS LOGFILE COMMAND...: in a process group of its own, no keyboard; 124 = took too long
limited() {
    t=$1 log=$2; shift 2
    set -m; "$@" < /dev/null >> "$log" 2>&1 & CHILD=$!; set +m
    end=$((SECONDS + t))
    while kill -0 "$CHILD" 2>/dev/null; do
        if [ $SECONDS -ge $end ]; then
            echo "build-all: stopped after $t seconds" >> "$log"
            kill -TERM -- "-$CHILD" 2>/dev/null; sleep 5; kill -KILL -- "-$CHILD" 2>/dev/null; wait "$CHILD" 2>/dev/null; CHILD=; emulators; return 124
        fi
        sleep 2
    done
    wait "$CHILD"; r=$?; CHILD=; return $r
}
newest_tag() { git ls-remote --tags --refs "$1" 2>/dev/null | sed 's#.*refs/tags/##' | grep -E '^v[0-9]+(\.[0-9]+)*$' | sed 's/^v//' | sort -t. -k1,1n -k2,2n -k3,3n | tail -1 | sed 's/^/v/'; }
clone() {       # clone NAME: at its newest tag
    url=$GH/$1.git; tag=$(newest_tag "$url")
    if [ ! -d "$DIR/$1/.git" ]; then git clone -q "$url" "$DIR/$1" || return 1; touch "$STATE/$1.ours"; else git -C "$DIR/$1" fetch -q --tags origin || true; fi
    [ -z "$tag" ] || git -C "$DIR/$1" -c advice.detachedHead=false checkout -q "$tag"
}
mins() { echo "$((($1 + 30) / 60)) min"; }

own_copy() {    # a kit on a branch or with changes is somebody's work: never touched
    [ -e "$DIR/$1" ] || return 1
    [ -d "$DIR/$1/.git" ] || return 0
    ! git -C "$DIR/$1" symbolic-ref -q HEAD >/dev/null || return 0
    [ -n "$(git -C "$DIR/$1" status --porcelain --untracked-files=no 2>/dev/null)" ]
}

row() { printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$@" > "$STATE/$k.row"; }
kit() {
    k=$1; f=$(folder "$k"); K=; L=$OUT/$k; began=$SECONDS
    if own_copy "$f"; then row "$k" - "left" - - "your own copy, not touched"; say "$k: $DIR/$f is your own copy (a branch, changes, or no git clone): not touched"; return; fi
    K=$DIR/$f
    [ "$k" != atari-xl ] || xl_roms
    if [ -f "$STATE/$k.ok" ] && [ -z "${AGAIN:-}" ]; then say "$k: finished already"; return; fi
    rm -rf "$L"; mkdir -p "$L"
    say "$(date +%H:%M)  $k: clone and build ..."
    if ! clone "$f" > "$L/clone.log" 2>&1; then row "$k" - FAILED - - "could not be cloned"; say "       FAILED: $(tail -1 "$L/clone.log")"; return; fi
    tag=$(git -C "$K" describe --tags --always)
    [ "$k" != atari-xl ] || xl_roms
    roms=
    if [ "$k" = pc ]; then if rom_pc >/dev/null; then mkdir -p "$K/roms"; for x in $PCROMS; do cp "$(find "$ROMS" -type f -iname "$x" | head -1)" "$K/roms/$x"; done; else roms="no ROMs"; fi; fi
    again=; [ ! -f "$STATE/$k.begun" ] || [ ! -f "$STATE/$f.ours" ] || again=1          # only a kit we have fetched ourselves
    touch "$STATE/$k.begun"
    limited "$LIMIT" "$L/setup.log" bash "$K/tools/setup-$SYS.sh"; r=$?
    if [ $r != 0 ] && tail -1 "$L/setup.log" | grep -q '^download failed'; then
        # a server that did not answer: nothing is broken, so wait a little and go on where it stopped
        say "       a download failed, trying again in a minute"; sleep 60
        limited "$LIMIT" "$L/setup.log" bash "$K/tools/setup-$SYS.sh"; r=$?
        ! tail -1 "$L/setup.log" | grep -q '^download failed' || again=
    fi
    ! tail -3 "$L/setup.log" | grep -q 'sudo apt install' || again=           # a package is missing: nothing is broken
    if [ $r != 0 ] && [ $r != 124 ] && [ -n "$again" ]; then
        # a run before was cut off and left something half done that the setup does not repair: once from the beginning
        say "       was cut off before and does not go on: this kit once more from the beginning"
        echo "build-all: once more from the beginning (opt, build and src removed, the downloads kept)" >> "$L/setup.log"
        rm -rf "$K/opt" "$K/build"; find "$K/src" -mindepth 1 -maxdepth 1 ! -name dl -exec rm -rf {} + 2>/dev/null
        limited "$LIMIT" "$L/setup.log" bash "$K/tools/setup-$SYS.sh"; r=$?
    fi
    took=$((SECONDS - began))
    if [ $r != 0 ]; then
        why="setup: exit $r"; [ $r != 124 ] || why="setup: longer than $(mins "$LIMIT"), stopped"
        mkdir -p "$L/logs"; for x in $(ls -t "$K"/build/logs/*.log 2>/dev/null | head -4); do tail -n 400 "$x" > "$L/logs/$(basename "$x")"; done
        row "$k" "$tag" FAILED "$(mins $took)" - "$why"; say "       FAILED after $(mins $took): $(tail -1 "$L/setup.log")"; return
    fi
    if [ "$k" = ti99-4a ]; then
        if rom_ti >/dev/null && python3 "$K/tools/roms.py" "$(romdir ti99-4a)" > "$L/roms.log" 2>&1; then :; else roms="no ROMs"; fi
        limited 1800 "$L/setup.log" bash "$K/tools/setup-tipi.sh" || roms="${roms:+$roms, }TIPI setup failed"
    fi
    ( cd "$K" && make -s versions ) > "$L/versions.txt" 2>&1
    limited 600 "$L/check.log" make -C "$K" check; c=$?
    size=$(du -sk "$K" | awk '{printf "%.1f GB", $1 / 1048576}')
    note=; state=ok
    if [ -n "$roms" ] && { [ "$k" = pc ] || [ "${roms#no ROMs}" != "$roms" ]; }; then
        row "$k" "$tag" "built" "$(mins $took)" "$size" "$roms: not run"; say "       built in $(mins $took), not run: $roms"; return
    fi
    [ -z "$roms" ] || note="$roms; "
    [ $c = 0 ] || { state=FAILED; note="${note}make check; "; }
    limited 900 "$L/shot.log" make -C "$K" all || { state=FAILED; note="${note}make; "; }
    limited 900 "$L/shot.log" make -C "$K" shot || { state=FAILED; note="${note}make shot; "; }
    cp "$K/build/shot.png" "$L/shot.png" 2>/dev/null || cp "$(ls -t "$K"/build/*.png 2>/dev/null | head -1)" "$L/shot.png" 2>/dev/null || { state=FAILED; note="${note}no picture; "; }
    # a new project, as the workbench's New project makes it
    P=$STATE/new-$k; rm -rf "$P"
    if limited 900 "$L/new.log" make -C "$K" new DIR="$P" NAME=hello && limited 900 "$L/new.log" make -C "$P/platforms/$k" DEV="$K" shot; then
        cp "$P/platforms/$k/build/shot.png" "$L/new-project.png" 2>/dev/null
        cp "$P/platforms/$k/build/shot.txt" "$L/new-project.txt" 2>/dev/null
    else state=FAILED; note="${note}new project; "; fi
    # and one with the network: it needs the kit's network library (built only, no server is asked)
    printf '%s\n' '#include "retro_platform.h"' '#include "rp_net.h"' 'static char answer[100];' 'int main(void)' '{' '    rp_init();' \
        '    if (rp_net_get("127.0.0.1:8090", "/", answer, sizeof answer) >= 0) rp_print(answer);' '    rp_exit();' '    return 0;' '}' > "$P/core/main.c"
    limited 900 "$L/network.log" make -C "$P/platforms/$k" DEV="$K" || { state=FAILED; note="${note}network program; "; }
    row "$k" "$tag" "$state" "$(mins $took)" "$size" "${note%; }"
    [ $state != ok ] || [ -n "$roms" ] || touch "$STATE/$k.ok"            # without the TIPI: tried again next time
    say "       $state, built in $(mins $took), $size ${note%; }"
}

workbench() {
    k=workbench; K=; L=$OUT/workbench; mkdir -p "$L"; rm -f "$L"/*; s=$SECONDS
    say "$(date +%H:%M)  the workbench (get-workbench.sh) ..."
    curl -fsSL -o "$STATE/get-workbench.sh" https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/get-workbench.sh || { row workbench - FAILED - - "no download"; return; }
    if NO_START=1 limited 1800 "$L/install.log" sh "$STATE/get-workbench.sh" "$DIR"; then
        v=$(sed -n 's/.*retro-workbench-\([0-9.]*[0-9]\)\.vsix.*/v\1/p' "$L/install.log" | head -1)
        row workbench "${v:--}" ok "$(mins $((SECONDS - s)))" - ""; say "       ok ${v:-}"
    elif grep -q 'sudo apparmor_parser' "$L/install.log"; then      # Ubuntu without Windows: VS Code is there, two lines are left
        row workbench - "waiting" "$(mins $((SECONDS - s)))" - "two sudo lines are left, see below"; say "       one step is left for you, see the end"
    else row workbench - FAILED "$(mins $((SECONDS - s)))" - "$(tail -1 "$L/install.log" | cut -c1-80)"; say "       FAILED: $(tail -1 "$L/install.log")"; fi
}
coaching() {    # the course and the projects its lessons use; the kits are ours already (KITS= : none for prepare.sh)
    k=coaching; K=; L=$OUT/coaching; mkdir -p "$L"; rm -f "$L"/*; s=$SECONDS; C=$DIR/coaching
    say "$(date +%H:%M)  the Coaching ..."
    if [ -e "$C" ] && [ ! -d "$C/.git" ]; then row coaching - FAILED - - "$C is no git clone"; say "       FAILED: $C is there, but no git clone"; return; fi
    [ -d "$C/.git" ] || git clone -q "$GH/coaching.git" "$C" > "$L/clone.log" 2>&1 || { row coaching - FAILED - - "could not be cloned"; say "       FAILED: $(tail -1 "$L/clone.log")"; return; }
    if KITS= limited 1800 "$L/prepare.log" sh "$C/tools/prepare.sh" --projects && limited 60 "$L/start.log" python3 "$C/web/serve.py" --help; then
        row coaching "$(git -C "$C" log -1 --format=%cs)" ok "$(mins $((SECONDS - s)))" - ""; say "       ok"
    else n=$(sed -n 's/^Failed: *//p' "$L/prepare.log" | tail -1); row coaching - FAILED "$(mins $((SECONDS - s)))" - "${n:-see the log}"; say "       FAILED: ${n:-see $L}"; fi
}
tests() {       # macOS: the workbench's tests on the installed kits
    L=$OUT/tests; mkdir -p "$L"; rm -f "$L"/*
    CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"; [ -x "$CODE" ] || CODE="$DIR/vscode/Visual Studio Code.app/Contents/Resources/app/bin/code"
    [ -x "$CODE" ] || { k=tests; row tests - FAILED - - "no VS Code"; return; }
    export CODE; clone retro-workbench > "$L/clone.log" 2>&1
    E=$DIR/retro-workbench/extension; good=0 wrong=
    for t in unit full chips_amiga chips_c64 chips_st chips_apple2 chips_ql chips_zx chips investigate freeze investigate_c64 freeze_c64 investigate_apple2 investigate_zx freeze_zx \
             investigate_st investigate_amiga investigate_ql investigate_cpc help; do
        say "$(date +%H:%M)  test $t ..."
        case $t in unit) limited 600 "$L/$t.log" sh "$E/tools/test.sh" ;; full) limited 1800 "$L/$t.log" sh "$E/tools/itest.sh" "$STATE/test-$t" ;;
                   *) RWB_INSPECT=$t limited 900 "$L/$t.log" sh "$E/tools/itest.sh" "$STATE/test-$t" ;; esac
        if [ $? = 0 ]; then good=$((good + 1)); else wrong="$wrong $t"; say "       FAILED: $t"; fi
    done
    k=tests; if [ -z "$wrong" ]; then row tests - ok - - "$good passed"; else row tests - FAILED - - "$good passed, failed:$wrong"; fi
}

report() {
    {
        echo "Retro Workbench, setup: $NAME, $(way_name "$WAY")"
        echo "written $(date '+%Y-%m-%d %H:%M')"
        echo
        printf '%-12s %-11s %-8s %-8s %-8s %s\n' what version result time size note
        for k in $ALL workbench coaching tests; do [ ! -f "$STATE/$k.row" ] || awk -F '\t' '{printf "%-12s %-11s %-8s %-8s %-8s %s\n", $1, $2, $3, $4, $5, $6}' "$STATE/$k.row"; done
        echo
        echo "--- the computer"
        echo "cores $(cores), memory $(memory) GB, jobs $JOBS, free $(free_gb "$DIR") GB"
        if [ $SYS = macos ]; then sw_vers; uname -m; xcode-select -p; clang --version | head -1; brew --version | head -1
        else uname -rm; grep -E '^PRETTY_NAME' /etc/os-release; gcc --version | head -1; fi
        [ -z "$WSL" ] || { wsl.exe --version 2>/dev/null | tr -d '\000\r'; cat "$(wslpath "$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')" 2>/dev/null)/.wslconfig" 2>/dev/null | sed 's/^/.wslconfig: /'; }
    } > "$OUT/REPORT.txt" 2>&1
    # no personal data: home folder, user and computer name are replaced in a copy
    C=$STATE/report-$NAME; rm -rf "$C"; cp -R "$OUT" "$C"
    me=$(id -un); host=$(hostname -s 2>/dev/null || hostname)
    find "$C" -type f \( -name '*.log' -o -name '*.txt' \) | while read -r x; do
        python3 - "$x" "$HOME" "$me" "$host" <<'PY'
import re, sys
p, home, me, host = sys.argv[1:]
t = open(p, encoding="utf-8", errors="replace").read()
t = t.replace(home, "~")
for w, r in ((me, "USER"), (host, "COMPUTER")):
    if len(w) > 2: t = re.sub(r"(?<![A-Za-z0-9])" + re.escape(w) + r"(?![A-Za-z0-9])", r, t, flags=re.I)
open(p, "w", encoding="utf-8").write(t)
PY
    done
    FILE=$DIR/report-$NAME.tar.gz
    tar czf "$FILE" -C "$STATE" "report-$NAME" && rm -rf "$C"
}

trap stop INT TERM
say "Into $DIR, $JOBS jobs at a time. Ctrl+C stops it, the same command goes on later."
start=$SECONDS
for k in $KITS; do kit "$k"; report; done
[ "$WAY" = 1 ] || workbench
[ "$WAY" != 3 ] || coaching
[ -z "${TESTS:-}" ] || [ $SYS != macos ] || [ "$WAY" = 1 ] || tests
report
rm -f "$LOCK"; [ -z "$AWAKE" ] || kill "$AWAKE" 2>/dev/null
say; sed -n '1,/^--- /p' "$OUT/REPORT.txt" | sed '$d'
say "It took $(mins $((SECONDS - start)))."
bad=; for k in $KITS workbench coaching; do [ ! -f "$STATE/$k.row" ] || [ "$(cut -f3 "$STATE/$k.row")" != FAILED ] || bad=1; done
if [ -n "$bad" ]; then
    say "Something FAILED. Start the script once more: it tries only that again. Still stuck? This file has the error messages,"
    say "your name and your computer's name are replaced in its texts, but may be seen in its pictures. Nothing is sent by itself:"; say "  $FILE"
fi
if [ "$WAY" != 1 ] && [ "$(cut -f3 "$STATE/workbench.row" 2>/dev/null)" = waiting ]; then
    say; say "One step is left, once: this Ubuntu starts VS Code only when it knows it. Run these two lines, then start the script again:"
    grep '^  sudo ' "$OUT/workbench/install.log"
fi
say; say "What now?"
k=${KITS%% *}; say "  a kit in the terminal:  cd $DIR/$(folder "$k") && make run"
if [ "$WAY" != 1 ]; then if [ -n "$WSL" ]; then say "  the workbench:          code $DIR/my-first-project"; else say "  the workbench:          $DIR/start-workbench.sh"; fi; fi
if [ "$WAY" = 3 ]; then say "  the Coaching:           python3 $DIR/coaching/web/serve.py"; say "                          (no browser opens? type http://127.0.0.1:8080 into yours)"; fi
say "  another computer:       bash build-all.sh, then c"
[ -z "$bad" ]
