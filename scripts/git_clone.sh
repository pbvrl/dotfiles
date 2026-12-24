#!/usr/bin/env bash

# Prompt for the clone URL using gum
clone_url=$(gum input --placeholder "Enter the clone URL")
# Check if the user canceled the prompt
if [[ -z "$clone_url" ]]; then
    exit 0
fi
# Clone the repository inside ~/projects/
repo_folder="$HOME/projects/$(basename "$clone_url" .git)"
if ! git clone "$clone_url" "$repo_folder"; then
    gum style --foreground 196 "Failed to clone the repository."
    exit 1
fi
# Move into the cloned repository in a new tmux session
sesh connect "$repo_folder"
