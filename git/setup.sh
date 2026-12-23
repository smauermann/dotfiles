#!/usr/bin/env bash
cd "$(dirname "$0")"

source ../utils.sh

safe_link $PWD/.gitconfig $HOME/.gitconfig
safe_link $PWD/.gitignore_global $HOME/.gitignore_global
