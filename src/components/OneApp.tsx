import { Check } from "lucide-react";
import { AppGrid } from "./AppGrid";
import { PlugRow } from "./Plugs";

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

          <AppGrid />
        </div>

        <div className="mt-20 border-t border-line pt-12 lg:mt-28 lg:pt-16">
          <PlugRow />
        </div>
      </div>
    </section>
  );
}
