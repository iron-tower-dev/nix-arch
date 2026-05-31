#!/usr/bin/env bash
# install-pacman.sh - Pacman fallback package installation and service enablement
# Sourced by setup.sh, not run directly.
set -euo pipefail

# --- Internal TOML Parsing Helpers ---

# _get_pacman_sections <file>
# List all [pacman.*] section names from packages.toml
# Outputs category names (e.g., "audio", "network", "bluetooth")
_get_pacman_sections() {
  local file="$1"
  grep -oP '^\[pacman\.\K[^\]]+' "$file"
}

# _get_toml_array <file> <section> <key>
# Extract array values from a TOML section.
# Handles single-line arrays like: packages = ["pkg1", "pkg2"]
_get_toml_array() {
  local file="$1"
  local section="$2"
  local key="$3"

  local in_section=0
  local found_key=0

  while IFS= read -r line; do
    # Strip leading/trailing whitespace
    local trimmed
    trimmed="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

    # Skip empty lines and comments
    [[ -z "$trimmed" ]] && continue
    [[ "$trimmed" == \#* ]] && continue

    # Detect section headers
    if [[ "$trimmed" =~ ^\[([^\]]+)\]$ ]]; then
      local current_section="${BASH_REMATCH[1]}"
      if [[ "$current_section" == "$section" ]]; then
        in_section=1
      elif (( in_section == 1 )); then
        # Left the target section
        break
      fi
      continue
    fi

    # Look for the key within the target section
    if (( in_section == 1 )); then
      if [[ "$trimmed" =~ ^${key}[[:space:]]*=[[:space:]]*(.*) ]]; then
        local raw_value="${BASH_REMATCH[1]}"
        # Extract array elements: strip brackets, split by comma, unquote
        raw_value="${raw_value#\[}"
        raw_value="${raw_value%\]}"
        # Split by comma and unquote each element
        IFS=',' read -ra elements <<< "$raw_value"
        for elem in "${elements[@]}"; do
          # Strip whitespace and quotes
          elem="$(echo "$elem" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//;s/^"//;s/"$//')"
          if [[ -n "$elem" ]]; then
            echo "$elem"
          fi
        done
        return 0
      fi
    fi
  done < "$file"

  return 1
}

# _get_toml_value <file> <section> <key>
# Extract a scalar string value from a TOML section.
_get_toml_value() {
  local file="$1"
  local section="$2"
  local key="$3"

  local in_section=0

  while IFS= read -r line; do
    local trimmed
    trimmed="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

    [[ -z "$trimmed" ]] && continue
    [[ "$trimmed" == \#* ]] && continue

    if [[ "$trimmed" =~ ^\[([^\]]+)\]$ ]]; then
      local current_section="${BASH_REMATCH[1]}"
      if [[ "$current_section" == "$section" ]]; then
        in_section=1
      elif (( in_section == 1 )); then
        break
      fi
      continue
    fi

    if (( in_section == 1 )); then
      if [[ "$trimmed" =~ ^${key}[[:space:]]*=[[:space:]]*(.*) ]]; then
        local raw_value="${BASH_REMATCH[1]}"
        # Strip surrounding quotes
        raw_value="$(echo "$raw_value" | sed 's/^"//;s/"$//;s/^'\''//;s/'\''$//')"
        echo "$raw_value"
        return 0
      fi
    fi
  done < "$file"

  return 1
}

# --- Public Functions ---

# Install all pacman fallback packages from packages.toml
install_pacman_packages() {
  local project_dir
  project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  local packages_file="$project_dir/packages.toml"

  if [[ ! -f "$packages_file" ]]; then
    echo "ERROR: packages.toml not found at $packages_file" >&2
    return 1
  fi

  echo "==> Installing pacman fallback packages..."

  local sections
  sections="$(_get_pacman_sections "$packages_file")"

  if [[ -z "$sections" ]]; then
    echo "    No pacman sections found in packages.toml. Skipping."
    return 0
  fi

  local all_packages=()

  while IFS= read -r category; do
    echo "    Reading [pacman.$category]..."
    local packages
    if packages="$(_get_toml_array "$packages_file" "pacman.$category" "packages")"; then
      while IFS= read -r pkg; do
        if [[ -n "$pkg" ]]; then
          all_packages+=("$pkg")
        fi
      done <<< "$packages"
    fi
  done <<< "$sections"

  if (( ${#all_packages[@]} == 0 )); then
    echo "    No packages to install."
    return 0
  fi

  echo "    Installing ${#all_packages[@]} packages: ${all_packages[*]}"

  # Install packages individually to handle failures gracefully
  local failed_packages=()
  for pkg in "${all_packages[@]}"; do
    if ! sudo pacman -S --noconfirm --needed "$pkg" 2>&1; then
      echo "WARNING: Failed to install package '$pkg'. Continuing..." >&2
      failed_packages+=("$pkg")
    fi
  done

  if (( ${#failed_packages[@]} > 0 )); then
    echo "    WARNING: The following packages failed to install: ${failed_packages[*]}"
  else
    echo "    All pacman packages installed successfully."
  fi
}

# Enable systemd services and load kernel modules as defined in packages.toml
enable_services() {
  local project_dir
  project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  local packages_file="$project_dir/packages.toml"

  if [[ ! -f "$packages_file" ]]; then
    echo "ERROR: packages.toml not found at $packages_file" >&2
    return 1
  fi

  echo "==> Enabling systemd services and loading kernel modules..."

  local sections
  sections="$(_get_pacman_sections "$packages_file")"

  if [[ -z "$sections" ]]; then
    echo "    No pacman sections found. Skipping."
    return 0
  fi

  while IFS= read -r category; do
    # Get services for this category
    local services
    if services="$(_get_toml_array "$packages_file" "pacman.$category" "services")"; then
      local service_type
      service_type="$(_get_toml_value "$packages_file" "pacman.$category" "service_type" 2>/dev/null || echo "")"

      while IFS= read -r service; do
        [[ -z "$service" ]] && continue

        if [[ "$service_type" == "user" ]]; then
          echo "    Enabling user service: $service"
          if ! systemctl --user enable --now "$service" 2>&1; then
            echo "    WARNING: Failed to enable user service '$service'. Continuing..." >&2
          fi
        else
          echo "    Enabling system service: $service"
          if ! sudo systemctl enable --now "$service" 2>&1; then
            echo "    WARNING: Failed to enable system service '$service'. Continuing..." >&2
          fi
        fi
      done <<< "$services"
    fi

    # Load kernel modules for this category
    local modules
    if modules="$(_get_toml_array "$packages_file" "pacman.$category" "kernel_modules")"; then
      while IFS= read -r mod; do
        [[ -z "$mod" ]] && continue
        echo "    Loading kernel module: $mod"
        if ! sudo modprobe "$mod" 2>&1; then
          echo "    WARNING: Failed to load kernel module '$mod'. Continuing..." >&2
        fi
        # Ensure module loads on boot
        if [[ ! -f "/etc/modules-load.d/${mod}.conf" ]]; then
          echo "    Persisting kernel module '$mod' for boot..."
          echo "$mod" | sudo tee "/etc/modules-load.d/${mod}.conf" >/dev/null 2>&1 || \
            echo "    WARNING: Failed to persist kernel module '$mod'." >&2
        fi
      done <<< "$modules"
    fi
  done <<< "$sections"

  echo "    Service enablement complete."
}
