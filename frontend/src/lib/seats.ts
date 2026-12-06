import type { AsientoElegidoDto } from '../api/types';

/** Seats picked so far: passenger id -> leg id (trayectoId) -> seat number such as "12A". */
export type SeatSelections = Record<string, Record<string, string>>;

/** Who holds a seat on a leg, if anybody. */
export function seatHolder(selections: SeatSelections, trayectoId: string, seat: string): string | undefined {
  return Object.keys(selections).find((passengerId) => selections[passengerId]?.[trayectoId] === seat);
}

/**
 * Picks a seat for a passenger on a leg. Picking the seat they already hold clears it; a seat that
 * another passenger already holds is left alone (the map shows it as taken).
 */
export function toggleSeat(selections: SeatSelections, passengerId: string, trayectoId: string, seat: string): SeatSelections {
  const holder = seatHolder(selections, trayectoId, seat);
  if (holder && holder !== passengerId) return selections;

  const mine = { ...(selections[passengerId] ?? {}) };
  if (mine[trayectoId] === seat) {
    delete mine[trayectoId];
  } else {
    mine[trayectoId] = seat;
  }
  const next = { ...selections, [passengerId]: mine };
  if (Object.keys(mine).length === 0) delete next[passengerId];
  return next;
}

/** The slice of a seat map that matters here: what the API sends per seat. */
export interface SeatMapLike {
  filas: { seats: { seatNumber: string; isAvailable: boolean; status?: string }[] }[];
}

/**
 * Removes from the picks of one leg the seats the map no longer offers (held or sold to someone
 * else). A seat the map does not mention is kept. Returns the SAME object when nothing was removed.
 */
export function dropUnavailable(selections: SeatSelections, trayectoId: string, mapa: SeatMapLike): { selections: SeatSelections; removed: string[] } {
  const gone = new Set<string>();
  for (const row of mapa.filas) {
    for (const seat of row.seats) {
      if (!seat.isAvailable) gone.add(seat.seatNumber);
    }
  }
  const removed: string[] = [];
  const next: SeatSelections = {};
  for (const [passengerId, legs] of Object.entries(selections)) {
    const seat = legs[trayectoId];
    if (seat && gone.has(seat)) {
      removed.push(seat);
      const rest = { ...legs };
      delete rest[trayectoId];
      if (Object.keys(rest).length > 0) next[passengerId] = rest;
    } else {
      next[passengerId] = legs;
    }
  }
  return removed.length === 0 ? { selections, removed } : { selections: next, removed };
}

/** The notice shown when {@link dropUnavailable} removed seats. */
export function unavailableSeatsNotice(seats: string[]): string {
  if (seats.length === 1) return `El asiento ${seats[0]} ya no está disponible; elige otro.`;
  return `Los asientos ${seats.slice(0, -1).join(', ')} y ${seats[seats.length - 1]} ya no están disponibles; elige otros.`;
}

/** The passenger who should pick next on a leg: the first without a seat after the current one. */
export function nextWithoutSeat(selections: SeatSelections, passengerIds: string[], trayectoId: string, currentId: string): string {
  const start = passengerIds.indexOf(currentId);
  for (let step = 1; step <= passengerIds.length; step += 1) {
    const candidate = passengerIds[(start + step) % passengerIds.length];
    if (!selections[candidate]?.[trayectoId]) return candidate;
  }
  return currentId;
}

/** What the API takes for one passenger; undefined when no seat was picked (the field is optional). */
export function toAsientosPayload(selections: SeatSelections, passengerId: string): AsientoElegidoDto[] | undefined {
  const mine = selections[passengerId];
  if (!mine) return undefined;
  const list = Object.entries(mine).map(([trayectoId, asiento]) => ({ trayectoId, asiento }));
  return list.length > 0 ? list : undefined;
}

/** Rebuilds the picks from a saved offer, so coming back to the step keeps them. */
export function selectionsFromRegistered(pasajeros?: { id: string; asientos?: AsientoElegidoDto[] }[]): SeatSelections {
  const out: SeatSelections = {};
  for (const p of pasajeros ?? []) {
    if (!p.asientos?.length) continue;
    out[p.id] = Object.fromEntries(p.asientos.map((a) => [a.trayectoId, a.asiento]));
  }
  return out;
}

const TRAITS: Record<string, string> = {
  WINDOW: 'ventana',
  AISLE: 'pasillo',
  EXTRA_LEGROOM: 'más espacio para las piernas',
  EMERGENCY_EXIT: 'salida de emergencia',
};

/** Spanish description of a seat's characteristics, for tooltips and screen readers. */
export function seatTraits(characteristics: string[]): string {
  return characteristics.map((c) => TRAITS[c]).filter(Boolean).join(', ');
}
