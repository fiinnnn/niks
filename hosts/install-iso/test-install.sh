#!/usr/bin/env bash

set -euo pipefail

PRIMARY_COLOR="#77B6E1"

gum style --border normal --margin "1" --padding "1 2" --border-foreground $PRIMARY_COLOR "Hello, there! Welcome to $(gum style --foreground $PRIMARY_COLOR 'niks')."

gum confirm "Clone config repo?"

git clone "https://github.com/fiinnnn/niks" "$HOME/niks"
