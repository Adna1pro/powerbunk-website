"use client";

import React from "react";
import { ArrowRight } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

interface HeroProps {
  onExploreChargers: () => void;
  onBecomeHost: () => void;
}

export const Hero: React.FC<HeroProps> = ({
  onExploreChargers,
  onBecomeHost,
}) => {
  return (
    <section
      id="home"
      className="relative w-full min-h-[82svh] lg:min-h-[88svh] flex flex-col justify-between overflow-x-clip pt-[74px] sm:pt-[82px] bg-[#FFF8F2]"
    >
      {/* Background Graphic Image (IMAGE 01: /images/hero/hero-bg.jpg) */}
      <div className="absolute inset-0 z-0 overflow-hidden">
        <img
          src="/images/hero/hero-bg.jpg"
          alt="PowerBunk EV Charging"
          className="w-full h-full object-cover object-right lg:object-center-right"
        />
        {/* Unified white-to-transparent overlay on left for high typography contrast */}
        <div className="absolute inset-0 bg-gradient-to-r from-white via-white/95 to-white/40 sm:to-transparent pointer-events-none" />
      </div>

      {/* Global Shared Content Container (1280px) */}
      <div className="relative z-10 max-w-[1280px] mx-auto px-6 sm:px-10 lg:px-16 w-full my-auto py-5 sm:py-8 lg:py-10">
        {/* Shared Left Text Column (560px max-width) */}
        <div className="max-w-[580px] text-left animate-in fade-in slide-in-from-left-4 duration-600">
          {/* Regional Positioning Badge */}
          <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-[0.05em] uppercase text-[#EC3299] mb-3 sm:mb-4 shadow-xs">
            <span className="w-2 h-2 rounded-full bg-[#FF7900] animate-pulse" />
            <span>Tamil Nadu&apos;s EV charging app.</span>
          </div>

          {/* Primary Heading */}
          <h1 className="text-[clamp(2.2rem,4vw,3.95rem)] font-extrabold font-heading tracking-[-0.035em] leading-[1.08] mb-2.5 sm:mb-3 text-[#10143F]">
            Need a charger? Find one.
          </h1>

          {/* Secondary Heading */}
          <h2 className="text-[clamp(1.5rem,2.6vw,2.35rem)] font-bold font-heading tracking-tight leading-[1.15] mb-4 text-[#FF7900]">
            Got a charger? Share it. Earn.
          </h2>

          {/* Description */}
          <p className="text-[clamp(1rem,1.3vw,1.2rem)] font-normal text-[#64748B] leading-[1.55] mb-2.5 font-sans">
            Find the right place to charge your EV, or let others charge at yours.
          </p>

          {/* Brand Statement */}
          <p className="text-[clamp(1.1rem,1.4vw,1.3rem)] font-extrabold font-heading text-[#FF7900] mb-6 sm:mb-7 font-sans">
            That&apos;s PowerBunk.
          </p>

          {/* Dual CTA Buttons: Orange for Explore Chargers, Purple for Become a Host */}
          <div className="flex flex-col sm:flex-row items-stretch sm:items-center gap-3 sm:gap-4 pt-1 w-full max-w-md sm:max-w-none">
            <button
              type="button"
              onClick={onExploreChargers}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-3 px-7 sm:px-9 py-3.5 sm:py-4 rounded-full bg-[#FF7900] text-white text-[16px] sm:text-[18px] font-bold hover:bg-[#E56D00] active:scale-95 transition-all shadow-xl shadow-[#FF7900]/25 group"
            >
              <span>Explore Chargers</span>
              <ArrowRight className="w-5 h-5 transition-transform group-hover:translate-x-1" />
            </button>

            <button
              type="button"
              onClick={onBecomeHost}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-3 px-7 sm:px-9 py-3.5 sm:py-4 rounded-full bg-[#8522E8] text-white text-[16px] sm:text-[18px] font-bold hover:bg-[#741BD0] active:scale-95 transition-all shadow-xl shadow-[#8522E8]/25 group"
            >
              <span>Explore Host</span>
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

