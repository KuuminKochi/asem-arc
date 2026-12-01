#!/bin/bash
# ASEM ARC 2026 - one-shot macOS setup.
# Installs Homebrew (if missing), Git, Docker Desktop, pulls the simulator image,
# clones the repo, checks out the latest S-version and puts "Update ASEM bot.command" on the Desktop.
REPO=https://github.com/KuuminKochi/asem-arc.git
DIR="$HOME/asem-arc"
IMAGE=virtual-robot:0.9.10-alpha-humble
step() { printf '\n\033[36m==> %s\033[0m\n' "$1"; }

step "Homebrew"
if ! command -v brew >/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || { echo "Homebrew install failed."; exit 1; }
fi
for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && eval "$($b shellenv)"; done

step "Git"
command -v git >/dev/null && git --version >/dev/null 2>&1 || brew install git

step "Docker Desktop"
if [ -n "$ASEM_SKIP_DOCKER" ]; then echo skipped
elif [ ! -d /Applications/Docker.app ]; then brew install --cask docker || { echo "Docker install failed."; exit 1; }; fi
if [ -z "$ASEM_SKIP_DOCKER" ] && ! docker info >/dev/null 2>&1; then
  echo "Starting Docker Desktop (accept its terms/permissions prompts if shown)..."
  open -a Docker
  for i in $(seq 1 60); do sleep 5; docker info >/dev/null 2>&1 && break; done
  docker info >/dev/null 2>&1 || { echo "Docker is not running. Open Docker Desktop, wait until it says running, then rerun."; exit 1; }
fi

step "Simulator image ($IMAGE)"
[ -n "$ASEM_SKIP_DOCKER" ] && echo skipped || docker pull "$IMAGE" || echo "Could not pull $IMAGE. Follow Booster's Docker guide in Booster Studio (it may need a login), then rerun."

step "Bot code"
if [ -d "$DIR/.git" ]; then echo "Already cloned at $DIR"; else git clone "$REPO" "$DIR" || exit 1; fi

step "Latest S-version"
bash "$DIR/mac/update.sh"

step "Desktop shortcut"
cp "$DIR/mac/ASEM-Update.command" "$HOME/Desktop/Update ASEM bot.command" && chmod +x "$HOME/Desktop/Update ASEM bot.command"

step "Booster Studio"
if [ -n "$ASEM_SKIP_DOCKER" ]; then echo skipped
elif ls /Applications 2>/dev/null | grep -qi booster; then echo "Found in /Applications"
else echo "Booster Studio is not installed. Opening the download page - install it and sign in."; open https://studio.booster.tech/; fi

printf '\n\033[32mDone. Code is in %s\033[0m\n' "$DIR"
echo "In Booster Studio: open that folder as a project, pick Booster T1 or K1, then activate > build > deploy > run."
echo 'New S-version announced? Double-click "Update ASEM bot" on the Desktop.'
