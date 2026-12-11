import { Check, PlugZap } from "lucide-react";
import { PlugRow } from "./Plugs";

// A phone home screen crowded with look-alike charging apps; PowerBunk is the only one that stands out.
const TILES = 16;
const POWERBUNK_TILE = 5;

const POINTS = [
  "EV aggregator: every charging network on one map.",
  "Two-step verified stations. No ghost stations.",
  "Built for cars, bikes, scooters, autos and buses.",
];

export function OneApp() {
  return (
    <section id="why" aria-labelledby="why-title" className="py-20 lg:py-32">
      <div className="wrap">
        <div className="grid items-center gap-16 lg:grid-cols-2 lg:gap-20">
          <div>
            <h2 id="why-title" className="display max-w-[14ch] text-[clamp(2.75rem,5vw,4.5rem)]">
              Why juggle <span className="whitespace-nowrap">10–20</span> charging apps?
            </h2>
            <p className="mt-6 max-w-[40ch] text-xl leading-snug text-graphite">
              Every network has its own app, its own login and its own map. PowerBunk brings them all together.
            </p>
            <ul className="mt-8 space-y-3">
              {POINTS.map((point) => (
                <li key={point} className="flex items-start gap-3 text-lg">
                  <span className="mt-0.5 grid size-6 shrink-0 place-items-center rounded-full bg-ink text-paper">
                    <Check size={14} strokeWidth={3} aria-hidden />
                  </span>
                  {point}
                </li>
              ))}
            </ul>
            <p className="mt-9 text-2xl font-extrabold tracking-tight wide">One app for all of it. PowerBunk.</p>
          </div>

          <div className="relative mx-auto w-full max-w-[400px]">
            <ul aria-hidden className="grid grid-cols-4 gap-4 rounded-[40px] bg-mist p-6 sm:gap-5 sm:p-8">
              {Array.from({ length: TILES }, (_, i) =>
                i === POWERBUNK_TILE ? (
                  <li key={i} className="relative z-10 scale-[1.18]">
                    <img
                      src="/logo/icon-512.png"
                      alt=""
                      className="aspect-square w-full rounded-[22%] shadow-[0_14px_30px_-10px_rgba(0,0,0,0.55)]"
                    />
                  </li>
                ) : (
                  <li key={i} className="grid aspect-square place-items-center rounded-[22%] bg-paper text-[#CFCFCF]">
                    <PlugZap size={22} strokeWidth={1.75} />
                  </li>
                ),
              )}
            </ul>
            <p className="absolute -top-4 right-2 rotate-[6deg] rounded-full bg-ink px-4 py-1.5 text-sm font-bold text-paper sm:-right-4">
              Uninstall the rest.
            </p>
          </div>
        </div>

        <div className="mt-20 border-t border-line pt-12 lg:mt-28 lg:pt-16">
          <PlugRow />
        </div>
      </div>
    </section>
  );
}
