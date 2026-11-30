"use client";

import React from "react";
import { Target, Eye, MapPin, Zap } from "lucide-react";
import { WaveDivider } from "@/components/ui/WaveDivider";

export const AboutUs: React.FC = () => {
  return (
    <section
      id="about-us"
      className="py-14 sm:py-20 bg-[#F8F2FF]/60 scroll-mt-24 relative overflow-hidden"
    >
      <div className="max-w-6xl mx-auto px-6 sm:px-8 text-center">
        {/* Purpose Pill */}
        <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] mb-4 shadow-xs">
          <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
          <span>OUR PURPOSE</span>
        </div>

        {/* Section Heading */}
        <h2 className="text-3xl sm:text-4xl lg:text-[46px] font-extrabold font-heading text-[#10143F] tracking-tight mb-12 max-w-3xl mx-auto leading-tight">
          <span className="block">One Aggregator. Every Charger.</span>
          <span className="block text-[#FF7900] mt-1.5 sm:mt-2">All Over Tamil Nadu.</span>
        </h2>

        {/* Mission and Vision Grid */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 sm:gap-10 text-left mb-12">
          {/* Mission Card */}
          <div className="bg-white p-8 sm:p-10 rounded-3xl border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div>
              <div className="w-14 h-14 rounded-2xl bg-[#FFF3E8] text-[#FF7900] flex items-center justify-center mb-6 shadow-2xs">
                <Target className="w-7 h-7 stroke-[2]" />
              </div>
              <h3 className="text-2xl sm:text-[28px] font-bold font-heading text-[#10143F] mb-3.5 tracking-tight">
                Our Mission
              </h3>
              <p className="text-[17px] sm:text-[18px] text-[#64748B] leading-relaxed font-sans">
                Simplify EV charging discovery and improve access to suitable charging facilities across every route.
              </p>
            </div>
          </div>

          {/* Vision Card */}
          <div className="bg-white p-8 sm:p-10 rounded-3xl border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div>
              <div className="w-14 h-14 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-6 shadow-2xs">
                <Eye className="w-7 h-7 stroke-[2]" />
              </div>
              <h3 className="text-2xl sm:text-[28px] font-bold font-heading text-[#10143F] mb-3.5 tracking-tight">
                Our Vision
              </h3>
              <p className="text-[17px] sm:text-[18px] text-[#64748B] leading-relaxed font-sans">
                Build a connected EV charging ecosystem empowering drivers, hosts, and clean mobility communities.
              </p>
            </div>
          </div>
        </div>

        {/* Launch City Pill */}
        <div className="inline-flex items-center gap-3 px-6 py-3 rounded-full bg-white border border-gray-200 text-sm sm:text-base text-gray-700 shadow-sm">
          <MapPin className="w-5 h-5 text-[#FF7900]" />
          <span>
            Starting in <strong className="text-[#10143F]">Tamil Nadu, India.</strong>
          </span>
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="mt-14 sm:mt-18 -mb-14 sm:-mb-20" />
    </section>
  );
};

