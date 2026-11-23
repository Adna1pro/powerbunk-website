"use client";

import React from "react";
import { ArrowRight, Zap } from "lucide-react";
import { AnimatedPhoneShowcase } from "@/components/ui/AnimatedPhoneShowcase";
import { WaveDivider } from "@/components/ui/WaveDivider";

interface PowerBunkAppProps {
  onOpenEarlyAccess: () => void;
}

export const PowerBunkApp: React.FC<PowerBunkAppProps> = ({
  onOpenEarlyAccess,
}) => {
  return (
    <section
      id="powerbunk-app"
      className="py-16 sm:py-24 bg-gradient-to-br from-[#FFF3E8]/80 via-[#FFF8F2] to-[#F8F2FF]/60 scroll-mt-24 relative overflow-hidden"
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-14 items-center">
          {/* Left Column — Text and CTA (5 cols) */}
          <div className="lg:col-span-5 space-y-6 text-left">
            {/* Small Label */}
            <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] shadow-xs">
              <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
              <span>POWERBUNK APP</span>
            </div>

            {/* Non-Clickable Heading */}
            <h2 className="text-4xl sm:text-5xl lg:text-[50px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.1]">
              Discover the <span className="italic text-[#FF7900]">PowerBunk</span> App.
            </h2>

            {/* Non-Clickable Subtitle */}
            <p className="text-xl sm:text-[22px] text-[#64748B] font-normal leading-relaxed font-sans">
              One app for your EV journey.
            </p>

            {/* CTA directly below subtitle */}
            <div className="pt-2">
              <button
                type="button"
                onClick={onOpenEarlyAccess}
                className="inline-flex items-center gap-3 px-8 sm:px-9 py-4 rounded-full bg-[#FF7900] text-white text-base sm:text-lg font-semibold hover:bg-[#E56D00] active:scale-95 transition-all shadow-xl shadow-[#FF7900]/25 group"
              >
                <span>Get Early Access</span>
                <ArrowRight className="w-5 h-5 transition-transform group-hover:translate-x-1" />
              </button>
            </div>
          </div>

          {/* Right Column — Automatic Animated Phone Showcase (7 cols) */}
          <div className="lg:col-span-7 w-full flex justify-center">
            <AnimatedPhoneShowcase />
          </div>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="mt-16 sm:mt-20 -mb-16 sm:-mb-24" />
    </section>
  );
};
