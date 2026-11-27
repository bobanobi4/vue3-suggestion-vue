import type { App } from 'vue'

import VueSuggestion from './components/VueSuggestion.vue'

export * from './types'

export { VueSuggestion }

export default {
  install(app: App) {
    app.component('VueSuggestion', VueSuggestion)
    app.component('vue-suggestion', VueSuggestion)
  }
}
