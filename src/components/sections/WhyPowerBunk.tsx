"use client";

import React from "react";
import { Home, Compass, SlidersHorizontal, Zap, ArrowRight } from "lucide-react";
import { ImagePlaceholder } from "@/components/ui/ImagePlaceholder";
import { WaveDivider } from "@/components/ui/WaveDivider";

export const WhyPowerBunk: React.FC = () => {
  const cards = [
    {
      slotKey: "whyHome" as const,
      heading: "Charge Beyond Stations",
      description: "Find charging points shared by people near you.",
      icon: Home,
    },
    {
      slotKey: "whyTrip" as const,
      heading: "Plan Your Journey",
      description: "Plan your route with charging stops along the way.",
      icon: Compass,
    },
    {
      slotKey: "whyFilters" as const,
      heading: "Find the Right Charger",
      description: "Filter by connector type, power and other preferences.",
      icon: SlidersHorizontal,
    },
    {
      slotKey: "whyApp" as const,
      heading: "Everything in One Place",
      description: "Discover chargers, view details and get directions.",
      icon: Zap,
    },
  ];

  return (
    <section
      id="why-powerbunk"
      className="py-16 sm:py-24 bg-[#FFF9F5] scroll-mt-24 relative overflow-hidden"
    >
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        {/* Section Header matching reference image */}
        <div className="text-center max-w-3xl mx-auto mb-14 sm:mb-16">
          <div className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-full bg-[#FFF0F8] border border-[#FFD5EC] text-xs font-bold tracking-wider uppercase text-[#EC3299] mb-4 shadow-xs">
            <Zap className="w-3.5 h-3.5 fill-[#EC3299]" />
            <span>WHY POWERBUNK?</span>
          </div>

          <h2 className="text-3xl sm:text-4xl lg:text-[48px] font-extrabold font-heading text-[#10143F] tracking-tight leading-[1.15]">
            Why <span className="italic text-[#FF7900]">PowerBunk</span>?
          </h2>
        </div>

        {/* 4 Cards (2 Rows x 2 Columns) matching reference image layout */}
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6 lg:gap-8 max-w-6xl mx-auto">
          {cards.map((card, idx) => {
            const IconComponent = card.icon;
            return (
              <div
                key={idx}
                className="bg-white rounded-3xl p-5 sm:p-6 border border-gray-100 shadow-md hover:shadow-xl transition-all duration-300 flex flex-col sm:flex-row items-center justify-between gap-5 group overflow-hidden"
              >
                {/* Left side: Icon, Title, Description, Orange Arrow Circle */}
                <div className="w-full sm:w-[52%] flex flex-col justify-between items-start text-left h-full">
                  <div>
                    <div className="w-11 h-11 rounded-2xl bg-[#F8F2FF] text-[#8522E8] flex items-center justify-center mb-3.5 shadow-2xs">
                      <IconComponent className="w-5 h-5 stroke-[2.2]" />
                    </div>

                    <h3 className="text-xl sm:text-[22px] font-extrabold font-heading text-[#10143F] mb-2 tracking-tight leading-snug">
                      {card.heading}
                    </h3>

                    <p className="text-sm sm:text-[15px] text-[#64748B] leading-relaxed font-sans mb-4">
                      {card.description}
                    </p>
                  </div>

                  <div className="w-9 h-9 rounded-full bg-[#FF7900] text-white flex items-center justify-center shadow-xs transition-transform group-hover:scale-110">
                    <ArrowRight className="w-4 h-4 stroke-[2.5]" />
                  </div>
                </div>

                {/* Right side: Image with curved mask */}
                <div className="w-full sm:w-[48%] aspect-[16/10] sm:aspect-[4/3] rounded-2xl overflow-hidden bg-gray-50 shadow-inner shrink-0">
                  <ImagePlaceholder
                    slotKey={card.slotKey}
                    className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.04]"
                  />
                </div>
              </div>
            );
          })}
        </div>
      </div>

      {/* Decorative Wave Ribbon Divider */}
      <WaveDivider className="mt-16 sm:mt-20 -mb-16 sm:-mb-24" />
    </section>
  );
};
