"use client";

import React from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { MapPin, Mail, ArrowUpRight, Zap } from "lucide-react";
import { SITE_CONFIG } from "@/lib/constants";

interface FooterProps {
  onOpenEarlyAccess?: () => void;
  onOpenHostInterest?: () => void;
}

export const Footer: React.FC<FooterProps> = ({
  onOpenEarlyAccess,
}) => {
  const pathname = usePathname();
  const router = useRouter();

  const scrollTo = (id: string) => {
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

  return (
    <footer className="bg-[#10143F] text-white pt-16 pb-12 border-t border-white/10 font-sans">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-10 pb-12 border-b border-white/10">
          {/* Brand info (5 cols) */}
          <div className="md:col-span-5 space-y-4">
            <div className="flex items-center gap-2.5">
              <div className="w-8 h-8 rounded-lg bg-gradient-to-tr from-[#FF7900] to-[#EC3299] flex items-center justify-center text-white">
                <Zap className="w-5 h-5 fill-white" />
              </div>
              <span className="text-2xl sm:text-[28px] font-extrabold font-heading tracking-tight text-white">
                Power<span className="text-[#FF7900]">Bunk</span>
              </span>
            </div>

            <p className="text-base text-gray-300 font-normal leading-relaxed max-w-sm">
              Making EV charging easier through discovery and sharing.
            </p>

            <div className="flex items-center gap-2 text-sm text-[#FF7900]">
              <MapPin className="w-4 h-4 shrink-0" />
              <span>Initial Focus: Tamil Nadu, India</span>
            </div>
          </div>

          {/* Quick Links (4 cols) */}
          <div className="md:col-span-4 space-y-3">
            <h4 className="text-xs font-bold uppercase tracking-wider text-gray-400">
              Platform Navigation
            </h4>
            <div className="grid grid-cols-2 gap-2.5 text-sm text-gray-300">
              <button
                type="button"
                onClick={() => scrollTo("home")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Home
              </button>
              <button
                type="button"
                onClick={() => scrollTo("features")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Core Features
              </button>
              <button
                type="button"
                onClick={() => scrollTo("find-a-charger")}
                className="text-left hover:text-[#FF7900] transition py-1 text-[15px]"
              >
                Find a Charger
              </button>
              <button
                type="button"
                onClick={() => scrollTo("why-powerbunk")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Why PowerBunk?
              </button>
              <button
                type="button"
                onClick={() => scrollTo("become-a-host")}
                className="text-left hover:text-[#8522E8] transition py-1 text-[15px]"
              >
                Become a Host
              </button>
              <button
                type="button"
                onClick={() => scrollTo("powerbunk-app")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                PowerBunk App
              </button>
              <button
                type="button"
                onClick={() => scrollTo("about")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                About Us
              </button>
              <button
                type="button"
                onClick={() => scrollTo("faq")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                FAQ
              </button>
            </div>
          </div>

          {/* Additional Links & Contact (3 cols) */}
          <div className="md:col-span-3 space-y-3">
            <h4 className="text-xs font-bold uppercase tracking-wider text-gray-400">
              Direct Access
            </h4>
            <div className="space-y-2 text-sm text-gray-300">
              <div>
                <button
                  type="button"
                  onClick={() => onOpenEarlyAccess?.()}
                  className="inline-flex items-center gap-1.5 text-[#FF7900] hover:text-[#E56D00] font-semibold transition"
                >
                  <span>Get Early Access</span>
                  <ArrowUpRight className="w-4 h-4" />
                </button>
              </div>
              <div className="flex items-center gap-2 pt-1 text-xs text-gray-400">
                <Mail className="w-4 h-4 text-[#FF7900] shrink-0" />
                <a
                  href={`mailto:${SITE_CONFIG.email}`}
                  className="hover:text-white transition underline underline-offset-4"
                >
                  {SITE_CONFIG.email}
                </a>
              </div>
            </div>
          </div>
        </div>

        {/* Bottom bar */}
        <div className="pt-8 flex flex-col sm:flex-row items-center justify-between text-xs sm:text-sm text-gray-400 gap-4">
          <p>© {SITE_CONFIG.year} PowerBunk. All rights reserved.</p>

          <div className="flex items-center gap-6">
            <Link href="/privacy" className="hover:text-white transition">
              Privacy Policy
            </Link>
            <Link href="/terms" className="hover:text-white transition">
              Terms of Service
            </Link>
          </div>
        </div>
      </div>
    </footer>
  );
};
