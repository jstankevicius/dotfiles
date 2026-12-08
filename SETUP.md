# Setting up a Mac from this config

The whole machine is described by this repo: Nix (via nix-darwin + home-manager) installs
command-line tools, apps (as Homebrew casks), shell, editor and terminal config, macOS
settings, keyboard remaps, wallpapers and security settings. This guide takes a wiped Mac
to the finished setup.

Roughly an hour, most of it waiting on downloads.

---

## 1. Before wiping the old Mac

Do these while you still have a working machine.

- [ ] **Push this repo.** Everything on the `nix` branch must be on GitHub:
      `git checkout master && git merge nix && git push`
- [ ] **Move SSH to a new key in 1Password.** The old `~/.ssh/id_rsa` is deleted by the wipe.
  1. 1Password → New Item → SSH Key → Generate → **Ed25519**.
  2. Add its public key everywhere you still SSH into (rsync.net, home machines, ...) and
     **test that each login works with it.** Do this first: if the old key is your only way
     into a server, wiping before this locks you out.
  3. Add it on GitHub twice: Settings → SSH and GPG keys → once as an **Authentication**
     key, once as a **Signing** key.
  4. Put the new public key in `sshKey` at the top of `nix/home.nix`, commit, push.
  5. Remove the old key (fingerprint `SHA256:RANhm7JW...`, comment `justas@wabi.lan`) from
     GitHub and from each server's `~/.ssh/authorized_keys`.
- [ ] **Save the Comic Code font.** It's a paid font, so it isn't in this public repo. Store
      `~/Library/Fonts/ComicCodeLigatures-Regular.otf` somewhere safe (e.g. as a 1Password
      document).
- [ ] **Back up anything else** that lives only on this Mac (documents, downloads, anything
      not synced elsewhere).
- [ ] **Wipe:** System Settings → General → Transfer or Reset → Erase All Content and
      Settings.

## 2. Setup Assistant

- **Account name: `justas`.** The config is written for that user (and user ID 501, which
  the first account gets). Display name and computer name don't matter; Nix sets the name
  to `wabi`.
- FileVault: **on**
- Siri: **off**
- Share Mac analytics / crash data with Apple and developers: **off**
- Location Services: your call
- Screen Time: your call

## 3. Check System Integrity Protection

Open Terminal and run:

```sh
csrutil status
```

It should say **enabled**. If it doesn't: shut down, hold the power button until the
startup options appear, open Options → Utilities → Terminal, run `csrutil enable`, restart,
then run `sudo nvram -d boot-args`.

## 4. Install the prerequisites

```sh
# Command line tools (git, compilers). A dialog pops up; click Install and wait.
xcode-select --install

# Lix (the Nix implementation this config uses). Answer yes to the prompts.
curl -sSf -L https://install.lix.systems/lix | sh -s -- install

# Homebrew (only used to install the GUI apps).
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Close Terminal and open a new window so `nix` is on the PATH. Check with `nix --version`.

## 5. Get the config and apply it

Clone over HTTPS: there's no SSH key on this machine yet.

```sh
git clone https://github.com/jstankevicius/dotfiles.git ~/dotfiles

# The Lix installer wrote its own nix.conf; nix-darwin takes that file over.
sudo mv /etc/nix/nix.conf /etc/nix/nix.conf.before-nix-darwin

# First run: nix-darwin isn't installed yet, so run it straight from GitHub.
sudo nix --extra-experimental-features 'nix-command flakes' \
  run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#wabi
