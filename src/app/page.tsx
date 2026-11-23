"use client";

import React, { useState } from "react";
import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";
import { Hero } from "@/components/sections/Hero";
import { CoreFeatures } from "@/components/sections/CoreFeatures";
import { FindChargerSection } from "@/components/sections/FindChargerSection";
import { WhyPowerBunk } from "@/components/sections/WhyPowerBunk";
import { BecomeHost } from "@/components/sections/BecomeHost";
import { PowerBunkApp } from "@/components/sections/PowerBunkApp";
import { AboutUs } from "@/components/sections/AboutUs";
import { FAQ } from "@/components/sections/FAQ";
import { EarlyAccessModal } from "@/components/modals/EarlyAccessModal";
import { HostInterestModal } from "@/components/modals/HostInterestModal";

export default function HomePage() {
  const [isEarlyAccessOpen, setIsEarlyAccessOpen] = useState(false);
  const [isHostInterestOpen, setIsHostInterestOpen] = useState(false);

  const scrollToFeatures = () => {
    const el = document.getElementById("features");
    if (el) {
      const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      el.scrollIntoView({ behavior: prefersReducedMotion ? "auto" : "smooth" });
    }
  };

  return (
    <div className="relative min-h-screen flex flex-col bg-white">
      {/* Sticky Clean Navbar */}
      <Navbar
        onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
        onOpenHostInterest={() => setIsHostInterestOpen(true)}
      />

      {/* Main Content: Exact Single-Page Sections in Required Order */}
      <main className="flex-1">
        {/* 1. Hero — #home */}
        <Hero onExploreFeatures={scrollToFeatures} />

        {/* 2. Core Features — #features */}
        <CoreFeatures />

        {/* 3. Find a Charger — #find-a-charger */}
        <FindChargerSection />

        {/* 4. Why PowerBunk? — #why-powerbunk */}
        <WhyPowerBunk />

        {/* 5. Become a Host — #become-a-host */}
        <BecomeHost
          onOpenHostInterest={() => setIsHostInterestOpen(true)}
        />

        {/* 6. Discover the PowerBunk App — #powerbunk-app */}
        <PowerBunkApp
          onOpenEarlyAccess={() => setIsEarlyAccessOpen(true)}
        />

        {/* 7. About Us — #about */}
        <AboutUs />

        {/* 8. FAQ — #faq */}
        <FAQ />
      </main>

      {/* 9. Footer */}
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
