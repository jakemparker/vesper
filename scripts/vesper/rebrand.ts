// Renames Handy to Vesper in on-screen text and tauri.conf.json. Safe to run again after every
// Handy update; scripts/vesper/sync-upstream.sh does so.
//
//   bun scripts/vesper/rebrand.ts           rewrite the files
//   bun scripts/vesper/rebrand.ts --check   change nothing; fail if text is off
//
// In translations only values change, never keys. Anything the script is unsure
// about is printed, left alone, and fails the run so a person looks at it.
import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

const ROOT = path.join(path.dirname(fileURLToPath(import.meta.url)), "../..");
const LOCALES = path.join(ROOT, "src/i18n/locales");
const CHECK = process.argv.includes("--check");

type Tree = { [key: string]: string | Tree };

// --- What stays "Handy", in every language.
const KEEP = new Set([
  "whatsNew.title", // labels Handy's own release notes
  "settings.about.supportDevelopment.title",
  "settings.about.supportDevelopment.description", // donations go to Handy
  "settings.about.fork.title",
  "settings.about.fork.description",
  "settings.about.fork.button",
]);

// --- English that needs more than a rename. `from` is Handy's text: if Handy
// rewrites it, the run fails so the replacement gets a second look.
const ENGLISH: Record<string, { from: string; to: string }> = {
  "onboarding.permissions.accessibility.name": {
    from: "Accessibility",
    to: "System & App Protection Override",
  },
  "onboarding.permissions.accessibility.why": {
    from: "So your shortcut works in every app, and Handy can type the text where your cursor is.",
    to: "So your shortcut works in every app, and Vesper can type the text where your cursor is. Before macOS 27.3, this is called Accessibility.",
  },
  "onboarding.try.doneHold": {
    from: "High five! That's holding.",
    to: "Nice! That's holding.",
  },
  "onboarding.try.doneTap": {
    from: "Up top! That's tapping.",
    to: "Great! That's tapping.",
  },
  "onboarding.try.giveFive": {
    from: "You got it! Give me five",
    to: "You've got it!",
  },
  "onboarding.try.highFive": { from: "High five", to: "Finish" },
  "onboarding.done.highFiveLabel": { from: "High five", to: "Vesper" },
  "settings.debug.updateChecks.lockedDescription": {
    from: "Disabled by system configuration (HANDY_DISABLE_UPDATER)",
    to: "Always off in Vesper. See VESPER.md for how to update.",
  },
  "settings.about.whatsNewUpdates.description": {
    from: "Show release notes after Handy updates",
    to: "Show Handy's release notes after Vesper updates",
  },
  "settings.about.supportDevelopment.title": {
    from: "Support Development",
    to: "Support Handy's Developer",
  },
  "settings.about.supportDevelopment.description": {
    from: "Help us continue building Handy",
    to: "Donate to CJ Pais, who makes Handy, the app Vesper is based on",
  },
};
const ENGLISH_KEEPS_HANDY = new Set([
  "settings.about.whatsNewUpdates.description",
]);

// --- Text Handy doesn't have. `other` gives the non-English version.
const OVERRIDE_PATH =
  "Privacy & Security → System & App Protection Override → + → Vesper → Override System Protections";
const ADDED: Record<string, { en: string; other?: (t: Tree) => string }> = {
  "onboarding.permissions.accessibility.turnOn": {
    en: "In System Settings, open Privacy & Security, then System & App Protection Override. Click +, choose Vesper, then Override System Protections.",
    other: (t) =>
      `${get(t, "onboarding.permissions.turnOnMac")} (${OVERRIDE_PATH})`,
  },
  "settings.about.fork.title": { en: "Based on Handy" },
  "settings.about.fork.description": {
    en: "Vesper is an unofficial fork of Handy by CJ Pais",
  },
  "settings.about.fork.button": { en: "View Handy" },
};

// --- High fives outside English: the glove is gone, so drop the opening cheer
// ("High five! That's holding.") and reuse text the language already has.
const dropFirstSentence = (s: string) =>
  s.replace(/^[^!！։]+[!！։]\s*(?=\S)/, "");
const OTHER: Record<string, (value: string, t: Tree) => string> = {
  "onboarding.try.doneHold": dropFirstSentence,
  "onboarding.try.doneTap": dropFirstSentence,
  "onboarding.try.giveFive": (_, t) => get(t, "onboarding.done.title")!,
  "onboarding.try.highFive": (_, t) => get(t, "onboarding.try.finish")!,
  "onboarding.done.highFiveLabel": () => "Vesper",
};

