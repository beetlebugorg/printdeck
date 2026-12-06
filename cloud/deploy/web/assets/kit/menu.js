// SPDX-License-Identifier: BSD-2-Clause
// The menu of the beetlebug projects, from one source.
//
// Each site loads this script from https://beetlebug.org/kit/menu.js
// (bb-head.html has the tag). The script gets menu.html from the same
// folder and puts it in each .bb-switch .bb-menu of the page. A link with
// aria-current in the menu of the page keeps the mark in the new menu.
// With no such link, the link of the site is the one with the longest
// URL that the page is under.
// The header of a site has a short menu: the home link and the link of
// the site. With no script or no network, that menu stays.
const src = new URL("menu.html", (document.currentScript && document.currentScript.src) || "https://beetlebug.org/kit/menu.js");

function fill(text) {
  for (const menu of document.querySelectorAll(".bb-switch .bb-menu")) {
    const here = new Set([...menu.querySelectorAll("a[aria-current]")].map((a) => a.href));
    menu.innerHTML = text;
    const links = [...menu.querySelectorAll("a")];
    // A short menu with no mark, such as the one of a shared style: the
    // link with the longest URL that the page is under gets the mark.
    if (!here.size) {
      const under = links.filter((a) => !a.classList.contains("bb-home") && location.href.startsWith(a.href.replace(/[^/]*$/, "")));
      under.sort((a, b) => b.href.length - a.href.length);
      if (under.length) here.add(under[0].href);
    }
    for (const a of links) {
      if (here.has(a.href)) a.setAttribute("aria-current", "page");
      else a.removeAttribute("aria-current");
    }
  }
}

fetch(src)
  .then((r) => (r.ok ? r.text() : Promise.reject(r.status)))
  .then((text) => {
    if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", () => fill(text), { once: true });
    else fill(text);
  })
  .catch(() => { /* the short menu of the page stays */ });
