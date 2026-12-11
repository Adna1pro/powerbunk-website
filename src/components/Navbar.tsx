"use client";

import { useEffect, useRef, useState } from "react";
import { Menu, X } from "lucide-react";

const LINKS = [
  ["Find stations", "/#find-a-charger"],
  ["Host stations", "/#become-a-host"],
  ["FAQ", "/#faq"],
  ["Team", "/#team"],
] as const;

export function Navbar() {
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);
  const charge = useRef<HTMLDivElement>(null);
  const close = () => setOpen(false);

  useEffect(() => {
    const onScroll = () => {
      setScrolled(window.scrollY > 8);
      // The bar "charges" as the reader moves down the page.
      const max = document.documentElement.scrollHeight - window.innerHeight;
      if (charge.current) charge.current.style.transform = `scaleX(${max > 0 ? window.scrollY / max : 0})`;
    };
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    window.addEventListener("resize", onScroll);
    return () => {
      window.removeEventListener("scroll", onScroll);
      window.removeEventListener("resize", onScroll);
    };
  }, []);

  useEffect(() => {
    if (!open) return;
    document.documentElement.style.overflow = "hidden";
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setOpen(false);
    // Close if the window grows past the mobile breakpoint (md = 768px) while open.
    const onResize = () => window.innerWidth >= 768 && setOpen(false);
    window.addEventListener("keydown", onKey);
    window.addEventListener("resize", onResize);
    return () => {
      document.documentElement.style.overflow = "";
      window.removeEventListener("keydown", onKey);
      window.removeEventListener("resize", onResize);
    };
  }, [open]);

  return (
    <>
      <header
        className={`fixed inset-x-0 top-0 z-40 h-[var(--nav-h)] transition-shadow duration-300 ${
          open ? "bg-paper" : "bg-paper/80 backdrop-blur-xl backdrop-saturate-150"
        } ${scrolled || open ? "shadow-[0_1px_0_#E3E3E3]" : ""}`}
      >
        <div ref={charge} aria-hidden className="absolute inset-x-0 bottom-0 h-[2px] origin-left scale-x-0 bg-go" />
        <nav aria-label="Main" className="wrap flex h-full items-center justify-between gap-4">
          <a href="/" aria-label="PowerBunk home" onClick={close}>
            <img src="/logo/wordmark-black.png" alt="PowerBunk" width={77} height={34} className="h-[34px] w-auto" />
          </a>

          <ul className="hidden items-center gap-9 text-[15px] md:flex">
            {LINKS.map(([label, href]) => (
              <li key={href}>
                <a href={href} className="text-graphite transition-colors hover:text-ink">
                  {label}
                </a>
              </li>
            ))}
          </ul>

          <div className="flex items-center gap-1">
            <a href="#early-access" onClick={close} className="btn-dark h-10 px-5 text-sm">
              Get early access
            </a>
            <button
              type="button"
              className="grid size-11 place-items-center md:hidden"
              aria-label={open ? "Close menu" : "Open menu"}
              aria-expanded={open}
              aria-controls="mobile-menu"
              onClick={() => setOpen(!open)}
            >
              {open ? <X size={24} /> : <Menu size={24} />}
            </button>
          </div>
        </nav>
      </header>

      {/* Kept outside <header>: its backdrop blur would otherwise trap this fixed panel inside the 64px bar. */}
      {open && (
        <div id="mobile-menu" className="fixed inset-x-0 bottom-0 top-[var(--nav-h)] z-30 flex flex-col overflow-y-auto bg-paper md:hidden">
          <ul className="wrap pt-6">
            {LINKS.map(([label, href]) => (
              <li key={href} className="border-b border-line">
                <a href={href} onClick={close} className="display block py-5 text-[2rem]">
                  {label}
                </a>
              </li>
            ))}
          </ul>
          <div className="wrap mt-auto pb-[max(2rem,env(safe-area-inset-bottom))] pt-10">
            <a href="#list-your-charger" onClick={close} className="btn-line w-full">
              List your charger
            </a>
            <a href="mailto:powerbunk.connect@gmail.com" className="mt-6 block text-center text-sm text-graphite">
              powerbunk.connect@gmail.com
            </a>
          </div>
        </div>
      )}
    </>
  );
}
