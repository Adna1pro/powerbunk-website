/**
 * Shared dynamic scroll navigation utilities.
 * Accounts for the live height of the sticky navbar across desktop, tablet,
 * mobile, and browser zoom levels, while respecting reduced-motion preferences.
 */

export function getNavbarHeight(): number {
  if (typeof window === "undefined") return 72;

  const navBar =
    document.getElementById("site-navbar-bar") ||
    document.querySelector("header");

  if (!navBar) return 72;

  return Math.ceil(navBar.getBoundingClientRect().height);
}

export function prefersReducedMotion(): boolean {
  if (typeof window === "undefined") return false;
  return window.matchMedia("(prefers-reduced-motion: reduce)").matches;
}

export function scrollToSection(id: string): boolean {
  if (typeof window === "undefined") return false;

  const behavior: ScrollBehavior = prefersReducedMotion() ? "auto" : "smooth";

  if (id === "home") {
    window.scrollTo({ top: 0, behavior });
    return true;
  }

  const target = document.getElementById(id);
  if (!target) return false;

  const navbarHeight = getNavbarHeight();
  const rect = target.getBoundingClientRect();
  const targetY = Math.max(0, window.scrollY + rect.top - navbarHeight);

  window.scrollTo({
    top: targetY,
    behavior,
  });

  return true;
}
