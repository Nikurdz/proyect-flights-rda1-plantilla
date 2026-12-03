// @vitest-environment jsdom
import React from 'react';
import { cleanup, fireEvent, render, screen } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { afterEach, describe, expect, it, vi } from 'vitest';

vi.mock('../../src/api/endpoints/catalog', () => ({
  useLocalidades: () => ({ data: [], isLoading: false, isError: false, refetch: vi.fn() }),
}));

import { SearchBar } from '../../src/features/search/SearchBar';

afterEach(cleanup);

const renderBar = () =>
  render(
    <MemoryRouter>
      <SearchBar />
    </MemoryRouter>,
  );

describe('SearchBar return date', () => {
  it('shows «Vuelta» for a round trip', () => {
    renderBar();
    expect(screen.getByLabelText('Vuelta')).toBeTruthy();
  });

  it('does not render «Vuelta» for a one-way trip', () => {
    renderBar();
    fireEvent.click(screen.getByRole('button', { name: 'Solo ida' }));
    expect(screen.queryByLabelText('Vuelta')).toBeNull();
    expect(screen.getByLabelText('Ida')).toBeTruthy();
  });

  it('keeps the last return date when going back to round trip', () => {
    renderBar();
    const first = screen.getByLabelText('Vuelta') as HTMLInputElement;
    const far = '2099-05-20';
    fireEvent.change(first, { target: { value: far } });
    fireEvent.click(screen.getByRole('button', { name: 'Solo ida' }));
    expect(screen.queryByLabelText('Vuelta')).toBeNull();
    fireEvent.click(screen.getByRole('button', { name: 'Ida y vuelta' }));
    expect((screen.getByLabelText('Vuelta') as HTMLInputElement).value).toBe(far);
  });
});
