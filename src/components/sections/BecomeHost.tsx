"use client";

import React from "react";
import { ArrowRight, CheckCircle2, Zap } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

interface BecomeHostProps {
  onOpenHostInterest: () => void;
}

export const BecomeHost: React.FC<BecomeHostProps> = ({
  onOpenHostInterest,
}) => {
  const benefits = [
    "Apply from your home or business.",
    "Share a suitable socket or EV charger.",
    "Help EV drivers access more charging options.",
    "Register your interest in a few simple steps.",
  ];

  return (
    <section
      id="become-a-host"
      className="relative w-full min-h-[85vh] lg:min-h-[88vh] flex flex-col justify-between overflow-hidden pt-20 sm:pt-24 bg-[#FFF8F2] scroll-mt-24"
    >
      {/* Background Graphic Image: Image 09 (Full-Width Immersive Composition) */}
      <div className="absolute inset-0 z-0">
        <img
          src="/images/hosting/hosting-banner.jpg"
          alt="PowerBunk Host Community"
          className="w-full h-full object-cover object-right lg:object-center-right"
        />
        {/* Unified white-to-transparent overlay on left matching Hero layout */}
        <div className="absolute inset-0 bg-gradient-to-r from-white via-white/95 to-white/40 sm:to-transparent pointer-events-none" />
      </div>

      {/* Global Shared Content Container (1280px matching Hero start position) */}
      <div className="relative z-10 max-w-[1280px] mx-auto px-6 sm:px-10 lg:px-16 w-full my-auto py-12 lg:py-16">
        {/* Shared Left Text Column (560px max-width) */}
        <div className="max-w-[560px] text-left animate-in fade-in slide-in-from-left-4 duration-600">
          {/* Section Label */}
          <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs sm:text-[13px] font-bold tracking-[0.05em] uppercase text-[#EC3299] mb-4 sm:mb-5 shadow-xs">
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>HOSTING COMMUNITY</span>
          </div>

          {/* Main Heading (Unified typography tokens) */}
          <h2 className="text-[clamp(2.5rem,4vw,3.75rem)] font-extrabold font-heading tracking-[-0.035em] leading-[1.1] mb-6 sm:mb-7 text-[#10143F]">
            Turn Your Charging Point Into an{" "}
            <span className="text-[#FF7900] block sm:inline">Income Source.</span>
          </h2>

          {/* Description */}
          <p className="text-[clamp(1.05rem,1.35vw,1.25rem)] font-normal text-[#64748B] leading-[1.6] mb-8 sm:mb-9 font-sans">
            Have a plug point or an EV charger? Share it with EV drivers and earn money.
          </p>

          {/* Four Benefits (Consistent icon sizing, equal icon-to-text spacing & font size) */}
          <div className="space-y-3.5 sm:space-y-4 mb-8 sm:mb-9 font-sans">
            {benefits.map((benefit, idx) => (
              <div key={idx} className="flex items-start gap-3.5 text-[17px] sm:text-[18px] text-[#10143F] font-medium leading-[1.5]">
                <CheckCircle2 className="w-5 h-5 text-[#8522E8] shrink-0 mt-0.5" />
                <span>{benefit}</span>
              </div>
            ))}
          </div>

          {/* Primary CTA: Only this button opens the Host Interest popup */}
          <div>
            <button
              type="button"
              onClick={onOpenHostInterest}
              className="inline-flex items-center justify-center gap-3 px-8 sm:px-9 py-4 rounded-full bg-[#8522E8] text-white text-[17px] sm:text-[18px] font-bold hover:bg-[#741BD0] active:scale-95 transition-all shadow-xl shadow-[#8522E8]/25 group"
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
