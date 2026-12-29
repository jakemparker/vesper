# Vesper — Brand & Rebrand Guide

A fork identity guide for **Vesper** (based on `cjpais/Handy`), replacing the original pink palette with a cobalt blue-to-teal system and title-case secondary copy.

## Brand Lockup & Text Listing
Use these exact strings for your `README.md`, social cards, and repository metadata:

* **Primary Wordmark:** `VESPER`
* **Subtitle (Title Case):** `Offline Voice Dictation`
* **Tagline Pill (Title Case):** `Free • Open Source • 100% Local Speech-To-Text`

## Color Palette & Swaps
Remove legacy pink/rose accent tokens and map UI surfaces and highlights to the Vesper system:

| Role | Hex | Usage |
| :--- | :--- | :--- |
| Deep Cobalt / Slate | `#0D1B42` | Primary dark background, gradient anchor, window chrome |
| Deep Teal | `#006D77` | Secondary gradient stop, subtle borders, active states |
| Electric Cyan | `#00E5FF` | Cursor/caret glow, waveform highlights, focus rings |
| Crisp White | `#FFFFFF` | Wordmark, primary headings, high-contrast labels |

### CSS / Token Swap Example
```css
:root {
  --vesper-bg-cobalt: #0d1b42;
  --vesper-teal: #006d77;
  --vesper-cyan: #00e5ff;
  --vesper-text-primary: #ffffff;
  --vesper-gradient-brand: linear-gradient(135deg, #0d1b42 0%, #006d77 100%);
}
```

## Typography
* **Wordmark & Display:** Geometric sans-serif (e.g., *Inter*, *Plus Jakarta Sans*, or *Space Grotesk*), wide tracking on secondary labels.
* **UI & Body:** System geometric sans (`-apple-system`, `BlinkMacSystemFont`, `Segoe UI`, `Inter`, sans-serif).
* **Shortcuts / Model Readouts:** Monospace (`JetBrains Mono`, `SF Mono`, `ui-monospace`, monospace).
* **Casing Rule:** Keep `VESPER` as the stylized wordmark; keep all surrounding subtitles, pills, and captions in Title Case (no all-caps UI badges).

## Icon & Banner Notes
* **App Icon:** Soundwave bars bisected by a text I-beam cursor inside a rounded cobalt-to-teal squircle.
* **Banner Cleanup:** Keep the composition clean—no bottom color-swatch strip and no floating shortcut/mic overlay card inside the hero graphic.
* **Cross-Platform Targets (Tauri v2):**
  * Update `src-tauri/tauri.conf.json` (`productName`, `identifier`, window title).
  * Regenerate platform icons in `src-tauri/icons/` (`.icns` for macOS, `.ico` / PNGs for Windows, RGBA PNGs for Linux, plus monochrome tray templates).
  * Preserve upstream attribution and the MIT `LICENSE` from `cjpais/Handy`.