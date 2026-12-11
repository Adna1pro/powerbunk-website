/** Oversized background word behind a section. Decorative only: hidden from screen readers. */
export function Watermark({ children, className }: { children: React.ReactNode; className: string }) {
  return (
    <p aria-hidden className={`pointer-events-none absolute select-none whitespace-nowrap leading-none ${className}`}>
      {children}
    </p>
  );
}
