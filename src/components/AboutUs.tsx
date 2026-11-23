"use client";

import React from "react";
import { Target, Eye, MapPin } from "lucide-react";

export const AboutUs: React.FC = () => {
  return (
    <section id="about" className="py-20 sm:py-28 bg-[#F1F5FF] border-t border-b border-gray-100">
      <div className="max-w-6xl mx-auto px-6 sm:px-8 text-center">
        {/* Purpose Pill */}
        <div className="inline-flex items-center gap-2 px-4 py-1.5 rounded-full bg-blue-50 border border-blue-100 text-[#0066FF] text-xs font-semibold mb-4">
          <span>Our Purpose</span>
        </div>

        {/* Section Heading (42-52px) */}
        <h2 className="text-3xl sm:text-4xl lg:text-5xl font-bold font-heading text-[#0B1F44] tracking-tight mb-12 sm:mb-16 max-w-3xl mx-auto leading-tight">
          Connecting People. <span className="text-[#0066FF]">Powering Journeys.</span>
        </h2>

        {/* Large Prominent Mission and Vision Cards */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 sm:gap-10 text-left mb-12">
          {/* Mission Card */}
          <div className="bg-white p-8 sm:p-12 rounded-3xl border border-gray-100 shadow-sm hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div>
              <div className="w-14 h-14 rounded-2xl bg-blue-50 text-[#0066FF] flex items-center justify-center mb-6 shadow-2xs">
                <Target className="w-7 h-7 stroke-[2]" />
              </div>
              <h3 className="text-2xl sm:text-[28px] font-bold font-heading text-[#0B1F44] mb-3.5 tracking-tight">
                Our Mission
              </h3>
              <p className="text-[18px] sm:text-[19px] text-gray-600 leading-relaxed font-sans">
                Simplify EV charging discovery and improve access to suitable charging facilities across every route.
              </p>
            </div>
          </div>

          {/* Vision Card */}
          <div className="bg-white p-8 sm:p-12 rounded-3xl border border-gray-100 shadow-sm hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div>
              <div className="w-14 h-14 rounded-2xl bg-green-50 text-[#10B981] flex items-center justify-center mb-6 shadow-2xs">
                <Eye className="w-7 h-7 stroke-[2]" />
              </div>
              <h3 className="text-2xl sm:text-[28px] font-bold font-heading text-[#0B1F44] mb-3.5 tracking-tight">
                Our Vision
              </h3>
              <p className="text-[18px] sm:text-[19px] text-gray-600 leading-relaxed font-sans">
                Build a connected EV charging ecosystem empowering drivers, hosts, and clean mobility communities.
              </p>
            </div>
          </div>
        </div>

        {/* Initial Launch Info (16-18px) */}
        <div className="inline-flex items-center gap-3 px-6 py-3 rounded-full bg-white border border-gray-200/90 text-sm sm:text-base text-gray-700 shadow-sm">
          <MapPin className="w-5 h-5 text-[#0066FF]" />
          <span>
            Initial Launch: <strong className="text-[#0B1F44]">Tamil Nadu, India</strong>
          </span>
        </div>
      </div>
    </section>
  );
};
