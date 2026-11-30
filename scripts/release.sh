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
