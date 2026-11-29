# Pokémon Omega Ruby / Alpha Sapphire — RG DS Port (ROCKNIX)

[Português](README.md) | **English**

A **native** port of *Pokémon Omega Ruby* and *Alpha Sapphire* for the **Anbernic RG DS** running **ROCKNIX**, with both screens, touch,
sound and controls.

This is not an emulator: the game's code is translated to native ARM64 code by
[3dsrecomp](https://github.com/nathsou/3dsrecomp). This repository provides the changes that make it work, and run
well, on the RG DS (Mali-G52 GPU, two 640×480 screens, RK3568 CPU).

> **This repository contains no game files.** You need your own *Pokémon Omega Ruby* or *Alpha Sapphire* cartridge and a dump you made of
> it yourself. Do not distribute dumps, compiled executables or any files generated from the game.

> [!WARNING]
> **Spontaneous freezes can still happen, especially in battles.** They have been reduced as much as possible, but not
> eliminated. Save often and keep backups of your saves. If one happens, please open an issue with the `log.txt` from
> the save folder.

---

## Highlights

| | |
|---|---|
| **Performance** | 30 FPS at the original 3DS speed in towns and routes; battles and heavy scenes assisted by frame skipping + frame generation |
| **Two screens** | top screen on the top panel, bottom screen (with touch) on the bottom panel |
| **Frame generation** | the port's own: fills skipped frames with motion-interpolated images, up to 32 images/s (adjustable) without taking CPU from the real frames |
| **3DS speed** | the game logic runs at 30 FPS even when not every frame is drawn |
| **Native vertex programs (AOT)** | the game's vertex programs are translated to native code as you play (step 7) |
| **Port menu** | Home button: colors (saturation, contrast, gamma, temperature, sharpness), turbo on L2, FPS counter, clock and battery |
| **Stability** | memory guard, safe settings writes, music that no longer stutters or doubles in heavy scenes, and protection against a rare sound-queue freeze |

## Requirements

**Device**
- Anbernic **RG DS** with **ROCKNIX** installed (tested with the `next` build from 2026-10-01), connected to Wi-Fi.
- ~2.5 GB free on the card (`/storage`).

**Computer** (to build, once)
- Windows 10/11 with **WSL 2**, or x86-64 Linux.
- ~15 GB free and an internet connection.

**Game**
- A ROM of **your own** *Pokémon Omega Ruby* (ID `000400000011C400`) or *Alpha Sapphire* (ID `000400000011C500`)
  cartridge, **which must be a decrypted `.3ds` file**. You can make one on a 3DS with homebrew using GodMode9
  (decrypted cartridge dump, saved as `.3ds`).
  - **Not supported:** `.cia`, `.cxi`, encrypted ROMs, or compressed archives (`.zip`, `.7z`): extract them first.
  - The game (OR or AS) and its region are **detected automatically** by step 3. Any region works (USA, Europe,
    Japan, Korea). **Only Omega Ruby USA Rev 2 has actually been tested**; the others should work but are untested.
  - The language follows the region: **Japanese** ROMs start in Japanese and **Korean** ones in Korean, with the
    **port menu translated** to match. The others start in English (another language: `RECOMP_LANGUAGE` in the shortcut).
  - In Alpha Sapphire the port menu's accent color is blue (`#206DD6`); in Omega Ruby, rosé red (`#FF003B`).

---

## Installation

The commands below run **as root in the WSL Ubuntu**. The scripts use the working folder `/root/oras-rgds`, which can
be changed with the `ORAS_WORK` variable.

### 1. Prepare the RG DS

1. In ROCKNIX, open **Network Settings**, enable Wi-Fi and **SSH** (*Enable SSH*).
2. Write down the device's **IP address** (shown in the network settings, e.g. `192.168.0.50`).

### 2. Install Ubuntu in WSL (Windows)

In PowerShell:

```powershell
wsl --install -d Ubuntu-24.04
```

Then open Ubuntu as root:

```powershell
wsl -d Ubuntu-24.04 -u root
```

### 3. Give the PC access to the RG DS (SSH key)

In Ubuntu, replace `RGDS_IP` with the address you wrote down:

```sh
ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519
ssh-copy-id root@RGDS_IP
```

The default ROCKNIX root password is `rocknix`. After this, the scripts access the device without asking for a
password.

### 4. Get this repository

```sh
cd /root
git clone https://github.com/DHollanda/Pokemon-ORAS-Anbernic-RGDS-Rocknix.git
cd Pokemon-ORAS-Anbernic-RGDS-Rocknix
```

### 5. Build and install

Run the scripts in order:

| Step | Command | What it does | Approx. time |
|---|---|---|---|
| 1 | `sh scripts/01_preparar_ambiente.sh` | compilers, 3dsrecomp, Vulkan, SDL 3 | 10–20 min |
| 2 | `sh scripts/02_aplicar_patch.sh` | applies the port's changes to 3dsrecomp | seconds |
| 3 | `sh scripts/03_extrair_jogo.sh "/mnt/c/Users/YOU/Downloads/Pokemon Omega Ruby.3ds"` | extracts **your** dump and the system archives | 2–5 min |
| 4 | `sh scripts/04_preparar_rgds.sh RGDS_IP` | copies the RG DS libraries for cross-compilation | 1 min |
| 5 | `sh scripts/05_compilar.sh` | translates the game to C and builds it for the RG DS | 15–25 min |
| 6 | `sh scripts/06_instalar.sh RGDS_IP` | sends the port (~1.8 GB) and creates the shortcut | 5–60 min (depends on Wi-Fi) |

> **The ROM must be a `.3ds` file** (decrypted). In WSL, Windows files are under `/mnt/c/...`. For example,
> `C:\Users\Maria\Downloads\game.3ds` becomes `/mnt/c/Users/Maria/Downloads/game.3ds`.

### 6. Play

1. On the RG DS, refresh the game list (*Start → Game Settings → Update Gamelists*) or reboot the device.
2. Open **Ports → Omega Ruby RGDS Port** (or **Alpha Sapphire RGDS Port**).

The first time, the game prepares visual effects as they appear, so there may be small hitches. They are cached and
do not happen again.

### 7. More performance (recommended)

While you play, the port records the game's vertex programs that are not yet translated to native code. Every now and
then, especially after visiting new places, battles and moves, run:

```sh
sh scripts/07_atualizar_aot.sh RGDS_IP
```

It fetches the recorded programs, translates them to native code, rebuilds and updates the executable on the device.
Close and reopen the game to use the new version. Each round makes more of the game faster.

---

## Controls

| RG DS | 3DS |
|---|---|
| Buttons, D-pad, analog stick | the same as on the 3DS (stick = Circle Pad) |
| Bottom screen | touch screen |
| **X** | the 3DS's X (opens the game's menu); **Y** is the 3DS's Y |
| **Screen-swap button** (next to the Anbernic button) or **Select + Start** | opens/closes the port menu (the game is paused while it is open). The Anbernic button does not open it |
| **L2** | turns the **turbo** on/off (speed chosen in the menu) |

