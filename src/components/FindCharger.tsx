"use client";

import React from "react";
import { Compass, Filter, Navigation } from "lucide-react";

export const FindCharger: React.FC = () => {
  return (
    <section id="find-charger" className="py-20 sm:py-28 bg-white">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-14 items-center">
          {/* Left Column — Text & Aligned Highlights (5 cols) */}
          <div className="lg:col-span-5 flex flex-col items-start text-left space-y-6">
            {/* Small Label Pill */}
            <span className="text-xs font-bold tracking-widest text-[#0066FF] uppercase bg-[#EBF3FF] border border-[#D0E2FF] px-4 py-1.5 rounded-full inline-block">
              CHARGER DISCOVERY
            </span>

            {/* Large Typography Heading */}
            <h2 className="text-4xl sm:text-5xl lg:text-[54px] font-bold font-heading tracking-tight leading-[1.08]">
              <span className="text-[#0B1F44] block">Find Your</span>
              <span className="text-[#0066FF] block">Charge.</span>
            </h2>

            {/* Supporting Text */}
            <p className="text-xl sm:text-[21px] text-[#4B5563] font-normal leading-relaxed font-sans max-w-lg">
              Find suitable charging locations along your journey.
            </p>

            {/* Feature Highlights Pills (Flawlessly Aligned Row with left edge) */}
            <div className="flex flex-wrap items-center gap-3 pt-2">
              {/* Discover Pill */}
              <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-[#F1F5FF] border border-[#DBEAFE] text-[15px] font-semibold text-[#0B1F44] shadow-2xs">
                <Compass className="w-4 h-4 text-[#0066FF]" />
                <span>Discover</span>
              </div>

              {/* Filter Pill */}
              <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-[#E8FAF0] border border-[#B7F0D4] text-[15px] font-semibold text-[#10B981] shadow-2xs">
                <Filter className="w-4 h-4 text-[#10B981]" />
                <span>Filter</span>
              </div>

              {/* Navigate Pill */}
              <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-[#F1F5FF] border border-[#DBEAFE] text-[15px] font-semibold text-[#0B1F44] shadow-2xs">
                <Navigation className="w-4 h-4 text-[#0066FF]" />
                <span>Navigate</span>
              </div>
            </div>
          </div>

          {/* Right Column — Large Prominent Photograph (7 cols) */}
          <div className="lg:col-span-7 w-full flex justify-center lg:justify-end">
            <div className="relative w-full rounded-[32px] overflow-hidden shadow-2xl border border-gray-100/90 bg-[#F1F5FF] aspect-[16/10.5] group">
              <img
                src="/images/find-charger-detail.jpg"
                alt="Find Your Charge - Mobile Discovery in Chennai"
                className="w-full h-full object-cover transition-transform duration-700 group-hover:scale-[1.02]"
              />
            </div>
          </div>
        </div>
      </div>
    </section>
  );
};
