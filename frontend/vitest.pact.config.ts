import { defineConfig } from 'vitest/config';

// Consumer-driven contract tests (Pact). Kept apart from `npm test`: they start a Pact mock server and write
// ../contracts/pact/vuelos-frontend-vuelos-api.json, which the backend verifies (npm run test:pact:provider).
export default defineConfig({
  test: {
    include: ['tests/pact/**/*.pact.ts'],
    environment: 'jsdom',
    testTimeout: 30_000,
  },
});
