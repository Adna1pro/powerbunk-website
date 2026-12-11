import type { CSSProperties } from "react";
import { Phone } from "./Phone";

// Pins sit left and right of the phone (which covers roughly x 140–460 of the 600-wide map).
const PINS: [number, number][] = [
  [60, 90],
  [500, 70],
  [105, 200],
  [530, 180],
  [40, 300],
  [485, 290],
  [95, 395],
  [520, 400],
  [55, 500],
  [495, 520],
  [110, 590],
  [540, 620],
  [70, 690],
  [480, 700],
];
const PULSING = new Set([2, 7, 10]);

const ROADS = [
  "M-20 140C120 160 220 90 330 120S520 210 620 180",
  "M80-20C110 180 30 330 100 470S170 700 140 780",
  "M-20 520C140 480 300 560 440 500S560 450 620 470",
  "M470-20C450 150 520 300 490 420S470 650 520 780",
];
const LANES = [
  "M-20 330C100 310 170 360 300 330",
  "M250 780C300 680 420 690 600 620",
  "M330-20C320 80 360 160 340 260",
  "M-20 640C60 620 90 660 160 640",
];

const style = (vars: Record<string, string | number>) => vars as CSSProperties;

export function Hero() {
  return (
    <section className="overflow-hidden pt-[calc(var(--nav-h)+48px)] lg:pt-[calc(var(--nav-h)+24px)]">
      <div className="wrap grid items-center gap-10 lg:min-h-[calc(100svh-var(--nav-h)-24px)] lg:grid-cols-[1.15fr_1fr] lg:gap-4">
        <div className="rise">
          <h1 className="display text-[clamp(3.25rem,7.4vw,6.25rem)]">10,000+ chargers. One app.</h1>
          <p className="mt-7 max-w-[30ch] text-[clamp(1.2rem,1.8vw,1.4rem)] leading-snug text-graphite">
            Find a charger that&apos;s free, fast and fits your EV. Got one at home? Share it and earn.
          </p>
          <div className="mt-9 flex flex-wrap gap-3">
            <a href="#early-access" className="btn-dark">
              Get early access
            </a>
            <a href="#list-your-charger" className="btn-line">
              List your charger
            </a>
          </div>
          <p className="mt-7 text-sm text-graphite">India&apos;s EV charging aggregator. Made in Chennai, launching first in Tamil Nadu.</p>
        </div>

        <div className="relative mx-auto w-full max-w-[560px] lg:mr-0">
          <svg
            viewBox="0 0 600 760"
            preserveAspectRatio="xMidYMid slice"
            className="absolute inset-0 h-full w-full [mask-image:radial-gradient(ellipse_at_center,#000_45%,transparent_75%)]"
            aria-hidden
          >
            <path d="M560-10C540 150 590 300 570 420S550 650 585 770H620V-10Z" fill="#F3F3F3" />
            <g fill="none" stroke="#EAEAEA" strokeLinecap="round">
              {ROADS.map((d) => (
                <path key={d} d={d} strokeWidth={14} />
              ))}
              {LANES.map((d) => (
                <path key={d} d={d} strokeWidth={6} />
              ))}
            </g>
            {PINS.map(([x, y], i) => (
              <g key={i} transform={`translate(${x} ${y})`}>
                {PULSING.has(i) && <circle className="ping" style={style({ "--i": i })} r={12} cy={-11} fill="#16A34A" />}
                <g className="pin" style={style({ "--i": i })}>
                  <path d="M0-24c-7 0-12.5 5.4-12.5 12.2C-12.5-2.6 0 10 0 10S12.5-2.6 12.5-11.8C12.5-18.6 7-24 0-24z" />
                  <circle cy={-12} r={4.4} fill="#fff" />
                </g>
              </g>
            ))}
          </svg>

          <div className="rise relative mx-auto w-[min(64vw,300px)] py-12" style={style({ "--d": "150ms" })}>
            <Phone
              eager
              shots={[
                {
                  src: "/app/map.webp",
                  alt: "PowerBunk map of Chennai with charger pins, and a list of nearby chargers showing free ports, speed and plug type",
                },
              ]}
            />
          </div>

          <div
            className="rise absolute left-0 top-[30%] hidden w-[264px] rounded-2xl bg-paper p-4 shadow-[0_20px_50px_-20px_rgba(0,0,0,0.35)] ring-1 ring-line sm:block"
            style={style({ "--d": "1600ms" })}
            aria-hidden
          >
            <div className="flex items-baseline justify-between gap-3">
              <p className="text-[15px] font-semibold">Zeon Charging Station</p>
              <p className="shrink-0 text-[13px] text-graphite">1.2 km</p>
            </div>
            <p className="mt-1 flex items-center gap-2 text-[13px] text-graphite">
              <span className="size-2 rounded-full bg-go" />2 of 2 free, 180 kW, CCS2
            </p>
          </div>
        </div>
      </div>
    </section>
  );
}