## Port menu

Open it with the **screen-swap button** (or Select + Start). The menu shows on the bottom screen while the top one keeps showing the game. Move with the D-pad, **A** selects, **←/→** change a value, **B** goes back.
The clock and the battery level show at the top. Everything is saved in `settings.ini` and applies the next time the
game starts.

| Page | Options |
|---|---|
| Main | **FPS counter** (`30 FPS`, or `20 FPS \| 30 FPS FG` with frame generation: real \| on screen), **Volume**, **Restart game** |
| Saves | back up now, back up at each launch (the last 3 automatic copies are kept), restore or delete backups |
| **Image & colors** | presets **Original**, **3DS screen**, **Vivid**, **Extra Vivid** (both with brightness +2), **Cool** and **Custom**; saturation, contrast, brightness, gamma, color temperature (warm/cool) and sharpness. While this page is open the menu sits on the bottom screen only, and the top screen shows the change live |
| Graphics | anti-aliasing (everything else is fixed at the values made for the RG DS) |
| Controls | L2 = 150% turbo (off: L2 is ZL), analog stick sensitivity, **smoothing** and dead zone |

## Where files live

| | Path on the RG DS |
|---|---|
| Port | `/storage/roms/ports/omega-ruby-rgds/` (Alpha Sapphire: `alpha-sapphire-rgds/`) |
| Saves and settings | `.../save/000400000011c400/` (Alpha Sapphire: `.../save/000400000011c500/`) |
| Automatic save backups | `.../save/<ID>/backups/` |
| Log (for troubleshooting) | `.../log.txt` |
| Shortcut | `/storage/roms/ports/Omega Ruby RGDS Port.sh` (or `Alpha Sapphire RGDS Port.sh`) |

## Settings (in the shortcut)

The shortcut (`Omega Ruby RGDS Port.sh` or `Alpha Sapphire RGDS Port.sh`) has its options commented. Frame generation and the analog stick can also be
set in the menu: the variables below only give the starting value, and what is chosen in the menu wins afterwards.
The main ones:

