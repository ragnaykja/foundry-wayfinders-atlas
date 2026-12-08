import { MODULE_ID, compat, t, escapeHTML } from "./common.js";

/*
 * Changelog: after an update the GM sees once what is new (the versions since the one last seen
 * on this client). The whole changelog can be opened any time from the module settings.
 * The text comes from the module's CHANGELOG.md: one "## <version> – <date>" section per version.
 */

const CHANGELOG_PATH = `modules/${MODULE_ID}/CHANGELOG.md`;

/**
 * Split the changelog into its versions (newest first, as written). The section of changes not
 * released yet ("## [Unveröffentlicht]" or similar, no version number) is left out.
 * @param {string} text
 * @returns {{version: string, title: string, body: string}[]}
 */
function parseChangelog(text) {
  const sections = [];
  let current = null;
  for ( const line of String(text).split(/\r?\n/) ) {
    const heading = line.match(/^##\s+\[?v?(\d+\.\d+\.\d+)\]?(.*)$/);
    if ( heading ) {
      current = { version: heading[1], title: `${heading[1]}${heading[2]}`.trim(), lines: [] };
      sections.push(current);
    }
    else if ( /^##\s/.test(line) || /^#\s/.test(line) ) current = null;
    else current?.lines.push(line);
  }
  return sections.map(({ version, title, lines }) => ({ version, title, body: lines.join("\n").trim() }));
}

/** Bold, code and links within a line (the text itself is escaped). */
function inline(text) {
  return escapeHTML(text)
    .replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>")
    .replace(/`([^`]+)`/g, "<code>$1</code>")
    .replace(/\[([^\]]+)\]\((https?:\/\/[^)\s]+)\)/g, `<a href="$2" target="_blank" rel="noopener">$1</a>`);
}

/**
 * The little Markdown the changelog uses: paragraphs, "- " lists, "###" headings, bold, code and
 * links. Kept small and predictable instead of depending on a converter Foundry may not offer.
 */
function markdown(text) {
  const out = [];
  let paragraph = [];
  let list = null;
  const endParagraph = () => {
    if ( paragraph.length ) out.push(`<p>${paragraph.map(inline).join("<br>")}</p>`);
    paragraph = [];
  };
  const endList = () => {
    if ( list ) out.push(`<ul>${list.map(item => `<li>${inline(item)}</li>`).join("")}</ul>`);
    list = null;
  };
  for ( const line of String(text).split(/\r?\n/) ) {
    const item = line.match(/^\s*[-*]\s+(.*)$/);
    const heading = line.match(/^#{3,6}\s+(.*)$/);
    if ( item ) {
      endParagraph();
      (list ??= []).push(item[1]);
    }
    else if ( !line.trim() ) {
      endParagraph();
      endList();
    }
    else if ( heading ) {
      endParagraph();
      endList();
      out.push(`<h3>${inline(heading[1])}</h3>`);
    }
    else if ( list && /^\s{2,}/.test(line) ) list[list.length - 1] += ` ${line.trim()}`; // item continued
    else {
      endList();
      paragraph.push(line);
    }
  }
  endParagraph();
  endList();
  return out.join("");
}

async function loadChangelog() {
  const url = foundry.utils.getRoute(CHANGELOG_PATH);
  const response = await fetch(url, { cache: "no-cache" });
  if ( !response.ok ) throw new Error(`${response.status} ${response.statusText}`);
  return parseChangelog(await response.text());
}

/**
 * Show the changelog.
 * @param {{since?: string, only?: string}} options  Versions newer than `since`, or just `only`
 */
async function showChangelog({ since, only } = {}) {
  let sections;
  try {
    sections = await loadChangelog();
  }
  catch(err) {
    console.warn(`${MODULE_ID} | Could not load the changelog`, err);
    ui.notifications.warn(t("Changelog.LoadFailed"));
    return;
  }
  if ( only ) sections = sections.filter(s => s.version === only);
  else if ( since ) sections = sections.filter(s => foundry.utils.isNewerVersion(s.version, since));
  if ( !sections.length ) return;

  const news = !!(since || only);
  const module = game.modules.get(MODULE_ID);
  await compat.DialogV2.wait({
    window: {
      title: news ? t("Changelog.TitleNew", { version: module?.version ?? "" }) : t("Changelog.Title"),
      icon: "fa-solid fa-scroll"
    },
    classes: ["atlas-changelog"],
    position: { width: 560 },
    content: `<div class="atlas-changelog-body">${sections.map(s => `
      <section>
        <h2>${escapeHTML(s.title)}</h2>
        ${markdown(s.body)}
      </section>`).join("")}</div>`,
    buttons: [{ action: "close", label: t("Buttons.Close"), icon: "fa-solid fa-check", default: true }],
    rejectClose: false
  });
}

/** The button in the module settings that opens the whole changelog. */
function menuClass() {
  const Base = foundry.applications?.api?.ApplicationV2 ?? globalThis.FormApplication;
  return class ChangelogMenu extends Base {
    render() {
      showChangelog();
      return this;
    }
  };
}

export function registerChangelog() {
  game.settings.register(MODULE_ID, "changelogSeen", { scope: "client", config: false, type: String, default: "" });
  game.settings.register(MODULE_ID, "changelogOnUpdate", {
    name: "ATLAS.Settings.changelogOnUpdate.Name",
    hint: "ATLAS.Settings.changelogOnUpdate.Hint",
    scope: "client",
    config: true,
    type: Boolean,
    default: true
  });
  game.settings.registerMenu(MODULE_ID, "changelog", {
    name: "ATLAS.Settings.changelog.Name",
    label: "ATLAS.Settings.changelog.Label",
    hint: "ATLAS.Settings.changelog.Hint",
    icon: "fa-solid fa-scroll",
    type: menuClass(),
    restricted: false
  });
}

/**
 * After an update, show the GM once what is new. The first time (no version seen yet on this
 * client) only the current version's news are shown, not the whole history.
 */
export async function changelogOnReady() {
  if ( !game.user.isGM ) return;
  const current = game.modules.get(MODULE_ID)?.version;
  if ( !current ) return;
  const seen = game.settings.get(MODULE_ID, "changelogSeen");
  if ( seen === current ) return;
  await game.settings.set(MODULE_ID, "changelogSeen", current);
  if ( !game.settings.get(MODULE_ID, "changelogOnUpdate") ) return;
  if ( !seen ) return showChangelog({ only: current });
  if ( foundry.utils.isNewerVersion(current, seen) ) return showChangelog({ since: seen });
}
