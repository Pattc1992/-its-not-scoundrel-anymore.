import { defineConfig } from 'vite';

export default defineConfig({
  base: process.env.GITHUB_ACTIONS ? '/-its-not-scoundrel-anymore./' : '/',
  build: { outDir: 'dist', sourcemap: true },
  server: { host: '0.0.0.0' }
});
