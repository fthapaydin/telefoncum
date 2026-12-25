import react from '@vitejs/plugin-react';
import { defineConfig } from 'vitest/config';

export default defineConfig({
  plugins: [react()],
  // Bağlantılar göreli: panel alan adının kökünde de alt klasöründe de açılır.
  base: './',
  server: { port: 5178, strictPort: true, host: '127.0.0.1' },
  test: { environment: 'node', testTimeout: 20000 },
});
