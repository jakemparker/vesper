# How Vesper Is Put Together

Vesper is Handy with a different name, logo and colors. The rule behind everything here: **keep the difference from Handy as small as possible**, because every extra changed line is a future merge conflict. Don't refactor, and don't rename code just because it says "handy".

## Branches

| Branch       | What it is                                                                  |
| ------------ | --------------------------------------------------------------------------- |
| `vesper`     | The default branch, with all of Vesper's work. Started from Handy `v0.10.3` |
| `main`       | An untouched copy of Handy's `main`. Never commit to it                     |
| `sync/<tag>` | A Handy release being merged, waiting for review                            |

`origin` is this fork. `upstream` is `cjpais/Handy`, with pushing disabled. Never open a pull request, issue or discussion there from this project.

## Bring In a New Handy Release

```bash
scripts/vesper/sync-upstream.sh
```

It finds Handy's newest stable release, merges it on a new `sync/<tag>` branch, puts Vesper's name back, and runs every check. It never pushes and never touches `vesper`. Give it a tag, such as `v0.11.0`, to pick a release.

It settles the conflicts that come up every time:

- **Translations and `tauri.conf.json`:** takes Handy's version, then `rebrand.ts` reapplies ours.
- **Icons, menu bar images, logo components, the README and the deleted funding file:** keeps ours.
- **Anything else:** stops and lists the files. Fix them, `git add` them, then run `scripts/vesper/sync-upstream.sh --continue`.

When it finishes:

1. Read what changed: `git diff vesper --stat`.
2. Build and try it (see below).
3. Adopt it:

   ```bash
   git switch vesper && git merge --ff-only sync/<tag>
   ```

   ```bash
   git push origin vesper main
   ```

If the `color-fallbacks` check fails, Handy added colors for older Macs. Its message gives the values that match Vesper's.

If the script stops on text, Handy has reworded something Vesper replaces, or used the name in a new way. Update the lists at the top of `scripts/vesper/rebrand.ts`, or fix the file it names, then run it again with `--continue`.

## Sign, Build and Install

macOS ties permissions to an app's signature. Handy's default signature changes with every build, so macOS can forget the permissions each time. Vesper is signed with the same certificate every time instead.

The certificate's name lives in `src-tauri/signing.local.json`, which git ignores. To set it up on another Mac, find the name with `security find-identity -v -p codesigning`, then create the file:

```json
{ "bundle": { "macOS": { "signingIdentity": "Apple Development: …" } } }
```

Build:

```bash
bun run tauri build --bundles app --config src-tauri/signing.local.json
```

Check the signature. It should name the certificate, not a `cdhash`:

```bash
codesign -dr - src-tauri/target/release/bundle/macos/Vesper.app
```

Quit Vesper, replace `/Applications/Vesper.app` with the new one, and open it.

An Apple Development certificate lasts a year. Create its replacement in Xcode (Settings > Accounts > Manage Certificates). If the new one has a different name, update the file and expect to grant the permissions once more.

### Permissions on macOS 27.3 or Later

Dictation apps are no longer under Accessibility. Go to **System Settings > Privacy & Security > System & App Protection Override**, click **+**, choose Vesper, then **Override System Protections**. Allowing only chosen apps looks like it worked, but the shortcut and typing won't.

Handy's setup screen doesn't explain this yet. [Pull request 2559](https://github.com/cjpais/Handy/pull/2559) would fix it and was still open on December 29, 2026; 2709 was closed without merging. When a fix ships, drop Vesper's wording: `accessibility.turnOn` and the two `accessibility` entries in `rebrand.ts`, and one line in `Permissions.tsx`.

## What Differs From Handy

| What                 | Where                                                                                             | Why                                                                                                        |
| -------------------- | ------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| Name and identifier  | `tauri.conf.json`, `lib.rs`, `tray.rs`, `cli.rs`, `llm_client.rs`, `index.html`                   | A separate identifier keeps Vesper's settings and permissions apart from Handy's                           |
| Updater forced off   | `settings.rs` (`VESPER_UPDATER_OFF`), no `endpoints`, no updater files                            | It reads Handy's releases, so it would offer to replace Vesper with Handy                                  |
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
- **Windows and Linux:** not built or tested.

## Checks

```bash
scripts/vesper/check.sh
```

Runs lint, formatting, translations, color fallbacks, the rebrand check, the frontend build, and the unit, Rust and browser tests.

## Artwork

`brand/source/` holds the original brand files. `brand/*.svg` and `brand/tray/*.svg` are the drawings everything is made from. App icons of 32 pixels and below use `vesper-icon-small.svg`; larger ones use `vesper-icon.svg`. In the menu bar, the plain mark means idle, a disc with a waveform means recording, and a disc with a text cursor means transcribing.
