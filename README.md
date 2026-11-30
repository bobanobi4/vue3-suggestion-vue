#  vue3-suggestion-vue

Компонент поля ввода с выпадающим списком подсказок для **Vue 3 + TypeScript**.

Это порт оригинального пакета [vue-suggestion](https://github.com/iamstevendao/vue-suggestion) с Vue 2 на Vue 3 с использованием Composition API и `<script setup>`.

## ✨ Возможности

- ✅ Полная поддержка Vue 3 и Composition API
- ✅ TypeScript из коробки
- ✅ Гибкая настройка через пропсы и слоты
- ✅ Группировка элементов
- ✅ Кастомный шаблон элемента списка
- ✅ Управление с клавиатуры (↑ ↓ Enter Esc)
- ✅ Локальная и удаленная фильтрация
- ✅ Состояние загрузки
- ✅ Легко кастомизируемые CSS классы

---

## 📦 Установка

```bash
npm install  vue3-suggestion-vue
```

Или через yarn:

```bash
yarn add  vue3-suggestion-vue
```

Или через pnpm:

```bash
pnpm add  vue3-suggestion-vue
```

---

## 🚀 Быстрый старт

### Регистрация через плагин (глобально)

```ts
// main.ts
import { createApp } from 'vue'
import VueSuggestion from ' vue3-suggestion-vue'
import ' vue3-suggestion-vue/dist/vue-suggestion.css'

import App from './App.vue'

const app = createApp(App)

app.use(VueSuggestion)

app.mount('#app')
```

После этого компонент будет доступен во всех шаблонах как `<VueSuggestion>` или `<vue-suggestion>`.

### Локальная регистрация

```vue
<script setup lang="ts">
import { VueSuggestion } from ' vue3-suggestion-vue'
import ' vue3-suggestion-vue/dist/vue-suggestion.css'
</script>

<template>
  <VueSuggestion v-model="item" :items="items" />
</template>
```

---

## 📝 Базовый пример

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { VueSuggestion } from ' vue3-suggestion-vue'
import type { SuggestionItem } from ' vue3-suggestion-vue'
import ItemTemplate from './ItemTemplate.vue'
import ' vue3-suggestion-vue/dist/vue-suggestion.css'

const item = ref<SuggestionItem | null>(null)

const items = ref<SuggestionItem[]>([
  { id: 1, name: 'Golden Retriever' },
  { id: 2, name: 'Cat' },
  { id: 3, name: 'Squirrel' },
])

function setLabel(item: SuggestionItem): string {
  return item.name
}

function onChanged(text: string): void {
  console.log('Поиск:', text)
}

function onSelected(selected: SuggestionItem): void {
  console.log('Выбрано:', selected)
}
</script>

<template>
  <VueSuggestion
    v-model="item"
    :items="items"
    :item-template="ItemTemplate"
    :set-label="setLabel"
    :min-len="0"
    :input-options="{ placeholder: 'Выберите животное...' }"
    @changed="onChanged"
    @selected="onSelected"
  />

  <div v-if="item">
    Выбрано: <strong>{{ item.name }}</strong> (id: {{ item.id }})
  </div>
</template>
```

### Шаблон элемента `ItemTemplate.vue`

```vue
<script setup lang="ts">
import type { SuggestionItem } from ' vue3-suggestion-vue'

defineProps<{
  item: SuggestionItem
}>()
</script>

<template>
  <div class="custom-item">
    <span class="custom-item__id">#{{ item.id }}</span>
    <span class="custom-item__name">{{ item.name }}</span>
  </div>
</template>

<style scoped>
.custom-item {
  display: flex;
  gap: 8px;
  align-items: center;
}

.custom-item__id {
  color: #6b7280;
  font-size: 0.85em;
}
</style>
```

---

## 🔍 Удаленный поиск (API)

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { VueSuggestion } from ' vue3-suggestion-vue'
import type { SuggestionItem } from ' vue3-suggestion-vue'
import ItemTemplate from './ItemTemplate.vue'

const item = ref<SuggestionItem | null>(null)
const items = ref<SuggestionItem[]>([])
const loading = ref(false)

function setLabel(item: SuggestionItem): string {
  return item.name
}

async function onChanged(text: string): Promise<void> {
  if (text.length < 2) {
    items.value = []
    return
  }

  loading.value = true

  try {
    const response = await fetch(
      `/api/search?q=${encodeURIComponent(text)}`
    )
    items.value = await response.json()
  } catch (error) {
    console.error('Ошибка поиска:', error)
    items.value = []
  } finally {
    loading.value = false
  }
}
</script>

<template>
  <VueSuggestion
    v-model="item"
    :items="items"
    :loading="loading"
    :min-len="2"
    :item-template="ItemTemplate"
    :set-label="setLabel"
    :input-options="{ placeholder: 'Поиск...' }"
    @changed="onChanged"
  >
    <template #loading>
      <div class="custom-loading">Загрузка...</div>
    </template>
  </VueSuggestion>
</template>
```

---

## 📂 Группировка элементов

Добавьте поле `suggestionGroup` к элементам — компонент автоматически сгруппирует их.

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { VueSuggestion } from ' vue3-suggestion-vue'
import type { SuggestionItem } from ' vue3-suggestion-vue'

const item = ref<SuggestionItem | null>(null)

const items = ref<SuggestionItem[]>([
  { id: 1, name: 'Dog', suggestionGroup: 'Pets' },
  { id: 2, name: 'Cat', suggestionGroup: 'Pets' },
  { id: 3, name: 'Squirrel', suggestionGroup: 'Wild' },
  { id: 4, name: 'Bird', suggestionGroup: 'Wild' },
])

function setLabel(item: SuggestionItem): string {
  return item.name
}
</script>

<template>
  <VueSuggestion
    v-model="item"
    :items="items"
    :min-len="0"
    :set-label="setLabel"
    :suggestion-options="{
      groupHeaderStyleClasses: 'group-header',
    }"
  />
