<script setup lang="ts">
import type { SuggestionItem } from '../types'

defineProps<{
  item: SuggestionItem
}>()
</script>

<template>
  <div style="display: flex; gap: 8px; align-items: center">
    <b style="color: #666">#{{ item.id }}</b>
    <span>{{ item.name }}</span>
  </div>
</template>
