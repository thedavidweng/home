import { defineConfig } from 'vite-plus'

export default defineConfig({
  build: {
    lib: { entry: 'src/index.ts', formats: ['es'] },
  },
  fmt: {
    ignorePatterns: ['.agents/**', 'dist/**', 'docs/**', '*.md', 'skills-lock.json', '.github/**'],
    semi: false,
    singleQuote: true,
  },
  lint: {
    ignorePatterns: ['.agents/**', 'dist/**'],
    options: { typeAware: true, typeCheck: true },
  },
})
