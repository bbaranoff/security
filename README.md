# security

The secured desktop: encrypted /home, Secure Boot, states and fingerprints, no telecom service at boot.

A **logical module** of the GSM bench ([osmo-operator](https://github.com/bbaranoff/osmo-operator)), taken out of it for the
migration to independent modules ([osmo-ppa/operator-full/MIGRATION.md](https://github.com/bbaranoff/osmo-ppa/blob/main/operator-full/MIGRATION.md)).
One module per function of the bench; each configuration and each script lives in the module of its function.

Made of: LUKS, TPM, shim. Enabled only on demand (`osmo-securite`).

## Install

The package `osmo-banc-security` puts the commands into **`/usr/sbin`** and **`/usr/bin`** (the paths the scripts
call each other by, rewritten from osmo-operator's `/usr/local`), the units into **`/usr/lib/systemd/system`** and
the rest (templates, launchers, autostarts, `init-crypthome.sh`, `tools/`) into **`/usr/share/osmo-banc-security`**.

```sh
sudo apt install -y dpkg-dev debhelper
make deb                       # dist/osmo-banc-security_*.deb
sudo apt install ./dist/osmo-banc-security_*.deb
```

**Installing it enables nothing.** No unit is enabled or started (`dh_installsystemd --no-enable --no-start`),
nothing is written to `/etc`: an Ubuntu with the package boots exactly as before.

From the [build](https://github.com/bbaranoff/build) module, for all the modules at once: `modules-install deb` (ready-made
packages) or `modules-install source` (clones each module and builds its package here, as the PPA would).

## The secured machine: `osmo-securite`

| command | what |
|---|---|
| `osmo-securite activer COMPTE [--mesure totp\|secret] [--sans-tpm] [--dry-run]` | ONCE, at installation: the [calamares](https://github.com/bbaranoff/calamares) job calls it in the target when the box « Machine securisee » is ticked. Everything `iso_modules/89-home-chiffre.sh` and the job did: `/etc/default/crypthome`, `crypthome-postinstall` (LUKS2 `/home` in « noauto », `unlock-home`, the osmo-swap swap), black box, zram, alarm drop-ins, launchers, autostarts, `/etc/osmo-tpm/actif`, then `osmo-racine-live poser`. Mode: attestation. Without an encrypted `/home` it stops there (mode normal). |
| `osmo-securite mode [normal\|attestation\|lock\|--choisir] [--phrase-stdin] [--dry-run]` | the mode of the NEXT boot, after the `/home` passphrase; written to the disk at once (through `overlayroot-chroot` when the session runs in RAM). Also asked at shutdown, on the console, right after the passphrase (`osmo-racine-live fin`, 10 s, Enter: unchanged), and on the menu (« Mode de securite »). |
| `osmo-securite etat` | mode, `/home`, TPM, units |

The three modes:

- **normal**: an ordinary Ubuntu boot. `/` read-write, `/home` opened by systemd-cryptsetup (its passphrase, as on any
  encrypted Ubuntu), no unlock-home, no RAM session, no TPM step, no black box, no fingerprint, the GDM gates removed.
  The files stay: the mode can be switched back.
- **attestation**: the bench as designed. The TPM shows the phone's code (TOTP) or your sentence after the PIN, you
  compare, you type the `/home` passphrase; every session runs in RAM and is written at shutdown only with it. Coming
  back from normal or lock, the initramfs is rebuilt: the first boot shows no code, then `sudo osmo-tpm sceller`.
- **lock**: `/home` opened by the TPM **and** a PIN - a LUKS2 keyslot enrolled by `systemd-cryptenroll --tpm2-with-pin=yes
  --tpm2-pcrs=0+2+4+7+8+9` (firmware, Secure Boot, shim/GRUB, GRUB commands, kernel and initramfs: the chain osmo-tpm
  seals to, without its PCR 13 that only the attestation initramfs extends). The crypttab line gets
  `tpm2-device=auto`: systemd-cryptsetup asks the PIN at boot, in the root file system, so the initramfs-tools world of
  Ubuntu is not involved (`/home` is not the root). The TPM refuses (a PCR changed) or the PIN is wrong: systemd asks
  the **recovery passphrase** - the `/home` passphrase, whose keyslot is kept. After a kernel, GRUB or firmware update:
  the passphrase once, then `sudo osmo-securite mode lock` again. Coming from attestation, the enrolment waits for
  the next boot (its initramfs and grub.cfg are rebuilt now, its PCR 8/9 unknown). Leaving lock wipes the TPM keyslot.

The passphrase guards the switch: in attestation a guest root (no `/home`) writes into RAM only and this command
refuses without the passphrase; a root that writes the block device by hand bypasses any command, and osmo-empreinte
then raises its alarm. In normal and lock, root is root: only the LUKS keyslots stay out of its reach.

A machine installed **without** « Machine securisee » has no LUKS2 `/home`, no black box and no osmo-swap partition:
only the mode normal exists there (`mode attestation|lock` refuses and says why).

## State

Taken from osmo-operator at commit `ac030f6` (2026-12-04), then rewired as a package: commands in `/usr/sbin` and
`/usr/bin`, units disabled, the activation and the modes in `osmo-securite`; `services/osmo-zram.service` and
`services/osmo-empreinte-fond.service` taken from osmo-operator `a70be20`. GTK windows use the osmo-gtk package's
runner, `/opt/GSM/osmo-gtk/tools/osmo-gtk-run.py`.

Still outside this module: `/usr/local/share/osmo-operator/flash.gif` and `osmo-matrix.psf.gz` (optional assets of
osmo-flash and osmo-rec), `/usr/local/sbin/osmo-pulse-link.sh` (run-as-owner, optional), `unimatrix` (osmo-rec falls
back to cmatrix).

Open in the TPM design (not changed by the migration): lockoutAuth unset, `/run/osmo-tpm/codes` not deleted, an empty
PIN accepted by osmo-tpm (the lock mode requires 6 characters). tpm2-tools failing silently: resolved, the package
now depends on it.

## Files

| file | in osmo-operator |
|---|---|
| `LICENSE` | same path |
| `README.md` | same path |
| `configs/crypthome/60-osmo-session.conf` | same path |
| `configs/crypthome/crypthome-fond` | same path |
| `configs/crypthome/crypthome-postinstall` | same path |
| `configs/crypthome/crypthome-session-setup` | same path |
| `configs/crypthome/crypthome-session.desktop` | same path |
| `configs/crypthome/crypthome.default` | same path |
| `configs/crypthome/init-crypthome.sh` | same path |
| `configs/crypthome/lock-home` | same path |
| `configs/crypthome/osmo-alarme-ecran` | same path |
| `configs/crypthome/osmo-boite` | same path |
| `configs/crypthome/osmo-diffs` | same path |
| `configs/crypthome/osmo-diffs-recevoir` | same path |
| `configs/crypthome/osmo-empreinte` | same path |
| `configs/crypthome/osmo-etats` | same path |
| `configs/crypthome/osmo-flash` | same path |
| `configs/crypthome/osmo-journal-root` | same path |
| `configs/crypthome/osmo-premier-ecran` | same path |
| `configs/crypthome/osmo-qr` | same path |
| `configs/crypthome/osmo-racine-live` | same path |
| `configs/crypthome/osmo-rec` | same path |
| `configs/crypthome/osmo-reenroler` | same path |
| `configs/crypthome/osmo-reset` | same path |
| `configs/crypthome/osmo-secrets` | same path |
| `configs/crypthome/osmo-swap-raccorder` | same path |
| `configs/crypthome/osmo-total` | same path |
| `configs/crypthome/osmo-tpm` | same path |
| `configs/crypthome/osmo-tpm-bienvenue` | same path |
| `configs/crypthome/osmo-valider-appliquer` | same path |
| `configs/crypthome/osmo-valider-session` | same path |
| `configs/crypthome/osmo-zram` | same path |
| `configs/crypthome/refresh-owner-apps` | same path |
| `configs/crypthome/run-as-owner` | same path |
| `configs/crypthome/unlock-home` | same path |
| `data/desktop/osmo-enregistrer.desktop` | same path |
| `data/desktop/osmo-etats.desktop` | same path |
| `data/desktop/osmo-reenroler.desktop` | same path |
| `data/desktop/osmo-reset.desktop` | same path |
| `data/desktop/osmo-secrets.desktop` | same path |
| `data/desktop/osmo-test-alarme.desktop` | same path |
| `doc/AUDIT-natif-services-auth.md` | same path |
| `services/osmo-diffs-init.service` | same path |
| `services/osmo-diffs.service` | same path |
| `services/osmo-empreinte.service` | same path |
| `services/osmo-fin-session.service` | same path |
| `services/osmo-garde.service` | same path |
| `services/osmo-point.service` | same path |
| `services/osmo-point.timer` | same path |
| `services/osmo-zram.service` | same path (osmo-operator `a70be20`) |
| `services/osmo-empreinte-fond.service` | same path (osmo-operator `a70be20`) |
| `services/unlock-home.service` | `configs/crypthome/unlock-home.service` |
| `configs/crypthome/osmo-securite` | new: activation and modes |
| `configs/tmpfiles/osmo-log.conf` | same path |
| `data/autostart/*.desktop`, `data/desktop/osmo-{valider,defaire,fin}-session.desktop`, `data/profile.d/`, `data/systemd/` | heredocs of `iso_modules/89-home-chiffre.sh` |
| `data/desktop/osmo-securite-mode.desktop` | new |
| `tools/osmo-telecom-boot.sh` | same path |
| `wiki/Poste-securise.md` | same path |

## Licence

GNU GPL version 3 or later, as osmo-operator (`LICENSE`).
