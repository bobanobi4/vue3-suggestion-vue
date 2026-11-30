#!/bin/bash

# ============================================================================
# Setup Release Infrastructure for vue3-suggestion-vue
# ============================================================================
# Устанавливает:
# - GitHub Actions для автоматической публикации в npm
# - release-it для управления релизами
# - commitlint + husky для conventional commits
# - Автоматический CHANGELOG
# - Скрипт для публикации в ветку release (GitHub install)
# ============================================================================

set -e

echo "🚀 Настройка инфраструктуры релизов..."
echo ""

# ----------------------------------------------------------------------------
# 0. Проверка что мы в корне проекта
# ----------------------------------------------------------------------------
if [ ! -f "package.json" ]; then
    echo "❌ Ошибка: package.json не найден. Запустите скрипт из корня проекта."
    exit 1
fi

# ----------------------------------------------------------------------------
# 1. Создание папок
# ----------------------------------------------------------------------------
echo "📁 Создание структуры директорий..."
mkdir -p .github/workflows
mkdir -p scripts

# ----------------------------------------------------------------------------
# 2. GitHub Actions: публикация в npm при создании Release
# ----------------------------------------------------------------------------
echo "📝 Создание .github/workflows/publish.yml..."

cat << 'EOF' > .github/workflows/publish.yml
name: Publish to npm

on:
  release:
    types: [published]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4
        with:
          fetch-depth: 0

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install dependencies
        run: npm ci

      - name: Type check
        run: npm run type-check || true

      - name: Build
        run: npm run build

  publish:
    needs: test
    runs-on: ubuntu-latest
    permissions:
      contents: read
      id-token: write
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          registry-url: 'https://registry.npmjs.org'

      - name: Install dependencies
        run: npm ci

      - name: Build
        run: npm run build

      - name: Publish to npm
        run: npm publish --access public
        env:
          NODE_AUTH_TOKEN: ${{ secrets.NPM_TOKEN }}
EOF

# ----------------------------------------------------------------------------
# 3. GitHub Actions: Nightly build
# ----------------------------------------------------------------------------
echo "📝 Создание .github/workflows/nightly.yml..."

cat << 'EOF' > .github/workflows/nightly.yml
name: Nightly Build

on:
  schedule:
    # Каждый день в 03:00 UTC
    - cron: '0 3 * * *'
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout
        uses: actions/checkout@v4

      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'

      - name: Install dependencies
        run: npm ci

      - name: Build
        run: npm run build

      - name: Upload artifact
        uses: actions/upload-artifact@v4
        with:
          name: nightly-build
          path: dist/
          retention-days: 7
EOF

# ----------------------------------------------------------------------------
# 4. GitHub Actions: автоматический changelog для PR
# ----------------------------------------------------------------------------
echo "📝 Создание .github/workflows/lint-pr.yml..."

cat << 'EOF' > .github/workflows/lint-pr.yml
name: Lint PR

on:
  pull_request:
    types:
      - opened
      - edited
      - synchronize

permissions:
  pull-requests: read

jobs:
  main:
    name: Validate PR title
    runs-on: ubuntu-latest
    steps:
      - uses: amannn/action-semantic-pull-request@v5
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
        with:
          types: |
            feat
            fix
            docs
            style
            refactor
            perf
            test
            build
            ci
            chore
            revert
          requireScope: false
EOF

# ----------------------------------------------------------------------------
# 5. Скрипт релиза
# ----------------------------------------------------------------------------
echo "📝 Создание scripts/release.sh..."

cat << 'EOF' > scripts/release.sh
#!/bin/bash

# ============================================================================
# Скрипт создания релиза
# ============================================================================

set -e

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🚀 Запуск процесса релиза...${NC}"
echo ""

# ----------------------------------------------------------------------------
# 1. Проверка что рабочая директория чистая
# ----------------------------------------------------------------------------
if [ -n "$(git status --porcelain)" ]; then
    echo -e "${RED}❌ Есть незакоммиченные изменения:${NC}"
    git status --short
    echo ""
    echo -e "${YELLOW}💡 Закоммитьте или отмените изменения перед релизом${NC}"
    exit 1
fi

# ----------------------------------------------------------------------------
# 2. Проверка что мы в правильной ветке
# ----------------------------------------------------------------------------
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ] && [ "$CURRENT_BRANCH" != "master" ]; then
    echo -e "${YELLOW}⚠️  Вы не в основной ветке (текущая: $CURRENT_BRANCH)${NC}"
    read -p "Продолжить? [y/N] " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# ----------------------------------------------------------------------------
