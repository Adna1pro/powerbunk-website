"use client";

import React, { useState, useEffect } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { Menu, X } from "lucide-react";
import { getNavbarHeight, scrollToSection as scrollToTarget } from "@/lib/scroll";

interface NavbarProps {
  onOpenEarlyAccess?: () => void;
}

export const Navbar: React.FC<NavbarProps> = ({
  onOpenEarlyAccess,
}) => {
  const [isScrolled, setIsScrolled] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [activeSection, setActiveSection] = useState("home");

  const pathname = usePathname();
  const router = useRouter();

  // Keep --navbar-height CSS variable synced with live sticky bar height
  useEffect(() => {
    const syncNavbarHeight = () => {
      const height = getNavbarHeight();
      document.documentElement.style.setProperty("--navbar-height", `${height}px`);
    };

    syncNavbarHeight();
    const navBar = document.getElementById("site-navbar-bar");
    let observer: ResizeObserver | undefined;
    if (navBar && typeof ResizeObserver !== "undefined") {
      observer = new ResizeObserver(syncNavbarHeight);
      observer.observe(navBar);
    }
    window.addEventListener("resize", syncNavbarHeight, { passive: true });
    return () => {
      observer?.disconnect();
      window.removeEventListener("resize", syncNavbarHeight);
    };
  }, []);

  // Scroll detection for sticky navbar styling and active section tracking
  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);

      if (pathname === "/") {
        const sections = [
          { id: "home", el: document.getElementById("home") },
          { id: "find-charger", el: document.getElementById("find-charger") },
          { id: "become-host", el: document.getElementById("become-host") },
          { id: "why-powerbunk", el: document.getElementById("why-powerbunk") },
          { id: "about-us", el: document.getElementById("about-us") },
          { id: "faq", el: document.getElementById("faq") },
        ];

        const scrollY = window.scrollY + getNavbarHeight() + 24;
        for (let i = sections.length - 1; i >= 0; i--) {
          const s = sections[i];
          if (s.el && s.el.offsetTop <= scrollY) {
            setActiveSection(s.id);
            break;
          }
        }
      }
    };

    handleScroll();
    window.addEventListener("scroll", handleScroll, { passive: true });
    return () => window.removeEventListener("scroll", handleScroll);
  }, [pathname]);

  const scrollToSection = (id: string) => {
    setMobileMenuOpen(false);

    if (pathname !== "/") {
      router.push(`/#${id}`);
      return;
    }

    scrollToTarget(id);
  };

  return (
    <header className="fixed top-0 left-0 right-0 z-50">
      <div
        id="site-navbar-bar"
        className={`transition-all duration-300 ${isScrolled
            ? "bg-white/95 backdrop-blur-md border-b border-gray-100/90 shadow-[0_4px_25px_rgba(16,20,63,0.06)] py-2.5 sm:py-3"
            : "bg-white/90 backdrop-blur-sm border-b border-gray-100/60 py-3 sm:py-3.5"
          }`}
      >
        <div className="max-w-7xl mx-auto px-6 sm:px-8 flex items-center justify-between">
        {/* Brand Logo */}
        <div className="flex items-center">
          <Link
            href="/"
            onClick={(e) => {
              if (pathname === "/") {
                e.preventDefault();
                scrollToSection("home");
              }
            }}
            className="group flex items-center focus:outline-hidden py-1 select-none"
            aria-label="PowerBunk Home"
          >
            <img
              src="/logo/pb-mark.png"
              alt="PowerBunk Icon"
              className="h-8 sm:h-9 md:h-10 w-auto object-contain transition-transform duration-200 group-hover:scale-105 shrink-0"
            />
            <img
              src="/logo/pb-brand.png"
              alt="PowerBunk"
              className="h-7 sm:h-8 md:h-9 w-auto object-contain transition-transform duration-200 group-hover:opacity-95 shrink-0 -ml-1 sm:-ml-1.5"
            />
          </Link>
        </div>

        {/* Desktop Navigation Links — Exactly 6 ordered links */}
        <nav className="hidden lg:flex items-center gap-1 font-sans text-[15px]">
          {/* 1. Home */}
          <button
            type="button"
            onClick={() => scrollToSection("home")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "home"
                ? "bg-[#FFF3E8] text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
              }`}
          >
            Home
          </button>

          {/* 2. Find a Charger */}
          <button
            type="button"
            onClick={() => scrollToSection("find-charger")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "find-charger"
                ? "bg-[#FFF3E8] text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
              }`}
          >
            Find a Charger
          </button>

          {/* 3. Become a Host */}
          <button
            type="button"
            onClick={() => scrollToSection("become-host")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "become-host"
                ? "bg-[#F8F2FF] text-[#8522E8] font-semibold"
                : "text-gray-700 hover:text-[#8522E8] hover:bg-[#F8F2FF]/60"
              }`}
          >
            Become a Host
          </button>

          {/* 4. Why PowerBunk? */}
          <button
            type="button"
            onClick={() => scrollToSection("why-powerbunk")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "why-powerbunk"
                ? "bg-[#FFF3E8] text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
              }`}
          >
            Why PowerBunk?
          </button>

          {/* 5. About Us */}
          <button
            type="button"
            onClick={() => scrollToSection("about-us")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "about-us"
                ? "bg-[#FFF3E8] text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
              }`}
          >
            About Us
          </button>

          {/* 6. FAQ */}
          <button
            type="button"
            onClick={() => scrollToSection("faq")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${activeSection === "faq"
                ? "bg-[#FFF3E8] text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
              }`}
          >
            FAQ
          </button>
        </nav>

        {/* Right CTA: Get Early Access */}
        <div className="hidden lg:flex items-center">
          <button
            type="button"
            onClick={() => onOpenEarlyAccess?.()}
            className="inline-flex items-center justify-center px-6 py-2.5 rounded-full bg-[#FF7900] text-white text-[15px] font-semibold hover:bg-[#E56D00] transition active:scale-95 shadow-md shadow-[#FF7900]/25"
          >
            Get Early Access
          </button>
        </div>

        {/* Mobile Hamburger Button */}
        <div className="flex items-center gap-3 lg:hidden">
          <button
            type="button"
            onClick={() => onOpenEarlyAccess?.()}
            className="px-4 py-2 bg-[#FF7900] text-white text-xs font-semibold rounded-full shadow-sm"
          >
            Early Access
          </button>

          <button
            type="button"
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="w-10 h-10 rounded-full bg-gray-50 flex items-center justify-center text-[#10143F] hover:bg-gray-100 transition"
            aria-label="Toggle Navigation Menu"
          >
            {mobileMenuOpen ? <X className="w-5 h-5" /> : <Menu className="w-5 h-5" />}
          </button>
        </div>
        </div>
      </div>

      {/* Mobile Drawer */}
      {mobileMenuOpen && (
        <div className="lg:hidden bg-white border-b border-gray-100 px-6 pt-5 pb-8 animate-in slide-in-from-top-4 duration-200 shadow-2xl max-h-[calc(100dvh-5rem)] overflow-y-auto overscroll-contain">
          <div className="flex flex-col space-y-2 font-sans text-left">
            <button
              type="button"
              onClick={() => scrollToSection("home")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "home" ? "bg-[#FFF3E8] text-[#FF7900]" : "text-[#10143F] hover:bg-[#FFF3E8]"
                }`}
            >
              Home
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("find-charger")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "find-charger" ? "bg-[#FFF3E8] text-[#FF7900]" : "text-[#10143F] hover:bg-[#FFF3E8]"
                }`}
            >
              Find a Charger
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("become-host")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "become-host" ? "bg-[#F8F2FF] text-[#8522E8]" : "text-[#10143F] hover:bg-[#F8F2FF]"
                }`}
            >
              Become a Host
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("why-powerbunk")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "why-powerbunk" ? "bg-[#FFF3E8] text-[#FF7900]" : "text-[#10143F] hover:bg-[#FFF3E8]"
                }`}
            >
              Why PowerBunk?
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("about-us")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "about-us" ? "bg-[#FFF3E8] text-[#FF7900]" : "text-[#10143F] hover:bg-[#FFF3E8]"
                }`}
            >
              About Us
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("faq")}
              className={`text-left py-2.5 px-3.5 text-base font-semibold rounded-xl ${activeSection === "faq" ? "bg-[#FFF3E8] text-[#FF7900]" : "text-[#10143F] hover:bg-[#FFF3E8]"
                }`}
            >
              FAQ
            </button>

            <div className="pt-4 border-t border-gray-100">
              <button
                type="button"
                onClick={() => {
                  setMobileMenuOpen(false);
                  onOpenEarlyAccess?.();
                }}
                className="w-full py-3.5 rounded-full bg-[#FF7900] text-white font-semibold text-base text-center shadow-md shadow-[#FF7900]/25"
              >
                Get Early Access
              </button>
            </div>
          </div>
        </div>
      )}
    </header>
  );
};

