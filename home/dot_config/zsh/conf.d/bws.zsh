# conf.d/bws.zsh: pass-like helpers for Bitwarden Secrets Manager (bws)
#
# Needs BWS_ACCESS_TOKEN (secrets.zsh) and BWS_PROJECT_ID (local.zsh or local.bash).
#   bws-ls              list secret keys
#   bws-show KEY        print one secret value
#   bws-insert KEY      prompt for a hidden value and create the secret
#   bws-edit KEY        prompt for a hidden value and replace the secret value

# Print the id of the secret named $1 (empty if it does not exist).
_bws_id() {
  bws secret list -o json | jq -r --arg k "$1" '.[] | select(.key == $k) | .id'
}

bws-ls() {
  bws secret list -o json | jq -r '.[].key' | sort
}

bws-show() {
  (( $# == 1 )) || { echo "usage: bws-show KEY" >&2; return 2; }
  local val
  val="$(bws secret list -o json | jq -r --arg k "$1" '.[] | select(.key == $k) | .value')"
  [[ -n $val ]] || { echo "bws-show: no secret named $1" >&2; return 1; }
  printf '%s\n' "$val"
}

bws-insert() {
  (( $# == 1 )) || { echo "usage: bws-insert KEY" >&2; return 2; }
  [[ $1 =~ ^[A-Z][A-Z0-9_]*$ ]] || { echo "bws-insert: use UPPER_SNAKE_CASE" >&2; return 2; }
  [[ -n ${BWS_PROJECT_ID:-} ]] || { echo "bws-insert: set BWS_PROJECT_ID in local.zsh or local.bash" >&2; return 1; }
  [[ -z $(_bws_id "$1") ]] || { echo "bws-insert: $1 exists, use bws-edit" >&2; return 1; }
  local val
  printf 'Value for %s: ' "$1"; IFS= read -rs val; echo
  [[ -n $val ]] || { echo "bws-insert: empty value" >&2; return 1; }
  bws secret create -o none -- "$1" "$val" "$BWS_PROJECT_ID" && echo "created $1"
}

bws-edit() {
  (( $# == 1 )) || { echo "usage: bws-edit KEY" >&2; return 2; }
  local id val
  id="$(_bws_id "$1")"
  [[ -n $id ]] || { echo "bws-edit: no secret named $1" >&2; return 1; }
  printf 'New value for %s: ' "$1"; IFS= read -rs val; echo
  [[ -n $val ]] || { echo "bws-edit: empty value" >&2; return 1; }
  bws secret edit -o none --value="$val" -- "$id" && echo "updated $1"
}
