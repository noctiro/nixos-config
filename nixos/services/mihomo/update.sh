# Executed by writeShellApplication with errexit, nounset and pipefail enabled.
umask 077

readonly config_dir="${MIHOMO_CONFIG_FILE%/*}"
readonly pending_file="$RUNTIME_DIRECTORY/activation.pending"
readonly max_download_bytes=$((50 * 1024 * 1024))

candidate_file=""
validation_dir=""
rollback_file=""
config_replaced=false

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

activate_config() {
    systemctl restart mihomo.service && sleep 2 && systemctl is-active --quiet mihomo.service
}

rollback_config() {
    if [[ -n "$rollback_file" ]]; then
        if ! mv -fT -- "$rollback_file" "$MIHOMO_CONFIG_FILE"; then
            printf 'Could not restore Mihomo configuration; backup remains at %s.\n' "$rollback_file" >&2
            return 1
        fi
        if ! activate_config; then
            printf '%s\n' 'Previous configuration restored, but reactivation failed.' >&2
            return 1
        fi
        printf '%s\n' 'Previous configuration restored and activated.'
    else
        rm -f -- "$MIHOMO_CONFIG_FILE" || return 1
        systemctl stop mihomo.service || return 1
        printf '%s\n' 'Removed the failed initial configuration.'
    fi
    rm -f -- "$pending_file"
}

cleanup() {
    if [[ "$config_replaced" == true ]]; then
        rollback_config || :
    elif [[ -n "$rollback_file" ]]; then
        rm -f -- "$rollback_file"
    fi
    if [[ -n "$candidate_file" ]]; then
        rm -f -- "$candidate_file"
    fi
    if [[ -n "$validation_dir" ]]; then
        rm -rf -- "$validation_dir"
    fi
}

trap cleanup EXIT
trap 'exit 143' TERM

exec 9>"$RUNTIME_DIRECTORY/update.lock"
flock -w 30 9 || fail "Another Mihomo update is still running."

[[ -f "$MIHOMO_SUBSCRIPTION_FILE" && ! -L "$MIHOMO_SUBSCRIPTION_FILE" ]] \
    || fail "The subscription URL must be stored in a regular file."
url_owner=$(stat -c '%u' -- "$MIHOMO_SUBSCRIPTION_FILE")
url_mode=$(stat -c '%a' -- "$MIHOMO_SUBSCRIPTION_FILE")
if [[ "$url_owner" != 0 ]] || (( (8#$url_mode & 077) != 0 )); then
    fail "The subscription URL file must be owned by root and private."
fi

[[ ! -L "$MIHOMO_CONFIG_FILE" && ( ! -e "$MIHOMO_CONFIG_FILE" || -f "$MIHOMO_CONFIG_FILE" ) ]] \
    || fail "The Mihomo configuration path must refer to a regular file."

subscription_url=""
while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%$'\r'}"
    [[ -n "$line" ]] || continue
    [[ -z "$subscription_url" ]] || fail "Expected a single subscription URL."
    subscription_url="$line"
done < "$MIHOMO_SUBSCRIPTION_FILE"
[[ "$subscription_url" == https://* && "$subscription_url" != *[[:space:][:cntrl:]]* ]] \
    || fail "The subscription URL must be an HTTPS URL."

# Keep the URL out of process arguments and logs.
curl_url="${subscription_url//\\/\\\\}"
curl_url="${curl_url//\"/\\\"}"
candidate_file=$(mktemp "$config_dir/.config.yaml.download.XXXXXX")
printf '%s\n' 'Downloading the Mihomo subscription.'
curl --disable --config - --fail --silent --globoff --location --max-redirs 5 \
    --proto '=https' --proto-redir '=https' --tlsv1.2 --compressed \
    --connect-timeout 15 --max-time 180 --retry 3 --retry-delay 2 \
    --retry-all-errors --retry-max-time 240 --max-filesize "$max_download_bytes" \
    --user-agent mihomo --output "$candidate_file" \
    <<< "url = \"$curl_url\"" 2>/dev/null || fail "Subscription download failed (curl exit $?)."

[[ -s "$candidate_file" ]] || fail "The subscription returned an empty file."
download_bytes=$(stat -c '%s' -- "$candidate_file")
(( download_bytes <= max_download_bytes )) || fail "The subscription exceeded the size limit."

# Reuse local provider and geodata files without changing the running daemon's state.
validation_dir=$(mktemp -d "$RUNTIME_DIRECTORY/validate.XXXXXX")
if [[ -d "$MIHOMO_STATE_DIR" ]]; then
    cp -R --reflink=auto -- "$MIHOMO_STATE_DIR/." "$validation_dir"
fi
"$MIHOMO_BIN" -t -d "$validation_dir" -f "$candidate_file" >/dev/null 2>&1 \
    || fail "Mihomo rejected the downloaded configuration."

if [[ -f "$MIHOMO_CONFIG_FILE" ]] && cmp -s -- "$candidate_file" "$MIHOMO_CONFIG_FILE"; then
    if [[ "${1:-}" != --force && ! -e "$pending_file" ]]; then
        printf '%s\n' 'Configuration unchanged. Skipped restart.'
        exit 0
    fi
else
    if [[ -f "$MIHOMO_CONFIG_FILE" ]]; then
        rollback_file=$(mktemp "$config_dir/.config.yaml.rollback.XXXXXX")
        cp -T -- "$MIHOMO_CONFIG_FILE" "$rollback_file"
    fi
    : > "$pending_file"
    config_replaced=true
    mv -fT -- "$candidate_file" "$MIHOMO_CONFIG_FILE"
    candidate_file=""
    printf '%s\n' 'Installed the validated configuration.'
fi

: > "$pending_file"
activate_config || fail "Mihomo activation failed."
config_replaced=false
rm -f -- "$pending_file"
printf '%s\n' 'Mihomo configuration activated.'
