#!/bin/bash
set -e

echo "Установка uv..."
if python3 -m pip install --user --break-system-packages uv 2>/dev/null; then
    echo "uv установлен из PyPI"
else
    echo "Ставлю uv через astral.sh..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi

export PATH="$HOME/.local/bin:$PATH"

echo "Проверка установки uv..."
uv --version

echo "Установка Python 3.13 через uv..."
uv python install 3.13

echo "Создание виртуального окружения и установка зависимостей..."
if [ -f "pyproject.toml" ]; then
    echo "Установка зависимостей из pyproject.toml..."
    uv sync --python 3.13
else
    echo "Файл pyproject.toml не найден, создаю базовое окружение..."
    uv venv .venv --python 3.13 --allow-existing
fi

VENV_ACTIVATE="source \"$(pwd)/.venv/bin/activate\""
if ! grep -Fq "$VENV_ACTIVATE" "$HOME/.bashrc"; then
    echo "$VENV_ACTIVATE" >> "$HOME/.bashrc"
fi

if [ ! -f ".env" ]; then
    echo "Создание .env файла..."
    if [ -f ".env.dist" ]; then
        cp .env.dist .env
        echo ".env файл создан на основе .env.dist"
    else
        cat > .env << EOF
# Базовые переменные окружения
EOF
        echo ".env файл создан по умолчанию"
    fi
fi