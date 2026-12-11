import type { ReactNode } from "react";

const dots = (pts: [number, number, number][]) =>
  pts.map(([cx, cy, r]) => <circle key={`${cx}-${cy}`} cx={cx} cy={cy} r={r} fill="currentColor" stroke="none" />);

// Simplified connector faces, drawn from the plug standards. Order follows how common each is in India.
const PLUGS: { name: string; kind: string; face: ReactNode }[] = [
  {
    name: "CCS2",
    kind: "DC",
    face: (
      <>
        <path d="M16.4 7H31.6A11 11 0 1 1 16.4 7Z" />
        {dots([
          [21, 11.5, 1.5],
          [27, 11.5, 1.5],
          [18.5, 16.5, 1.6],
          [24, 16.5, 1.6],
          [29.5, 16.5, 1.6],
        ])}
        <rect x="12.5" y="30" width="23" height="13" rx="6.5" />
        {dots([
          [19, 36.5, 3],
          [29, 36.5, 3],
        ])}
      </>
    ),
  },
  {
    name: "Type 2",
    kind: "AC",
    face: (
      <>
        <path d="M13.4 10H34.6A16 16 0 1 1 13.4 10Z" />
        {dots([
          [19.5, 16, 2],
          [28.5, 16, 2],
          [15.5, 24, 2.2],
          [24, 24, 2.2],
          [32.5, 24, 2.2],
          [19.5, 32, 2],
          [28.5, 32, 2],
        ])}
      </>
    ),
  },
  {
    name: "CHAdeMO",
    kind: "DC",
    face: (
      <>
        <circle cx="24" cy="24" r="17" />
        <circle cx="16.5" cy="24" r="4.2" />
        <circle cx="31.5" cy="24" r="4.2" />
        {dots([
          [24, 14.5, 1.6],
          [24, 33.5, 1.6],
          [24, 24, 1.6],
        ])}
      </>
    ),
  },
  {
    name: "Bharat DC",
    kind: "GB/T",
    face: (
      <>
        <circle cx="24" cy="24" r="17" />
        {dots([
          [17.5, 15.5, 1.6],
          [24, 13.5, 1.6],
          [30.5, 15.5, 1.6],
          [16, 22.5, 1.6],
          [24, 21, 1.6],
          [32, 22.5, 1.6],
        ])}
        <circle cx="18" cy="31" r="3.6" />
        <circle cx="30" cy="31" r="3.6" />
      </>
    ),
  },
  {
    name: "3-pin",
    kind: "Bharat AC",
    face: (
      <>
        <path d="M24 7.5 41 37.5H7Z" />
        {dots([
          [24, 19, 2.8],
          [17.5, 31, 2.2],
          [30.5, 31, 2.2],
        ])}
      </>
    ),
  },
  {
    name: "Type 1",
    kind: "AC",
    face: (
      <>
        <circle cx="24" cy="24" r="17" />
        {dots([
          [18.5, 18, 2.8],
          [29.5, 18, 2.8],
          [24, 31, 3.2],
          [17, 28, 1.4],
          [31, 28, 1.4],
        ])}
      </>
    ),
  },
  {
    name: "CCS1",
    kind: "DC",
    face: (
      <>
        <circle cx="24" cy="16" r="10.5" />
        {dots([
          [20.5, 13, 1.8],
          [27.5, 13, 1.8],
          [24, 20, 2],
        ])}
        <rect x="12.5" y="30" width="23" height="13" rx="6.5" />
        {dots([
          [19, 36.5, 3],
          [29, 36.5, 3],
        ])}
      </>
    ),
  },
  {
    name: "NACS",
    kind: "Tesla",
    face: (
      <>
        <path d="M24 6c11 0 17 7.5 17 17s-7.6 19-17 19S7 32.5 7 23 13 6 24 6Z" />
        {dots([
          [17.5, 21, 3.4],
          [30.5, 21, 3.4],
          [24, 32, 2.4],
          [19, 31, 1.4],
          [29, 31, 1.4],
        ])}
      </>
    ),
  },
];

export function Plugs() {
  return (
    <section aria-labelledby="plugs-title" className="border-y border-line py-20 lg:py-24">
      <div className="wrap grid gap-12 lg:grid-cols-[minmax(0,1fr)_minmax(0,2.2fr)] lg:items-center lg:gap-16">
        <div>
          <h2 id="plugs-title" className="text-[clamp(1.75rem,3vw,2.5rem)] font-extrabold leading-tight tracking-tight wide">
            Whatever you plug in.
          </h2>
          <p className="mt-3 max-w-[34ch] text-graphite">
            From a CCS2 fast charger to the 3-pin socket at home. Pick your plug and skip the chargers that don&apos;t fit.
          </p>
        </div>
        <ul className="grid grid-cols-4 gap-x-4 gap-y-10 sm:grid-cols-8">
          {PLUGS.map((p) => (
            <li key={p.name} className="flex flex-col items-center text-center">
              <svg
                viewBox="0 0 48 48"
                className="size-12 sm:size-14 lg:size-16"
                fill="none"
                stroke="currentColor"
                strokeWidth={1.6}
                strokeLinejoin="round"
                aria-hidden
              >
                {p.face}
              </svg>
              <p className="mt-3 text-[15px] font-semibold leading-tight">{p.name}</p>
              <p className="text-[13px] text-graphite">{p.kind}</p>
            </li>
          ))}
        </ul>
      </div>
    </section>
  );
}
