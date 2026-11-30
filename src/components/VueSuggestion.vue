<script setup lang="ts">
import {
  computed,
  onMounted,
  ref,
  watch
} from 'vue'

import type { Component } from 'vue'

import type {
  InputOptions,
  ItemGroup,
  NormalizedItem,
  SuggestionItem,
  SuggestionOptions
} from '../types'

// ---------------------------------------------------------------------------
// Props — только типы, без ссылок на локальные переменные
// ---------------------------------------------------------------------------
const props = defineProps<{
  modelValue?: SuggestionItem | string | number | null
  itemTemplate?: Component | null
  minLen?: number
  setLabel?: (item: SuggestionItem) => string
  items?: SuggestionItem[]
  disabled?: boolean
  loading?: boolean
  styleClasses?: string | string[] | Record<string, boolean>
  inputOptions?: InputOptions
  suggestionOptions?: SuggestionOptions
}>()

// ---------------------------------------------------------------------------
// Дефолты через computed — это решает проблему с локальными переменными
// ---------------------------------------------------------------------------
const mergedInputOptions = computed<InputOptions>(() => ({
  id: '',
  maxlength: 100,
  type: 'search',
  placeholder: '',
  styleClasses: '',
  wrapperStyleClasses: '',
  ...props.inputOptions
}))

const mergedSuggestionOptions = computed<SuggestionOptions>(() => ({
  listStyleClasses: '',
  groupStyleClasses: '',
  groupHeaderStyleClasses: '',
  itemWrapperStyleClasses: '',
  itemStyleClasses: '',
  ...props.suggestionOptions
}))

const mergedMinLen = computed(() => props.minLen ?? 2)

const mergedSetLabel = computed(
  () => props.setLabel ?? ((item: SuggestionItem) => String(item))
)

// ---------------------------------------------------------------------------
// Emits
// ---------------------------------------------------------------------------
const emit = defineEmits<{
  (e: 'update:modelValue', value: SuggestionItem | null): void
  (e: 'selected', item: SuggestionItem): void
  (e: 'changed', searchText: string): void
  (e: 'clear'): void
  (e: 'focus', searchText: string): void
  (e: 'blur', searchText: string): void
  (e: 'key-up', searchText: string): void
  (e: 'key-down', searchText: string): void
  (e: 'enter', item: SuggestionItem | undefined): void
}>()

// ---------------------------------------------------------------------------
// Reactive state
// ---------------------------------------------------------------------------
const searchText = ref('')
const showList = ref(false)
const cursor = ref(0)

// ---------------------------------------------------------------------------
// Computed
// ---------------------------------------------------------------------------
const itemGroups = computed<ItemGroup[]>(() => {
  return props.items.reduce<ItemGroup[]>((prv, crr, index) => {
    const groupName = crr.suggestionGroup || ''
    const item: NormalizedItem = {
      ...crr,
      vsItemIndex: index
    }
    const foundGroup = prv.find(gr => gr.header === groupName)
    if (foundGroup) {
      foundGroup.items.push(item)
    } else {
      prv.push({
        header: groupName,
        items: [item]
      })
    }
    return prv
  }, [])
})

// ---------------------------------------------------------------------------
// Methods
// ---------------------------------------------------------------------------
function isAbleToShowList(): boolean {
  return (
    (searchText.value || '').length >= mergedMinLen.value &&
    props.items.length > 0
  )
}

function checkMissingProps(): void {
  if (!props.itemTemplate) {
    console.warn(
      'You need to pass `itemTemplate` as the suggestion list item template'
    )
  }
}

function inputChange(): void {
  showList.value = isAbleToShowList()
  cursor.value = 0
  emit('changed', searchText.value)
}

function clear(): void {
  emit('clear')
}

function focus(): void {
  emit('focus', searchText.value)
  showList.value = isAbleToShowList()
}

function blur(): void {
  emit('blur', searchText.value)
  // timeout чтобы событие клика по элементу списка успело сработать
  setTimeout(() => {
    showList.value = false
  }, 200)
}