# 3. Получение текущей версии
# ----------------------------------------------------------------------------
CURRENT_VERSION=$(node -p "require('./package.json').version")
echo -e "${BLUE}📦 Текущая версия: ${YELLOW}$CURRENT_VERSION${NC}"
echo ""

# ----------------------------------------------------------------------------
# 4. Выбор типа релиза
# ----------------------------------------------------------------------------
echo -e "${BLUE}Выберите тип релиза:${NC}"
echo "  1) patch   - исправления багов (0.0.1 → 0.0.2)"
echo "  2) minor   - новая функциональность (0.0.1 → 0.1.0)"
echo "  3) major   - ломающие изменения (0.0.1 → 1.0.0)"
echo "  4) prepatch - pre-release patch (0.0.1 → 0.0.2-alpha.0)"
echo "  5) preminor - pre-release minor (0.0.1 → 0.1.0-alpha.0)"
echo "  6) premajor - pre-release major (0.0.1 → 1.0.0-alpha.0)"
echo ""
read -p "Ваш выбор (1-6): " choice

case $choice in
    1) RELEASE_TYPE="patch" ;;
    2) RELEASE_TYPE="minor" ;;
    3) RELEASE_TYPE="major" ;;
    4) RELEASE_TYPE="prepatch" ;;
    5) RELEASE_TYPE="preminor" ;;
    6) RELEASE_TYPE="premajor" ;;
    *)
        echo -e "${RED}❌ Неверный выбор${NC}"
        exit 1
        ;;
esac

echo ""
echo -e "${BLUE}🎯 Создаем $RELEASE_TYPE релиз...${NC}"
echo ""

# ----------------------------------------------------------------------------
# 5. Запуск release-it
# ----------------------------------------------------------------------------
if command -v npx &> /dev/null; then
    npx release-it $RELEASE_TYPE --ci
else
    echo -e "${RED}❌ npx не найден. Установите Node.js${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✅ Релиз успешно создан!${NC}"
echo ""
echo -e "${BLUE}📋 Дальнейшие действия:${NC}"
echo -e "  1. Откройте ${YELLOW}https://github.com/$(git remote get-url origin | sed -E 's#.*github.com[/:]([^/]+/[^/]+)(\.git)?$#\1#')/releases${NC}"
echo -e "  2. Проверьте созданный релиз"
echo -e "  3. GitHub Actions автоматически опубликует пакет в npm"
echo ""
EOF

chmod +x scripts/release.sh

# ----------------------------------------------------------------------------
# 6. Скрипт публикации в ветку release (для GitHub install)
# ----------------------------------------------------------------------------
echo "📝 Создание scripts/deploy-release.sh..."

cat << 'EOF' > scripts/deploy-release.sh
#!/bin/bash

# ============================================================================
# Публикация сборки в отдельную ветку release
# ============================================================================
# Это позволяет пользователям устанавливать пакет через:
#   npm install github:user/repo#release
# ============================================================================

set -e

RELEASE_BRANCH="release"

echo "🚀 Публикация сборки в ветку $RELEASE_BRANCH..."

# ----------------------------------------------------------------------------
# 0. Проверка: рабочая директория должна быть чистой
# ----------------------------------------------------------------------------
if [ -n "$(git status --porcelain)" ]; then
    echo "❌ Ошибка: есть незакоммиченные изменения."
    git status --short
    exit 1
fi

CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
CURRENT_COMMIT=$(git rev-parse --short HEAD)

echo "📍 Текущая ветка: $CURRENT_BRANCH ($CURRENT_COMMIT)"

# ----------------------------------------------------------------------------
# 1. Сборка проекта
# ----------------------------------------------------------------------------
echo "🔨 Сборка проекта..."
npm run build

if [ ! -d "dist" ]; then
    echo "❌ Ошибка: папка dist не найдена после сборки"
    exit 1
fi

# ----------------------------------------------------------------------------
# 2. Подготовка файлов
# ----------------------------------------------------------------------------
echo "📦 Подготовка файлов..."
TEMP_DIR=$(mktemp -d)

cp -r dist "$TEMP_DIR/"
cp package.json "$TEMP_DIR/"
[ -f "README.md" ] && cp README.md "$TEMP_DIR/"
[ -f "LICENSE" ] && cp LICENSE "$TEMP_DIR/"
[ -f "CHANGELOG.md" ] && cp CHANGELOG.md "$TEMP_DIR/"

