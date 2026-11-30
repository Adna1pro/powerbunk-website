"use client";

import React, { useState } from "react";
import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { Hero } from "@/components/sections/Hero";
import { FindChargerSection } from "@/components/sections/FindChargerSection";
import { BecomeHost } from "@/components/sections/BecomeHost";
import { WhyPowerBunk } from "@/components/sections/WhyPowerBunk";
import { AboutUs } from "@/components/sections/AboutUs";
import { FAQ } from "@/components/sections/FAQ";
import { EarlyAccessModal } from "@/components/modals/EarlyAccessModal";
import { HostInterestModal } from "@/components/modals/HostInterestModal";

export default function HomePage() {
  const [isEarlyAccessOpen, setIsEarlyAccessOpen] = useState(false);
  const [isHostInterestOpen, setIsHostInterestOpen] = useState(false);

  const scrollToSection = (id: string) => {
    const el = document.getElementById(id);
    if (el) {
      const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      const rect = el.getBoundingClientRect();
      const navbarOffset = id === "become-host-cta" ? 110 : 80;
      const targetY = Math.max(0, window.scrollY + rect.top - navbarOffset);

      window.scrollTo({
        top: targetY,
        behavior: prefersReducedMotion ? "auto" : "smooth",
      });
    }
  };

  return (
    <div className="relative min-h-screen flex flex-col bg-white">
      {/* Sticky Clean Navbar */}
      <Navbar
        onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
      />

      {/* Main Content: Exact 7 Sections in Required Order */}
      <main className="flex-1">
        {/* 1. Hero — #home */}
        <Hero
          onExploreChargers={() => scrollToSection("find-charger")}
          onBecomeHost={() => scrollToSection("become-host-cta")}
        />

        {/* 2. Find a Charger — #find-charger */}
        <FindChargerSection />

        {/* 3. Become a Host — #become-host */}
        <BecomeHost
          onOpenHostInterest={() => setIsHostInterestOpen(true)}
        />

        {/* 4. Why PowerBunk? — #why-powerbunk */}
        <WhyPowerBunk />

        {/* 5. About Us — #about-us */}
        <AboutUs />

        {/* 6. FAQ — #faq */}
        <FAQ />
      </main>

      {/* 7. Footer */}
      <Footer
        onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
        onOpenHostInterest={() => setIsHostInterestOpen(true)}
      />

      {/* Interactive Popups */}
      <EarlyAccessModal
        isOpen={isEarlyAccessOpen}
        onClose={() => setIsEarlyAccessOpen(false)}
      />
      <HostInterestModal
        isOpen={isHostInterestOpen}
        onClose={() => setIsHostInterestOpen(false)}
      />
    </div>
  );
}

