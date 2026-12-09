#!/usr/bin/env bash
# =====================================================================================
#  AIM: To conduct version control using GitHub, to synchronize local Git repositories
#       with a remote repository, and to perform related operations:
#       push, pull, fetch, clone, branching, pull request, tagging and undoing changes,
#       using the Git cheat sheet.
#
#  Remote repository : https://github.com/rushabhjain-max/git-lab-commands
#  How to run        : Open Terminal (Mac/Linux) or Git Bash (Windows) and run the
#                      commands ONE STEP AT A TIME, in order. Do not run the whole file.
#  Password prompt   : When Git asks for a password, paste a GitHub Personal Access Token
#                      (GitHub > Settings > Developer settings > Personal access tokens).
# =====================================================================================


# =====================================================================================
# STEP 1: CONFIGURE GIT (one time only)
# =====================================================================================
git --version                                        # Shows the installed Git version (checks Git is installed)
git config --global user.name  "Your Name"           # Sets the name recorded as author of every commit
git config --global user.email "you@example.com"     # Sets the email recorded as author of every commit (use your GitHub email)
git config --global init.defaultBranch main          # New repositories will start on a branch named "main"
git config --global core.editor "nano"               # Editor Git opens for messages (merge, revert, tag)
git config --list                                    # Lists all settings so you can verify them


# =====================================================================================
# STEP 2: CREATE A LOCAL REPOSITORY
# =====================================================================================
mkdir ~/Desktop/local-repo                           # Creates a new project folder on the Desktop
cd ~/Desktop/local-repo                              # Moves into that folder
git init                                             # Converts the folder into a Git repository (creates hidden .git folder)
echo "# Local Repo for Git Lab" > README.md          # Creates a file to put under version control
git status                                           # Shows the file as "untracked"
git add README.md                                    # Stages the file (adds it to the staging area)
git commit -m "Initial commit"                       # Saves the staged snapshot permanently in local history
git log --oneline                                    # Shows local commit history, one line per commit


# =====================================================================================
# STEP 3: CONNECT LOCAL REPOSITORY TO THE REMOTE (GitHub) AND SYNCHRONIZE
# =====================================================================================
git remote add origin https://github.com/rushabhjain-max/git-lab-commands.git   # Links this local repo to the GitHub repo under the name "origin"
git remote -v                                        # Displays the fetch and push URLs of "origin"
git fetch origin                                     # Downloads the remote's history so local Git knows what is on GitHub
git pull origin main --allow-unrelated-histories --no-edit   # Merges GitHub's main into local main (needed once, because both repos started separately)
git push -u origin main                              # Uploads local commits to GitHub; -u sets origin/main as the default upstream
git status                                           # Should say "Your branch is up to date with 'origin/main'"


# =====================================================================================
# STEP 4: CLONE (copy the remote repository to a second local folder)
# =====================================================================================
cd ~/Desktop                                         # Goes back to the Desktop
git clone https://github.com/rushabhjain-max/git-lab-commands.git clone-repo    # Downloads a full copy of the remote repo, with history, into "clone-repo"
cd clone-repo                                        # Enters the clone (this acts as a second developer)
git remote -v                                        # A clone already has "origin" set to the GitHub URL
git log --oneline                                    # Same history as on GitHub


# =====================================================================================
# STEP 5: PUSH (send local changes to the remote)
# =====================================================================================
echo "Change made from clone-repo" >> README.md      # Edits a file in the clone
git add README.md                                    # Stages the edit
git commit -m "Update README from clone-repo"        # Records the edit locally
git push origin main                                 # Uploads the new commit to GitHub


# =====================================================================================
# STEP 6: FETCH (download changes WITHOUT changing your files)
# =====================================================================================
cd ~/Desktop/local-repo                              # Switches to the first local repo, which is now behind GitHub
git fetch origin                                     # Downloads new commits into origin/main only; working files are untouched
git status                                           # Shows "Your branch is behind 'origin/main' by 1 commit"
git log --oneline main..origin/main                  # Lists the commits that exist on GitHub but not locally
git diff main origin/main                            # Shows exactly what those commits change
git merge origin/main                                # Applies the fetched commits to local main


# =====================================================================================
# STEP 7: PULL (download AND merge in one command)
# =====================================================================================
cd ~/Desktop/clone-repo                              # Switches to the clone
echo "Second change from clone-repo" >> README.md    # Makes another change
git commit -am "Second update from clone-repo"       # -a stages modified tracked files and commits in one step
git push                                             # Sends it to GitHub
cd ~/Desktop/local-repo                              # Back to the first repo
git pull origin main                                 # PULL = fetch + merge: local main now matches GitHub
git log --oneline                                    # Confirms the new commit has arrived


