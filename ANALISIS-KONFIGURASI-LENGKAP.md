# 📋 Analisis Lengkap: Semua Konfigurasi Sistem & User

## 📊 Ringkasan Status Backup

| Kategori | Lokasi | Status di `config-fedora-kde` | Butuh Script Terpisah? |
|----------|--------|-------------------------------|------------------------|
| **KDE Plasma Config** | `~/.config/*`, `~/.local/share/*` | ✅ **SUDAH LENGKAP** (backup-kde.sh) | ❌ Tidak |
| **Power Management (System)** | `/etc/default/grub`, `/etc/thermald/`, `/etc/tuned/` | ❌ **BELUM ADA** | ✅ **YA** |
| **Kernel Params Runtime** | `/sys/...` (no_turbo, boost) | ❌ **BELUM ADA** | ✅ **YA** (via systemd service) |
| **Modprobe.d Custom** | `/etc/modprobe.d/` | ❌ **BELUM ADA** | ✅ **YA** |
| **Charge Limit 80%** | Hardware/BMS (EEPROM) | ✅ **PERMANEN** (tidak perlu backup) | ❌ Tidak |
| **Plymouth Boot Theme** | `/usr/share/plymouth/themes/`, `/etc/plymouth/` | ⚠️ **SEBAGIAN** (hanya config di repo) | Manual (sudo) |
| **Shell Config** | `~/.bashrc`, `~/.bash_profile`, dll | ✅ **SUDAH ADA** (backup-kde.sh) | ❌ Tidak |
| **Systemd User Services** | `~/.config/systemd/user/` | ✅ **SUDAH ADA** (backup-kde.sh) | ❌ Tidak |
| **Flatpak Overrides** | `~/.var/app/*/config/` | ❌ **BELUM ADA** | Opsional |
| **Fontconfig User** | `~/.config/fontconfig/` | ✅ **SUDAH ADA** (backup-kde.sh) | ❌ Tidak |
| **SSH/GnuPG Keys** | `~/.ssh/`, `~/.gnupg/` | ❌ **BELUM ADA** (security) | Manual |
| **Git Config** | `~/.gitconfig` | ❌ **BELUM ADA** | Opsional |

---

## 🔍 Detail Konfigurasi Power Management (System Level)

### 1. GRUB Parameters (`/etc/default/grub`)
```bash
GRUB_CMDLINE_LINUX="pcie_aspm=force nvme_core.default_ps_max_latency_us=5500 mem_sleep_default=deep "
```
**Fungsi:**
- `pcie_aspm=force` → Force ASPM (Active State Power Management) untuk PCIe
- `nvme_core.default_ps_max_latency_us=5500` → NVMe power state latency
- `mem_sleep_default=deep` → Default ke deep sleep (S3/S0ix)

**Status:** ❌ **HILANG saat install ulang** (di root partition `/`)

---

### 2. Thermald Config (`/etc/thermald/`)
| File | Isi | Fungsi |
|------|-----|--------|
| `thermal-cpu-cdev-order.xml` | Cooling device order: rapl_controller → intel_pstate → intel_powerclamp → cpufreq → Processor | Urutan pendinginan CPU |
| `thermald-features.xml` | DbusControl=0, XMLThermalConfig=1, DataVaultFromFileSystem=1, KobjectUeventSupport=1 | Feature flags thermald |
| `ppd_base_profile` | (kosong/default) | Base power profile |
| `active_profile` | `balanced` | Profil aktif |
| `profile_mode` | `balanced` | Mode profil |

**Status:** ❌ **HILANG saat install ulang** (Fedora default sudah aktif `balanced`, tapi custom config hilang)

---

### 3. Tuned Profile (`/etc/tuned/`)
```
Current active profile: powersave
```
**Profile `powersave`** → Optimize for low power consumption

**Status:** ❌ **HILANG saat install ulang** (default Fedora: `balanced`)

---

### 4. No Turbo / CPU Boost (Runtime Kernel Params)
```bash
# Intel PState
/sys/devices/system/cpu/intel_pstate/no_turbo     # 1 = disable turbo
# AMD/Generic
/sys/devices/system/cpu/cpufreq/boost             # 0 = disable boost
```
**Status:** ❌ **HILANG saat reboot** (runtime only)
**Solusi:** Buat systemd service untuk set otomatis saat boot

