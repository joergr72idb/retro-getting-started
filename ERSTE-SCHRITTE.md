> **Neu, wird noch getestet.** Auf einem ganz frischen Computer ist diesen Weg noch niemand gegangen. Hakt etwas oder ist etwas
> unklar? [Schreib es uns](https://github.com/joergr72idb/retro-getting-started/issues), gern auf Deutsch: Jeder Hinweis macht diese Seite besser.

*[English version](FIRST-STEPS.md)*

# Erste Schritte: Du kennst alte Computer, aber kein Linux

Du weißt, was ein C64, ein CPC oder ein Atari kann. Diese Seite bringt dich von einem normalen Windows-PC oder Mac zu
**deinem ersten eigenen Programm auf dem Bildschirm eines alten Computers**. Du musst kein Linux können, und du brauchst den alten
Computer nicht: Ein Emulator übernimmt seinen Platz. Hast du den echten, kann dein Programm später auch dort laufen.

Du kopierst ein paar Zeilen, drückst Enter und wartest. Was jede Zeile macht, steht dabei.

| | |
|---|---|
| **Deine eigene Arbeit** | etwa eine halbe Stunde |
| **Die Arbeit des Computers** | von einigen Minuten bis zu mehreren Stunden, je nachdem, welche Computer du auswählst. Er arbeitet allein |
| **Du brauchst** | Windows 11 oder einen Mac mit Apple-Chip (M1 oder neuer), Internet und freien Speicherplatz (siehe [Schritt 2](#schritt-2-such-dir-deine-computer-aus)) |
| **Es kostet** | nichts |

**Kann ich etwas kaputt machen?** Nein. Alles kommt in einen einzigen Ordner namens `retro`. Deine Dateien werden nicht
angefasst, und wenn du den Ordner löschst, ist alles weg. Die wenigen Systemprogramme, die nötig sind, werden dir vor der
Installation angezeigt.

**Du benutzt schon Linux?** Dann geh direkt zu [Schritt 2](#schritt-2-such-dir-deine-computer-aus).

**Die Programme selbst sind auf Englisch.** Die Knöpfe heißen hier deshalb so, wie du sie auf dem Bildschirm siehst.

## Schritt 1: Den eigenen Computer vorbereiten

Das machst du nur einmal.

### Unter Windows

Die Werkzeuge sind für Linux gemacht. Windows kann ein kleines Linux in sich laufen lassen. Es kommt von Microsoft und heißt **WSL**.

1. Klick auf **Start**, tippe `powershell`, klick mit der **rechten Maustaste** auf „Windows PowerShell“ und wähle **Als Administrator
   ausführen**. Ein Fenster mit Text geht auf.
2. Kopiere diese Zeile, klick in das Fenster, drück die **rechte Maustaste** (das fügt ein) und dann **Enter**:

   ```
   wsl --install -d Ubuntu-26.04
   ```

3. **Starte den Computer neu**, wenn die Installation fertig ist.
4. Klick auf **Start**, tippe `ubuntu` und öffne es. Beim ersten Mal fragt es nach einem **Benutzernamen** und einem **Passwort**.
   Denk dir beides aus: Kleinbuchstaben, keine Leerzeichen. **Beim Tippen des Passworts erscheint nichts, nicht einmal Punkte.** Das ist
   normal. Schreib es dir auf, du brauchst es in Schritt 3 wieder.
5. Jetzt kommt der Editor, in dem du deine Programme schreibst. Öffne PowerShell noch einmal, diesmal **ohne** Administrator, und
   füge ein:

   ```
   winget install -e --id Microsoft.VisualStudioCode
   ```

6. Starte **Visual Studio Code**. Klick links auf das Symbol mit den vier Quadraten, tippe `WSL` und klick beim Eintrag „WSL“ von
   Microsoft auf **Install** (oder **Installieren**).
7. Schließ das Ubuntu-Fenster und öffne es neu. Sonst kennt es den Editor noch nicht.

Ab jetzt ist mit „Terminal“ **das Ubuntu-Fenster** gemeint, nicht PowerShell.

### Auf dem Mac

1. Drück **Cmd + Leertaste**, tippe `terminal` und drück **Enter**. Ein Fenster mit Text geht auf: Das ist „das Terminal“.
2. Öffne [brew.sh](https://brew.sh) im Browser. Das ist **Homebrew**, der übliche Weg, freie Werkzeuge auf einen Mac zu bekommen. Kopiere
   die Zeile unter „Install Homebrew“, füge sie im Terminal ein (**Cmd + V**) und drück **Enter**.
3. Es fragt nach dem **Passwort deines Macs**. **Beim Tippen erscheint nichts.** Das ist normal.
4. **Lies das Ende des Textes.** Unter „Next steps“ stehen zwei oder drei Zeilen, die du noch kopieren und ausführen musst. Das wird leicht
   übersehen, und dann findet der Mac Homebrew nicht.

## Schritt 2: Such dir deine Computer aus

Fang mit **einem oder zwei** an. Weitere kannst du jederzeit dazunehmen.

| Computer | Windows-Laptop | Mac | Speicherplatz | Gut zu wissen |
|---|---|---|---|---|
| Schneider/Amstrad CPC | 7 min | 1 min | 0,2 GB | schnell, ein guter Anfang |
| Sinclair QL | etwa 12 min | etwa 5 min | 0,1 GB | Zeiten geschätzt |
| Commodore 64 | 27 min | 5 min | 1,5 GB |  |
| Atari XL/XE | 9 min | wenige Minuten | 0,9 GB |  |
| Apple II | 11 min | 2 min | 1,3 GB |  |
| ZX Spectrum | 19 min | 6 min | 1,1 GB |  |
| Atari ST | 25 min | 4 min | 3,6 GB |  |
| Amiga | 47 min | 12 min | 2,9 GB |  |
| IBM PC/AT | 70 min | 30 min | 4,1 GB | braucht die ROMs deines eigenen IBM AT |
| TI-99/4A | 74 min | 7 min | 7,3 GB | braucht die ROMs deiner eigenen Konsole |

Gemessen auf einem Laptop mit 8 Kernen und 8 GB Arbeitsspeicher und auf einem Mac mit Apple-Chip, 10 Kernen und 16 GB. Ein älterer Computer braucht länger.
Dazu kommt 1 GB für den Editor. **Alle zusammen:** etwa 5 Stunden und 24 GB auf dem Laptop, gut eine Stunde und 19 GB auf dem Mac.

**Warum dauert das so lange?** Die Compiler und Emulatoren werden auf deinem Computer aus den Quelltexten ihrer Autoren gebaut. Das passiert
nur einmal.

**Warum brauchen zwei davon ROMs und die anderen nicht?** Jeder alte Computer hat sein erstes Programm in Chips, den ROMs. Auch ein
Emulator braucht dieses Programm, und meistens gehört es noch dem Hersteller. Es kommt also darauf an, woher man es bekommt:

| Computer | Woher die ROMs kommen |
|---|---|
| Atari XL/XE, Atari ST, Amiga, Sinclair QL | **Ein freier Ersatz**, von Liebhabern geschrieben: AltirraOS, EmuTOS, AROS und Minerva. Vom Hersteller wird nichts gebraucht |
| Schneider/Amstrad CPC, ZX Spectrum | **Der Hersteller erlaubt es:** Beides gehört Amstrad, und Emulatoren dürfen die Originale mitbringen |
| Commodore 64, Apple II | **Der Emulator bringt sie mit.** Sie gehören weiterhin ihren Eigentümern. Die Autoren dieser Emulatoren veröffentlichen sie seit vielen Jahren so; unser Skript holt nur den Emulator |
| IBM PC/AT, TI-99/4A | **Nichts davon.** Die Emulatoren kommen ohne ROMs, deshalb brauchst du die Dateien aus deinem eigenen Computer |

Du hast diese Dateien? Das Skript legt einen Ordner dafür an, siehe Schritt 3. Du kannst sie auch später noch hineinlegen.

**Du möchtest auf dem Atari XL, Atari ST oder Amiga lieber das Original?** Auch für sie gibt es einen Ordner für deine eigenen ROMs. Das ist
freiwillig: In der Datei `PUT-FILES-HERE.txt` darin steht (auf Englisch), wie sie benutzt werden.

## Schritt 3: Die Einrichtung starten

1. Füge diese zwei Zeilen nacheinander im Terminal ein. Die erste holt das Skript, die zweite startet es:

   ```sh
   curl -O https://raw.githubusercontent.com/joergr72idb/retro-getting-started/main/build-all.sh
   bash build-all.sh
   ```

   Einfügen im Ubuntu-Fenster: **rechte Maustaste**. Auf dem Mac: **Cmd + V**.

2. Es stellt **zwei Fragen**. Die erste: Welche Computer möchtest du? Tippe ihre Nummern und drück **Enter**:

   ```
      1  Schneider/Amstrad CPC   about  7 min   0.2 GB
      2  Sinclair QL             about 12 min   0.1 GB
      3  Apple II                about 11 min   1.1 GB
      ...
   Their numbers, for example 1 3, or all:
   ```

   Die zweite: Was möchtest du damit machen? Drück **Enter** für die **2**, damit geht diese Seite weiter. Mit der **3** bekommst du zusätzlich einen
   Kurs im Browser, der erklärt, wie Computer funktionieren. Du kannst es dir später noch anders überlegen.

3. Nur für IBM PC/AT und TI-99/4A: Es hat die Ordner `retro/roms/pc` und `retro/roms/ti99-4a` angelegt. **Leg deine ROM-Dateien dort
   hinein.** Was hineingehört, steht in der Datei `PUT-FILES-HERE.txt`. Tippe unter Windows `explorer.exe ~/retro/roms` im Ubuntu-Fenster,
   auf dem Mac `open ~/retro/roms`: Der Ordner geht so auf, wie du es kennst. Ohne die Dateien werden die beiden gebaut, können aber nicht starten.
   Leg sie dann später hinein und starte das Skript noch einmal.

4. Es prüft, ob alles da ist. Unter Windows meldet es wahrscheinlich **MISSING packages**, also fehlende Pakete. Das sind kleine Werkzeuge
   von Ubuntu. Darunter steht eine lange Zeile, die mit `sudo apt` beginnt. Kopiere sie, füge sie ein, drück **Enter** und tippe das
   **Passwort aus Schritt 1**. Starte danach das Skript noch einmal: Drück die **Pfeiltaste nach oben**, bis `bash build-all.sh`
   erscheint, dann **Enter**.

5. Jetzt baut es. Für jeden Computer siehst du eine Zeile:

   ```
   20:15  cpc: clone and build ...
          ok, built in 8 min, 0.2 GB
   20:24  c64: clone and build ...
   ```

   **Lass das Fenster offen** und den Computer wach. Beim Laptop: Netzteil anschließen, Deckel offen lassen. Du kannst weiterarbeiten oder
   schlafen gehen.

**Wenn du unterbrechen musst:** Drück **Strg + C** (auf dem Mac **Ctrl + C**) oder schalte den Computer einfach aus. Starte das Skript
später noch einmal: Fertige Computer bleiben, und es macht mit dem weiter, an dem es gerade war.

## Schritt 4: Dein erstes Programm

1. Auf dem Mac: Füge `~/retro/start-workbench.sh` im Terminal ein. Unter Windows: `code ~/retro/my-first-project`.
2. Der Editor geht auf und fragt, **ob du den Autoren** der Dateien in diesem Ordner **vertraust**. Klick auf **Yes** (oder **Ja**). Es ist
   dein eigener Ordner, und ohne das Ja bleibt die Workbench ausgeschaltet.
3. Klick ganz links in der Leiste auf den **Roboter**. Du siehst deine Computer, hinter jedem steht **ready**.
4. Klick oben in dieser Liste auf die drei Punkte **...** und wähle **New project**. Nimm diesen Ordner, hak deine Computer an und antworte auf
   die Frage nach einem Server mit **No**.
5. Klick auf **Verify all target machines**, den ersten Knopf über der Liste.

Kurz darauf siehst du die Bildschirme deiner Computer nebeneinander. Auf allen läuft dasselbe Programm:

![Links das Programm, rechts die Bildschirme von vier Computern](https://raw.githubusercontent.com/joergr72idb/retro-workbench/master/docs/images/workbench-verify-all.png)

**Jetzt mach es zu deinem.** Die Datei `core/main.c` ist offen. Such den Text mit `HELLO`, schreib deinen eigenen Namen hinein, speichere
mit **Strg + S** (Mac: **Cmd + S**) und klick noch einmal auf **Verify**. Jetzt grüßt dich jeder Computer. Nimm am Anfang keine
Umlaute: Die meisten alten Computer kennen sie nicht.

Klick bei einem von ihnen auf **Run**: Ein Fenster geht auf, und du kannst selbst auf dem alten Computer tippen.

**Gut gemacht. Du hast gerade ein Programm für Computer geschrieben, die 40 Jahre alt sind.**

## Wie geht es weiter?

Die Seiten hinter diesen Links sind auf Englisch.

| Ich möchte ... | Hier steht es |
|---|---|
| mein Programm Schritt für Schritt ausbauen | [das Handbuch](https://github.com/joergr72idb/retro-workbench/blob/master/docs/HANDBOOK.md), ab Kapitel 2 |
| ein richtiges Spiel sehen, das auf diesen Computern läuft | [Solder Bugs](https://github.com/joergr72idb/solder-bugs) |
| mein Programm auf den echten Computer bringen | [das Handbuch, Kapitel 6](https://github.com/joergr72idb/retro-workbench/blob/master/docs/HANDBOOK.md#6-onto-the-real-machine) |
| einen weiteren Computer dazunehmen | `bash build-all.sh` noch einmal starten, `c` tippen und ihn auswählen |
| lernen, wie Computer wirklich funktionieren | der Kurs, auch auf Deutsch: `python3 ~/retro/coaching/web/serve.py`. Noch nicht da? `bash build-all.sh`, `c`, dann die **3** |
| mehr über die Werkzeuge wissen | [Getting started with the development kits](https://github.com/joergr72idb/retro-getting-started/blob/main/GETTING-STARTED.md) |

Die Programme sind in **C** geschrieben. Wenn du nur BASIC kennst: Texte und Zahlen kannst du sofort ändern, und den Rest lernst du
unterwegs.

## Wenn etwas nicht klappt

| Was du siehst | Was du tun kannst |
|---|---|
| `command not found` | Such nach einem Tippfehler: Kopiere die Zeile noch einmal, und zwar ganz. Auf dem Mac bei `brew`: die „Next steps“ in Schritt 1 |
| `MISSING ...` | Kopiere die angezeigte Zeile, führe sie aus und starte das Skript noch einmal |
| `TOO LITTLE SPACE` | Der Speicherplatz reicht nicht. Nimm weniger Computer oder schaff Platz |
| Bei einem Computer steht `FAILED` | Die anderen laufen weiter. Starte das Skript noch einmal, es versucht dann nur diesen neu |
| Scheinbar passiert nichts | Die großen Compiler melden sich bis zu einer Stunde lang nicht. Warte ab |
| Das Passwort ist „falsch“ | Unter Windows ist es das, das du dir für **Ubuntu** ausgedacht hast, nicht dein Windows-Passwort |
| Die Liste im Editor ist leer | Klick im Menü mit den drei Punkten auf **Refresh** |
| Windows: WSL startet nicht | Vielleicht ist die „Virtualisierung“ im BIOS des PCs ausgeschaltet. Microsoft [erklärt es hier](https://learn.microsoft.com/de-de/windows/wsl/troubleshooting) |

**Immer noch keine Lösung?** Das Skript hat einen Bericht in deinen Ordner `retro` gelegt: was gebaut wurde, wie lange es gedauert hat und
die Fehlermeldungen. Er heißt `report-...tar.gz`. Dein Benutzername und der Name deines Computers sind in den Texten ersetzt, können aber auf den Bildern darin zu sehen sein. **Von selbst wird nichts verschickt.** Wenn du Hilfe
möchtest, [schreib uns hier](https://github.com/joergr72idb/retro-getting-started/issues), gern auf Deutsch, und häng die Datei an.

## Wie werde ich alles wieder los?

Lösch den Ordner: `rm -r ~/retro` im Terminal. **Deine eigenen Programme liegen auch darin**, kopiere sie also vorher heraus. Die Pakete von
Ubuntu oder Homebrew bleiben, sie stören nicht. Unter Windows entfernt `wsl --unregister Ubuntu-26.04` in PowerShell das ganze Linux **mit
allem, was darin ist**.

## Wörter

| Wort | Bedeutung |
|---|---|
| **Terminal** | ein Fenster, in dem du Befehle tippst, wie beim blauen Bildschirm des C64 |
| **Emulator** | ein Programm, das sich wie der alte Computer verhält |
| **Compiler** | macht aus dem Text deines Programms etwas, das der alte Computer ausführen kann |
| **Kit** | Compiler, Emulator und Werkzeuge für einen alten Computer, in einem Ordner |
| **Workbench** | der Teil im Editor, der alle Kits bedient |
| **Paket** | ein Werkzeug von Ubuntu oder Homebrew, das die Kits brauchen |
| **`sudo`** | „mach das als Administrator“: Es fragt nach deinem Passwort. Benutze es nur, wenn diese Seite oder das Skript es zeigt |
