"use client";

import React from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { Mail, MapPin } from "lucide-react";

export const Footer: React.FC = () => {
  const pathname = usePathname();
  const router = useRouter();

  const scrollTo = (id: string) => {
    if (pathname !== "/") {
      router.push(`/#${id}`);
      return;
    }
    const el = document.getElementById(id);
    if (el) {
      el.scrollIntoView({ behavior: "smooth" });
    }
  };

  return (
    <footer className="bg-[#0B1F44] text-white pt-16 pb-12 border-t border-gray-800">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 md:grid-cols-12 gap-10 pb-12 border-b border-white/10">
          {/* Brand info */}
          <div className="md:col-span-5 space-y-4">
            <div className="flex items-center gap-3">
              <img
                src="/images/pb-mark.png"
                alt="PowerBunk Logo"
                className="h-10 sm:h-11 w-auto object-contain"
              />
              <span className="text-2xl sm:text-[26px] font-bold font-heading tracking-tight text-white">
                Power<span className="text-[#0066FF]">Bunk</span>
              </span>
            </div>

            <p className="text-base text-gray-300 font-medium font-sans">
              Your next charge is closer than you think.
            </p>

            <div className="flex items-center gap-2 text-sm text-gray-400 font-sans">
              <MapPin className="w-4 h-4 text-[#10B981]" />
              <span>Initial Launch: Tamil Nadu, India</span>
            </div>
          </div>

          {/* Quick Links: Home, Find a Charger, Become a Host, About Us, FAQ */}
          <div className="md:col-span-4 space-y-3 font-sans">
            <h4 className="text-xs font-bold uppercase tracking-wider text-gray-400">
              Platform Navigation
            </h4>
            <div className="grid grid-cols-2 gap-2.5 text-sm text-gray-300">
              <button
                onClick={() => scrollTo("home")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Home
              </button>
              <button
                onClick={() => scrollTo("find-charger")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Find a Charger
              </button>
              <button
                onClick={() => scrollTo("host")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                Become a Host
              </button>
              <button
                onClick={() => scrollTo("about")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                About Us
              </button>
              <button
                onClick={() => scrollTo("faq")}
                className="text-left hover:text-white transition py-1 text-[15px]"
              >
                FAQ
              </button>
            </div>
          </div>

          {/* Contact info */}
          <div className="md:col-span-3 space-y-3 font-sans">
            <h4 className="text-xs font-bold uppercase tracking-wider text-gray-400">
              Direct Contact
            </h4>
            <div className="flex items-center gap-2.5 text-sm text-gray-300">
              <Mail className="w-4 h-4 text-[#0066FF] shrink-0" />
              <a
                href="mailto:powerbunk@gmail.com"
                className="hover:text-white transition underline underline-offset-4 text-[15px]"
              >
                powerbunk@gmail.com
              </a>
            </div>
          </div>
        </div>

        {/* Bottom bar */}
        <div className="pt-8 flex flex-col sm:flex-row items-center justify-between text-xs sm:text-sm text-gray-400 gap-4 font-sans">
          <p>© 2026 PowerBunk. All rights reserved.</p>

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