---

### 5. Modprobe.d Custom (`/etc/modprobe.d/`)
**Current:** Hanya file default Fedora (blacklist modules)
**Potensial custom:** `thinkpad_acpi`, `iwlwifi` power save, `snd_hda_intel` power save, dll

---

## 🛡️ Yang Sudah Tersimpan di Repo KDE (User Level)

### KDE Power Profiles (`~/.config/powermanagementprofilesrc`)
```ini
[Migration]
MigratedProfilesToPlasma6=powerdevilrc
```
✅ **SUDAH DI-BACKUP** oleh `backup-kde.sh` → `kde-backup/config/powermanagementprofilesrc`

### Semua KDE Config Lainnya
- Panel layout, widgets, shortcuts, KWin effects
- Tema, icons, color schemes
- Plasmoids custom (6 buah)
- Video wallpaper config
- Systemd user services (wallpaper-selector, splash-delay, dll)
- Shell config (.bashrc + fastfetch)

---

## 📦 Yang Belum Di-Backup (Priority: Tinggi → Rendah)

| Prioritas | Config | Lokasi | Solusi |
|-----------|--------|--------|--------|
| **🔴 CRITICAL** | GRUB params | `/etc/default/grub` | `backup-power-config.sh` → shared NTFS |
| **🔴 CRITICAL** | Thermald custom | `/etc/thermald/` | `backup-power-config.sh` → shared NTFS |
| **🔴 CRITICAL** | Tuned profile | `/etc/tuned/` | `backup-power-config.sh` → shared NTFS |
| **🟡 HIGH** | No_turbo persist | Runtime → systemd service | Buat service di `backup-power-config.sh` |
| **🟡 HIGH** | Modprobe.d custom | `/etc/modprobe.d/` | `backup-power-config.sh` → shared NTFS |
| **🟢 MEDIUM** | Plymouth theme files | `/usr/share/plymouth/themes/` | ✅ **SUDAH DI-BACKUP** ke NTFS (`/DATA/my-config-backup/plymouth/`), auto-restore via `restore-power-config.sh` |
| **🔵 LOW** | Flatpak overrides | `~/.var/app/*/config/` | Optional script terpisah |
| **🔵 LOW** | Git config | `~/.gitconfig` | Optional script terpisah |
| **🔵 LOW** | SSH/GPG keys | `~/.ssh/`, `~/.gnupg/` | **Manual only** (security) |

---

## 🎯 Rekomendasi Arsitektur Backup

```
Shared ext4 Partition (/run/media/r4mzy/linux/  ← nvme0n1p9, 96G)
└── my-config-backup/
    ├── power/                    # ← System-level power config
    │   ├── grub/grub             # /etc/default/grub
    │   ├── thermald/             # /etc/thermald/*
    │   ├── tuned/                # /etc/tuned/*
    │   ├── modprobe.d/           # /etc/modprobe.d/* (custom only)
    │   ├── systemd/
    │   │   └── disable-turbo.service  # Systemd service untuk no_turbo persist
    │   ├── restore-power-config.sh    # 1 command restore all (includes Plymouth)
    │   └── metadata.txt
    │
    ├── plymouth/                 # ← Plymouth theme (456 MB, NOT in git)
    │   └── huntShowdown-plymouth/     # Theme files from /usr/share/plymouth/themes/
    │
    ├── kde/                      # ← User-level KDE config (git-tracked)
    │   └── (managed by backup-kde.sh / restore-kde.sh)
    │
    └── user/                     # ← OPSIONAL: User-level non-KDE
        ├── gitconfig
        ├── ssh/ (public only)
        ├── flatpak-overrides/
        └── restore-user-config.sh
```

---

## 🚀 Next Steps

1. **Buat `backup-power-config.sh`** → Backup semua system-level power config ke `/run/media/r4mzy/DATA/my-config-backup/power/`
2. **Buat `restore-power-config.sh`** → Restore 1 command pasca-install Fedora
3. **Buat systemd service `disable-turbo.service`** → Persist `no_turbo=1` across reboot
4. **Update `backup-kde.sh`** → Tambah panggilan ke `backup-power-config.sh` (opsional, biar terpusat)
5. **Documentasi** → Tambah ke README.md repo