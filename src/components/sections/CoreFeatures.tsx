"use client";

import React from "react";
import { ArrowRight, MapPin, Home, Zap } from "lucide-react";
import { ImagePlaceholder } from "@/components/ui/ImagePlaceholder";
import { WaveDivider } from "@/components/ui/WaveDivider";

export const CoreFeatures: React.FC = () => {
  const scrollTo = (id: string) => {
    const el = document.getElementById(id);
    if (el) {
      const prefersReducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
      el.scrollIntoView({ behavior: prefersReducedMotion ? "auto" : "smooth" });
    }
  };

  return (
    <section
      id="features"
      className="py-16 sm:py-24 bg-[#FFF8F4] scroll-mt-24 relative overflow-hidden"
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        {/* Section Header matching reference image badge and title */}
        <div className="text-center max-w-3xl mx-auto mb-14 sm:mb-16">
          <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] mb-4 shadow-xs">
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>CORE FEATURES</span>
          </div>

          <h2 className="text-3xl sm:text-4xl lg:text-[48px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.15] mb-3">
            Charge When You Need. Earn When{" "}
            <span className="italic text-[#FF7900]">You Share.</span>
          </h2>

          <p className="text-lg sm:text-[20px] text-[#64748B] font-normal leading-relaxed font-sans max-w-2xl mx-auto">
            Two simple ways to be part of the EV charging community.
          </p>
        </div>

        {/* Two Horizontal Split Cards (Matching reference image UI) */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8 lg:gap-10 max-w-6xl mx-auto">
          {/* CARD 1 — FIND A CHARGER */}
          <div className="bg-white rounded-3xl p-5 sm:p-7 border border-gray-100 shadow-xl hover:shadow-2xl transition-all duration-300 flex flex-col sm:flex-row items-center gap-6 group">
            {/* Left: Canopy Station Image */}
            <div className="w-full sm:w-[48%] aspect-[16/10] rounded-2xl overflow-hidden bg-[#FFF3E8] shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="featureCharger"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
              />
            </div>

            {/* Right: Text & Action */}
            <div className="w-full sm:w-[52%] flex flex-col justify-center items-start text-left">
              <div className="w-10 h-10 rounded-xl bg-[#FFF3E8] text-[#FF7900] flex items-center justify-center mb-3 shadow-2xs">
                <MapPin className="w-5 h-5" />
              </div>

              <h3 className="text-2xl sm:text-[26px] font-extrabold font-heading text-[#10143F] mb-1.5 tracking-tight">
                Find a Charger
              </h3>

              <p className="text-base sm:text-[17px] text-[#64748B] mb-5 leading-relaxed font-sans">
                Find EV chargers near you.
              </p>

              <button
                type="button"
                onClick={() => scrollTo("find-a-charger")}
                className="inline-flex items-center gap-2.5 px-6 py-3 rounded-full bg-[#FF7900] text-white hover:bg-[#E56D00] text-sm sm:text-base font-semibold transition-all shadow-md shadow-[#FF7900]/25 active:scale-95 group/btn"
              >
                <span>Explore Chargers</span>
                <ArrowRight className="w-4 h-4 transition-transform group-hover/btn:translate-x-1" />
              </button>
            </div>
          </div>

          {/* CARD 2 — BECOME A HOST */}
          <div className="bg-white rounded-3xl p-5 sm:p-7 border border-gray-100 shadow-xl hover:shadow-2xl transition-all duration-300 flex flex-col sm:flex-row items-center gap-6 group">
            {/* Left: Host Smiling with Phone Image */}
            <div className="w-full sm:w-[48%] aspect-[16/10] rounded-2xl overflow-hidden bg-[#F8F2FF] shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="featureHost"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
              />
            </div>

            {/* Right: Text & Action */}
            <div className="w-full sm:w-[52%] flex flex-col justify-center items-start text-left">
              <div className="w-10 h-10 rounded-xl bg-[#FFF3E8] text-[#FF7900] flex items-center justify-center mb-3 shadow-2xs">
                <Home className="w-5 h-5" />
              </div>

              <h3 className="text-2xl sm:text-[26px] font-extrabold font-heading text-[#10143F] mb-1.5 tracking-tight">
                Become a Host
              </h3>

              <p className="text-base sm:text-[17px] text-[#64748B] mb-5 leading-relaxed font-sans">
                Share your charger. Start earning.
              </p>

              <button
                type="button"
                onClick={() => scrollTo("become-a-host")}
                className="inline-flex items-center gap-2.5 px-6 py-3 rounded-full bg-[#8522E8] text-white hover:bg-[#741BD0] text-sm sm:text-base font-semibold transition-all shadow-md shadow-[#8522E8]/25 active:scale-95 group/btn"
              >
                <span>Become a Host</span>
                <ArrowRight className="w-4 h-4 transition-transform group-hover/btn:translate-x-1" />
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="mt-16 sm:mt-20 -mb-16 sm:-mb-24" />
    </section>
  );
};
