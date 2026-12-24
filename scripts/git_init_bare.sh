#!/usr/bin/env bash

# Prompt for the project name using gum
project_name=$(gum input --placeholder "Enter the project name")
# Check if the user canceled the prompt
if [[ -z "$project_name" ]]; then
    exit 0
fi
# Create a bare repository inside the project folder
project_folder="$HOME/projects/$project_name"
if ! git init --bare -b master "$project_folder/.bare"; then
    gum style --foreground 196 "Failed to create the repository."
    exit 1
fi
# Point git commands run from the project folder at the bare repository
echo "gitdir: ./.bare" >"$project_folder/.git"
# Set up the worktree for master where worktrunk's worktree-path template puts it, with an initial commit
git -C "$project_folder" worktree add --orphan -b master master
git -C "$project_folder/master" commit --allow-empty -m "initial commit"
# Move into the master worktree in a new tmux session
sesh connect "$project_folder/master"
