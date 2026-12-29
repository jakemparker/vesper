![Vesper: Offline Voice Dictation](brand/source/vesper-branding.jpeg)

# VESPER

**Offline Voice Dictation**

Free • Open Source • 100% Local Speech-To-Text

Hold a shortcut, speak, and let go. Your words appear wherever your cursor is. Speech is turned into text on your own computer, so your voice never leaves it.

> Vesper is an unofficial fork of [Handy](https://github.com/cjpais/Handy) by CJ Pais, with a different name, logo and colors. All the hard work is Handy's. **If you want a dictation app, you probably want [Handy](https://handy.computer).**

## Build and Install on a Mac

There are no downloads; you build it yourself. You need the Xcode Command Line Tools, [Rust](https://rustup.rs/), [Bun](https://bun.sh/) and CMake (`brew install cmake`).

```bash
git clone https://github.com/jakemparker/vesper.git
cd vesper
bun install
bun run tauri build --bundles app
```

Then copy `src-tauri/target/release/bundle/macos/Vesper.app` to `/Applications` and open it.

Vesper asks for two permissions: the microphone, and permission to type into other apps. On macOS 27.3 or later, the second is under **System Settings > Privacy & Security > System & App Protection Override**. Click **+**, choose Vesper, then **Override System Protections**.

[VESPER.md](VESPER.md) covers signing, which keeps those permissions across rebuilds, and how to bring in a new Handy release.

## Help

Vesper works the way Handy does, so [Handy's README](https://github.com/cjpais/Handy#readme) and [Handy's documentation](https://handy.computer/docs) apply. Please don't report Vesper problems to Handy.

## Credit

Vesper is an unofficial fork of [Handy](https://github.com/cjpais/Handy) by CJ Pais and the Handy contributors. It is not affiliated with or endorsed by Handy. To support the person who makes this possible, [donate to Handy](https://handy.computer/donate).

[MIT licensed](LICENSE), like Handy.
