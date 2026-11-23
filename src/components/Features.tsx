"use client";

import React from "react";
import { ArrowRight } from "lucide-react";

export const Features: React.FC = () => {
  const hostAppUrl = process.env.NEXT_PUBLIC_HOST_APP_URL;

  const scrollTo = (id: string) => {
    const el = document.getElementById(id);
    if (el) {
      el.scrollIntoView({ behavior: "smooth" });
    }
  };

  const handleHostAction = () => {
    if (hostAppUrl && hostAppUrl.trim()) {
      window.location.href = hostAppUrl;
    } else {
      scrollTo("host");
    }
  };

  return (
    <section id="features" className="py-20 sm:py-28 bg-[#F1F5FF] border-t border-b border-gray-100">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        {/* Section Header */}
        <div className="text-center max-w-3xl mx-auto mb-12 sm:mb-16">
          <span className="text-xs font-bold tracking-widest text-[#0066FF] uppercase bg-blue-50 px-4 py-1.5 rounded-full inline-block mb-3.5 border border-blue-100">
            Core Features
          </span>
          <h2 className="text-3xl sm:text-4xl lg:text-5xl font-bold font-heading text-[#0B1F44] tracking-tight">
            Everything You Need to Charge.
          </h2>
        </div>

        {/* 2 Equal-Width Prominent Feature Cards (Large Visuals, 26-32px headings, 18-20px text) */}
        <div className="grid grid-cols-1 md:grid-cols-2 max-w-6xl mx-auto gap-8 lg:gap-12">
          {/* FEATURE 1 — FIND A CHARGER */}
          <div className="group bg-white rounded-3xl p-6 sm:p-7 border border-gray-100 shadow-sm hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div className="rounded-2xl overflow-hidden mb-6 bg-[#F1F5FF] aspect-[16/10] sm:aspect-[16/10.5] shadow-inner">
              <img
                src="/images/img-02-find-charger.jpg"
                alt="Find a Charger"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
              />
            </div>

            <div className="px-1 pb-1">
              <div className="flex items-center justify-between mb-3">
                <h3 className="text-2xl sm:text-3xl font-bold font-heading text-[#0B1F44] tracking-tight">
                  Find a Charger
                </h3>
                <span className="text-xs font-semibold tracking-wider uppercase text-gray-400 bg-gray-50 px-2.5 py-1 rounded-full">
                  Discovery
                </span>
              </div>

              <p className="text-[18px] sm:text-[19px] text-gray-600 mb-6 leading-relaxed font-sans">
                Find EV chargers near you.
              </p>

              <div className="flex items-center justify-between pt-2 border-t border-gray-100/80">
                <button
                  type="button"
                  onClick={() => scrollTo("find-charger")}
                  className="inline-flex items-center gap-2.5 px-6 py-3 rounded-full border-2 border-[#0066FF] text-[#0066FF] hover:bg-[#0066FF] hover:text-white text-base font-semibold transition-all group-hover:shadow-md"
                >
                  <span>Explore Chargers</span>
                  <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
                </button>

                <div className="w-11 h-11 rounded-full bg-[#F1F5FF] text-[#0066FF] flex items-center justify-center border border-blue-100 group-hover:bg-[#0066FF] group-hover:text-white transition-all shadow-2xs">
                  <ArrowRight className="w-5 h-5" />
                </div>
              </div>
            </div>
          </div>

          {/* FEATURE 2 — BECOME A HOST */}
          <div className="group bg-white rounded-3xl p-6 sm:p-7 border border-gray-100 shadow-sm hover:shadow-xl transition-all duration-300 flex flex-col justify-between">
            <div className="rounded-2xl overflow-hidden mb-6 bg-[#F1F5FF] aspect-[16/10] sm:aspect-[16/10.5] shadow-inner">
              <img
                src="/images/img-03-become-host.jpg"
                alt="Become a Host with Earnings"
                className="w-full h-full object-cover transition-transform duration-500 group-hover:scale-[1.03]"
              />
            </div>

            <div className="px-1 pb-1">
              <div className="flex items-center justify-between mb-3">
                <h3 className="text-2xl sm:text-3xl font-bold font-heading text-[#0B1F44] tracking-tight">
                  Become a Host
                </h3>
                <span className="text-xs font-semibold tracking-wider uppercase text-gray-400 bg-gray-50 px-2.5 py-1 rounded-full">
                  Hosting
                </span>
              </div>

              <p className="text-[18px] sm:text-[19px] text-gray-600 mb-6 leading-relaxed font-sans">
                Share your charger. Start earning.
              </p>

              <div className="flex items-center justify-between pt-2 border-t border-gray-100/80">
                <button
                  type="button"
                  onClick={handleHostAction}
                  className="inline-flex items-center gap-2.5 px-6 py-3 rounded-full border-2 border-[#0066FF] text-[#0066FF] hover:bg-[#0066FF] hover:text-white text-base font-semibold transition-all group-hover:shadow-md"
                >
                  <span>Become a Host</span>
                  <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
                </button>

                <div className="w-11 h-11 rounded-full bg-[#F1F5FF] text-[#0066FF] flex items-center justify-center border border-blue-100 group-hover:bg-[#0066FF] group-hover:text-white transition-all shadow-2xs">
                  <ArrowRight className="w-5 h-5" />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
};
