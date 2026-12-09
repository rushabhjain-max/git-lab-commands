#!/usr/bin/env bash
# =====================================================================
#  GIT & GITHUB LAB: Version control step by step
#  Covers: config, init, commit, remote, push, clone, fetch, pull,
#          branching, pull request, tagging, undoing changes
#
#  How to use: run the commands one section at a time in Git Bash
#  (Windows) or Terminal (Mac/Linux). Do NOT run the whole file at once.
#  Replace <username> with your GitHub username.
# =====================================================================


# ---------------------------------------------------------------------
# STEP 0: ONE-TIME SETUP
# ---------------------------------------------------------------------
git --version                                  # Checks that Git is installed and shows its version
git config --global user.name "Your Name"      # Sets the author name stored in every commit
git config --global user.email "you@example.com"  # Sets the author email stored in every commit
git config --global init.defaultBranch main    # Makes new repos start on a branch called "main"
git config --list                              # Shows all your Git settings to verify them


# ---------------------------------------------------------------------
# STEP 1: CREATE A LOCAL REPOSITORY AND FIRST COMMIT
# ---------------------------------------------------------------------
mkdir git-lab                                  # Creates a new project folder
cd git-lab                                     # Moves into that folder
git init                                       # Turns the folder into a Git repo (creates hidden .git folder)
echo "# Git Lab" > README.md                   # Creates a file to track
git status                                     # Shows untracked / modified / staged files
git add README.md                              # STAGES the file (moves it to the staging area)
git add .                                      # Stages ALL changed files in the folder
git commit -m "Initial commit"                 # COMMITS staged files: saves a permanent snapshot with a message
git log                                        # Shows full commit history (id, author, date, message)
git log --oneline                              # Shows history in short one-line form


# ---------------------------------------------------------------------
# STEP 2: CONNECT TO GITHUB (REMOTE) AND PUSH
#   First create an EMPTY repo on github.com named git-lab
#   (no README, no .gitignore). Use a Personal Access Token as password.
# ---------------------------------------------------------------------
git remote add origin https://github.com/<username>/git-lab.git  # Links local repo to GitHub, names the link "origin"
git remote -v                                  # Lists remote links (fetch and push URLs)
git push -u origin main                        # PUSH: uploads local commits on main to GitHub; -u remembers the link


# ---------------------------------------------------------------------
# STEP 3: CLONE
# ---------------------------------------------------------------------
cd ..                                          # Goes up one folder
git clone https://github.com/<username>/git-lab.git git-lab-clone  # CLONE: downloads a full copy of the remote repo with history
cd git-lab-clone                               # Enters the cloned copy (acts as a second developer)
git log --oneline                              # Confirms the history came down too


# ---------------------------------------------------------------------
# STEP 4: PUSH A CHANGE FROM THE CLONE
# ---------------------------------------------------------------------
echo "Line from clone" >> README.md            # Edits the file
git add .                                      # Stages the change
git commit -m "Update from clone"              # Commits the change locally
git push                                       # Uploads the new commit to GitHub


# ---------------------------------------------------------------------
# STEP 5: FETCH vs PULL (back in the original folder)
# ---------------------------------------------------------------------
cd ../git-lab                                  # Switches back to the original repo
git fetch origin                               # FETCH: downloads new commits but does NOT change your files
git log --oneline main..origin/main            # Shows commits on GitHub that you don't have yet
git status                                     # Shows "Your branch is behind by 1 commit"
git merge origin/main                          # Merges the fetched commits into your local main
git pull origin main                           # PULL: fetch + merge in one command


# ---------------------------------------------------------------------
# STEP 6: BRANCHING
# ---------------------------------------------------------------------
git branch                                     # Lists local branches (* marks current one)
git branch -a                                  # Lists local AND remote branches
git switch -c feature-login                    # Creates a new branch and switches to it
# git checkout -b feature-login                # Same as above, older syntax
echo "login page" > login.txt                  # Makes a change on the new branch
git add login.txt                              # Stages it
git commit -m "Add login page"                 # Commits it on feature-login only (main is untouched)
git push -u origin feature-login               # Pushes the new branch to GitHub
git switch main                                # Switches back to main (login.txt disappears here)
# git merge feature-login                      # (Optional) merges branch into main locally instead of using a PR


# ---------------------------------------------------------------------
# STEP 7: PULL REQUEST (done on github.com)
#   1. Open repo on GitHub, click "Compare & pull request"
#   2. base: main  <-  compare: feature-login
#   3. Add title/description, click "Create pull request"
#   4. Check "Files changed", click "Merge pull request" > "Confirm merge"
#   Then update your local copy:
# ---------------------------------------------------------------------
git switch main                                # Makes sure you are on main
git pull origin main                           # Downloads the merged PR result into local main
git branch -d feature-login                    # Deletes the local branch (already merged)
git push origin --delete feature-login         # Deletes the branch on GitHub


# ---------------------------------------------------------------------
# STEP 8: TAGGING (marking releases)
# ---------------------------------------------------------------------
git tag v1.0                                   # Creates a LIGHTWEIGHT tag (just a name on the current commit)
git tag -a v1.1 -m "Release version 1.1"       # Creates an ANNOTATED tag (with message, author, date)
git tag                                        # Lists all tags
git show v1.1                                  # Shows tag details and the commit it points to
git push origin v1.1                           # Pushes one tag to GitHub
git push origin --tags                         # Pushes all tags to GitHub
git tag -d v1.0                                # Deletes a tag locally
git push origin --delete v1.0                  # Deletes a tag on GitHub


# ---------------------------------------------------------------------
# STEP 9: UNDOING CHANGES
# ---------------------------------------------------------------------
echo "mistake" >> README.md                    # Makes an unwanted edit
git restore README.md                          # Discards unstaged edits in the file (back to last commit)

echo "mistake" >> README.md
git add README.md
git restore --staged README.md                 # Unstages the file but KEEPS the edit in it
git restore README.md                          # Now discards the edit too

git commit --amend -m "Better message"         # Rewrites the LAST commit message (only if not pushed)

git reset --soft HEAD~1                        # Undoes last commit, changes stay STAGED
git reset HEAD~1                               # Undoes last commit, changes stay in files but UNSTAGED
git reset --hard HEAD~1                        # Undoes last commit AND deletes its changes (dangerous)

echo "bad commit" >> README.md
git commit -am "Bad commit"                    # -a stages tracked files and commits in one step
git revert HEAD                                # REVERT: makes a NEW commit that reverses the last one (safe for pushed work)
git push                                       # Shares the revert with GitHub

git stash                                      # Temporarily shelves uncommitted changes
git stash list                                 # Lists stashed changes
git stash pop                                  # Brings the latest stash back and removes it from the list

# RULE: use "revert" for commits already pushed; use "reset" only for local commits.


# ---------------------------------------------------------------------
# STEP 10: VERIFY EVERYTHING
# ---------------------------------------------------------------------
git log --oneline --graph --all                # Draws all branches and commits as a graph
git remote show origin                         # Shows remote details and tracked branches
git status                                     # Confirms working tree is clean
