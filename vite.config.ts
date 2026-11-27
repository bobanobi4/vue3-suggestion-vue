import { fileURLToPath, URL } from 'node:url'

import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import dts from 'vite-plugin-dts'

export default defineConfig({
  plugins: [
    vue(),
    dts({
      insertTypesEntry: true,
      include: ['src/**/*.ts', 'src/**/*.vue'],
      outDir: 'dist/types'
    })
  ],

  build: {
    lib: {
      entry: fileURLToPath(new URL('./src/index.ts', import.meta.url)),
      name: 'VueSuggestion',
      formats: ['es', 'umd', 'cjs'],
      fileName: format => {
        if (format === 'es') return 'vue-suggestion.mjs'
        if (format === 'umd') return 'vue-suggestion.umd.js'
        return 'vue-suggestion.cjs'
      }
    },

    rollupOptions: {
      external: ['vue'],
      output: {
        globals: {
          vue: 'Vue'
        },
        assetFileNames: assetInfo => {
          if (assetInfo.name === 'style.css') return 'vue-suggestion.css'
          return assetInfo.name ?? 'assets/[name].[ext]'
        }
      }
    },

    cssCodeSplit: false
  }
})
