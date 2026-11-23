"use client";

import React, { useState } from "react";
import { ArrowRight } from "lucide-react";

export const HostSection: React.FC = () => {
  const [showPortalNotice, setShowPortalNotice] = useState(false);
  const hostAppUrl = process.env.NEXT_PUBLIC_HOST_APP_URL;

  const handleHostClick = () => {
    if (hostAppUrl && hostAppUrl.trim()) {
      window.location.href = hostAppUrl;
    } else {
      setShowPortalNotice(true);
      setTimeout(() => setShowPortalNotice(false), 4500);
    }
  };

  return (
    <section id="host" className="py-20 sm:py-28 bg-white">
      <div className="max-w-7xl mx-auto px-6 sm:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-14 items-center">
          {/* Left Column — Text (5 cols) */}
          <div className="lg:col-span-5 space-y-6">
            {/* Small Label */}
            <span className="text-xs font-bold tracking-widest text-[#0066FF] uppercase bg-blue-50 px-4 py-1.5 rounded-full inline-block border border-blue-100">
              HOSTING COMMUNITY
            </span>

            {/* Large Typography Heading (42-52px) */}
            <h2 className="text-4xl sm:text-5xl lg:text-[52px] font-bold font-heading tracking-tight leading-[1.1]">
              <span className="text-[#0B1F44] block">Your Charger.</span>
              <span className="text-[#0066FF] block">Someone&apos;s Journey.</span>
            </h2>

            {/* Supporting Line (20-22px) */}
            <p className="text-xl sm:text-[21px] text-gray-600 font-normal leading-relaxed font-sans">
              Share your charging point. Help EV drivers.
            </p>

            {/* Primary CTA: Become a Host → */}
            <div className="pt-2">
              <button
                type="button"
                onClick={handleHostClick}
                className="inline-flex items-center gap-3 px-8 sm:px-9 py-4 sm:py-4.5 bg-[#0066FF] text-white rounded-full text-base sm:text-lg font-semibold hover:bg-blue-600 active:scale-95 transition-all shadow-xl shadow-blue-500/25 group"
              >
                <span>Become a Host</span>
                <ArrowRight className="w-5 h-5 transition-transform group-hover:translate-x-1" />
              </button>

              {showPortalNotice && (
                <div className="mt-4 p-4 rounded-2xl bg-blue-50 border border-blue-200 text-sm text-[#0B1F44] animate-in fade-in max-w-md shadow-xs">
                  Host registration portal is launching soon for Tamil Nadu! Inquiries:{" "}
                  <a href="mailto:powerbunk@gmail.com" className="font-semibold text-[#0066FF] underline">
                    powerbunk@gmail.com
                  </a>
                </div>
              )}
            </div>
          </div>

          {/* Right Column — Large Prominent Host Photograph (7 cols) */}
          <div className="lg:col-span-7 w-full flex justify-center lg:justify-end">
            <div className="relative w-full rounded-[32px] overflow-hidden shadow-2xl border border-gray-100 bg-[#F1F5FF] aspect-[16/10.5] group">
              <img
                src="/images/host-lifestyle.jpg"
                alt="PowerBunk Host with EV Charger and Earnings Display"
                className="w-full h-full object-cover rounded-[32px] transition-transform duration-700 group-hover:scale-[1.02]"
              />
            </div>
          </div>
        </div>
      </div>
    </section>
  );
};