```

This takes a while. It builds the system, then installs about 20 apps through Homebrew.
Some of them (Parallels, Docker, Zoom, Citrix, Private Internet Access) run their own
installers and may ask for your password.

If it stops partway, fix what it complains about (see [Troubleshooting](#troubleshooting))
and run the same command again. It picks up where it left off.

## 6. Log out and back in

This makes fish your login shell, and applies the keyboard remaps, menu bar settings and
Dock layout. From now on, `darwin-rebuild` is on your PATH.

## 7. Finish by hand

These can't be set from Nix.

- [ ] **1Password:** sign in, then Settings → Developer → turn on **Use the SSH agent**.
      SSH logins and git commit signing both go through it. Until it's on, `git commit`
      fails.
- [ ] **Check SSH**, then switch the repo to SSH:
      ```sh
      ssh -T git@github.com     # should greet you by username
      git -C ~/dotfiles remote set-url origin git@github.com:jstankevicius/dotfiles.git
      ```
- [ ] **Font:** copy `ComicCodeLigatures-Regular.otf` into `~/Library/Fonts`, then restart
      Ghostty.
- [ ] **Lock screen:** System Settings → Lock Screen → "Require password after screen saver
      begins or display is turned off" → **Immediately**.
- [ ] **Ads:** System Settings → Privacy & Security → Apple Advertising → Personalised Ads
      **off**.
- [ ] **App permissions:** open Tailscale, Docker, Logi Options+ and Private Internet
      Access once each, and approve the system extension / login item prompts in
      System Settings → Privacy & Security.
- [ ] **Sign in** to the apps you use (Firefox, Chrome, Signal, WhatsApp, Steam, ...).

Already handled by the config: firewall with stealth mode, Touch ID for `sudo`, Homebrew
analytics off, Dock, Finder, keyboard and menu bar settings, keyboard remaps,
screenshot folder (`~/Desktop/screenshots`) and the hourly wallpaper rotation.

---

## Day to day

| To... | Do |
|---|---|
| Apply a change | `sudo darwin-rebuild switch --flake ~/dotfiles#wabi` |
| Add a command-line tool | Add it to `home.packages` in `nix/home.nix`, then apply. Search names at <https://search.nixos.org/packages>. |
| Add an app | Add its cask name to `homebrew.casks` in `nix/darwin.nix`, then apply. Find names with `brew search`. |
| Remove an app | Delete it from the list and apply. It's uninstalled along with its data. |
| Add a wallpaper | Put it in `wallpapers/`, `git add` it, apply. |
| Update everything | `nix flake update --flake ~/dotfiles`, apply, then commit `flake.lock`. |
| Undo the last apply | `sudo darwin-rebuild switch --rollback` |

Old versions are cleaned up automatically after 30 days.

**Don't install apps with `brew install` directly.** Homebrew is set to remove anything
not listed in `nix/darwin.nix` (including its data) on the next apply. Add it to the list
instead.

New files must be `git add`ed before applying: Nix only sees files git is tracking.

## Troubleshooting

**"Unexpected files in /etc, aborting activation."** A file nix-darwin wants to manage
already exists. Check it has nothing you need, then rename it by adding
`.before-nix-darwin` to the end (as with `nix.conf` above) and run again.

**"Existing file ... is in the way."** Home-manager doesn't overwrite files it didn't
create. It's set to rename them with a `.before-nix` suffix instead, so this should only
come up if a backup with that name already exists. Delete the old backup and run again.

**`darwin-rebuild: command not found`.** You haven't logged out and back in since the first
run. Use the full path, `/run/current-system/sw/bin/darwin-rebuild`, or log out.

**`git commit` fails with a signing error.** 1Password is locked or its SSH agent is off
(step 7).

**A cask fails to install.** Usually a download hiccup or a cancelled password prompt. Run
the apply command again.

**An external keyboard's modifier keys are wrong.** Remaps are matched by keyboard model,
in `keyboardRemaps` in `nix/darwin.nix`. A new keyboard needs its own entry. Set it up in
System Settings → Keyboard → Modifier Keys, then read the values with
`defaults -currentHost read -g | grep -A20 modifiermapping`.

**Setting up a second Mac.** The config is named `wabi` and sets that hostname. For another
machine, copy the `darwinConfigurations."wabi"` block in `flake.nix` under a new name and
use that name after `#` in the commands.
