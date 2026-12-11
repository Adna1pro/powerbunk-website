"use client";

import { useEffect, useState } from "react";
import { Menu, X } from "lucide-react";

const LINKS = [
  ["Drivers", "/#find-a-charger"],
  ["Hosts", "/#become-a-host"],
  ["FAQ", "/#faq"],
  ["Team", "/#team"],
] as const;

export function Navbar() {
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  useEffect(() => {
    document.documentElement.style.overflow = open ? "hidden" : "";
  }, [open]);

  return (
    <header
      className={`fixed inset-x-0 top-0 z-40 h-[var(--nav-h)] bg-paper/80 backdrop-blur-xl backdrop-saturate-150 transition-shadow duration-300 ${
        scrolled || open ? "shadow-[0_1px_0_#E3E3E3]" : ""
      }`}
    >
      <nav aria-label="Main" className="wrap flex h-full items-center justify-between gap-4">
        <a href="/" aria-label="PowerBunk home" onClick={() => setOpen(false)}>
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
          <a href="#early-access" className="btn-dark h-10 px-5 text-sm">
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

      {open && (
        <div id="mobile-menu" className="fixed inset-x-0 bottom-0 top-[var(--nav-h)] bg-paper md:hidden">
          <ul className="wrap pt-8">
            {LINKS.map(([label, href]) => (
              <li key={href}>
                <a href={href} onClick={() => setOpen(false)} className="display block py-3 text-[2.75rem]">
                  {label}
                </a>
              </li>
            ))}
          </ul>
        </div>
      )}
    </header>
  );
}
