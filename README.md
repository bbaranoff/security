# security

The secured desktop: encrypted /home, Secure Boot, states and fingerprints, no telecom service at boot.

A **logical module** of the GSM bench ([osmo-operator](https://github.com/bbaranoff/osmo-operator)), taken out of it for the
migration to independent modules ([osmo-ppa/operator-full/MIGRATION.md](https://github.com/bbaranoff/osmo-ppa/blob/main/operator-full/MIGRATION.md)).
One module per function of the bench; each configuration and each script lives in the module of its function.

Made of: LUKS, TPM, shim.

## Install

The package `osmo-banc-security` puts this tree, as it is, into **`/opt/GSM/security`** (the name of the module, as every
module of the bench: `/opt/GSM/operator`, `/opt/GSM/pbx`, ...).

```sh
sudo apt install -y dpkg-dev debhelper
make deb                       # dist/osmo-banc-security_*.deb
sudo apt install ./dist/osmo-banc-security_*.deb
```

From the [build](https://github.com/bbaranoff/build) module, for all the modules at once: `modules-install deb` (ready-made
packages) or `modules-install source` (clones each module and builds its package here, as the PPA would).

## State

**First step of the split: the files, as they are, and their package.** Copied unchanged from osmo-operator at
commit `ac030f6` (2026-12-04), at the same paths under the module. **Nothing is rewired yet**: the scripts still
expect the osmo-operator tree (`/opt/GSM/osmo-operator`, its `lib/`, its `configs/`); the package only declares
`bash` as dependencies. osmo-operator itself is untouched and remains the reference until the
module runs from `/opt/GSM/security` and is in `osmo-operator-full`.

To do: paths and dependencies on the other modules, real `Depends`, commands in `/usr/bin`, the PPA.

## Files (52)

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
| `configs/crypthome/unlock-home.service` | same path |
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
| `tools/osmo-telecom-boot.sh` | same path |
| `wiki/Poste-securise.md` | same path |

## Licence

GNU GPL version 3 or later, as osmo-operator (`LICENSE`).
