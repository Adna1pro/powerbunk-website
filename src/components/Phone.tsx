export type Shot = {
  src: string;
  alt: string;
  /** "contain" for screenshots shorter than the screen (e.g. keyboard cropped off). */
  fit?: "cover" | "contain";
};

/** iPhone-style frame. Pass several shots and an `active` index to cross-fade between screens. */
export function Phone({ shots, active = 0, eager = false }: { shots: Shot[]; active?: number; eager?: boolean }) {
  return (
    <div className="relative rounded-[46px] bg-ink p-[9px] shadow-[0_50px_90px_-40px_rgba(0,0,0,0.55)]">
      <div className="relative aspect-[9/19.5] overflow-hidden rounded-[37px] bg-paper">
        <div className="flex h-[30px] items-center justify-between px-6 pt-1 text-[12px] font-semibold" aria-hidden>
          <span>9:41</span>
          <svg width="40" height="11" viewBox="0 0 40 11" fill="currentColor">
            <rect x="0" y="7" width="3" height="4" rx="1" />
            <rect x="4.5" y="5" width="3" height="6" rx="1" />
            <rect x="9" y="2.5" width="3" height="8.5" rx="1" />
            <rect x="13.5" y="0" width="3" height="11" rx="1" />
            <rect x="21" y="0.5" width="17" height="10" rx="3" fill="none" stroke="currentColor" />
            <rect x="23" y="2.5" width="11" height="6" rx="1.5" />
          </svg>
        </div>
        <div className="absolute left-1/2 top-[8px] h-[22px] w-[30%] -translate-x-1/2 rounded-full bg-ink" />
        <div className="absolute inset-x-0 bottom-0 top-[30px]">
          {shots.map((s, i) => (
            <img
              key={s.src}
              src={s.src}
              alt={s.alt}
              loading={eager ? "eager" : "lazy"}
              decoding="async"
              aria-hidden={i !== active}
              className={`absolute inset-0 h-full w-full object-top grayscale transition-opacity duration-500 ${
                s.fit === "contain" ? "object-contain" : "object-cover"
              } ${i === active ? "opacity-100" : "opacity-0"}`}
            />
          ))}
        </div>
      </div>
    </div>
  );
}
