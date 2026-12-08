"use client";

import React from "react";
import { MapPin, Zap, Navigation } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

export const FindChargerSection: React.FC = () => {
  return (
    <section
      id="find-charger"
      className="relative w-full min-h-[78svh] lg:min-h-[calc(100svh-var(--navbar-height,72px))] flex flex-col justify-between overflow-x-clip pt-4 sm:pt-6 bg-[#FFF8F2]"
    >
      {/* Background Graphic Image: Image 08 (Full-Width Immersive Composition) */}
      <div className="absolute inset-0 z-0 overflow-hidden">
        <img
          src="/images/find-charger/charger-discovery.jpg"
          alt="PowerBunk EV Charger Discovery"
          className="w-full h-full object-cover object-right lg:object-center-right"
        />
        {/* Unified white-to-transparent overlay on left matching Hero layout */}
        <div className="absolute inset-0 bg-gradient-to-r from-white via-white/95 to-white/40 sm:to-transparent pointer-events-none" />
      </div>

      {/* Global Shared Content Container (1280px matching Hero start position) */}
      <div className="relative z-10 max-w-[1280px] mx-auto px-6 sm:px-10 lg:px-16 w-full my-auto py-4 sm:py-6 lg:py-8">
        {/* Shared Left Text Column (560px max-width) */}
        <div className="max-w-[580px] text-left animate-in fade-in slide-in-from-left-4 duration-600">
          {/* Section Label */}
          <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs sm:text-[13px] font-bold tracking-[0.05em] uppercase text-[#EC3299] mb-3 sm:mb-4 shadow-xs">
            <MapPin className="w-3.5 h-3.5 text-[#FF7900]" />
            <span>FIND A CHARGER</span>
          </div>

          {/* Main Heading (Unified typography tokens) */}
          <h2 className="text-[clamp(2rem,3.4vw,3.35rem)] font-extrabold font-heading tracking-[-0.035em] leading-[1.12] mb-3 sm:mb-4 text-[#10143F]">
            Why Ten Charging Apps?{" "}
            <span className="text-[#FF7900] block mt-1">PowerBunk Is All You Need.</span>
          </h2>

          {/* Description */}
          <p className="text-[clamp(1rem,1.3vw,1.2rem)] font-normal text-[#64748B] leading-[1.55] mb-5 sm:mb-6 font-sans">
            Low battery? Your next charger is nearby.
          </p>

          {/* Three Steps (Responsive timeline row with equal spacing) */}
          <div className="flex items-start gap-1.5 sm:gap-4 max-w-lg mb-5 sm:mb-6">
            {/* Step 1: Search Nearby */}
            <div className="flex flex-col items-center text-center flex-1 group/step">
              <div className="w-11 h-11 sm:w-12 sm:h-12 rounded-full bg-white text-[#FF7900] shadow-md border border-gray-100 flex items-center justify-center mb-2 transition-transform group-hover/step:scale-105">
                <MapPin className="w-4 h-4 sm:w-5 sm:h-5" />
              </div>
              <span className="text-[11px] sm:text-[14px] font-bold text-[#10143F] leading-tight sm:leading-snug">
                Search Nearby
              </span>
            </div>

            {/* Connecting Line 1 */}
            <div className="w-3 sm:w-8 md:w-12 h-[2px] bg-gradient-to-r from-[#FF7900] to-[#EC3299] mt-5 sm:mt-6 shrink-0 opacity-60" />

            {/* Step 2: Check Availability */}
            <div className="flex flex-col items-center text-center flex-1 group/step">
              <div className="w-11 h-11 sm:w-12 sm:h-12 rounded-full bg-white text-[#EC3299] shadow-md border border-gray-100 flex items-center justify-center mb-2 transition-transform group-hover/step:scale-105">
                <Zap className="w-4 h-4 sm:w-5 sm:h-5 fill-[#EC3299]" />
              </div>
              <span className="text-[11px] sm:text-[14px] font-bold text-[#10143F] leading-tight sm:leading-snug">
                Check Availability
              </span>
            </div>

            {/* Connecting Line 2 */}
            <div className="w-3 sm:w-8 md:w-12 h-[2px] bg-gradient-to-r from-[#EC3299] to-[#8522E8] mt-5 sm:mt-6 shrink-0 opacity-60" />

            {/* Step 3: Navigate to Charger */}
            <div className="flex flex-col items-center text-center flex-1 group/step">
              <div className="w-11 h-11 sm:w-12 sm:h-12 rounded-full bg-white text-[#8522E8] shadow-md border border-gray-100 flex items-center justify-center mb-2 transition-transform group-hover/step:scale-105">
                <Navigation className="w-4 h-4 sm:w-5 sm:h-5" />
              </div>
              <span className="text-[11px] sm:text-[14px] font-bold text-[#10143F] leading-tight sm:leading-snug">
                Navigate to Charger
              </span>
            </div>
          </div>

          {/* Closing Tagline */}
          <div className="pt-1">
            <p className="text-xl sm:text-2xl font-extrabold font-heading tracking-tight leading-snug">
              <span className="text-[#10143F]">Stop searching. </span>
              <span className="text-[#FF7900]">Start charging.</span>
            </p>
          </div>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="z-20 mt-auto" />
    </section>
  );
};

