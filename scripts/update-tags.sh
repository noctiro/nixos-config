#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
flake_file="${FLAKE_FILE:-${repo_root}/flake.nix}"
check_only=0
allow_major=0
selected=()

usage() {
    cat <<'EOF'
Usage: update-tags.sh [OPTIONS] [INPUT...]

Update tag-pinned inputs in flake.nix to their latest matching remote tags.
SemVer inputs stay within their current major version unless --major is passed;
CalVer inputs follow the latest tag automatically.

Options:
  -n, --check         Check for newer tags without editing flake.nix
      --major         Allow SemVer major version bumps
      --flake <path>  Path to flake.nix (default: <repo>/flake.nix)
  -h, --help          Show this help message
EOF
}

while (($# > 0)); do
    case "$1" in
        -n|--check) check_only=1 ;;
        --major) allow_major=1 ;;
        --flake)
            if (($# < 2)); then
                printf 'error: --flake requires a path\n' >&2
                exit 2
            fi
            flake_file="$2"
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        --)
            shift
            selected+=("$@")
            break
            ;;
        -*)
            printf 'error: unknown option: %s\n' "$1" >&2
            exit 2
            ;;
        *) selected+=("$1") ;;
    esac
    shift
done

is_selected() {
    local target="$1" item
    ((${#selected[@]} == 0)) && return 0
    for item in "${selected[@]}"; do
        [[ "$item" == "$target" ]] && return 0
    done
    return 1
}

parse_inputs() {
    awk '
        function strip_comment(s,    i, c, in_q, out) {
            in_q = 0; out = ""
            for (i = 1; i <= length(s); i++) {
                c = substr(s, i, 1)
                if (c == "\"" && substr(s, i - 1, 1) != "\\") in_q = !in_q
                if (c == "#" && !in_q) break
                out = out c
            }
            return out
        }
        function count_braces(s,    i, c, in_q, d) {
            in_q = 0; d = 0
            for (i = 1; i <= length(s); i++) {
                c = substr(s, i, 1)
                if (c == "\"" && substr(s, i - 1, 1) != "\\") in_q = !in_q
                if (!in_q) {
                    if (c == "{") d++
                    else if (c == "}") d--
                }
            }
            return d
        }
        {
            code = strip_comment($0)

            if (!in_inputs) {
                if (code ~ /^[[:space:]]*inputs[[:space:]]*=[[:space:]]*\{/) {
                    in_inputs = 1
                    depth = count_braces(code)
                }
                next
            }

            if (depth == 1) {
                if (match(code, /^[[:space:]]*([A-Za-z0-9_-]+)[[:space:]]*=[[:space:]]*\{/, m)) {
                    cur_input = m[1]
                    if (match(code, /[{;[:space:]]url[[:space:]]*=[[:space:]]*"([^"]+)"/, u)) {
                        print cur_input "\t" u[1]
                    }
                } else if (match(code, /^[[:space:]]*([A-Za-z0-9_-]+)\.url[[:space:]]*=[[:space:]]*"([^"]+)"/, m)) {
                    print m[1] "\t" m[2]
                }
            } else if (depth == 2 && cur_input != "") {
                if (match(code, /^[[:space:]]*url[[:space:]]*=[[:space:]]*"([^"]+)"/, m)) {
                    print cur_input "\t" m[1]
                }
            }

            depth += count_braces(code)
            if (depth <= 1) cur_input = ""
            if (depth <= 0) in_inputs = 0
        }
    ' "$1"
}

replace_url() {
    local file="$1" old_url="$2" new_url="$3" tmp
    tmp="$(mktemp)"
    trap 'rm -f "$tmp"' RETURN
    OLD_URL="\"$old_url\"" NEW_URL="\"$new_url\"" awk '
        {
            old = ENVIRON["OLD_URL"]
            new = ENVIRON["NEW_URL"]
            pos = index($0, old)
            if (pos > 0) {
                $0 = substr($0, 1, pos - 1) new substr($0, pos + length(old))
            }
            print
        }
    ' "$file" > "$tmp"
    cat "$tmp" > "$file"
}

this_year="$(date +%Y)"
entries="$(parse_inputs "$flake_file")"

while IFS=$'\t' read -r name url; do
    [[ -z "$name" ]] && continue
    is_selected "$name" || continue

    repo_url="" current_tag="" tag_kind="" owner="" repo=""
    if [[ "$url" =~ ^git\+(https?://[^?]+)\?(.*&)?ref=refs/tags/([^&]+)(&.*)?$ ]]; then
        repo_url="${BASH_REMATCH[1]}"
        current_tag="${BASH_REMATCH[3]}"
        tag_kind="git"
    elif [[ "$url" =~ ^github:([^/?]+)/([^/?]+)/([^/?]+)(\?.*)?$ ]]; then
        owner="${BASH_REMATCH[1]}"
        repo="${BASH_REMATCH[2]}"
        ref="${BASH_REMATCH[3]}"
        if [[ "$ref" =~ ^v?[0-9]+(\.[0-9]+)+$ ]]; then
            repo_url="https://github.com/${owner}/${repo}.git"
            current_tag="$ref"
            tag_kind="github-path"
        else
            continue
        fi
    elif [[ "$url" =~ ^github:([^/?]+)/([^/?]+)\?(.*&)?ref=refs/tags/([^&]+)(&.*)?$ ]]; then
        repo_url="https://github.com/${BASH_REMATCH[1]}/${BASH_REMATCH[2]}.git"
        current_tag="${BASH_REMATCH[4]}"
        tag_kind="github-query"
    else
        continue
    fi

    if [[ ! "$current_tag" =~ ^([^0-9]*)([0-9]+(\.[0-9]+)+)$ ]]; then
        printf 'warning: unsupported tag format for %s (%s); skipped\n' "$name" "$current_tag" >&2
        continue
    fi
    tag_pfx="${BASH_REMATCH[1]}"
    cur_ver="${BASH_REMATCH[2]}"

    if ! remote_tags="$(GIT_TERMINAL_PROMPT=0 git ls-remote --tags --refs "$repo_url")"; then
        printf 'error: failed to query tags for %s (%s)\n' "$name" "$repo_url" >&2
        exit 1
    fi

    candidates="$(
        printf '%s\n' "$remote_tags" \
            | TAG_PFX="$tag_pfx" awk '
                BEGIN { pfx = ENVIRON["TAG_PFX"]; plen = length(pfx) }
                {
                    sub(/^.*refs\/tags\//, "")
                    if (plen > 0 && index($0, pfx) != 1) next
                    ver = substr($0, plen + 1)
                    if (ver ~ /^[0-9]+(\.[0-9]+)+$/) print $0 "\t" ver
                }
            '
    )"

    if [[ -z "$candidates" ]]; then
        printf 'warning: no matching tags found for %s (%s)\n' "$name" "$repo_url" >&2
        continue
    fi

    is_calver="$(
        printf '%s\n' "$candidates" \
            | CUR_VER="$cur_ver" THIS_YEAR="$this_year" awk -F'\t' '
                BEGIN {
                    split(ENVIRON["CUR_VER"], c, ".")
                    cmaj = c[1] + 0; cmin = c[2] + 0
                    y4 = ENVIRON["THIS_YEAR"] + 0
                    y2 = y4 % 100
                    is_y4 = (cmaj >= 2000 && cmaj <= y4 + 1 && cmin >= 1 && cmin <= 12)
                    is_y2 = (cmaj >= y2 - 5 && cmaj <= y2 + 1 && cmin >= 1 && cmin <= 12)
                    all_months = 1
                }
                {
                    split($2, v, ".")
                    maj = v[1] + 0; min = v[2] + 0
                    if (maj >= cmaj - 2 && (min < 1 || min > 12)) all_months = 0
                }
                END { print ((is_y4 || is_y2) && all_months) ? 1 : 0 }
            '
    )"

    overall_latest="$(printf '%s\n' "$candidates" | cut -f1 | sort -V | tail -n 1)"
    if ((allow_major || is_calver)); then
        target_tag="$overall_latest"
    else
        target_tag="$(
            printf '%s\n' "$candidates" \
                | CUR_VER="$cur_ver" awk -F'\t' '
                    BEGIN { split(ENVIRON["CUR_VER"], c, "."); cmaj = c[1] + 0 }
                    { split($2, v, "."); if (v[1] + 0 == cmaj) print $1 }
                ' \
                | sort -V \
                | tail -n 1
        )"
    fi

    [[ -n "$target_tag" ]] || target_tag="$current_tag"

    major_note=""
    if [[ -n "$overall_latest" && "$overall_latest" != "$target_tag" ]]; then
        if [[ "$(printf '%s\n%s\n' "$target_tag" "$overall_latest" | sort -V | tail -n 1)" == "$overall_latest" ]]; then
            major_note="newer major ${overall_latest} available, use --major"
        fi
    fi

    newest="$(printf '%s\n%s\n' "$current_tag" "$target_tag" | sort -V | tail -n 1)"
    if [[ "$target_tag" == "$current_tag" || "$newest" != "$target_tag" ]]; then
        if [[ -n "$major_note" ]]; then
            printf '  %s: %s (up to date; %s)\n' "$name" "$current_tag" "$major_note"
        else
            printf '  %s: %s (up to date)\n' "$name" "$current_tag"
        fi
        continue
    fi

    if ((check_only)); then
        if [[ -n "$major_note" ]]; then
            printf '  %s: %s -> %s (available; %s)\n' "$name" "$current_tag" "$target_tag" "$major_note"
        else
            printf '  %s: %s -> %s (available)\n' "$name" "$current_tag" "$target_tag"
        fi
        continue
    fi

    if [[ "$tag_kind" == "github-path" ]]; then
        new_url="${url/github:${owner}\/${repo}\/${current_tag}/github:${owner}\/${repo}\/${target_tag}}"
    else
        new_url="${url/ref=refs\/tags\/${current_tag}/ref=refs\/tags\/${target_tag}}"
    fi

    replace_url "$flake_file" "$url" "$new_url"

    if [[ -n "$major_note" ]]; then
        printf '  %s: %s -> %s (%s)\n' "$name" "$current_tag" "$target_tag" "$major_note"
    else
        printf '  %s: %s -> %s\n' "$name" "$current_tag" "$target_tag"
    fi
done <<< "$entries"
