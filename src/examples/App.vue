<script setup lang="ts">
import { ref } from 'vue'

import VueSuggestion from '../components/VueSuggestion.vue'
import ItemTemplate from './ItemTemplate.vue'
import type { SuggestionItem } from '../types'

const item = ref<SuggestionItem | null>(null)

const allItems = ref<SuggestionItem[]>([
  { id: 1, name: 'Golden Retriever' },
  { id: 2, name: 'Cat' },
  { id: 3, name: 'Squirrel' },
  { id: 4, name: 'Rabbit' },
  { id: 5, name: 'Hamster' }
])

const filteredItems = ref<SuggestionItem[]>([])

function setLabel(item: SuggestionItem): string {
  return item.name
}

function onInputChanged(text: string): void {
  if (!text) {
    filteredItems.value = []
    return
  }

  filteredItems.value = allItems.value.filter(i =>
    i.name.toLowerCase().includes(text.toLowerCase())
  )
}

function onItemSelected(selectedItem: SuggestionItem): void {
  console.log('Selected:', selectedItem)
}
</script>

<template>
  <div style="max-width: 400px; margin: 40px auto; padding: 20px">
    <h2>Vue Suggestion Demo</h2>

    <VueSuggestion
      v-model="item"
      :items="filteredItems"
      :item-template="ItemTemplate"
      :set-label="setLabel"
      :min-len="1"
      :input-options="{
        placeholder: 'Введите животное...',
        type: 'text'
      }"
      @changed="onInputChanged"
      @selected="onItemSelected"
    />

    <div v-if="item" style="margin-top: 20px; padding: 12px; background: #f0f9ff; border-radius: 6px">
      <strong>Выбрано:</strong>
      <pre>{{ JSON.stringify(item, null, 2) }}</pre>
    </div>
  </div>
</template>
