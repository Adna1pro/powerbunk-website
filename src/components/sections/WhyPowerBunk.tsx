"use client";

import React from "react";
import { Home, Compass, SlidersHorizontal, Zap, ArrowRight } from "lucide-react";
import { ImagePlaceholder } from "@/components/ui/ImagePlaceholder";
import { WaveDivider } from "@/components/ui/WaveDivider";

export const WhyPowerBunk: React.FC = () => {
  return (
    <section
      id="why-powerbunk"
      className="py-14 sm:py-20 bg-[#FFF9F5] scroll-mt-24 relative overflow-hidden"
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        {/* Section Header */}
        <div className="text-center max-w-3xl mx-auto mb-12 sm:mb-14">
          <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] mb-4 shadow-xs">
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>WHY POWERBUNK?</span>
          </div>

          <h2 className="text-3xl sm:text-4xl lg:text-[46px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.15]">
            Why <span className="italic text-[#FF7900]">PowerBunk</span>?
          </h2>
        </div>

        {/* 4 Cards (2 Rows x 2 Columns) */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6 lg:gap-8 max-w-6xl mx-auto">
          {/* CARD 1 — TOP LEFT */}
          <div className="bg-white rounded-3xl p-5 sm:p-6 border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col sm:flex-row items-center justify-between gap-5 group overflow-hidden">
            <div className="w-full sm:w-[52%] flex flex-col justify-between items-start text-left h-full">
              <div>
                <div className="w-11 h-11 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-3.5 shadow-2xs">
                  <Home className="w-5 h-5 stroke-[2.2]" />
                </div>
                <h3 className="text-xl sm:text-[22px] font-extrabold font-heading text-[#10143F] mb-2 tracking-tight leading-snug">
                  Charge at a neighbour&apos;s home
                </h3>
                <p className="text-sm sm:text-[15px] text-[#64748B] leading-relaxed font-sans mb-4">
                  Home owners share their EV chargers. Find one near you, book a time, and plug in.
                </p>
              </div>
              <div className="w-9 h-9 rounded-full bg-[#FF7900] text-white flex items-center justify-center shadow-xs transition-transform group-hover:scale-110">
                <ArrowRight className="w-4 h-4 stroke-[2.5]" />
              </div>
            </div>
            <div className="w-full sm:w-[48%] aspect-[16/10] sm:aspect-[4/3] rounded-2xl overflow-hidden bg-gray-50 shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="whyHome"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.04]"
              />
            </div>
          </div>

          {/* CARD 2 — TOP RIGHT */}
          <div className="bg-white rounded-3xl p-5 sm:p-6 border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col sm:flex-row items-center justify-between gap-5 group overflow-hidden">
            <div className="w-full sm:w-[52%] flex flex-col justify-between items-start text-left h-full">
              <div>
                <div className="w-11 h-11 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-3.5 shadow-2xs">
                  <Compass className="w-5 h-5 stroke-[2.2]" />
                </div>
                <h3 className="text-xl sm:text-[22px] font-extrabold font-heading text-[#10143F] mb-2 tracking-tight leading-snug">
                  Find charging stops along your route
                </h3>
                <p className="text-sm sm:text-[15px] text-[#64748B] leading-relaxed font-sans mb-4">
                  Planning a long trip? Discover reliable charging stops along highways and city routes.
                </p>
              </div>
              <div className="w-9 h-9 rounded-full bg-[#FF7900] text-white flex items-center justify-center shadow-xs transition-transform group-hover:scale-110">
                <ArrowRight className="w-4 h-4 stroke-[2.5]" />
              </div>
            </div>
            <div className="w-full sm:w-[48%] aspect-[16/10] sm:aspect-[4/3] rounded-2xl overflow-hidden bg-gray-50 shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="whyTrip"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.04]"
              />
            </div>
          </div>

          {/* CARD 3 — BOTTOM LEFT */}
          <div className="bg-white rounded-3xl p-5 sm:p-6 border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col sm:flex-row items-center justify-between gap-5 group overflow-hidden">
            <div className="w-full sm:w-[52%] flex flex-col justify-between items-start text-left h-full">
              <div>
                <div className="w-11 h-11 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-3.5 shadow-2xs">
                  <SlidersHorizontal className="w-5 h-5 stroke-[2.2]" />
                </div>
                <h3 className="text-xl sm:text-[22px] font-extrabold font-heading text-[#10143F] mb-2 tracking-tight leading-snug">
                  Filter by connector type and power
                </h3>
                <p className="text-sm sm:text-[15px] text-[#64748B] leading-relaxed font-sans mb-4">
                  Will your plug fit? Easily filter chargers by connector type, charging speed, and availability.
                </p>
              </div>
              <div className="w-9 h-9 rounded-full bg-[#FF7900] text-white flex items-center justify-center shadow-xs transition-transform group-hover:scale-110">
                <ArrowRight className="w-4 h-4 stroke-[2.5]" />
              </div>
            </div>
            <div className="w-full sm:w-[48%] aspect-[16/10] sm:aspect-[4/3] rounded-2xl overflow-hidden bg-gray-50 shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="whyFilters"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.04]"
              />
            </div>
          </div>

          {/* CARD 4 — BOTTOM RIGHT */}
          <div className="bg-white rounded-3xl p-5 sm:p-6 border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col sm:flex-row items-center justify-between gap-5 group overflow-hidden">
            <div className="w-full sm:w-[52%] flex flex-col justify-between items-start text-left h-full">
              <div>
                <div className="w-11 h-11 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-3.5 shadow-2xs">
                  <Zap className="w-5 h-5 stroke-[2.2]" />
                </div>
                <h3 className="text-xl sm:text-[22px] font-extrabold font-heading text-[#10143F] mb-2 tracking-tight leading-snug">
                  Check details before you drive there
                </h3>
                <p className="text-sm sm:text-[15px] text-[#64748B] leading-relaxed font-sans mb-4">
                  Is that station even working? See real-time station status, live photos, and driver reviews.
                </p>
              </div>
              <div className="w-9 h-9 rounded-full bg-[#FF7900] text-white flex items-center justify-center shadow-xs transition-transform group-hover:scale-110">
                <ArrowRight className="w-4 h-4 stroke-[2.5]" />
              </div>
            </div>
            <div className="w-full sm:w-[48%] aspect-[16/10] sm:aspect-[4/3] rounded-2xl overflow-hidden bg-gray-50 shadow-inner shrink-0">
              <ImagePlaceholder
                slotKey="whyApp"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.04]"
              />
            </div>
          </div>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="mt-14 sm:mt-18 -mb-14 sm:-mb-20" />
    </section>
  );
};

