"use client";

import React from "react";
import { ArrowRight, Zap } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

interface BecomeHostProps {
  onOpenHostInterest: () => void;
}

export const BecomeHost: React.FC<BecomeHostProps> = ({
  onOpenHostInterest,
}) => {
  return (
    <section
      id="become-host"
      className="relative w-full min-h-[78svh] lg:min-h-[calc(100svh-var(--navbar-height,72px))] flex flex-col justify-between overflow-x-clip pt-4 sm:pt-6 bg-[#FFF8F2]"
    >
      {/* Background Graphic Image: Image 09 (Full-Width Immersive Composition) */}
      <div className="absolute inset-0 z-0 overflow-hidden">
        <img
          src="/images/hosting/hosting-banner.jpg"
          alt="PowerBunk Host Community"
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
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>BECOME A HOST</span>
          </div>

          {/* Main Heading (Unified typography tokens) */}
          <h2 className="text-[clamp(2rem,3.4vw,3.35rem)] font-extrabold font-heading tracking-[-0.035em] leading-[1.12] mb-3 sm:mb-4 text-[#10143F]">
            Airbnb for EV charging.{" "}
            <span className="text-[#FF7900] block mt-1">Yes, your charger can earn too.</span>
          </h2>

          {/* Description */}
          <p className="text-[clamp(1rem,1.3vw,1.2rem)] font-normal text-[#64748B] leading-[1.55] mb-4 sm:mb-5 font-sans">
            Have a charger at your home or business? List it on PowerBunk and let EV drivers find and book a place to charge.
          </p>

          {/* Supporting Statement */}
          <div className="bg-[#FFF3E8]/80 border-l-4 border-[#FF7900] p-3.5 sm:p-4 rounded-r-2xl mb-5 sm:mb-6">
            <p className="text-base sm:text-[17px] font-semibold text-[#10143F] leading-snug">
              You have the charger. We&apos;ll connect you with people who need it.
            </p>
          </div>

          {/* Primary CTA: Opens Host Interest Popup */}
          <div id="become-host-cta">
            <button
              id="become-host-btn"
              type="button"
              onClick={onOpenHostInterest}
              className="w-full sm:w-auto inline-flex items-center justify-center gap-3 px-8 sm:px-9 py-3.5 sm:py-4 rounded-full bg-[#8522E8] text-white text-[16px] sm:text-[18px] font-bold hover:bg-[#741BD0] active:scale-95 transition-all shadow-xl shadow-[#8522E8]/25 group"
            >
              <span>Become a Host</span>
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