# =====================================================================================
# STEP 8: BRANCHING (work in isolation, then merge)
# =====================================================================================
git branch                                           # Lists local branches; * marks the current branch
git branch -a                                        # Lists local and remote-tracking branches
git branch feature-login                             # Creates a new branch (stays on current branch)
git switch feature-login                             # Moves to the new branch (older syntax: git checkout feature-login)
git switch -c feature-signup                         # Creates AND switches in one step (older syntax: git checkout -b feature-signup)
git switch feature-login                             # Back to feature-login
echo "Login page" > login.txt                        # Adds work on the branch
git add login.txt                                    # Stages it
git commit -m "Add login page"                       # Commits it to feature-login only; main is unchanged
git push -u origin feature-login                     # Publishes the branch to GitHub
git switch main                                      # Returns to main (login.txt is not here yet)
git merge feature-signup                             # Example local merge of a branch into main (nothing to merge here)
git branch -d feature-signup                         # Deletes a branch that is fully merged
git branch -m old-name new-name                      # (Reference) Renames a branch


# =====================================================================================
# STEP 9: PULL REQUEST (merge a branch on GitHub after review)
# -------------------------------------------------------------------------------------
#  Using the website:
#    1. Open https://github.com/rushabhjain-max/git-lab-commands
#    2. Click "Compare & pull request" for feature-login
#    3. base: main  <-  compare: feature-login ; add a title and description
#    4. Click "Create pull request", review "Files changed",
#       then "Merge pull request" > "Confirm merge"
#
#  Or using the GitHub CLI (install from https://cli.github.com, then: gh auth login):
# =====================================================================================
gh pr create --base main --head feature-login --title "Add login page" --body "Adds login.txt"   # Opens a pull request from feature-login into main
gh pr list                                           # Lists open pull requests
gh pr view --web                                     # Opens the pull request in the browser
gh pr merge feature-login --merge --delete-branch    # Merges the PR on GitHub and deletes the remote branch

# After the PR is merged, bring the result to your computer:
git switch main                                      # Make sure you are on main
git pull origin main                                 # Downloads the merge commit; login.txt now appears on main
git branch -d feature-login                          # Deletes the local branch (already merged)
git fetch --prune                                    # Removes local references to branches deleted on GitHub
git push origin --delete feature-login               # (If not deleted by the PR) deletes the branch on GitHub


# =====================================================================================
# STEP 10: TAGGING (mark release points)
# =====================================================================================
git tag v1.0                                         # Lightweight tag: just a name on the current commit
git tag -a v1.1 -m "Release version 1.1"             # Annotated tag: stores message, tagger and date (recommended)
git tag -a v0.9 -m "Older release" HEAD~1           # Tags an earlier commit (HEAD~1 = one before latest; or paste an id from git log --oneline)
git tag                                              # Lists all tags
git show v1.1                                        # Shows tag details and the commit it points to
git push origin v1.1                                 # Pushes one tag to GitHub
git push origin --tags                               # Pushes all tags to GitHub (see the repo's "Tags" page)
git checkout v1.0                                    # Views the code as it was at v1.0 ("detached HEAD")
git switch main                                      # Returns to the latest code
git tag -d v1.0                                      # Deletes a tag locally
git push origin --delete v1.0                        # Deletes a tag on GitHub


# =====================================================================================
# STEP 11: UNDOING CHANGES
# =====================================================================================
# 11a. Discard edits that are NOT staged
echo "mistake" >> README.md                          # Makes an unwanted edit
git restore README.md                                # Throws the edit away; file returns to last commit

# 11b. Unstage a file but keep its edits
echo "mistake" >> README.md
git add README.md                                    # Stages the unwanted edit
git restore --staged README.md                       # Removes it from staging; edit stays in the file
git restore README.md                                # Now discards the edit as well

# 11c. Fix the most recent commit (only if NOT pushed yet)
git commit --amend -m "Corrected commit message"     # Replaces the last commit's message (and adds any staged files)

# 11d. Remove local commits with reset (only if NOT pushed yet)
git reset --soft HEAD~1                              # Undoes last commit; its changes stay staged
git reset --mixed HEAD~1                             # Undoes last commit; its changes stay in files, unstaged (default)
git reset --hard HEAD~1                              # Undoes last commit and deletes its changes completely

# 11e. Undo a commit that IS already pushed (safe for shared history)
echo "bad line" >> README.md
git commit -am "Bad commit"                          # Creates a commit we want to undo
git push                                             # Pretend it is already on GitHub
git revert HEAD --no-edit                            # Creates a NEW commit that reverses the bad one; history is kept
git push                                             # Sends the fix to GitHub

# 11f. Recover anything with reflog
git reflog                                           # Lists every position HEAD has been at, including "lost" commits
git reset --hard HEAD@{1}                            # Moves back to an earlier position shown in reflog

# 11g. Put work aside temporarily
echo "work in progress" >> README.md
git stash                                            # Saves uncommitted changes and cleans the working folder
git stash list                                       # Shows saved stashes
git stash pop                                        # Restores the latest stash and removes it from the list

# 11h. Remove untracked files
git clean -n                                         # Dry run: lists untracked files that would be deleted
git clean -f                                         # Deletes untracked files

# RULE: use "git revert" for commits already pushed; use "git reset" only for local commits.


# =====================================================================================
# STEP 12: VERIFY SYNCHRONIZATION
# =====================================================================================
git fetch origin                                     # Gets the latest state of GitHub
git status                                           # Should say "up to date with 'origin/main'"
git log --oneline --graph --decorate --all           # Draws all branches, tags and commits as a graph
git remote show origin                               # Shows remote URL, branches and whether local is in sync
