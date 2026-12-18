const menu = document.querySelector(".mobile-menu");
menu?.addEventListener("click", event => {
  if (event.target.closest("a")) menu.open = false;
});

if ("IntersectionObserver" in window) {
  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      entry.target.toggleAttribute("data-resting", !entry.isIntersecting);
    }
  }, { rootMargin: "100px" });
  document.querySelectorAll("main > section").forEach(section => observer.observe(section));
}
document.addEventListener("visibilitychange", () => {
  document.documentElement.toggleAttribute("data-paused", document.hidden);
});