| Variable | Effect |
|---|---|
| `GPU_FRAMESKIP=1` / `RECOMP_VBLANK_CATCHUP=1` / `RECOMP_FRAMEGEN=1` | 3DS speed and 30 images/s in heavy scenes. Delete the line to turn them off |
| `RECOMP_FRAMEGEN_STRICT=0.055` | how uncertain a generated frame may be before it is replaced by a real one (lower = less distortion, less smooth) |
| `RECOMP_FG_FPS=32` | frame generation's cap on images per second (real + generated). With the game at a real 30 it barely generates; in heavy scenes it fills up to the cap. Higher values (e.g. 45) look smoother, but generation uses more CPU and costs ~2-3 real frames. `0` = the old 30/20 pace |
| `RECOMP_FG_DOWN_MS=46` / `RECOMP_FG_UP_MS=40` | (only with `RECOMP_FG_FPS=0`) limits of the old pace: drops from 30 to 20 images/s when the game goes over 46 ms a frame and comes back under 40 ms |
| `RECOMP_VBLANK_THREAD=1` | the game's VBlank on its own thread: a slow screen image no longer slows the game down. `0` = the old way |
| `GPU_SUBMIT_LISTS=6` | command lists sent to the GPU 6 at a time (less time in the Mali driver). `1` = one per list |
| `GPU_TEX_TRUST=1` | textures decoded on the CPU are checked only when the game says it wrote them (not every frame) |
| `GPU_UI_WAIT_MS=12` | how long the screen waits for the GPU's new image before showing the previous one again (no frozen picture) |
| `GPU_SHADER_WAIT_MS=40` | how long a draw waits for a new shader (built in the background) before being skipped: caps the hitches the first time each effect shows up. `0` = wait for the whole build |
| `RECOMP_DSP_WAIT_MS=25` | (default, not needed in the shortcut) how long the sound waits for a late game before moving on: keeps the music from stuttering or playing doubled in heavy scenes. `0` = off |
| `RECOMP_DOOR_WIPE=0` | back to the original circle at doors (the default is a black curtain coming down with a soft edge) |
| `RECOMP_STICK_GAIN` / `RECOMP_STICK_DEADZONE` | analog stick sensitivity and dead zone |
| `MODO_DESEMPENHO=1` | CPU and GPU at maximum clock while playing (restored on exit) |

## Troubleshooting

- **After quitting, the EmulationStation screen is black:** press any button.
- **The game closes by itself:** check the end of `log.txt`. If it shows `guarda_memoria`, the game went over 1.5 GB of
  RAM and was closed to protect the device.
- **Freezes of several seconds and slow loading:** the game reads its code and data from the SD card. Make sure
  nothing else is reading the card at the same time (for instance a forgotten `dd if=/dev/mmcblk1 ...` test:
  `pidof dd`) and that the card has no errors (`dmesg | grep -i mmc`). A card with bad sectors causes the same freezes.
- **The music stutters or plays doubled (with a delayed echo):** fixed in v1.1.1. If it still happens, look in
  `log.txt` for the `voices ... out of step` and `DSP waited for the game` lines and open an issue with them.
- **The shortcut does not show up:** refresh the game list or reboot the RG DS.
- **The patch does not apply (step 2):** 3dsrecomp must be at commit `1649de2` with no other changes. Delete
  `/root/oras-rgds/3dsrecomp` and run step 1 again.

---

## How it works

1. **3dsrecomp** translates the game's ARM code (and its `.cro` modules) to C, compiled for ARM64. The 3DS services,
   the PICA200 GPU and the DSP audio are reimplemented by its runtime.
2. This repository's patch (`patch/rgds-port.patch`) adapts the runtime to the RG DS:
   - **Vulkan on the Mali-G52** without *push descriptors*, *depth clamp* or *clip distances*, with screen images going
     through the CPU;
   - a **"Two displays"** layout for the two panels;
   - **optimizations**:
     - depth read as a texture on the GPU;
     - vertices written straight into the batch;
     - annotated screen clears, so memory is not checked every frame;
     - vertex programs translated to C++ (AOT);
     - command lists grouped into a single GPU submission; a texture cache indexed by page, with no re-hash every
       frame; screen clears that do not read memory back;
   - **proportional frame skipping**, **no lost VBlanks, on a thread of their own** and **frame generation**
     (block-based motion estimation, on its own thread, with a cap on images per second) to keep the 3DS speed and
     smoothness; the screen never waits long for the GPU, nor while holding locks the GPU side needs;
   - the **port menu**: color adjustment on the CPU as the picture goes to the screen (per-channel curve + 3×3 color
     matrix + light sharpening, after frame generation), the Home button read straight from `/dev/input`
     (`adc-keys-home`), turbo, clock and battery (`/sys/class/power_supply`);
   - fixes: the "SD corrupted" warning on every boot, an empty `settings.ini` after powering off with the game open,
     and protection against the infinite loop in the sound queue.

## Credits and license

- [3dsrecomp](https://github.com/nathsou/3dsrecomp) by nathsou: recompiler and runtime (EUPL-1.2).
- [Azahar](https://github.com/azahar-emu/azahar): open-source replacements for the 3DS system archives.
- The patch and the scripts in this repository are distributed under the **EUPL-1.2**, the same license as 3dsrecomp
  (see `LICENSE.md`).

*Pokémon* and *Pokémon Omega Ruby* are trademarks of Nintendo, Creatures Inc. and GAME FREAK inc. This project is not
affiliated with them, contains none of their material, and is only meant for playing a copy of the game you legally
own.