# ----------------------------------------------------------------------------
# 3. Переключение на ветку релиза
# ----------------------------------------------------------------------------
echo "🌿 Переключение на ветку $RELEASE_BRANCH..."

if git show-ref --verify --quiet "refs/heads/$RELEASE_BRANCH"; then
    git checkout "$RELEASE_BRANCH"
else
    git checkout --orphan "$RELEASE_BRANCH"
fi

# ----------------------------------------------------------------------------
# 4. Очистка
# ----------------------------------------------------------------------------
git rm -rf . 2>/dev/null || true
find . -maxdepth 1 \
    -not -name '.' \
    -not -name '.git' \
    -exec rm -rf {} + 2>/dev/null || true

# ----------------------------------------------------------------------------
# 5. Копирование файлов
# ----------------------------------------------------------------------------
cp -r "$TEMP_DIR"/* .

# ----------------------------------------------------------------------------
# 6. Коммит
# ----------------------------------------------------------------------------
git add .

COMMIT_MSG="release: build from $CURRENT_BRANCH@$CURRENT_COMMIT ($(date +%Y-%m-%d))"

if git diff --cached --quiet; then
    echo "   Изменений нет"
else
    git commit -m "$COMMIT_MSG"
    git push origin "$RELEASE_BRANCH" --force
fi

# ----------------------------------------------------------------------------
# 7. Возврат
# ----------------------------------------------------------------------------
git checkout "$CURRENT_BRANCH"
rm -rf "$TEMP_DIR"

echo ""
echo "✅ Готово! Установка: npm install github:$(git remote get-url origin | sed -E 's#.*github.com[/:]([^/]+/[^/]+)(\.git)?$#\1#')#release"
EOF

chmod +x scripts/deploy-release.sh

# ----------------------------------------------------------------------------
# 7. release-it конфигурация
# ----------------------------------------------------------------------------
echo "📝 Создание .release-it.json..."

cat << 'EOF' > .release-it.json
{
  "git": {
    "commitMessage": "chore: release v${version}",
    "tagName": "v${version}",
    "tagAnnotation": "Release v${version}",
    "push": true,
    "requireBranch": ["main", "master"],
    "requireCleanWorkingDir": true
  },
  "github": {
    "release": true,
    "releaseName": "v${version}",
    "autoGenerate": true,
    "web": true
  },
  "npm": {
    "publish": false
  },
  "hooks": {
    "before:init": ["npm run type-check || true", "npm run build"],
    "after:bump": "npx auto-changelog -p && git add CHANGELOG.md",
    "after:release": "echo '✅ Release v${version} создан!'"
  },
  "plugins": {
    "@release-it/conventional-changelog": {
      "preset": "angular",
      "infile": "CHANGELOG.md",
      "header": "# Changelog\n\nВсе значимые изменения этого проекта будут документироваться в этом файле.\n\nФормат основан на [Keep a Changelog](https://keepachangelog.com/),\nи этот проект придерживается [Semantic Versioning](https://semver.org/)."
    }
  }
}
EOF

# ----------------------------------------------------------------------------
# 8. Commitlint конфигурация
# ----------------------------------------------------------------------------
echo "📝 Создание commitlint.config.js..."

cat << 'EOF' > commitlint.config.ts
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',     // новая функциональность
        'fix',      // исправление бага
        'docs',     // изменения документации
        'style',    // форматирование кода
        'refactor', // рефакторинг
        'perf',     // улучшение производительности
        'test',     // добавление тестов
        'build',    // изменения в системе сборки
        'ci',       // изменения CI конфигурации
        'chore',    // прочие изменения
        'revert',   // откат коммита
      ],
    ],
    'subject-case': [0],
    'subject-max-length': [2, 'always', 100],
  },
};
EOF

# ----------------------------------------------------------------------------
# 9. Husky конфигурация
# ----------------------------------------------------------------------------
echo "📝 Настройка Husky..."

mkdir -p .husky

cat << 'EOF' > .husky/commit-msg
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npx --no -- commitlint --edit ${1}
EOF

chmod +x .husky/commit-msg

cat << 'EOF' > .husky/pre-commit
#!/usr/bin/env sh
. "$(dirname -- "$0")/_/husky.sh"

npm run type-check
EOF

chmod +x .husky/pre-commit

# ----------------------------------------------------------------------------
# 10. Auto-changelog конфигурация
# ----------------------------------------------------------------------------
echo "📝 Создание .auto-changelog..."

cat << 'EOF' > .auto-changelog
{
  "output": "CHANGELOG.md",
  "template": "keepachangelog",
  "unreleased": true,
  "commitLimit": false,
  "backfillLimit": false,
  "hideCredit": true
}
EOF

# ----------------------------------------------------------------------------
# 11. Создание начального CHANGELOG.md
# ----------------------------------------------------------------------------
echo "📝 Создание CHANGELOG.md..."

cat << 'EOF' > CHANGELOG.md
# Changelog

Все значимые изменения этого проекта будут документироваться в этом файле.

Формат основан на [Keep a Changelog](https://keepachangelog.com/),
и этот проект придерживается [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Добавлено
- Инфраструктура автоматических релизов
- GitHub Actions для публикации в npm
- Commitlint для conventional commits
- Автоматический CHANGELOG

EOF

# ----------------------------------------------------------------------------
# 12. Обновление .gitignore
# ----------------------------------------------------------------------------
echo "📝 Обновление .gitignore..."

if [ -f ".gitignore" ]; then
    # Добавляем только если еще нет
    grep -qxF "# release-it" .gitignore || cat << 'EOF' >> .gitignore

# release-it
.release-it.json.bak

# husky
.husky/_
EOF
else
    cat << 'EOF' > .gitignore
# Dependencies
node_modules/

# Build
dist/
*.local

# IDE
.vscode/*
!.vscode/extensions.json
.idea
*.sw?

# OS
.DS_Store
Thumbs.db

# Env
.env
.env.local
.env.*.local

# Logs
*.log
npm-debug.log*

# release-it
.release-it.json.bak

# husky
.husky/_
EOF
fi

# ----------------------------------------------------------------------------
# 13. Обновление package.json
# ----------------------------------------------------------------------------
echo "📝 Обновление package.json..."

# Используем node для безопасного обновления
node << 'EOF'
const fs = require('fs');
const pkg = JSON.parse(fs.readFileSync('./package.json', 'utf8'));

// Добавляем новые скрипты
pkg.scripts = pkg.scripts || {};
pkg.scripts = {
  ...pkg.scripts,
  'release': 'bash scripts/release.sh',
  'release:patch': 'release-it patch --ci',
  'release:minor': 'release-it minor --ci',
  'release:major': 'release-it major --ci',
  'deploy:release': 'bash scripts/deploy-release.sh',
  'prepare': 'husky install',
  'changelog': 'npx auto-changelog -p',
};

// Добавляем devDependencies
pkg.devDependencies = pkg.devDependencies || {};
pkg.devDependencies = {
  ...pkg.devDependencies,
  '@commitlint/cli': '^18.4.3',
  '@commitlint/config-conventional': '^18.4.3',
  '@release-it/conventional-changelog': '^8.0.1',
  'auto-changelog': '^2.4.0',
  'husky': '^8.0.3',
  'release-it': '^17.0.1',
};

// Добавляем config для commitizen
pkg.config = pkg.config || {};
pkg.config.commitizen = {
  path: './node_modules/cz-conventional-changelog'
};

fs.writeFileSync('./package.json', JSON.stringify(pkg, null, 2) + '\n');
console.log('✅ package.json обновлен');
EOF

# ----------------------------------------------------------------------------
# 14. Установка зависимостей
# ----------------------------------------------------------------------------
echo ""
echo "📦 Установка новых зависимостей..."
npm install

# ----------------------------------------------------------------------------
# 15. Инициализация Husky
# ----------------------------------------------------------------------------
echo ""
echo "🔧 Инициализация Husky..."
npx husky install

# ----------------------------------------------------------------------------
# 16. Создание файла с инструкциями
# ----------------------------------------------------------------------------
echo ""
echo "📝 Создание RELEASE_GUIDE.md..."

cat << 'EOF' > RELEASE_GUIDE.md
# 📋 Руководство по релизам

Это руководство описывает процесс создания релизов в проекте.

## 🎯 Типы релизов

Согласно [Semantic Versioning](https://semver.org/):

- **patch** (0.0.1 → 0.0.2) — исправления багов, обратно совместимые
- **minor** (0.0.1 → 0.1.0) — новая функциональность, обратно совместимая
- **major** (0.0.1 → 1.0.0) — ломающие изменения API

## 🚀 Создание релиза

### Автоматический способ (рекомендуется)

```bash
npm run release