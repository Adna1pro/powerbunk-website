"use client";

import React, { useState } from "react";
import { Compass, Filter, Eye } from "lucide-react";

export const AppExperience: React.FC = () => {
  const [activeView, setActiveView] = useState<"discover" | "filters" | "view">("discover");

  const getPhoneStyle = (type: "filters" | "discover" | "view") => {
    const base = "transition-all duration-500 ease-out cursor-pointer absolute";

    if (activeView === "discover") {
      if (type === "discover") {
        return `${base} z-30 scale-100 sm:scale-105 translate-x-0 rotate-0 shadow-[0_25px_60px_rgba(11,31,68,0.28)]`;
      }
      if (type === "filters") {
        return `${base} z-10 scale-90 -translate-x-24 sm:-translate-x-32 -rotate-6 opacity-85 hover:opacity-100 shadow-lg`;
      }
      if (type === "view") {
        return `${base} z-10 scale-90 translate-x-24 sm:translate-x-32 rotate-6 opacity-85 hover:opacity-100 shadow-lg`;
      }
    }

    if (activeView === "filters") {
      if (type === "filters") {
        return `${base} z-30 scale-100 sm:scale-105 translate-x-0 rotate-0 shadow-[0_25px_60px_rgba(11,31,68,0.28)]`;
      }
      if (type === "discover") {
        return `${base} z-10 scale-90 translate-x-24 sm:translate-x-32 rotate-6 opacity-85 hover:opacity-100 shadow-lg`;
      }
      if (type === "view") {
        return `${base} z-0 scale-80 translate-x-44 sm:-translate-x-56 rotate-12 opacity-60 hover:opacity-90 shadow-md`;
      }
    }

    if (activeView === "view") {
      if (type === "view") {
        return `${base} z-30 scale-100 sm:scale-105 translate-x-0 rotate-0 shadow-[0_25px_60px_rgba(11,31,68,0.28)]`;
      }
      if (type === "discover") {
        return `${base} z-10 scale-90 -translate-x-24 sm:-translate-x-32 -rotate-6 opacity-85 hover:opacity-100 shadow-lg`;
      }
      if (type === "filters") {
        return `${base} z-0 scale-80 -translate-x-44 sm:-translate-x-56 -rotate-12 opacity-60 hover:opacity-90 shadow-md`;
      }
    }

    return base;
  };

  return (
    <section id="app-experience" className="py-20 sm:py-28 bg-[#F1F5FF] border-t border-b border-gray-100 overflow-hidden">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-14 items-center">
          {/* Left Column — Text and Controls (5 cols) */}
          <div className="lg:col-span-5 space-y-6">
            {/* Small Label */}
            <span className="text-xs font-bold tracking-widest text-[#0066FF] uppercase bg-blue-50 px-4 py-1.5 rounded-full inline-block border border-blue-100">
              POWERBUNK APP
            </span>

            {/* Large Typography Heading (42-52px) */}
            <h2 className="text-4xl sm:text-5xl lg:text-[52px] font-bold font-heading tracking-tight leading-[1.1]">
              <span className="text-[#0B1F44] block">Discover the</span>
              <span className="text-[#10B981] block">PowerBunk</span>
              <span className="text-[#0B1F44] block">App.</span>
            </h2>

            {/* Supporting Line (20-22px) */}
            <p className="text-xl sm:text-[21px] text-gray-600 font-normal leading-relaxed font-sans">
              One app for your EV journey.
            </p>

            {/* Feature Selection Buttons (Flawlessly Aligned Row without layout-shifting scale) */}
            <div className="flex flex-wrap items-center gap-3 pt-2">
              <button
                type="button"
                onClick={() => setActiveView("discover")}
                className={`inline-flex items-center justify-center gap-2 px-6 py-3 rounded-full text-base font-semibold transition-all duration-200 ${
                  activeView === "discover"
                    ? "bg-[#0066FF] text-white shadow-md shadow-blue-500/25"
                    : "bg-white text-[#0B1F44] hover:text-[#0066FF] border border-blue-100 hover:bg-gray-50 shadow-2xs"
                }`}
              >
                <Compass className="w-4 h-4" />
                <span>Discover</span>
              </button>

              <button
                type="button"
                onClick={() => setActiveView("filters")}
                className={`inline-flex items-center justify-center gap-2 px-6 py-3 rounded-full text-base font-semibold transition-all duration-200 ${
                  activeView === "filters"
                    ? "bg-[#0066FF] text-white shadow-md shadow-blue-500/25"
                    : "bg-white text-[#0B1F44] hover:text-[#0066FF] border border-blue-100 hover:bg-gray-50 shadow-2xs"
                }`}
              >
                <Filter className="w-4 h-4" />
                <span>Filters</span>
              </button>

              <button
                type="button"
                onClick={() => setActiveView("view")}
                className={`inline-flex items-center justify-center gap-2 px-6 py-3 rounded-full text-base font-semibold transition-all duration-200 ${
                  activeView === "view"
                    ? "bg-[#0066FF] text-white shadow-md shadow-blue-500/25"
                    : "bg-white text-[#0B1F44] hover:text-[#0066FF] border border-blue-100 hover:bg-gray-50 shadow-2xs"
                }`}
              >
                <Eye className="w-4 h-4" />
                <span>View</span>
              </button>
            </div>
          </div>

          {/* Right Column — Prominent Animated Phone Mockups (7 cols) */}
          <div className="lg:col-span-7 relative w-full h-[560px] sm:h-[620px] flex items-center justify-center">
            {/* Ambient backdrop glow */}
            <div className="absolute w-80 h-80 rounded-full bg-blue-200/50 blur-3xl pointer-events-none" />

            {/* Left Phone: Filters */}
            <div
              className={`w-[240px] sm:w-[275px] aspect-[1/2] ${getPhoneStyle("filters")}`}
              onClick={() => setActiveView("filters")}
              title="Click to view Filters"
            >
              <div className="relative w-full h-full bg-[#0B1F44] p-2.5 rounded-[42px] border-2 border-gray-700/80 overflow-hidden shadow-2xl">
                <div className="absolute top-3.5 left-1/2 -translate-x-1/2 w-20 h-3.5 bg-black rounded-full z-20" />
                <div className="w-full h-full rounded-[34px] overflow-hidden bg-white">
                  <img
                    src="/images/app-filters.png"
                    alt="PowerBunk App Filters"
                    className="w-full h-full object-cover"
                  />
                </div>
              </div>
            </div>

            {/* Centre Phone: Discover (driver-preview-1.png) */}
            <div
              className={`w-[240px] sm:w-[275px] aspect-[1/2] ${getPhoneStyle("discover")}`}
              onClick={() => setActiveView("discover")}
              title="Click to view Map Discovery"
            >
              <div className="relative w-full h-full bg-[#0B1F44] p-2.5 rounded-[42px] border-2 border-gray-700/80 overflow-hidden shadow-2xl">
                <div className="absolute top-3.5 left-1/2 -translate-x-1/2 w-20 h-3.5 bg-black rounded-full z-20" />
                <div className="w-full h-full rounded-[34px] overflow-hidden bg-white">
                  <img
                    src="/images/driver-preview-1.png"
                    alt="PowerBunk Driver Map Preview"
                    className="w-full h-full object-cover"
                  />
                </div>
              </div>
            </div>

            {/* Right Phone: View / Details (driver-preview-2.png) */}
            <div
              className={`w-[240px] sm:w-[275px] aspect-[1/2] ${getPhoneStyle("view")}`}
              onClick={() => setActiveView("view")}
              title="Click to view Station Details"
            >
              <div className="relative w-full h-full bg-[#0B1F44] p-2.5 rounded-[42px] border-2 border-gray-700/80 overflow-hidden shadow-2xl">
                <div className="absolute top-3.5 left-1/2 -translate-x-1/2 w-20 h-3.5 bg-black rounded-full z-20" />
                <div className="w-full h-full rounded-[34px] overflow-hidden bg-white">
                  <img
                    src="/images/driver-preview-2.png"
                    alt="PowerBunk Station Details Preview"
                    className="w-full h-full object-cover"
                  />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
};
