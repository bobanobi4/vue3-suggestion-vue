<script setup lang="ts">
import {
  computed,
  onMounted,
  ref,
  watch
} from 'vue'

import type {
  Component,
} from 'vue'

import type {
  InputOptions,
  ItemGroup,
  NormalizedItem,
  SuggestionItem,
  SuggestionOptions
} from '../types'

// Default options
const defaultInputOptions: InputOptions = {
  id: '',
  maxlength: 100,
  type: 'search',
  placeholder: '',
  styleClasses: '',
  wrapperStyleClasses: ''
}

const defaultSuggestionOptions: SuggestionOptions = {
  listStyleClasses: '',
  groupStyleClasses: '',
  groupHeaderStyleClasses: '',
  itemWrapperStyleClasses: '',
  itemStyleClasses: ''
}

// Props
const props = withDefaults(
  defineProps<{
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
  }>(),
  {
    modelValue: null,
    itemTemplate: null,
    minLen: 2,
    setLabel: (item: SuggestionItem) => item as string,
    items: () => [],
    disabled: false,
    loading: false,
    styleClasses: '',
    inputOptions: () => ({ ...defaultInputOptions }),
    suggestionOptions: () => ({ ...defaultSuggestionOptions })
  }
)

// Emits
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

// Reactive state
const searchText = ref('')
const showList = ref(false)
const cursor = ref(0)

// Computed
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

// Methods
function isAbleToShowList(): boolean {
  return (searchText.value || '').length >= props.minLen && props.items.length > 0
}

function checkMissingProps(): void {
  if (!props.itemTemplate) {
    console.warn('You need to pass `itemTemplate` as the suggestion list item template')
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
  // set timeout for the click event to work
  setTimeout(() => {
    showList.value = false
  }, 200)
}

function selectItem(item: NormalizedItem): void {
  if (item) {
    searchText.value = props.setLabel(item)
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

// Watchers
watch(
  () => props.modelValue,
  value => {
    if (!value) {
      return
    }
    if (typeof value === 'object') {
      searchText.value = props.setLabel(value as SuggestionItem)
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

// Lifecycle
onMounted(() => {
  checkMissingProps()
  if (props.modelValue) {
    if (typeof props.modelValue === 'object') {
      searchText.value = props.setLabel(props.modelValue as SuggestionItem)
    }
  }
})
</script>

<template>
  <div :class="[styleClasses, 'vue-suggestion']">
    <div :class="[{ vs__selected: modelValue }, inputOptions.wrapperStyleClasses, 'vs__input-group']">
      <input
        v-model="searchText"
        :type="inputOptions.type"
        :class="[inputOptions.styleClasses, 'vs__input']"
        :placeholder="inputOptions.placeholder"
        :disabled="disabled"
        :maxlength="inputOptions.maxlength"
        :id="inputOptions.id"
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
      <div :class="[suggestionOptions.listStyleClasses, 'vs__list']">
        <div
          v-for="(group, index) in itemGroups"
          :class="suggestionOptions.groupStyleClasses"
          :key="index"
        >
          <div
            v-if="itemGroups.length > 1 || group.header"
            :class="[suggestionOptions.groupHeaderStyleClasses, 'vs__group-header']"
          >
            {{ group.header }}
          </div>
          <div
            v-for="item in group.items"
            :key="item.vsItemIndex"
            :class="[
              { 'vs__item-active': item.vsItemIndex === cursor },
              suggestionOptions.itemWrapperStyleClasses,
              'vs__list-item',
            ]"
            @click="selectItem(item)"
            @mouseover="cursor = item.vsItemIndex"
          >
            <div :class="suggestionOptions.itemStyleClasses">
              <component
                v-if="itemTemplate"
                :is="itemTemplate"
                :item="item"
              />
              <span v-else>{{ setLabel(item) }}</span>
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
