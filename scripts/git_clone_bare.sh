#!/usr/bin/env bash

# Prompt for the clone URL using gum
clone_url=$(gum input --placeholder "Enter the clone URL")
# Check if the user canceled the prompt
if [[ -z "$clone_url" ]]; then
    exit 0
fi
# Clone the repository as a bare repository inside the project folder
project_folder="$HOME/projects/$(basename "$clone_url" .git)"
bare_folder="$project_folder/.bare"
if ! git clone --bare "$clone_url" "$bare_folder"; then
    gum style --foreground 196 "Failed to clone the repository."
    exit 1
fi
# Point git commands run from the project folder at the bare repository
echo "gitdir: ./.bare" >"$project_folder/.git"
# A bare clone copies the remote branches as local ones and sets no fetch refspec, so fetch would never update origin/*
git -C "$bare_folder" config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
git -C "$bare_folder" fetch origin
# Keep only the default branch local, tracking origin; wt switch creates the others from origin/* when needed
main_branch=$(git -C "$bare_folder" symbolic-ref --short HEAD)
git -C "$bare_folder" for-each-ref --format='%(refname:short)' refs/heads | grep -vx "$main_branch" | xargs -r git -C "$bare_folder" branch -q -D
git -C "$bare_folder" branch --set-upstream-to="origin/$main_branch" "$main_branch"
# Set up the worktree for the default branch where worktrunk's worktree-path template puts it
git -C "$project_folder" worktree add "${main_branch//\//-}" "$main_branch"
# Move into the default branch worktree in a new tmux session
sesh connect "$project_folder/${main_branch//\//-}"
