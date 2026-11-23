"use client";

import React from "react";
import { ArrowRight } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

interface HeroProps {
  onExploreFeatures: () => void;
}

export const Hero: React.FC<HeroProps> = ({ onExploreFeatures }) => {
  return (
    <section
      id="home"
      className="relative w-full min-h-[85vh] lg:min-h-[88vh] flex flex-col justify-between overflow-hidden pt-28 bg-[#FFF8F2] scroll-mt-24"
    >
      {/* Background Graphic Image (IMAGE 01: /images/hero/hero-bg.jpg) */}
      <div className="absolute inset-0 z-0">
        <img
          src="/images/hero/hero-bg.jpg"
          alt="PowerBunk EV Charging"
          className="w-full h-full object-cover object-right lg:object-center-right"
        />
        {/* Unified white-to-transparent overlay on left for high typography contrast */}
        <div className="absolute inset-0 bg-gradient-to-r from-white via-white/95 to-white/40 sm:to-transparent pointer-events-none" />
      </div>

      {/* Global Shared Content Container (1280px) */}
      <div className="relative z-10 max-w-[1280px] mx-auto px-6 sm:px-10 lg:px-16 w-full my-auto py-12 lg:py-16">
        {/* Shared Left Text Column (560px max-width) */}
        <div className="max-w-[560px] text-left animate-in fade-in slide-in-from-left-4 duration-600">
          {/* Main Heading (Unified typography tokens) */}
          <h1 className="text-[clamp(2.75rem,4.5vw,4.25rem)] font-extrabold font-heading tracking-[-0.035em] leading-[1.08] mb-6 sm:mb-7">
            <span className="text-[#10143F] block">EV Charging Made Easy.</span>
            <span className="text-[#FF7900] block mt-1">Share Your Charger.</span>
            <span className="text-[#EC3299] block mt-0.5">Earn Money.</span>
          </h1>

          {/* Description */}
          <p className="text-[clamp(1.05rem,1.35vw,1.25rem)] font-normal text-[#64748B] leading-[1.6] mb-8 sm:mb-9 font-sans">
            A reliable EV charging aggregator app to find chargers in one place.
          </p>

          {/* Primary CTA Button */}
          <div>
            <button
              type="button"
              onClick={onExploreFeatures}
              className="inline-flex items-center justify-center gap-3 px-8 sm:px-9 py-4 rounded-full bg-[#FF7900] text-white text-[17px] sm:text-[18px] font-bold hover:bg-[#E56D00] active:scale-95 transition-all shadow-xl shadow-[#FF7900]/25 group"
            >
              <span>Explore Features</span>
              <ArrowRight className="w-5 h-5 transition-transform group-hover:translate-x-1" />
            </button>
          </div>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="z-20 mt-auto" />
    </section>
  );
};
