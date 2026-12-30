# How Vesper Is Put Together

Vesper is Handy with a different name, logo and colors. The rule behind everything here: **keep the difference from Handy as small as possible**, because every extra changed line is a future merge conflict. Don't refactor, and don't rename code just because it says "handy".

## Branches

| Branch       | What it is                                                                  |
| ------------ | --------------------------------------------------------------------------- |
| `vesper`     | The default branch, with all of Vesper's work. Started from Handy `v0.10.3` |
| `main`       | An untouched copy of Handy's `main`. Never commit to it                     |
| `sync/<tag>` | A Handy release being merged, waiting for review                            |

`origin` is this fork. `upstream` is `cjpais/Handy`, with pushing disabled. Never open a pull request, issue or discussion there from this project.

## How Updates Reach Your Computers

1. **Every Monday**, the `Weekly Handy check` workflow looks for a new stable Handy release. It merges it on a `sync/<tag>` branch, runs every check and opens a pull request here. If something needs a person, it opens an issue instead.
2. **You merge the pull request.** Use a merge commit; squashing would break the next update, so it's turned off.
3. **`Release Vesper` runs** when the version on `vesper` changes. It builds and signs the app for Apple silicon, then publishes it under [Releases](https://github.com/jakemparker/vesper/releases) as `vesper-v<version>`. Then it adds the Linux Mint version to the same release.
4. **Vesper offers the update** in its footer the next time it starts. One click installs it; Linux also asks for your password. To look sooner, use Check for Updates in the menu bar.

If the Linux build fails, the Macs still get their update and Linux copies are offered nothing. The weekly check only tests on a Mac, so this is where a Linux problem would first show. Fix it, then open Actions > Release Vesper > Run workflow, which adds only what the release is missing.

To look for a release now, open Actions > Weekly Handy check > Run workflow.

The version is always Handy's, and the updater only installs a higher one. So a change of Vesper's own reaches your computers with the next Handy release.

GitHub turns off weekly schedules after 60 days without any activity in the repository. If the weekly check has stopped, turn it back on under Actions.

### The Keys

`scripts/vesper/setup-updates.sh` creates these once and stores them as GitHub secrets. There is no other copy. Only workflows on the `vesper` branch can use them, and Handy's code never runs in a job that has them.

| Key                 | What it does                                                               | If it's lost or leaked                                                                          |
| ------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| Signing certificate | Tells macOS every build is the same app, which keeps permissions           | Run the script with `--new-keys`, install by hand once on each Mac, and grant permissions again |
| Update key          | Proves an update is yours. The public half is `scripts/vesper/updater.pub` | The same                                                                                        |
| Deploy key          | Lets the weekly check push its branch                                      | The same script replaces it                                                                     |

After `--new-keys`, commit the two files it changes.

## Bring In a New Handy Release by Hand

For when the weekly check opens an issue, or you don't want to wait:

```bash
scripts/vesper/sync-upstream.sh
```

It finds Handy's newest stable release, merges it on a new `sync/<tag>` branch, puts Vesper's name back, and runs every check. It never pushes and never touches `vesper`. Give it a tag, such as `v0.11.0`, to pick a release.

It settles the conflicts that come up every time:

- **Translations and `tauri.conf.json`:** takes Handy's version, then `rebrand.ts` reapplies ours.
- **Icons, menu bar images, logo components, the README and the deleted funding file:** keeps ours.
- **GitHub workflows:** always ours, conflict or not. Handy's are turned off here, and nothing from Handy should run near the signing keys.
- **Anything else:** stops and lists the files. Fix them, `git add` them, then run `scripts/vesper/sync-upstream.sh --continue`.

When it finishes, push the branch and open a pull request. Always pass `--repo`, or `gh` may aim it at Handy:

```bash
gh pr create --repo jakemparker/vesper --base vesper
```

If the `color-fallbacks` check fails, Handy added colors for older Macs. Its message gives the values that match Vesper's.

If the script stops on text, Handy has reworded something Vesper replaces, or used the name in a new way. Update the lists at the top of `scripts/vesper/rebrand.ts`, or fix the file it names, then run it again with `--continue`.

## Install on a Mac

Vesper needs a Mac with Apple silicon. Do this once; after that it updates itself.

1. Download `Vesper.app.tar.gz` from [Releases](https://github.com/jakemparker/vesper/releases/latest), open it, and move Vesper to Applications.
2. Open it. macOS will say it can't check the app, because Vesper isn't notarized by Apple. Go to System Settings > Privacy & Security, scroll down and click **Open Anyway**.
3. Grant the permissions under [Permissions on macOS 27.3 or Later](#permissions-on-macos-273-or-later).

## Install on Linux Mint

Vesper needs Mint 21 or later on an Intel or AMD PC. Do this once; after that it updates itself.

1. Download `Vesper_amd64.deb` from [Releases](https://github.com/jakemparker/vesper/releases/latest), open it, and click Install.
2. Install the helper Vesper uses to paste: `sudo apt install xdotool`.
3. Open Vesper from the menu.

The recording overlay is off by default on Linux, because it can stop text from being pasted. Handy's [Linux notes](https://github.com/cjpais/Handy#linux-notes) cover this and Wayland. Where they say `handy`, type `vesper`.

`scripts/vesper/build-linux.sh` builds the package on GitHub and installs it on clean copies of Ubuntu 22.04 and 24.04, which Mint 21 and 22 are made from. If Handy changes the Linux steps in its `build.yml`, change them there too. The merge leaves that file alone, so compare it on GitHub.

## Build It Yourself

```bash
bun run tauri build --bundles app
```

This is for trying changes on a Mac. It isn't signed with Vesper's certificate, so installing it over the released app makes macOS forget Vesper's permissions.

## Permissions on macOS 27.3 or Later

Dictation apps are no longer under Accessibility. Go to **System Settings > Privacy & Security > System & App Protection Override**, click **+**, choose Vesper, then **Override System Protections**. Allowing only chosen apps looks like it worked, but the shortcut and typing won't.

Handy's setup screen doesn't explain this yet. [Pull request 2559](https://github.com/cjpais/Handy/pull/2559) would fix it and was still open on December 29, 2026; 2709 was closed without merging. When a fix ships, drop Vesper's wording: `accessibility.turnOn` and the two `accessibility` entries in `rebrand.ts`, and one line in `Permissions.tsx`.

## What Differs From Handy

| What                 | Where                                                                                             | Why                                                                                                        |
| -------------------- | ------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| Name and identifier  | `tauri.conf.json`, `lib.rs`, `tray.rs`, `cli.rs`, `llm_client.rs`, `index.html`                   | A separate identifier keeps Vesper's settings and permissions apart from Handy's                           |
| Updater              | `tauri.conf.json`, through `rebrand.ts`; `vesper-*.yml` in `.github/workflows`                    | Handy's updater, pointed at Vesper's releases and key                                                      |
| Linux library folder | `build.rs`; `tauri.conf.json`, through `rebrand.ts`                                               | `/usr/lib/Vesper`, so Vesper and Handy can both be installed                                               |
| Windows signing gone | `tauri.conf.json`                                                                                 | It used Handy's own account                                                                                |
| Colors               | `theme.css`, `RecordingOverlay.css`, `demo.css`, `tryit.css`                                      | Same token names, new values. Text on the accent color uses the background color so it reads in both modes |
| Focus rings          | `Button.tsx`                                                                                      | Handy's is the same color as the button, so it can't be seen                                               |
| Logo and icons       | `src-tauri/icons`, `src-tauri/resources`, `HandyTextLogo`, `HandyHand`, `HandyMascot`, `TrayIcon` | Handy's file names, props and sizes are kept. Drawings are in `brand/`                                     |
| Mascot               | `Mascot.tsx`, `App.css`, the end of `tryit.css`                                                   | The mark pulses instead of tilting and waving                                                              |
| On-screen text       | `src/i18n/locales`, all through `scripts/vesper/rebrand.ts`                                       | Never edit these by hand; the next update would undo it                                                    |
| About screen         | `AboutSettings.tsx`                                                                               | Links here, credits Handy, and labels donations as Handy's                                                 |

The version always matches the Handy release Vesper is based on. "What's New" shows Handy's notes unedited, under the title "New in Handy".

### Known Rough Edges

- **Other languages:** English is checked by hand. Elsewhere the name is swapped by script, so a grammar ending can be slightly off, such as Turkish `Vesper'nin`. The credit to Handy and the new permission steps are partly in English.
- **What stays "handy":** package, crate and model names, `HANDY_*` variables, log text, tests, and model downloads from `blob.handy.computer`.
- **Linux:** only built for Mint and Ubuntu on Intel and AMD PCs.
- **Windows:** not built or tested.

## Checks

```bash
scripts/vesper/check.sh
```

Runs lint, formatting, translations, color fallbacks, the rebrand check, the frontend build, and the unit, Rust and browser tests.

## Artwork

`brand/source/` holds the original brand files. `brand/*.svg` and `brand/tray/*.svg` are the drawings everything is made from. App icons of 32 pixels and below use `vesper-icon-small.svg`; larger ones use `vesper-icon.svg`. In the menu bar, the plain mark means idle, a disc with a waveform means recording, and a disc with a text cursor means transcribing.

The README shows `brand/vesper-banner.jpg`, which is `brand/vesper-banner.svg` saved as a picture. That drawing puts `vesper-icon.svg` over the original artwork, so if the icon changes, open it in a browser and save it again at 2720 by 1530.