</template>

<style>
.group-header {
  font-weight: bold;
  padding: 8px;
  background: #f1f5f9;
  text-transform: uppercase;
  font-size: 0.75em;
  color: #64748b;
}
</style>
```

---

## 🔧 API

### Props

| Prop | Тип | По умолчанию | Описание |
|------|-----|--------------|----------|
| `modelValue` | `SuggestionItem \| string \| number \| null` | `null` | Текущее выбранное значение (v-model) |
| `items` | `SuggestionItem[]` | `[]` | Массив элементов для отображения в списке |
| `itemTemplate` | `Component \| null` | `null` | Vue-компонент для рендера элемента списка |
| `setLabel` | `(item: SuggestionItem) => string` | `(item) => item` | Функция для получения текста, который будет показан в input |
| `minLen` | `number` | `2` | Минимальная длина текста для показа списка |
| `loading` | `boolean` | `false` | Включает отображение индикатора загрузки |
| `disabled` | `boolean` | `false` | Отключает поле ввода |
| `styleClasses` | `string \| string[] \| object` | `''` | CSS-классы для корневого контейнера |
| `inputOptions` | `InputOptions` | `{}` | Настройки поля ввода (см. ниже) |
| `suggestionOptions` | `SuggestionOptions` | `{}` | Настройки списка подсказок (см. ниже) |

### `InputOptions`

| Поле | Тип | По умолчанию | Описание |
|------|-----|--------------|----------|
| `id` | `string` | `''` | HTML-атрибут `id` у input |
| `maxlength` | `number` | `100` | Максимальная длина ввода |
| `type` | `string` | `'search'` | Тип поля (`text`, `search` и т.д.) |
| `placeholder` | `string` | `''` | Плейсхолдер |
| `styleClasses` | `string \| string[] \| object` | `''` | Классы для `<input>` |
| `wrapperStyleClasses` | `string \| string[] \| object` | `''` | Классы для обертки input |

### `SuggestionOptions`

| Поле | Тип | По умолчанию | Описание |
|------|-----|--------------|----------|
| `listStyleClasses` | `string \| string[] \| object` | `''` | Классы для контейнера списка |
| `groupStyleClasses` | `string \| string[] \| object` | `''` | Классы для группы элементов |
| `groupHeaderStyleClasses` | `string \| string[] \| object` | `''` | Классы для заголовка группы |
| `itemWrapperStyleClasses` | `string \| string[] \| object` | `''` | Классы для обертки элемента |
| `itemStyleClasses` | `string \| string[] \| object` | `''` | Классы для содержимого элемента |

---

### Events

| Событие | Payload | Описание |
|---------|---------|----------|
| `update:modelValue` | `SuggestionItem \| null` | Срабатывает при выборе элемента (для v-model) |
| `selected` | `SuggestionItem` | Выбран элемент из списка |
| `changed` | `string` | Изменился текст в поле ввода |
| `clear` | — | Нажатие на кнопку очистки (в type="search") |
| `focus` | `string` | Поле получило фокус |
| `blur` | `string` | Поле потеряло фокус |
| `enter` | `SuggestionItem \| undefined` | Нажатие Enter |
| `key-up` | `string` | Нажатие стрелки вверх |
| `key-down` | `string` | Нажатие стрелки вниз |

**Пример использования всех событий:**

```vue
<VueSuggestion
  v-model="item"
  :items="items"
  @update:model-value="onUpdate"
  @selected="onSelected"
  @changed="onChanged"
  @clear="onClear"
  @focus="onFocus"
  @blur="onBlur"
  @enter="onEnter"
  @key-up="onKeyUp"
  @key-down="onKeyDown"
