// Light, wampire and dark. Load it in <head> without defer, so the saved mode is set before the page shows.
{
  const MODES = {
    light: ["Light", '<circle cx="12" cy="12" r="5"/><path d="M11 1h2v4h-2zM11 19h2v4h-2zM1 11h4v2H1zM19 11h4v2h-4zM4 5.400 5.400 4l2.800 2.800-1.400 1.400zM15.800 17.200l1.400-1.400L20 18.600 18.600 20zM4 18.600l2.800-2.800 1.400 1.400L5.400 20zM15.800 6.800 18.600 4 20 5.400l-2.800 2.800z"/>'],
    wampire: ["Wampire", '<path d="M12 9.500 10.600 6.500 9.800 9C7 9 4 8 1 5.500c.2 4 1 7.500 2.500 10.500 1-1.500 2.500-2 4-1.200C9 15.500 10.500 17 12 19.500c1.500-2.500 3-4 4.500-4.700 1.500-.8 3-.3 4 1.200C22 13 22.800 9.500 23 5.500 20 8 17 9 14.200 9l-.8-2.500z"/>'],
    dark: ["Dark", '<path d="M20.500 14.500A9 9 0 0 1 9.500 3.500a9 9 0 1 0 11 11z"/>'],
  };
  const root = document.documentElement;
  let saved;
  try { saved = localStorage.getItem("theme"); } catch { /* storage can be blocked */ }
  root.dataset.theme = MODES[saved] ? saved : "light";
  addEventListener("DOMContentLoaded", () => {
    const box = document.getElementById("modes");
    const mark = () => box.querySelectorAll("button").forEach((b) => b.setAttribute("aria-pressed", b.value === root.dataset.theme));
    box.innerHTML = Object.entries(MODES).map(([key, [name, icon]]) => `<button type="button" value="${key}" title="${name}"><svg viewBox="0 0 24 24" aria-hidden="true">${icon}</svg><span>${name}</span></button>`).join("");
    box.addEventListener("click", (e) => {
      const b = e.target.closest("button");
      if (!b) return;
      root.dataset.theme = b.value;
      try { localStorage.setItem("theme", b.value); } catch { /* the choice lasts until the page closes */ }
      mark();
    });
    mark();
  });
}
