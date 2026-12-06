import React, { useEffect, useState } from 'react';

export interface BrandLoaderStep {
  /** Milliseconds after the overlay opens. */
  after: number;
  message: string;
}

/** Messages while an offer is created. The last one tells the server was asleep (it scales to zero on Azure). */
const RESERVATION_LOADER_STEPS: BrandLoaderStep[] = [
  { after: 0, message: 'Preparando tu reserva…' },
  { after: 1500, message: 'Apartando tus asientos…' },
  { after: 4000, message: 'Despertando el servidor, puede tardar unos segundos…' },
];

const ARC = 'fill-none stroke-gold [stroke-linecap:round] [stroke-width:4.5]';

/**
 * Full-screen, non-dismissible loader with the brand emblem drawing itself (same animation as the
 * `#ram-loader` of the Flutter web shell) and a message that changes while the wait goes on.
 * With reduced motion the emblem is drawn and still.
 */
export const BrandLoaderOverlay: React.FC<{ steps?: BrandLoaderStep[] }> = ({ steps = RESERVATION_LOADER_STEPS }) => {
  const [message, setMessage] = useState(steps[0]?.message ?? '');

  useEffect(() => {
    const timers = steps.slice(1).map((step) => setTimeout(() => setMessage(step.message), step.after));
    return () => timers.forEach(clearTimeout);
  }, [steps]);

  return (
    <div
      role="status"
      aria-live="polite"
      aria-busy="true"
      className="fixed inset-0 z-[100] flex flex-col items-center justify-center gap-5 bg-paper/95 px-6 text-center"
    >
      <svg viewBox="0 0 64 64" className="h-[72px] w-[72px] overflow-visible" aria-hidden="true" focusable="false">
        <path
          d="M32 14a18 18 0 1 0 18 18"
          className={`${ARC} [stroke-dasharray:120] [stroke-dashoffset:120] motion-safe:animate-ram-draw motion-reduce:[stroke-dashoffset:0]`}
        />
        <path
          d="M32 24a8 8 0 1 0 8 8"
          className={`${ARC} [stroke-dasharray:52] [stroke-dashoffset:52] motion-safe:animate-ram-draw motion-safe:[animation-delay:250ms] motion-reduce:[stroke-dashoffset:0]`}
        />
        <circle cx="50" cy="32" r="3.2" className="fill-gold motion-safe:animate-ram-dot" />
      </svg>
      <p className="text-[15px] tracking-[0.32em] text-ink" aria-hidden="true">
        <b className="font-semibold">RAM</b> <span className="font-light">ALLIANCE</span>
      </p>
      <p className="max-w-xs text-small text-muted">{message}</p>
    </div>
  );
};
