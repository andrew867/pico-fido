# EdDSA UF2 builds — download and flash (BOOTSEL)

This fork’s GitHub Actions workflow [`.github/workflows/eddsa-uf2.yml`](../.github/workflows/eddsa-uf2.yml) builds **Release** firmware with:

- `ENABLE_EDDSA=ON` (Ed25519 / EdDSA algorithms advertised to WebAuthn RPs)
- Both builds use `ENABLE_OTP_APP=OFF`. The `pico` profile uses `ENABLE_OATH_APP=OFF`. The `pico-ccid` profile uses `ENABLE_OATH_APP=ON`, which enables CCID and WebCCID in the firmware build.
- Default PicoKeys USB identity **`2e8a:10fe`** (no YubiKey / Nitro VID/PID spoofing)
- Board: **`pico`** (generic RP2040; same target upstream ships for clones)

## Which UF2 for a USB-C RP2040 clone?

Use the **`pico`** artifact for Waveshare-style / generic **RP2040 USB-C** clones (RP2040-Zero class, ~2 MB flash):

| Artifact name | Board cmake | Use when |
| --- | --- | --- |
| `pico-fido-pico-eddsa-uf2` → `pico_fido_pico-eddsa.uf2` | `pico` | Generic Pico / USB-C clones (Andrew’s board) |
| `pico-fido-pico-ccid-eddsa-uf2` | `pico` | Same RP2040 target with the smart-card management interfaces |

`pico_w` is **not** built here: pico-keys-sdk currently errors on `PHY_LED_DRIVER_CYW43` for that board, and Andrew’s clone does not need the Pico W Wi-Fi LED path.

### USB-C / clone caveats

- Official v8.0 ships a generic `pico` UF2; there is often **no board-specific UF2** for USB-C clones.
- **LED GPIO** may differ (e.g. WS2812 on GPIO 16 vs stock Pico LED on GPIO 25). Presence/BOOTSEL still works; LED config can be adjusted later via open vendor/config tooling (`picokey-free`).
- Some **4 MB** clones have reported hangs on first CTAP2 with older builds — prefer a current `main` commit from this CI.
- Flashing **wipes the credential store**. Save recovery codes elsewhere; never leave this key as your only OpenAI / Daybreak sign-in.

## Download artifacts

### From a workflow run (push / PR / manual)

1. Open the repo on GitHub → **Actions** → workflow **EdDSA UF2**.
2. Open the latest green run.
3. Under **Artifacts**, download `pico-fido-pico-eddsa-uf2`.
4. Unzip; use `pico_fido_pico-eddsa.uf2` (or the SHA-stamped twin).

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

For the CCID profile, use `./workflows/build-eddsa-uf2.sh pico-ccid` with `PICO_SDK_PATH` set.
