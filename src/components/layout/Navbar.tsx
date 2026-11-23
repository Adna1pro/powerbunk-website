"use client";

import React, { useState, useEffect, useRef } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ChevronDown, Menu, X, MapPin, Zap } from "lucide-react";

interface NavbarProps {
  onOpenEarlyAccess?: () => void;
  onOpenHostInterest?: () => void;
}

export const Navbar: React.FC<NavbarProps> = ({
  onOpenEarlyAccess,
  onOpenHostInterest,
}) => {
  const [isScrolled, setIsScrolled] = useState(false);
  const [featuresOpen, setFeaturesOpen] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [activeSection, setActiveSection] = useState("home");
  const dropdownRef = useRef<HTMLDivElement>(null);

  const pathname = usePathname();
  const router = useRouter();

  // Scroll detection for sticky navbar styling and active section tracking
  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);

      if (pathname === "/") {
        const sections = [
          { id: "home", el: document.getElementById("home") },
          { id: "features", el: document.getElementById("features") },
          { id: "find-a-charger", el: document.getElementById("find-a-charger") },
          { id: "why-powerbunk", el: document.getElementById("why-powerbunk") },
          { id: "become-a-host", el: document.getElementById("become-a-host") },
          { id: "powerbunk-app", el: document.getElementById("powerbunk-app") },
          { id: "about", el: document.getElementById("about") },
          { id: "faq", el: document.getElementById("faq") },
        ];

        const scrollY = window.scrollY + 140;
        for (let i = sections.length - 1; i >= 0; i--) {
          const s = sections[i];
          if (s.el && s.el.offsetTop <= scrollY) {
            setActiveSection(s.id);
            break;
          }
        }
      }
    };

    window.addEventListener("scroll", handleScroll, { passive: true });
    return () => window.removeEventListener("scroll", handleScroll);
  }, [pathname]);

  // Click outside listener for features dropdown
  useEffect(() => {
    const handleClickOutside = (e: MouseEvent) => {
      if (dropdownRef.current && !dropdownRef.current.contains(e.target as Node)) {
        setFeaturesOpen(false);
      }
    };
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  const scrollToSection = (id: string) => {
    setFeaturesOpen(false);
    setMobileMenuOpen(false);

    if (pathname !== "/") {
      router.push(`/#${id}`);
      return;
    }

    const el = document.getElementById(id);
    if (el) {
      const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      el.scrollIntoView({ behavior: prefersReducedMotion ? "auto" : "smooth" });
    }
  };

  const handleFeaturesClick = () => {
    scrollToSection("features");
  };

  return (
    <header
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-300 ${
        isScrolled
          ? "bg-white/95 backdrop-blur-md border-b border-gray-100/90 shadow-[0_4px_25px_rgba(16,20,63,0.06)] py-3"
          : "bg-white/90 backdrop-blur-sm border-b border-gray-100/60 py-3.5 sm:py-4"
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
            className="group flex items-center gap-2.5 focus:outline-hidden"
            aria-label="PowerBunk Home"
          >
            <div className="w-8 h-8 rounded-lg bg-gradient-to-tr from-[#FF7900] to-[#EC3299] flex items-center justify-center text-white shadow-xs">
              <Zap className="w-5 h-5 fill-white" />
            </div>
            <span className="text-2xl sm:text-[26px] font-extrabold font-heading tracking-tight text-[#10143F]">
              Power<span className="text-[#FF7900]">Bunk</span>
            </span>
          </Link>
        </div>

        {/* Desktop Navigation Links */}
        <nav className="hidden lg:flex items-center gap-1 font-sans text-[15px]">
          {/* Home */}
          <button
            type="button"
            onClick={() => scrollToSection("home")}
            className={`px-4 py-1.5 rounded-full font-semibold transition-colors ${
              activeSection === "home"
                ? "bg-[#FFF3E8] text-[#FF7900]"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
            }`}
          >
            Home
          </button>

          {/* Features with Dropdown */}
          <div className="relative" ref={dropdownRef}>
            <div className="inline-flex items-center rounded-full hover:bg-[#FFF3E8]/50 transition-colors">
              <button
                type="button"
                onClick={handleFeaturesClick}
                className={`pl-3.5 pr-1 py-1.5 font-medium transition-colors ${
                  activeSection === "features" || activeSection === "find-a-charger"
                    ? "text-[#FF7900] font-semibold"
                    : "text-gray-700 hover:text-[#10143F]"
                }`}
              >
                Features
              </button>
              <button
                type="button"
                onClick={() => setFeaturesOpen(!featuresOpen)}
                className="p-1.5 pr-2.5 text-gray-500 hover:text-[#10143F] focus:outline-hidden"
                aria-label="Toggle Features Menu"
                aria-expanded={featuresOpen}
              >
                <ChevronDown
                  className={`w-4 h-4 transition-transform duration-200 ${
                    featuresOpen ? "rotate-180 text-[#FF7900]" : ""
                  }`}
                />
              </button>
            </div>

            {/* Dropdown Menu - ONLY Find a Charger */}
            {featuresOpen && (
              <div
                className="absolute top-full left-0 mt-2 w-72 bg-white rounded-2xl shadow-2xl border border-gray-100 p-2 animate-in fade-in slide-in-from-top-2 duration-150 z-50"
              >
                <button
                  type="button"
                  onClick={() => scrollToSection("find-a-charger")}
                  className="w-full flex items-start gap-3 p-3 rounded-xl hover:bg-[#FFF3E8] transition text-left group"
                >
                  <div className="w-9 h-9 rounded-xl bg-[#FFF3E8] text-[#FF7900] flex items-center justify-center shrink-0 mt-0.5 group-hover:bg-[#FF7900] group-hover:text-white transition-colors shadow-2xs">
                    <MapPin className="w-4 h-4" />
                  </div>
                  <div>
                    <span className="block text-[15px] font-bold text-[#10143F] leading-snug">
                      Find a Charger
                    </span>
                    <span className="block text-[13px] text-gray-500 mt-0.5 leading-relaxed">
                      Find EV charging points near you.
                    </span>
                  </div>
                </button>
              </div>
            )}
          </div>

          {/* Why PowerBunk? */}
          <button
            type="button"
            onClick={() => scrollToSection("why-powerbunk")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${
              activeSection === "why-powerbunk"
                ? "text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
            }`}
          >
            Why PowerBunk?
          </button>

          {/* Become a Host (Smooth scrolls to #become-a-host) */}
          <button
            type="button"
            onClick={() => scrollToSection("become-a-host")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${
              activeSection === "become-a-host"
                ? "text-[#8522E8] font-semibold"
                : "text-gray-700 hover:text-[#8522E8] hover:bg-[#F8F2FF]/60"
            }`}
          >
            Become a Host
          </button>

          {/* About Us */}
          <button
            type="button"
            onClick={() => scrollToSection("about")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${
              activeSection === "about"
                ? "text-[#FF7900] font-semibold"
                : "text-gray-700 hover:text-[#10143F] hover:bg-[#FFF3E8]/50"
            }`}
          >
            About Us
          </button>

          {/* FAQ */}
          <button
            type="button"
            onClick={() => scrollToSection("faq")}
            className={`px-3.5 py-1.5 rounded-full font-medium transition-colors ${
              activeSection === "faq"
                ? "text-[#FF7900] font-semibold"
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

      {/* Mobile Drawer */}
      {mobileMenuOpen && (
        <div className="lg:hidden bg-white border-b border-gray-100 px-6 pt-5 pb-8 animate-in slide-in-from-top-4 duration-200 shadow-2xl max-h-[calc(100dvh-5rem)] overflow-y-auto overscroll-contain">
          <div className="flex flex-col space-y-2 font-sans text-left">
            <button
              type="button"
              onClick={() => scrollToSection("home")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
            >
              Home
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("features")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
            >
              Core Features
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("find-a-charger")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#FF7900] rounded-xl hover:bg-[#FFF3E8] pl-6 flex items-center gap-2"
            >
              <span>↳ Find a Charger</span>
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("why-powerbunk")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
            >
              Why PowerBunk?
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("become-a-host")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#8522E8] rounded-xl hover:bg-[#F8F2FF]"
            >
              Become a Host
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("powerbunk-app")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
            >
              PowerBunk App
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("about")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
            >
              About Us
            </button>

            <button
              type="button"
              onClick={() => scrollToSection("faq")}
              className="text-left py-2.5 px-3.5 text-base font-semibold text-[#10143F] rounded-xl hover:bg-[#FFF3E8]"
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
