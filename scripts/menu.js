import { t, setting, escapeHTML, displayName, STATES, STATE_ICONS, stateOf } from "./common.js";
import { setMarkerState } from "./discovery.js";
import { editMarker } from "./config.js";

/** Remembered for the session: announce reveals from the quick menu? */
let menuAnnounce = null;

/** The world scene a marker links to, or null (none, deleted, or only in a compendium). */
function linkedScene(marker) {
  if ( !marker.scene ) return null;
  let doc = null;
  try { doc = fromUuidSync(marker.scene); } catch { return null; }
  return (doc?.documentName === "Scene") && (typeof doc.view === "function") ? doc : null;
}

/**
 * GM quick menu for a marker (right-click on the map or the list): change its discovery state,
 * go to its linked scene or activate it for everyone, edit it.
 */
export function showStateMenu(marker, clientX, clientY) {
  closeStateMenu();
  menuAnnounce ??= setting("announceReveal");
  const current = stateOf(marker);
  const scene = linkedScene(marker);
  const sceneName = scene ? `<span class="atlas-menu-sub">${escapeHTML(scene.name)}</span>` : "";
  const menu = document.createElement("div");
  menu.id = "atlas-state-menu";
  menu.innerHTML = `
    <header>${escapeHTML(displayName(marker))}</header>
    ${STATES.map(s => `
      <button type="button" data-state="${s}" class="${s === current ? "active" : ""}">
        <i class="fa-solid ${STATE_ICONS[s]}"></i> ${t(`States.${s}`)}
      </button>`).join("")}
    <label class="atlas-menu-announce">
      <input type="checkbox" ${menuAnnounce ? "checked" : ""}> ${t("Menu.Announce")}
    </label>
    <hr>
    ${scene ? `
      <button type="button" data-action="view-scene" class="${scene.isView ? "active" : ""}">
        <i class="fa-solid fa-map"></i> ${t("Buttons.ViewScene")} ${sceneName}
      </button>
      <button type="button" data-action="activate-scene" class="${scene.active ? "active" : ""}">
        <i class="fa-solid fa-bullseye"></i> ${t("Buttons.ActivateScene")}
      </button>
      <hr>` : ""}
    <button type="button" data-action="edit"><i class="fa-solid fa-pen"></i> ${t("Buttons.Edit")}</button>`;
  document.body.append(menu);

  // Keep the menu on screen
  const { width, height } = menu.getBoundingClientRect();
  menu.style.left = `${Math.min(clientX, window.innerWidth - width - 8)}px`;
  menu.style.top = `${Math.min(clientY, window.innerHeight - height - 8)}px`;

  menu.querySelector(".atlas-menu-announce input").addEventListener("change", ev => { menuAnnounce = ev.target.checked; });
  menu.addEventListener("click", ev => {
    const button = ev.target.closest("button");
    if ( !button ) return;
    closeStateMenu();
    const action = button.dataset.action;
    if ( action === "edit" ) return editMarker(marker);
    // Only the GM switches over; activating takes all players along
    if ( action === "view-scene" ) return scene.view();
    if ( action === "activate-scene" ) return scene.activate();
    setMarkerState(marker, button.dataset.state, { announce: menuAnnounce });
  });
  menu.addEventListener("contextmenu", ev => ev.preventDefault());
  setTimeout(() => {
    document.addEventListener("pointerdown", onOutsidePointer, { capture: true });
    document.addEventListener("keydown", onMenuKey, { capture: true });
    document.addEventListener("wheel", closeStateMenu, { capture: true, once: true });
  });
}

function onOutsidePointer(ev) {
  if ( !ev.target.closest?.("#atlas-state-menu") ) closeStateMenu();
}

function onMenuKey(ev) {
  if ( ev.key === "Escape" ) closeStateMenu();
}

function closeStateMenu() {
  document.getElementById("atlas-state-menu")?.remove();
  document.removeEventListener("pointerdown", onOutsidePointer, { capture: true });
  document.removeEventListener("keydown", onMenuKey, { capture: true });
  document.removeEventListener("wheel", closeStateMenu, { capture: true });
}