function selectItem(item: NormalizedItem): void {
  if (item) {
    searchText.value = mergedSetLabel.value(item)
    emit('selected', item)
  }
  emit('update:modelValue', item)
}

function keyUp(): void {
  emit('key-up', searchText.value)
  if (cursor.value > 0) {
    cursor.value -= 1
  }
}

function keyDown(): void {
  emit('key-down', searchText.value)
  if (cursor.value < props.items.length - 1) {
    cursor.value += 1
  }
}

function keyEnter(): void {
  if (showList.value && props.items[cursor.value]) {
    selectItem(props.items[cursor.value] as NormalizedItem)
    showList.value = false
  }
  emit('enter', props.items[cursor.value])
}

// ---------------------------------------------------------------------------
// Watchers
// ---------------------------------------------------------------------------
watch(
  () => props.modelValue,
  value => {
    if (!value) {
      return
    }
    if (typeof value === 'object') {
      searchText.value = mergedSetLabel.value(value as SuggestionItem)
    }
  },
  { deep: true }
)

watch(
  () => props.items.length,
  () => {
    showList.value = isAbleToShowList()
  }
)

// ---------------------------------------------------------------------------
// Lifecycle
// ---------------------------------------------------------------------------
onMounted(() => {
  checkMissingProps()
  if (props.modelValue && typeof props.modelValue === 'object') {
    searchText.value = mergedSetLabel.value(props.modelValue as SuggestionItem)
  }
})
</script>

<template>
  <div :class="[styleClasses, 'vue-suggestion']">
    <div
      :class="[
        { vs__selected: modelValue },
        mergedInputOptions.wrapperStyleClasses,
        'vs__input-group'
      ]"
    >
      <input
        v-model="searchText"
        :type="mergedInputOptions.type"
        :class="[mergedInputOptions.styleClasses, 'vs__input']"
        :placeholder="mergedInputOptions.placeholder"
        :disabled="disabled"
        :maxlength="mergedInputOptions.maxlength"
        :id="mergedInputOptions.id"
        @search="clear"
        @blur="blur"
        @focus="focus"
        @input="inputChange"
        @keydown.enter.prevent="keyEnter"
        @keydown.up.prevent="keyUp"
        @keydown.down.prevent="keyDown"
      />
      <slot name="input-append" />
    </div>

    <slot v-if="loading" name="loading">
      <div class="vs__loading">Loading...</div>
    </slot>

    <slot v-else-if="showList" name="suggestionList">
      <div :class="[mergedSuggestionOptions.listStyleClasses, 'vs__list']">
        <div
          v-for="(group, index) in itemGroups"
          :class="mergedSuggestionOptions.groupStyleClasses"
          :key="index"
        >
          <div
            v-if="itemGroups.length > 1 || group.header"
            :class="[
              mergedSuggestionOptions.groupHeaderStyleClasses,
              'vs__group-header'
            ]"
          >
            {{ group.header }}
          </div>
          <div
            v-for="item in group.items"
            :key="item.vsItemIndex"
            :class="[
              { 'vs__item-active': item.vsItemIndex === cursor },
              mergedSuggestionOptions.itemWrapperStyleClasses,
              'vs__list-item'
            ]"
            @click="selectItem(item)"
            @mouseover="cursor = item.vsItemIndex"
          >
            <div :class="mergedSuggestionOptions.itemStyleClasses">
              <component
                v-if="itemTemplate"
                :is="itemTemplate"
                :item="item"
              />
              <span v-else>{{ mergedSetLabel(item) }}</span>
            </div>
          </div>
        </div>
      </div>
    </slot>
  </div>
</template>

<style>
.vue-suggestion {
  position: relative;
}
.vue-suggestion .vs__list,
.vue-suggestion .vs__loading {
  position: absolute;
}
.vue-suggestion .vs__list .vs__list-item {
  cursor: pointer;
}
.vue-suggestion .vs__list .vs__list-item.vs__item-active {
  background-color: #f3f6fa;
}
</style>