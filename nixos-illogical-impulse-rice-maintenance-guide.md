# NixOS `illogical-impulse` Rice Maintenance Guide

This guide covers how to safely maintain, update, and back up your **`illogical-impulse`** NixOS configuration (`~/nixconfig`, branch `illogical-impulse`) on your **ASUS Zenbook 14** without re-introducing boot issues or breaking your Quickshell mirror.

---

## 1. Key Hardware & Repo Fixes to Preserve

Keep these local fixes intact whenever you update or refactor your config:

* **Real `hardware-configuration.nix`:** Always keep your Zenbook 14's generated file at `hosts/Default/hardware-configuration.nix`. Never overwrite it with `/etc/nixos/configuration.nix` (which causes an infinite recursion / stack overflow).
* **Removed `i915` kernel flags:** Ensure `i915.enable_fbc=1`, `i915.fastboot=1`, and `i915.enable_dc=2` stay removed from `boot.kernelParams` so the laptop doesn't boot into a black screen after GRUB.
* **Quickshell GitHub mirror:** `flake.lock` is patched to use `https://github.com/quickshell-mirror/quickshell` instead of `https://git.outfoxxed.me/outfoxxed/quickshell` to avoid Git authentication prompts.
* **Swap & build limits:** Keep your declarative swap (`swapDevices` or `zramSwap`) enabled and limit parallel jobs during large rebuilds to prevent OOM (`SIGKILL`) errors.
* **Git ownership:** Never run `git` commands with `sudo`. If `.git` permissions ever break, restore ownership with:

  ```bash
  sudo chown -R varun:users ~/nixconfig
  ```

---

## 2. Saving & Backing Up Your Working State

After any successful rebuild, commit and push your changes so you always have a clean rollback point on GitHub:

```bash
cd ~/nixconfig
git status
git add -u
git commit -m "chore(zenbook): describe your change here"
git push origin illogical-impulse
```

*Verification:* Run `git status` and confirm it reports `nothing to commit, working tree clean`.

---

## 3. Safe Update Workflow

Avoid running a blind `nix flake update`—it can stall on broken tarballs (like `gitlab:rycee/nur-expressions`) or revert `quickshell` back to `git.outfoxxed.me`.

### Step A: Update one input at a time

```bash
cd ~/nixconfig
nix flake update nixpkgs
# Or update illogical-flake specifically:
# nix flake update illogical-flake
```

### Step B: Verify the `quickshell` mirror

Check if the update re-introduced `git.outfoxxed.me`:

```bash
grep -rn "outfoxxed" flake.lock
```

If it prints any matches, re-apply the GitHub mirror patch:

```bash
sed -i 's|https://git.outfoxxed.me/outfoxxed/quickshell|https://github.com/quickshell-mirror/quickshell|g' flake.lock
git add flake.lock
```

### Step C: Rebuild with safe memory limits

```bash
sudo nixos-rebuild switch --flake ~/nixconfig#Default --max-jobs 2 --cores 2
```

*Verification:* Log out/in (or reboot) and confirm Hyprland, Quickshell, Wi-Fi, audio, and Discord work before committing the updated `flake.lock`.

---

## 4. Rollback & Troubleshooting

* **If an update breaks your desktop:**
  1. Revert `flake.lock`: `git checkout -- flake.lock`
  2. Rebuild: `sudo nixos-rebuild switch --flake ~/nixconfig#Default --max-jobs 2 --cores 2`
* **If a build fails to boot:**
  1. Select the **previous NixOS generation** in the GRUB boot menu.
  2. If you see a black screen right after GRUB, press **`e`** on the entry and temporarily remove any problematic `i915.*` flags or add `nomodeset` at the end of the `linux` line, then press **`Ctrl + X`**.
* **If `nixos-rebuild` fails with `stack overflow; max-call-depth exceeded`:** Check that `hosts/Default/hardware-configuration.nix` starts with `# Do not modify this file!` and is not a copy of `configuration.nix`.
* **If `nix flake update` fails with `Truncated tar archive detected`:** Clear the Nix tarball cache and retry:

  ```bash
  rm -rf ~/.cache/nix/tarball-cache
  ```

---

## 5. Routine Disk Cleanup (Nix Store)

Old generations and build artifacts accumulate quickly on a laptop SSD. Once or twice a month, clear generations older than 14 days:

```bash
sudo nix-collect-garbage --delete-older-than 14d
# Refresh GRUB menu entries to match remaining generations
sudo nixos-rebuild switch --flake ~/nixconfig#Default
```

*Verification:* Run `df -h /` before and after to confirm reclaimed disk space.

---

## 6. Recommended Declarative Additions (`hosts/Default/configuration.nix`)

### Swapfile (for heavy Nix builds)

```nix
swapDevices = [ {
  device = "/var/lib/swapfile";
  size = 8 * 1024; # 8 GB in MB
} ];
```

### `zramSwap` (fast compressed RAM swap)

```nix
zramSwap = {
  enable = true;
  algorithm = "zstd";
  memoryPercent = 50;
};
```

### Automatic weekly garbage collection

```nix
nix.gc = {
  automatic = true;
  dates = "weekly";
  options = "--delete-older-than 14d";
};
```

---

## 7. Quick Command Cheat Sheet

| Task | Command |
| :--- | :--- |
| Rebuild safely | `sudo nixos-rebuild switch --flake ~/nixconfig#Default --max-jobs 2 --cores 2` |
| Fix git permissions | `sudo chown -R varun:users ~/nixconfig` |
| Check for `outfoxxed` URL | `grep -rn "outfoxxed" ~/nixconfig/flake.lock` |
| Check active swap | `free -h && swapon --show` |
| Clean old generations | `sudo nix-collect-garbage --delete-older-than 14d` |
| Check boot errors | `journalctl -b -p err --no-pager \| tail -n 30` |