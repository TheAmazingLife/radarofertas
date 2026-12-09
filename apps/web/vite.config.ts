import { defineConfig } from 'vitest/config'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { VitePWA } from 'vite-plugin-pwa'
import { OPCIONES_PWA } from './src/pwa/opciones'

export default defineConfig({
  plugins: [react(), tailwindcss(), VitePWA(OPCIONES_PWA)],
  test: {
    environment: 'node',
  },
})
