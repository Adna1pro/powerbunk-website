"use client";

import { useEffect, useRef, useState } from "react";
import { PlugZap } from "lucide-react";

// A home screen crowded with look-alike charging apps. When it scrolls into view they
// "uninstall" one by one, leaving empty slots and PowerBunk.
const TILES = 16;
const POWERBUNK_TILE = 5;

export function AppGrid() {
  const ref = useRef<HTMLDivElement>(null);
  const [cleared, setCleared] = useState(false);

  useEffect(() => {
    const io = new IntersectionObserver(
      ([e]) => {
        if (e.isIntersecting) {
          setCleared(true);
          io.disconnect();
        }
      },
      { threshold: 0.6 },
    );
    io.observe(ref.current!);
    return () => io.disconnect();
  }, []);

  return (
    <div ref={ref} aria-hidden className="relative mx-auto w-full max-w-[400px]">
      <ul className="grid grid-cols-4 gap-4 rounded-[40px] bg-mist p-6 sm:gap-5 sm:p-8">
        {Array.from({ length: TILES }, (_, i) =>
          i === POWERBUNK_TILE ? (
            <li key={i} className="relative z-10 scale-[1.18]">
              <img
                src="/logo/icon-512.png"
                alt=""
                className="aspect-square w-full rounded-[22%] shadow-[0_14px_30px_-10px_rgba(0,0,0,0.55)]"
              />
              <span
                className={`absolute -right-1 -top-1 size-3.5 rounded-full bg-go ring-2 ring-mist transition-opacity duration-500 motion-reduce:transition-none ${
                  cleared ? "opacity-100 delay-[900ms]" : "opacity-0"
                }`}
              />
            </li>
          ) : (
            <li key={i} className="aspect-square rounded-[22%] border border-dashed border-[#D6D6D6]">
              <span
                className={`grid h-full w-full place-items-center rounded-[22%] bg-paper text-[#CFCFCF] transition-[transform,opacity] duration-300 ease-in motion-reduce:transition-none ${
                  cleared ? "scale-50 opacity-0" : ""
                }`}
                style={{ transitionDelay: cleared ? `${((i * 7) % 15) * 45}ms` : "0ms" }}
              >
                <PlugZap size={22} strokeWidth={1.75} />
              </span>
            </li>
          ),
        )}
      </ul>
      <p
        className={`absolute -top-4 right-2 rounded-full bg-ink px-4 py-1.5 text-sm font-bold text-paper transition-[transform,opacity] duration-500 motion-reduce:transition-none sm:-right-4 ${
          cleared ? "rotate-[6deg] opacity-100 delay-700" : "rotate-0 scale-75 opacity-0"
        }`}
      >
        Uninstall the rest.
      </p>
    </div>
  );
}