// --- The rename. Latin letters right after the name are a grammar ending
// (Handys, Handyvel) if listed here; otherwise it may be another word.
const ENDINGS = new Set(
  "s t n hez vel ben ból nek re ról nál tól ért től höz nak ra".split(" "),
);
// "Handy" is German for a mobile phone. The app's name takes no article.
const GERMAN_PHONE =
  /(?<!\p{L})(?:das|dem|des|ein|eine[ms]|(?:mein|dein|sein|ihr|unser|kein)(?:e[ms])?|am|vom|zum|jede[ms]) Handy(?![-\p{L}])|Handy(?:nummer|s\b|vertrag)|Smartphone|Mobiltelefon/iu;

function rename(s: string, unsure: (why: string) => void, lang: string) {
  if (/(?<![\p{L}\p{N}_@./-])handy(?![\p{L}\p{N}_.-])/u.test(s))
    console.log(`  note: ordinary word "handy" left alone (${lang}): ${s}`);
  if (lang === "de" && GERMAN_PHONE.test(s)) {
    unsure("may mean a mobile phone");
    return s;
  }
  return s.replace(
    /(?<![A-Za-z0-9_@./])Handy(\p{Script=Latin}*)/gu,
    (match, ending: string) => {
      if (ending && !ENDINGS.has(ending)) {
        unsure(`unknown word "${match}"`);
        return match;
      }
      return `Vesper${ending}`;
    },
  );
}

// --- Tree helpers.
function get(t: Tree, key: string): string | undefined {
  let node: string | Tree | undefined = t;
  for (const part of key.split("."))
    node = typeof node === "object" ? node[part] : undefined;
  return typeof node === "string" ? node : undefined;
}

function set(t: Tree, key: string, value: string) {
  const parts = key.split(".");
  const last = parts.pop()!;
  let node = t;
  for (const part of parts) node = (node[part] ??= {}) as Tree;
  node[last] = value;
}

function* leaves(t: Tree, prefix = ""): Generator<[string, string]> {
  for (const [k, v] of Object.entries(t)) {
    const key = prefix ? `${prefix}.${k}` : k;
    if (typeof v === "string") yield [key, v];
    else if (v && typeof v === "object") yield* leaves(v, key);
  }
}

// --- Translation files.
const problems: string[] = [];
let changed = 0;

for (const lang of fs.readdirSync(LOCALES).sort()) {
  const file = path.join(LOCALES, lang, "translation.json");
  if (!fs.existsSync(file)) continue;
  const before = fs.readFileSync(file, "utf8");
  const tree = JSON.parse(before) as Tree;
  const flag = (key: string) => (why: string) =>
    problems.push(`${lang} ${key}: ${why}: ${get(tree, key)}`);

  for (const [key, value] of [...leaves(tree)]) {
    if (lang === "en" && ENGLISH[key]) {
      const { from, to } = ENGLISH[key];
      const known = [from, to, rename(from, () => {}, lang)];
      if (known.includes(value)) set(tree, key, to);
      else
        flag(key)("Handy changed this text, so update ENGLISH in rebrand.ts");
    } else if (!KEEP.has(key)) {
      set(tree, key, rename(value, flag(key), lang));
    }
  }
  if (lang === "en") {
    for (const key of Object.keys(ENGLISH))
      if (get(tree, key) === undefined)
        problems.push(`en ${key}: gone from Handy, so update rebrand.ts`);
  } else {
    for (const [key, change] of Object.entries(OTHER)) {
      const value = get(tree, key);
      const next = value === undefined ? undefined : change(value, tree);
      if (next) set(tree, key, next);
      else problems.push(`${lang} ${key}: missing, so update rebrand.ts`);
    }
  }
  for (const [key, { en, other }] of Object.entries(ADDED))
    set(tree, key, lang === "en" || !other ? en : other(tree));

  for (const [key, value] of leaves(tree))
    if (
      /(?<![A-Za-z0-9_@./])Handy/.test(value) &&
      !KEEP.has(key) &&
      !(lang === "en" && ENGLISH_KEEPS_HANDY.has(key)) &&
      !problems.some((p) => p.startsWith(`${lang} ${key}:`))
    )
      flag(key)('still says "Handy"');

  const after = JSON.stringify(tree, null, 2) + "\n";
  if (after === before) continue;
  changed++;
  if (CHECK) {
    const old = JSON.parse(before) as Tree;
    for (const [key, value] of leaves(tree))
      if (get(old, key) !== value)
        problems.push(`${lang} ${key}: not rebranded: ${get(old, key)}`);
  } else fs.writeFileSync(file, after);
}

// --- tauri.conf.json. Handy bumps its version there on every release, right
// next to these lines, so updates take Handy's file and this reapplies ours.
const CONFIG = "src-tauri/tauri.conf.json";
const UPDATE_URL =
  "https://github.com/jakemparker/vesper/releases/latest/download/latest.json";
const UPDATE_KEY = fs
  .readFileSync(path.join(ROOT, "scripts/vesper/updater.pub"), "utf8")
  .trim();
