#!/usr/bin/env bash
set -euo pipefail

# Determine k9s config directory (Linux XDG / macOS / custom override)
if [[ -n "${K9S_CONFIG_DIR:-}" ]]; then
  K9S_DIR="$K9S_CONFIG_DIR"
elif [[ -n "${XDG_CONFIG_HOME:-}" ]]; then
  K9S_DIR="$XDG_CONFIG_HOME/k9s"
elif [[ "${OSTYPE:-}" == darwin* ]] && [[ ! -d "$HOME/.config/k9s" ]]; then
  K9S_DIR="$HOME/Library/Application Support/k9s"
else
  K9S_DIR="$HOME/.config/k9s"
fi

SKINS_DIR="$K9S_DIR/skins"
SKIN_NAME="adwaita-dark"
SKIN_FILE="$SKINS_DIR/${SKIN_NAME}.yaml"
CONFIG_FILE="$K9S_DIR/config.yaml"

mkdir -p "$SKINS_DIR"

cat <<'EOF' > "$SKIN_FILE"
# Adwaita Dark skin for k9s
# Based on the GNOME / libadwaita dark color palette

foreground: &foreground "#f6f5f4"
background: &background "#242424"
surface: &surface "#303030"
current_line: &current_line "#383838"
selection: &selection "#3584e4"
comment: &comment "#9a9996"
border: &border "#4a4a4a"
blue: &blue "#62a0ea"
blue_bright: &blue_bright "#99c1f1"
cyan: &cyan "#33c7de"
green: &green "#33d17a"
orange: &orange "#ffa348"
purple: &purple "#c061cb"
red: &red "#f66151"
yellow: &yellow "#f6d32d"

k9s:
  body:
    fgColor: *foreground
    bgColor: *background
    logoColor: *blue
  prompt:
    fgColor: *foreground
    bgColor: *background
    suggestColor: *blue
  info:
    fgColor: *blue_bright
    sectionColor: *foreground
  dialog:
    fgColor: *foreground
    bgColor: *surface
    buttonFgColor: *foreground
    buttonBgColor: *border
    buttonFocusFgColor: "#ffffff"
    buttonFocusBgColor: *selection
    labelFgColor: *blue_bright
    fieldFgColor: *foreground
  frame:
    border:
      fgColor: *border
      focusColor: *blue
    menu:
      fgColor: *foreground
      keyColor: *blue_bright
      numKeyColor: *blue_bright
    crumbs:
      fgColor: *foreground
      bgColor: *surface
      activeColor: *selection
    status:
      newColor: *cyan
      modifyColor: *blue
      addColor: *green
      errorColor: *red
      highlightColor: *orange
      killColor: *comment
      completedColor: *comment
    title:
      fgColor: *foreground
      bgColor: *background
      highlightColor: *blue_bright
      counterColor: *blue
      filterColor: *purple
  views:
    charts:
      bgColor: *background
      defaultDialColors:
        - *blue
        - *red
      defaultChartColors:
        - *blue
        - *red
    table:
      fgColor: *foreground
      bgColor: *background
      cursorFgColor: "#ffffff"
      cursorBgColor: *selection
      markColor: *yellow
      header:
        fgColor: *comment
        bgColor: *background
        sorterColor: *blue_bright
    xray:
      fgColor: *foreground
      bgColor: *background
      cursorColor: *current_line
      graphicColor: *blue
      showIcons: false
    yaml:
      keyColor: *blue_bright
      colonColor: *comment
      valueColor: *foreground
    logs:
      fgColor: *foreground
      bgColor: *background
      indicator:
        fgColor: *foreground
        bgColor: *surface
        toggleOnColor: *green
        toggleOffColor: *comment
    help:
      fgColor: *foreground
      bgColor: *background
      indicator:
        fgColor: *blue_bright
EOF

if [[ ! -f "$CONFIG_FILE" ]]; then
  cat <<EOF > "$CONFIG_FILE"
k9s:
  ui:
    skin: ${SKIN_NAME}
EOF
else
  TMP_FILE="$(mktemp)"
  trap 'rm -f "$TMP_FILE"' EXIT

  if grep -qE '^[[:space:]]+skin:[[:space:]]*' "$CONFIG_FILE"; then
    awk -v skin="$SKIN_NAME" '
      /^[[:space:]]+skin:[[:space:]]*/ && !done {
        match($0, /^[[:space:]]+/)
        indent = substr($0, RSTART, RLENGTH)
        print indent "skin: " skin
        done = 1
        next
      }
      { print }
    ' "$CONFIG_FILE" > "$TMP_FILE"
  elif grep -qE '^[[:space:]]+ui:[[:space:]]*$' "$CONFIG_FILE"; then
    awk -v skin="$SKIN_NAME" '
      /^[[:space:]]+ui:[[:space:]]*$/ && !done {
        print
        match($0, /^[[:space:]]+/)
        indent = substr($0, RSTART, RLENGTH)
        print indent "  skin: " skin
        done = 1
        next
      }
      { print }
    ' "$CONFIG_FILE" > "$TMP_FILE"
  else
    cp "$CONFIG_FILE" "$TMP_FILE"
    cat <<EOF >> "$TMP_FILE"
k9s:
  ui:
    skin: ${SKIN_NAME}
EOF
  fi

  mv "$TMP_FILE" "$CONFIG_FILE"
fi

echo "k9s Adwaita Dark theme installed:"
echo "  Skin:   $SKIN_FILE"
echo "  Config: $CONFIG_FILE"
