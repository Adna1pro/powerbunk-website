"use client";

import React, { useState, useEffect, useRef } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ChevronDown, Menu, X, MapPin } from "lucide-react";

export const Navbar: React.FC = () => {
  const [isScrolled, setIsScrolled] = useState(false);
  const [featuresOpen, setFeaturesOpen] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [mobileFeaturesOpen, setMobileFeaturesOpen] = useState(false);
  const [activeSection, setActiveSection] = useState("home");
  const dropdownRef = useRef<HTMLDivElement>(null);

  const pathname = usePathname();
  const router = useRouter();

  const hostAppUrl = process.env.NEXT_PUBLIC_HOST_APP_URL;

  // Scroll detection for sticky header styling and active section highlights
  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);

      if (pathname === "/") {
        const sections = [
          { id: "home", el: document.getElementById("home") },
          { id: "features", el: document.getElementById("features") },
          { id: "find-charger", el: document.getElementById("find-charger") },
          { id: "app-experience", el: document.getElementById("app-experience") },
          { id: "host", el: document.getElementById("host") },
          { id: "about", el: document.getElementById("about") },
          { id: "faq", el: document.getElementById("faq") },
        ];

        const scrollPos = window.scrollY + 200;
        for (let i = sections.length - 1; i >= 0; i--) {
          const sec = sections[i];
          if (sec.el && sec.el.offsetTop <= scrollPos) {
            setActiveSection(sec.id);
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
      el.scrollIntoView({ behavior: "smooth" });
    }
  };

  const handleTopLevelHostClick = () => {
    setFeaturesOpen(false);
    setMobileMenuOpen(false);

    if (hostAppUrl && hostAppUrl.trim()) {
      window.location.href = hostAppUrl;
    } else {
      scrollToSection("host");
    }
  };

  const isFeaturesActive =
    activeSection === "features" ||
    activeSection === "find-charger" ||
    activeSection === "app-experience";

  return (
    <header
      className={`fixed top-0 left-0 right-0 z-40 transition-all duration-300 ${
        isScrolled
          ? "bg-white/95 backdrop-blur-md border-b border-gray-100 shadow-[0_4px_25px_rgba(0,0,0,0.04)] py-4"
          : "bg-white/85 backdrop-blur-sm border-b border-gray-100/70 py-4 sm:py-5"
      }`}
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8 flex items-center justify-between">
        {/* Brand Logo & Wordmark */}
        <div className="flex items-center">
          <Link
            href="/"
            onClick={(e) => {
              if (pathname === "/") {
                e.preventDefault();
                scrollToSection("home");
              }
            }}
            className="group flex items-center gap-3 focus:outline-none"
            aria-label="PowerBunk Home"
          >
            <img
              src="/images/pb-mark.png"
              alt="PowerBunk Logo"
              className="h-10 sm:h-11 w-auto object-contain transition-transform group-hover:scale-105"
            />
            <span className="text-2xl sm:text-[26px] font-bold font-heading tracking-tight text-[#0B1F44]">
              Power<span className="text-[#0066FF]">Bunk</span>
            </span>
          </Link>
        </div>

        {/* Desktop Navigation: 17–18px font size as specified */}
        <nav className="hidden lg:flex items-center gap-2 font-sans">
          {/* Home */}
          <button
            onClick={() => scrollToSection("home")}
            className={`px-4 py-2 text-[17px] font-medium rounded-full transition-colors ${
              activeSection === "home"
                ? "text-[#0066FF] bg-blue-50/80 font-semibold"
                : "text-gray-700 hover:text-[#0B1F44] hover:bg-gray-50"
            }`}
          >
            Home
          </button>

          {/* Features Dropdown - Contains ONLY "Find a Charger" */}
          <div className="relative" ref={dropdownRef}>
            <button
              onClick={() => setFeaturesOpen(!featuresOpen)}
              onMouseEnter={() => setFeaturesOpen(true)}
              className={`flex items-center gap-2 px-4 py-2 text-[17px] font-medium rounded-full transition-colors ${
                isFeaturesActive
                  ? "text-[#0066FF] bg-blue-50/80 font-semibold"
                  : "text-gray-700 hover:text-[#0B1F44] hover:bg-gray-50"
              }`}
            >
              <span>Features</span>
              <ChevronDown
                className={`w-4 h-4 transition-transform duration-200 ${
                  featuresOpen ? "rotate-180" : ""
                }`}
              />
            </button>

            {/* Dropdown Menu: STRICTLY ONLY "Find a Charger" with 17-18px title, 15-16px desc */}
            {featuresOpen && (
              <div
                onMouseLeave={() => setFeaturesOpen(false)}
                className="absolute top-full left-0 mt-2.5 w-80 bg-white rounded-2xl shadow-2xl border border-gray-100 p-3 animate-in fade-in slide-in-from-top-2 duration-150 z-50"
              >
                <button
                  onClick={() => scrollToSection("find-charger")}
                  className="w-full flex items-start gap-3.5 p-3 rounded-xl hover:bg-[#F1F5FF] transition text-left group"
                >
                  <div className="w-10 h-10 rounded-xl bg-blue-50 text-[#0066FF] flex items-center justify-center shrink-0 mt-0.5 group-hover:bg-[#0066FF] group-hover:text-white transition-colors shadow-2xs">
                    <MapPin className="w-5 h-5" />
                  </div>
                  <div>
                    <span className="block text-[17px] font-bold text-[#0B1F44] leading-snug">
                      Find a Charger
                    </span>
                    <span className="block text-[15px] text-gray-500 mt-0.5 leading-relaxed">
                      Discover charging stops near you
                    </span>
                  </div>
                </button>
              </div>
            )}
          </div>

          {/* Top-Level Become a Host */}
          <button
            onClick={handleTopLevelHostClick}
            className={`px-4 py-2 text-[17px] font-medium rounded-full transition-colors ${
              activeSection === "host"
                ? "text-[#0066FF] bg-blue-50/80 font-semibold"
                : "text-gray-700 hover:text-[#0B1F44] hover:bg-gray-50"
            }`}
          >
            Become a Host
          </button>

          {/* About Us */}
          <button
            onClick={() => scrollToSection("about")}
            className={`px-4 py-2 text-[17px] font-medium rounded-full transition-colors ${
              activeSection === "about"
                ? "text-[#0066FF] bg-blue-50/80 font-semibold"
                : "text-gray-700 hover:text-[#0B1F44] hover:bg-gray-50"
            }`}
          >
            About Us
          </button>

          {/* FAQ */}
          <button
            onClick={() => scrollToSection("faq")}
            className={`px-4 py-2 text-[17px] font-medium rounded-full transition-colors ${
              activeSection === "faq"
                ? "text-[#0066FF] bg-blue-50/80 font-semibold"
                : "text-gray-700 hover:text-[#0B1F44] hover:bg-gray-50"
            }`}
          >
            FAQ
          </button>
        </nav>

        {/* Mobile Menu Button */}
        <div className="flex items-center gap-3 lg:hidden">
          <button
            onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
            className="w-11 h-11 rounded-full bg-gray-50 flex items-center justify-center text-[#0B1F44] hover:bg-gray-100 transition"
            aria-label="Toggle Navigation Menu"
          >
            {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
          </button>
        </div>
      </div>

      {/* Mobile Menu Drawer */}
      {mobileMenuOpen && (
        <div className="lg:hidden bg-white border-b border-gray-100 px-6 py-6 animate-in slide-in-from-top-4 duration-200 shadow-xl max-h-[85vh] overflow-y-auto">
          <div className="flex flex-col space-y-2.5 font-sans">
            <button
              onClick={() => scrollToSection("home")}
              className="text-left py-3 px-4 text-lg font-semibold text-[#0B1F44] rounded-xl hover:bg-[#F1F5FF]"
            >
              Home
            </button>

            {/* Mobile Features Collapsible - ONLY "Find a Charger" */}
            <div className="py-2.5 px-3.5 bg-[#F1F5FF] rounded-2xl space-y-1.5">
              <button
                onClick={() => setMobileFeaturesOpen(!mobileFeaturesOpen)}
                className="w-full flex items-center justify-between text-xs font-bold uppercase tracking-wider text-gray-500 py-1 px-1"
              >
                <span>Features</span>
                <ChevronDown
                  className={`w-4 h-4 transition-transform ${
                    mobileFeaturesOpen ? "rotate-180" : ""
                  }`}
                />
              </button>

              <div className="space-y-1 pt-1">
                <button
                  onClick={() => scrollToSection("find-charger")}
                  className="w-full text-left py-2.5 px-3 rounded-xl hover:bg-white flex items-center justify-between group"
                >
                  <div className="flex items-center gap-2.5">
                    <MapPin className="w-4 h-4 text-[#0066FF]" />
                    <div>
                      <span className="block text-base font-semibold text-[#0B1F44]">
                        Find a Charger
                      </span>
                      <span className="block text-xs text-gray-500">
                        Discover charging stops near you
                      </span>
                    </div>
                  </div>
                </button>
              </div>
            </div>

            <button
              onClick={handleTopLevelHostClick}
              className="text-left py-3 px-4 text-lg font-semibold text-[#0B1F44] rounded-xl hover:bg-[#F1F5FF]"
            >
              Become a Host
            </button>

            <button
              onClick={() => scrollToSection("about")}
              className="text-left py-3 px-4 text-lg font-semibold text-[#0B1F44] rounded-xl hover:bg-[#F1F5FF]"
            >
              About Us
            </button>

            <button
              onClick={() => scrollToSection("faq")}
              className="text-left py-3 px-4 text-lg font-semibold text-[#0B1F44] rounded-xl hover:bg-[#F1F5FF]"
            >
              FAQ
            </button>
          </div>
        </div>
      )}
    </header>
  );
};