/>
```

---

### Slots

| Слот | Описание |
|------|----------|
| `loading` | Кастомный контент во время загрузки (по умолчанию: `"Loading..."`) |
| `suggestionList` | Полная замена шаблона списка подсказок |
| `input-append` | Контент справа от поля ввода (иконки, кнопки и т.д.) |

**Пример:**

```vue
<VueSuggestion v-model="item" :items="items">
  <template #loading>
    <div class="spinner" />
  </template>

  <template #input-append>
    <button class="search-btn">🔍</button>
  </template>
</VueSuggestion>
```

---

## 🎨 Кастомизация стилей

Базовые CSS-классы, которые можно переопределить:

```css
.vue-suggestion {
  position: relative;
}

.vue-suggestion .vs__input-group {
  position: relative;
}

.vue-suggestion .vs__input {
  /* стили для input */
}

.vue-suggestion .vs__list {
  position: absolute;
  width: 100%;
}

.vue-suggestion .vs__list .vs__list-item {
  cursor: pointer;
  padding: 8px;
}

.vue-suggestion .vs__list .vs__list-item.vs__item-active {
  background-color: #f3f6fa;
}

.vue-suggestion .vs__loading {
  position: absolute;
  padding: 8px;
}

.vue-suggestion .vs__group-header {
  /* стили заголовка группы */
}
```

---

## 🔄 Миграция с Vue 2

Основные отличия от оригинального `vue-suggestion` для Vue 2:

| Vue 2 | Vue 3 |
|-------|-------|
| `:value="item"` | `v-model="item"` (использует `modelValue`) |
| `@input` | `@update:model-value` |
| `Vue.use(VueSuggestion)` | `app.use(VueSuggestion)` |
| Options API внутри компонента | Composition API (`<script setup>`) |
| `:itemTemplate="template"` работает через `:is` | Тоже работает через `:is`, но компонент получает `item` как пропс |

**До (Vue 2):**

```vue
<template>
  <vue-suggestion
    v-model="item"
    :items="items"
    :item-template="itemTemplate"
    :set-label="setLabel"
    @input="onInput"
    @selected="onSelected"
  />
</template>

<script>
import { VueSuggestion } from 'vue-suggestion'
import itemTemplate from './item-template.vue'

export default {
  components: { VueSuggestion },
  data() {
    return {
      item: {},
      items: [],
      itemTemplate,
    }
  },
  methods: {
    setLabel(item) {
      return item.name
    },
    onInput(value) {
      this.item = value
    },
  },
}
</script>
```

**После (Vue 3):**

```vue
<script setup lang="ts">
import { ref } from 'vue'
import { VueSuggestion } from ' vue3-suggestion-vue'
import type { SuggestionItem } from ' vue3-suggestion-vue'
import ItemTemplate from './ItemTemplate.vue'

const item = ref<SuggestionItem | null>(null)
const items = ref<SuggestionItem[]>([])

function setLabel(item: SuggestionItem): string {
  return item.name
}
</script>

<template>
  <VueSuggestion
    v-model="item"
    :items="items"
    :item-template="ItemTemplate"
    :set-label="setLabel"
  />
</template>
```

---

## 🧪 Разработка

```bash
# Клонировать репозиторий
git clone <your-repo-url>
cd  vue3-suggestion-vue

# Установить зависимости
npm install

# Запустить dev-сервер с примером
npm run dev

# Собрать пакет
npm run build

# Проверка типов
npm run type-check
```

---

## 📄 License

MIT