const CONFIG_EDITS: [from: RegExp, to: string][] = [
  [
    /"productName": "Handy",\n/,
    '"productName": "Vesper",\n  "mainBinaryName": "vesper",\n',
  ],
  [
    /"identifier": "com\.pais\.handy"/,
    '"identifier": "io.github.jakemparker.vesper"',
  ],
  [/"createUpdaterArtifacts": true/, '"createUpdaterArtifacts": false'],
  [/ *"signCommand": ".*",\n/, ""], // Handy's own Windows signing account
  // Shown by Linux Mint's installer and menu. Handy leaves it as "Handy".
  [
    /"license": "MIT",\n(?! *"shortDescription")/,
    '"license": "MIT",\n    "shortDescription": "Offline voice dictation",\n',
  ],
  // Linux libraries, so Vesper and Handy can both be installed. build.rs has
  // the other half.
  [/"\/usr\/lib\/Handy"/g, '"/usr/lib/Vesper"'],
  // Vesper's own releases. setup-updates.sh writes the key.
  [/"pubkey": "[^"]*"/, `"pubkey": "${UPDATE_KEY}"`],
  [
    /"endpoints": \[[^\]]*\]/,
    `"endpoints": [\n        "${UPDATE_URL}"\n      ]`,
  ],
];
{
  const file = path.join(ROOT, CONFIG);
  const before = fs.readFileSync(file, "utf8");
  const after = CONFIG_EDITS.reduce((s, [a, b]) => s.replace(a, b), before);
  const config = JSON.parse(after);
  const wrong = {
    productName: config.productName !== "Vesper",
    mainBinaryName: config.mainBinaryName !== "vesper",
    identifier: config.identifier !== "io.github.jakemparker.vesper",
    createUpdaterArtifacts: config.bundle.createUpdaterArtifacts !== false,
    signCommand: config.bundle.windows?.signCommand !== undefined,
    shortDescription:
      config.bundle.shortDescription !== "Offline voice dictation",
    linuxLibraries:
      config.bundle.linux.deb.files["/usr/lib/Vesper"] !== "transcribe-libs",
    pubkey: !UPDATE_KEY || config.plugins.updater.pubkey !== UPDATE_KEY,
    endpoints: config.plugins.updater.endpoints.join() !== UPDATE_URL,
  };
  for (const [name, bad] of Object.entries(wrong))
    if (bad) problems.push(`${CONFIG}: ${name} isn't Vesper's`);
  if (after !== before) {
    if (CHECK) problems.push(`${CONFIG}: not rebranded`);
    else fs.writeFileSync(file, after);
  }
}

// --- Names outside those files. These are edited by hand, once.
const read = (file: string) => fs.readFileSync(path.join(ROOT, file), "utf8");
const EXPECT: [file: string, text: string][] = [
  ["src-tauri/build.rs", "$ORIGIN/../lib/Vesper:"],
  ["src-tauri/src/lib.rs", '.title("Vesper")'],
  ["src-tauri/src/tray.rs", '"Vesper v{}"'],
  ["src-tauri/src/llm_client.rs", 'from_static("Vesper")'],
  ["index.html", "<title>Vesper</title>"],
];
for (const [file, text] of EXPECT)
  if (!read(file).includes(text)) problems.push(`${file}: expected ${text}`);
if (/\bHandy\b/.test(read("src-tauri/src/cli.rs")))
  problems.push('src-tauri/src/cli.rs: help text still says "Handy"');

const ALLOWED_CODE = [
  '"Handy Keys"', // the shortcut library's name, in debug settings
  "https://github.com/cjpais/Handy", // credit, and the switched-off updater
];
for (const entry of fs.readdirSync(path.join(ROOT, "src"), {
  recursive: true,
})) {
  const file = `src/${entry}`;
  if (!/\.tsx?$/.test(file) || /\.test\.tsx?$|^src\/bindings\.ts$/.test(file))
    continue;
  // Blank out comments, keeping line numbers. "://" is not a comment.
  const code = read(file)
    .replace(/\/\*[\s\S]*?\*\//g, (c) => c.replace(/[^\n]/g, ""))
    .replace(/(?<!:)\/\/.*$/gm, "");
  code.split("\n").forEach((line, i) => {
    const rest = ALLOWED_CODE.reduce((l, ok) => l.replaceAll(ok, ""), line);
    if (/\bHandy\b/.test(rest))
      problems.push(`${file}:${i + 1}: says "Handy": ${line.trim()}`);
  });
}

if (problems.length) {
  console.error(`✗ ${problems.length} to look at:`);
  for (const p of problems) console.error(`  ${p}`);
  process.exit(1);
}
console.log(
  CHECK || !changed
    ? "✓ On-screen text says Vesper"
    : `✓ Rebranded ${changed} translation files`,
);
