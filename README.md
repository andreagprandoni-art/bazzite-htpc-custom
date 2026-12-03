# Bazzite HTPC Custom (i5-14400F + RX 9070 + LG C5 4K)

Immagine **Bazzite Deck (`bazzite-deck:stable`)** immutabile e su misura per:
- **CPU:** Intel Core i5-14400F
- **GPU:** AMD Radeon RX 9070 (RDNA 4) — `amdgpu.ppfeaturemask=0xffffffff` sbloccato di default
- **Scheda madre & Rete:** ASUS TUF GAMING B760M-PLUS II + Wi-Fi/BT Intel (`wifi.powersave = 2`, `FastConnectable = true`)
- **TV:** LG C5 42" 4K OLED
- **Controller:** 8BitDo / Xbox (`xpadneo` e regole udev inclusi in Bazzite)
- **Storage:** SSD OS (128GB o NVMe 1) + 2× 1TB NVMe per i giochi

---

## Come generare la `.iso`

Dato che questa macchina locale è `aarch64` (ARM64) e il PC target è `x86_64`, hai due modi per generare la ISO:

### Opzione A: GitHub Actions (consigliata, zero setup locale)
1. Crea un repository su GitHub e fai push di questa cartella (`main`).
2. Vai su **Actions → Build Custom Bazzite HTPC Image & ISO → Run workflow**.
3. Al termine, scarica l'artifact **`bazzite-htpc-custom-iso`** (`install.iso`).
4. Scrivi la ISO su chiavetta USB con **Ventoy**, **Fedora Media Writer** o `dd`.

### Opzione B: Build locale su un PC Linux `x86_64` con `podman`
```bash
chmod +x build-iso.sh
./build-iso.sh
```
La ISO verrà salvata in `output/bootiso/install.iso`.

---

## Installazione e configurazione post-install

1. **Installazione OS:** Avvia dalla chiavetta USB e seleziona **solo l'NVMe da 128GB** come disco di destinazione (lascia non toccati i due NVMe da 1TB).
2. **Montaggio dei 2× 1TB NVMe dedicati allo storage:**
   Passa in modalità Desktop (o apri un terminale) ed esegui:
   ```bash
   ujust setup-games-nvme
   ```
   Lo script protegge automaticamente l'NVMe da 128GB del sistema e ti permette di scegliere se:
   - montare i due NVMe separatamente (`/var/mnt/games1` e `/var/mnt/games2`), oppure
   - unirli in un unico volume Btrfs da ~2TB (`/var/mnt/games`).
   Poi aggiungili in **Steam → Impostazioni → Archiviazione** (Steam salverà lì anche `compatdata` e `shadercache`, lasciando leggero l'NVMe da 128GB).
3. **Verifica rapida hardware:**
   ```bash
   ujust check-htpc
   ```

## Note per LG C5 4K & RX 9070
- **HDMI 2.1 su Linux:** il driver open-source `amdgpu` ha il blocco dell'HDMI Forum per HDMI 2.1 FRL (4K 120Hz RGB 10-bit su cavo HDMI diretto). Per sfruttare **4K@120Hz RGB + HDR + VRR** pieni sulla LG C5 usa un adattatore attivo **DisplayPort 1.4/2.1 → HDMI 2.1**; via cavo HDMI diretto funziona comunque fino a 4K@60Hz (o 1440p@120Hz).
- **Undervolt / Ventole RX 9070:** **LACT** (`lactd`) è preinstallato e attivo di default nell'immagine per gestire curva ventole, power limit e undervolt dalla modalità Desktop.
