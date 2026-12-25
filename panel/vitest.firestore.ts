import { defineConfig } from 'vitest/config';

export default defineConfig({ test: { include: ['test/firestore/*.ftest.ts'], testTimeout: 40000, fileParallelism: false } });
