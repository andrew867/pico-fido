# EdDSA UF2 builds — download and flash (BOOTSEL)

This fork’s GitHub Actions workflow [`.github/workflows/eddsa-uf2.yml`](../.github/workflows/eddsa-uf2.yml) builds **Release** firmware with:

- `ENABLE_EDDSA=ON` (Ed25519 / EdDSA algorithms advertised to WebAuthn RPs)
- `ENABLE_OATH_APP=OFF`, `ENABLE_OTP_APP=OFF` (FIDO-focused image)
- Default PicoKeys USB identity **`2e8a:10fe`** (no YubiKey / Nitro VID/PID spoofing)
- Boards: **`pico`** and **`pico_w`**

## Which UF2 for a USB-C RP2040 clone?

Most Waveshare-style / generic **RP2040 USB-C** clones (RP2040-Zero class, ~2 MB flash) should use the **`pico`** artifact:

| Artifact name | Board cmake | Use when |
| --- | --- | --- |
| `pico-fido-pico-eddsa-uf2` → `pico_fido_pico-eddsa.uf2` | `pico` | Generic Pico / USB-C clones (preferred for Andrew’s board) |
| `pico-fido-pico_w-eddsa-uf2` → `pico_fido_pico_w-eddsa.uf2` | `pico_w` | Official Pico W (CYW43 Wi-Fi module present) |

### USB-C / clone caveats

- Official v8.0 ships a generic `pico` UF2; there is often **no board-specific UF2** for USB-C clones.
- **LED GPIO** may differ (e.g. WS2812 on GPIO 16 vs stock Pico LED on GPIO 25). Presence/BOOTSEL still works; LED config can be adjusted later via open vendor/config tooling (`picokey-free`).
- Some **4 MB** clones have reported hangs on first CTAP2 with older builds — prefer a current `main` commit from this CI.
- Flashing **wipes the credential store**. Save recovery codes elsewhere; never leave this key as your only OpenAI / Daybreak sign-in.

## Download artifacts

### From a workflow run (push / PR / manual)

1. Open the repo on GitHub → **Actions** → workflow **EdDSA UF2**.
2. Open the latest green run.
3. Under **Artifacts**, download:
   - `pico-fido-pico-eddsa-uf2` (clone / generic), and/or
   - `pico-fido-pico_w-eddsa-uf2`
4. Unzip; use `pico_fido_<board>-eddsa.uf2` (or the SHA-stamped twin).

### From a tag / Release

Pushing a tag matching `v*` or `eddsa-*` attaches the UF2s to a GitHub **Release**. Download the `.uf2` assets from the Release page.

## Flash via BOOTSEL

1. Hold the board’s **BOOTSEL** button.
2. Plug in USB (keep holding BOOTSEL until the mass-storage volume appears).
3. A drive named **`RPI-RP2`** should mount.
4. Copy the UF2 onto that drive (drag-and-drop or `cp`).
5. The board reboots into pico-fido; the drive disconnects.
6. Confirm USB ID `2e8a:10fe` (`lsusb` / Device Manager) and run `fido2-token -I` (or `picokey-free info`).

Example on Linux:

```sh
# After RPI-RP2 appears (path varies):
cp pico_fido_pico-eddsa.uf2 /media/$USER/RPI-RP2/
sync
```

Linux HID access for day-to-day use usually needs a udev rule for `2e8a:10fe` with `TAG+="uaccess"` (or plugdev group).

## Local rebuild (same flags as CI)

```sh
export PICO_SDK_PATH=/path/to/pico-sdk
git submodule update --init --recursive
cmake -S . -B build \
  -DCMAKE_BUILD_TYPE=Release \
  -DPICO_BOARD=pico \
  -DENABLE_EDDSA=ON \
  -DENABLE_OATH_APP=OFF \
  -DENABLE_OTP_APP=OFF
cmake --build build --parallel
# flash build/pico_fido.uf2 via BOOTSEL
```

Do **not** pass `VIDPID=Yubikey5` (or any foreign vendor VID/PID).
