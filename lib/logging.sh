#!/bin/sh

[ -n "${LOGGING_REVAMPED_LOGGING_LOADED:-}" ] && return 0
LOGGING_REVAMPED_LOGGING_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/tmux.sh
. "${REVAMPED_LIB}/tmux.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"
# shellcheck source=SCRIPTDIR/../lib/publish.sh
. "${REVAMPED_LIB}/publish.sh"

logging_revamped_format() {
  printf '%s\n' "${LOGGING_REVAMPED_SETTINGS}" | awk -F '\t' -v file="${LOGGING_REVAMPED_FILE}" '{ printf "%s#{@logging_revamped_%s}", (NR > 1 ? "\t" : ""), $1 } END { printf "\t#{pane_pipe}\t#{pane_id}\t#{session_name}\t#{window_index}\t#{pane_index}\t#{window_id}\t#{%s}\t#{@revamped_breakpoints}", file }'
}

logging_revamped_resolve() {
  logging_revamped_resolve_rows="${LOGGING_REVAMPED_SETTINGS}" logging_revamped_resolve_values="$1" awk "${REVAMPED_TMUX_CODEC}"'
    BEGIN {
      count = split(ENVIRON["logging_revamped_resolve_rows"], rows, "\n")
      split(ENVIRON["logging_revamped_resolve_values"], live, "\t")
      for (i = 1; i <= count; i++) {
        split(rows[i], field, "\t")
        name[i] = field[1]
        value[i] = (live[i] != "") ? live[i] : revamped_encode(field[2])
        key = "LOGGING_REVAMPED_" toupper(field[1])
        if (key in ENVIRON) { value[i] = revamped_encode(ENVIRON[key]) }
      }
      for (i = 1; i <= count; i++) { print name[i] "\t" value[i] }
      print "piped\t" live[count + 1]
      print "pane\t" live[count + 2]
      print "session\t" live[count + 3]
      print "window\t" live[count + 4]
      print "index\t" live[count + 5]
      print "window_id\t" live[count + 6]
      print "file\t" live[count + 7]
      print "breakpoints\t" live[count + 8]
    }
  '
}

logging_revamped_setting_rows() {
  logging_revamped_setting_rows_format=$(logging_revamped_format) || return
  logging_revamped_setting_rows_live=$(revamped_tmux_fields "${logging_revamped_setting_rows_format}") || return
  logging_revamped_resolve "${logging_revamped_setting_rows_live}"
}

logging_revamped_load() {
  logging_revamped_load_values=$(logging_revamped_setting_rows) || return
  while IFS='	' read -r logging_revamped_load_name logging_revamped_load_value; do
    revamped_tmux_decode "${logging_revamped_load_value}" || return
    eval "LOGGING_REVAMPED_S_${logging_revamped_load_name}=\${REVAMPED_TMUX_VALUE}"
  done <<EOF
${logging_revamped_load_values}
EOF
}

logging_revamped_parse_version() {
  printf '%s\n' "$1" | sed -En 's/^tmux[ -]([a-z]+-)?([0-9]+\.[0-9]+).*/\2/p'
}

logging_revamped_version_ge() {
  case "$1:$2" in
  *[!0-9.:]* | :* | *:) return 1 ;;
  *) ;;
  esac
  logging_revamped_version_ge_have="${1%%.*}"
  logging_revamped_version_ge_want="${2%%.*}"
  [ "${logging_revamped_version_ge_have}" -gt "${logging_revamped_version_ge_want}" ] && return 0
  [ "${logging_revamped_version_ge_have}" -eq "${logging_revamped_version_ge_want}" ] || return 1
  logging_revamped_version_ge_have="${1#*.}"
  logging_revamped_version_ge_want="${2#*.}"
  [ "${logging_revamped_version_ge_have%%.*}" -ge "${logging_revamped_version_ge_want%%.*}" ]
}

logging_revamped_emit() {
  for logging_revamped_emit_arg in "$@"; do
    revamped_tmux_word "${logging_revamped_emit_arg}"
    LOGGING_REVAMPED_PLAN="${LOGGING_REVAMPED_PLAN}${REVAMPED_TMUX_VALUE:-${LOGGING_REVAMPED_EMPTY}}
"
  done
  LOGGING_REVAMPED_PLAN="${LOGGING_REVAMPED_PLAN}
"
}

logging_revamped_literal() {
  printf '%s\n' "$1" | sed -e "s/'/'\\\\''/g" -e "s/#/'\"\$(printf '%b' '\\\\0043')\"'/g" -e "1s/^/'/" -e "\$s/\$/'/"
}

logging_revamped_tmux_string() {
  printf '%s\n' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/\$/\\$/g'
}

logging_revamped_doubled() {
  printf '%s\n' "$1" | sed 's/#/##/g'
}

logging_revamped_say() {
  logging_revamped_say_text=$(logging_revamped_doubled "$1") || return
  logging_revamped_emit display-message "${logging_revamped_say_text}"
}

logging_revamped_carried() {
  logging_revamped_carried_out=""
  for logging_revamped_carried_name in ${LOGGING_REVAMPED_CARRIED}; do
    logging_revamped_carried_upper=$(printf '%s\n' "${logging_revamped_carried_name}" | tr '[:lower:]' '[:upper:]') || return
    logging_revamped_carried_key="LOGGING_REVAMPED_${logging_revamped_carried_upper}" awk 'BEGIN { exit !(ENVIRON["logging_revamped_carried_key"] in ENVIRON) }' || continue
    logging_revamped_carried_value=$(logging_revamped_setting "${logging_revamped_carried_name}")
    logging_revamped_carried_flag=$(printf '%s\n' "${logging_revamped_carried_name}" | tr '_' '-') || return
    logging_revamped_carried_out="${logging_revamped_carried_out} --${logging_revamped_carried_flag} $(logging_revamped_literal "${logging_revamped_carried_value}")" || return
  done
  printf '%s' "${logging_revamped_carried_out}"
}

logging_revamped_setting() {
  case "$1" in
  status_on) printf '%s\n' "${LOGGING_REVAMPED_S_status_on}" ;;
  status_off) printf '%s\n' "${LOGGING_REVAMPED_S_status_off}" ;;
  path) printf '%s\n' "${LOGGING_REVAMPED_S_path}" ;;
  rolling) printf '%s\n' "${LOGGING_REVAMPED_S_rolling}" ;;
  color) printf '%s\n' "${LOGGING_REVAMPED_S_color}" ;;
  output_only) printf '%s\n' "${LOGGING_REVAMPED_S_output_only}" ;;
  prompt_pattern) printf '%s\n' "${LOGGING_REVAMPED_S_prompt_pattern}" ;;
  pager) printf '%s\n' "${LOGGING_REVAMPED_S_pager}" ;;
  retain_days) printf '%s\n' "${LOGGING_REVAMPED_S_retain_days}" ;;
  *) printf '%s\n' "${LOGGING_REVAMPED_S_retain_max}" ;;
  esac
}

logging_revamped_key_of() {
  case "$1" in
  toggle) printf '%s\n' "${LOGGING_REVAMPED_S_toggle_key}" ;;
  save) printf '%s\n' "${LOGGING_REVAMPED_S_save_key}" ;;
  screenshot) printf '%s\n' "${LOGGING_REVAMPED_S_screenshot_key}" ;;
  label) printf '%s\n' "${LOGGING_REVAMPED_S_label_key}" ;;
  window) printf '%s\n' "${LOGGING_REVAMPED_S_window_key}" ;;
  clear) printf '%s\n' "${LOGGING_REVAMPED_S_clear_key}" ;;
  tail) printf '%s\n' "${LOGGING_REVAMPED_S_tail_key}" ;;
  *) printf '%s\n' "${LOGGING_REVAMPED_S_search_key}" ;;
  esac
}

logging_revamped_held() {
  logging_revamped_held_keys=$(tmux list-keys -T prefix 2>/dev/null) || logging_revamped_held_keys=""
  printf '%s' "${logging_revamped_held_keys}" | awk '
    {
      at = 2
      if ($at == "-r") { at++ }
      if ($at == "-T") { at += 2 }
      key = $at
      if (key ~ /^\\./) { key = substr(key, 2) }
      rest = ""
      for (i = at + 1; i <= NF; i++) { rest = rest " " $i }
      if (index(rest, "logging-revamped") == 0 && index(rest, "-T Logging") == 0) { printf "%s ", key }
    }
  '
}

logging_revamped_bind() {
  case "$1" in
  "" | off) return 0 ;;
  *) ;;
  esac
  case " ${LOGGING_REVAMPED_BOUND} " in
  *" $1 "*)
    LOGGING_REVAMPED_SKIPPED="${LOGGING_REVAMPED_SKIPPED}${LOGGING_REVAMPED_SKIPPED:+ }$1"
    return 0
    ;;
  *) ;;
  esac
  LOGGING_REVAMPED_BOUND="${LOGGING_REVAMPED_BOUND} $1"
  logging_revamped_bind_key="$1" logging_revamped_bind_note="$2"
  shift 2
  set -- "${logging_revamped_bind_key}" "$@"
  [ "${LOGGING_REVAMPED_NOTES}" != 1 ] || set -- -N "${logging_revamped_bind_note}" "$@"
  logging_revamped_emit bind-key "$@"
}

logging_revamped_plan_keys() {
  while IFS='	' read -r logging_revamped_plan_keys_action logging_revamped_plan_keys_note; do
    logging_revamped_plan_keys_key=$(logging_revamped_key_of "${logging_revamped_plan_keys_action}")
    logging_revamped_bind "${logging_revamped_plan_keys_key}" "${logging_revamped_plan_keys_note}" run-shell "${LOGGING_REVAMPED_TOOL} ${logging_revamped_plan_keys_action}"
  done <<EOF
${LOGGING_REVAMPED_ACTIONS}
EOF
}

logging_revamped_plan_menu() {
  logging_revamped_plan_menu_tool=$(logging_revamped_tmux_string "${LOGGING_REVAMPED_TOOL}") || return
  set -- display-menu -T Logging
  while IFS='	' read -r logging_revamped_plan_menu_action logging_revamped_plan_menu_label; do
    set -- "$@" "${logging_revamped_plan_menu_label}" "" "run-shell \"${logging_revamped_plan_menu_tool} ${logging_revamped_plan_menu_action}\""
  done <<EOF
${LOGGING_REVAMPED_MENU}
EOF
  set -- "$@" Doctor "" "display-popup -E -w 90% -h 90% \"${logging_revamped_plan_menu_tool} doctor; read -r logging_revamped_wait\""
  case "${LOGGING_REVAMPED_S_menu_key}: ${LOGGING_REVAMPED_KEYS} " in
  "${LOGGING_REVAMPED_DEFAULT_MENU_KEY}:"*" ${LOGGING_REVAMPED_DEFAULT_MENU_KEY} "*)
    LOGGING_REVAMPED_SKIPPED="${LOGGING_REVAMPED_SKIPPED}${LOGGING_REVAMPED_SKIPPED:+ }${LOGGING_REVAMPED_DEFAULT_MENU_KEY}"
    return 0
    ;;
  *) ;;
  esac
  logging_revamped_bind "${LOGGING_REVAMPED_S_menu_key}" "Logging menu" "$@"
}

logging_revamped_status_format() {
  revamped_tmux_swap , '#,' "${LOGGING_REVAMPED_S_status_on}"
  logging_revamped_status_format_on="${REVAMPED_TMUX_VALUE}"
  revamped_tmux_swap , '#,' "${LOGGING_REVAMPED_S_status_off}"
  printf '#{?pane_pipe,%s,%s}\n' "${logging_revamped_status_format_on}" "${REVAMPED_TMUX_VALUE}"
}

logging_revamped_status_medium() {
  revamped_tmux_swap , '#,' "${LOGGING_REVAMPED_S_status_on}"
  printf '#{?pane_pipe,%s,}\n' "${REVAMPED_TMUX_VALUE}"
}

logging_revamped_status_compact() {
  logging_revamped_status_compact_mark="${LOGGING_REVAMPED_S_status_on%"${LOGGING_REVAMPED_S_status_on#?}"}"
  case "${logging_revamped_status_compact_mark}" in
  '#') logging_revamped_status_compact_mark="${LOGGING_REVAMPED_COMPACT_MARK}" ;;
  *) ;;
  esac
  revamped_tmux_swap , '#,' "${logging_revamped_status_compact_mark}"
  printf '#{?pane_pipe,%s,}\n' "${REVAMPED_TMUX_VALUE}"
}

logging_revamped_replaced() {
  revamped_publish_breakpoints "${LOGGING_REVAMPED_S_breakpoints}"
  logging_revamped_replaced_tiered=$(revamped_publish_placeholders "$1" '#{' "${LOGGING_REVAMPED_PLACEHOLDERS}" "#{E:${LOGGING_REVAMPED_STATUS_OPTION}" '}' "${LOGGING_REVAMPED_S_medium}" "${LOGGING_REVAMPED_S_compact}" "${LOGGING_REVAMPED_SHORT}" '_') || return
  revamped_publish_replace "${LOGGING_REVAMPED_PLACEHOLDER}" "#{E:${LOGGING_REVAMPED_STATUS_OPTION}${LOGGING_REVAMPED_STATUS_KIND}}" "$1"
  if [ "${logging_revamped_replaced_tiered}" != "${revamped_publish_replace_out}" ]; then
    printf '%s\n' "${logging_revamped_replaced_tiered}"
    return 0
  fi
  revamped_publish_replace "${LOGGING_REVAMPED_PLACEHOLDER}" "$2" "$1"
  printf '%s\n' "${revamped_publish_replace_out}"
}

logging_revamped_plan_status_store() {
  logging_revamped_emit set-option -gq "${LOGGING_REVAMPED_STATUS_OPTION}${LOGGING_REVAMPED_STATUS_KIND}" "$1"
  logging_revamped_emit set-option -gq "${LOGGING_REVAMPED_STATUS_OPTION}${LOGGING_REVAMPED_STATUS_KIND}_medium" "$2"
  logging_revamped_emit set-option -gq "${LOGGING_REVAMPED_STATUS_OPTION}${LOGGING_REVAMPED_STATUS_KIND}_compact" "$3"
}

logging_revamped_plan_status() {
  logging_revamped_plan_status_format=$(logging_revamped_status_format) || return
  logging_revamped_plan_status_medium=$(logging_revamped_status_medium) || return
  logging_revamped_plan_status_compact=$(logging_revamped_status_compact) || return
  for logging_revamped_plan_status_option in status-left status-right; do
    logging_revamped_plan_status_now=$(tmux show-option -gqv "${logging_revamped_plan_status_option}" 2>/dev/null) || logging_revamped_plan_status_now=""
    case "${logging_revamped_plan_status_now}" in
    *"${LOGGING_REVAMPED_PLACEHOLDER}"*) ;;
    *) continue ;;
    esac
    logging_revamped_plan_status_new=$(logging_revamped_replaced "${logging_revamped_plan_status_now}" "${logging_revamped_plan_status_format}") || return
    case "${logging_revamped_plan_status_new}" in
    *"#{E:${LOGGING_REVAMPED_STATUS_OPTION}${LOGGING_REVAMPED_STATUS_KIND}"*) logging_revamped_plan_status_store "${logging_revamped_plan_status_format}" "${logging_revamped_plan_status_medium}" "${logging_revamped_plan_status_compact}" ;;
    *) ;;
    esac
    logging_revamped_emit set-option -gq "${logging_revamped_plan_status_option}" "${logging_revamped_plan_status_new}"
  done
}

logging_revamped_plan() {
  logging_revamped_load || return
  logging_revamped_plan_raw=$(tmux -V 2>/dev/null) || logging_revamped_plan_raw=""
  LOGGING_REVAMPED_TMUX=$(logging_revamped_parse_version "${logging_revamped_plan_raw}") || return
  LOGGING_REVAMPED_NOTES=0
  ! logging_revamped_version_ge "${LOGGING_REVAMPED_TMUX}" "${LOGGING_REVAMPED_NOTES_SINCE}" || LOGGING_REVAMPED_NOTES=1
  logging_revamped_plan_path=$(logging_revamped_literal "${REVAMPED_LIB%/lib}/bin/logging-revamped") || return
  LOGGING_REVAMPED_TOOL="${logging_revamped_plan_path}$(logging_revamped_carried)" || return
  LOGGING_REVAMPED_KEYS=$(logging_revamped_held) || return
  LOGGING_REVAMPED_PLAN="" LOGGING_REVAMPED_SKIPPED="" LOGGING_REVAMPED_BOUND=""
  logging_revamped_plan_keys
  logging_revamped_plan_menu || return
  logging_revamped_plan_status
}

logging_revamped_send() {
  set --
  logging_revamped_send_sep=""
  while IFS= read -r logging_revamped_send_line; do
    if [ -z "${logging_revamped_send_line}" ]; then
      [ "$#" -eq 0 ] || logging_revamped_send_sep=";"
      continue
    fi
    [ -z "${logging_revamped_send_sep}" ] || set -- "$@" "${logging_revamped_send_sep}"
    logging_revamped_send_sep=""
    [ "${logging_revamped_send_line}" != "${LOGGING_REVAMPED_EMPTY}" ] || logging_revamped_send_line=""
    revamped_tmux_unword "${logging_revamped_send_line}" || return
    set -- "$@" "${REVAMPED_TMUX_VALUE}"
  done <<PLAN
${LOGGING_REVAMPED_PLAN}
PLAN
  [ "$#" -gt 0 ] || return 0
  tmux "$@" 2>/dev/null
}

logging_revamped_send_each() {
  logging_revamped_send_each_status=0
  set --
  while IFS= read -r logging_revamped_send_each_line; do
    if [ -n "${logging_revamped_send_each_line}" ]; then
      [ "${logging_revamped_send_each_line}" != "${LOGGING_REVAMPED_EMPTY}" ] || logging_revamped_send_each_line=""
      revamped_tmux_unword "${logging_revamped_send_each_line}" || return
      set -- "$@" "${REVAMPED_TMUX_VALUE}"
      continue
    fi
    [ "$#" -gt 0 ] || continue
    tmux "$@" || logging_revamped_send_each_status=1
    set --
  done <<PLAN
${LOGGING_REVAMPED_PLAN}
PLAN
  return "${logging_revamped_send_each_status}"
}

logging_revamped_deliver() {
  ! logging_revamped_send || return 0
  logging_revamped_send_each
}

logging_revamped_apply() {
  logging_revamped_plan || return
  logging_revamped_deliver
}

logging_revamped_lines() {
  printf '%s' "${LOGGING_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${LOGGING_REVAMPED_EMPTY}" 'index($0, lines) == 1 { $0 = substr($0, length(lines) + 1) } $0 == empty { $0 = "\"\"" } $0 == "" && line != "" { print line; line = ""; next } $0 == "" { next } { line = (line == "" ? $0 : line " " $0) } END { if (line != "") { print line } }'
}

logging_revamped_json() {
  printf '%s' "${LOGGING_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${LOGGING_REVAMPED_EMPTY}" '
    function quote(s, kept,    out, i, c) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" && !kept) { out = out "\\\\" } else if (c == "\"") { out = out "\\\"" } else { out = out c }
      }
      return "\"" out "\""
    }
    /^$/ { if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" } args = ""; next }
    $0 == empty { $0 = "" }
    { args = args (args == "" ? "" : ",") (index($0, lines) == 1 ? quote(substr($0, length(lines) + 1), 1) : quote($0, 0)) }
    END {
      if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" }
      print "{\"bindings\":[" rows "]}"
    }
  '
}

logging_revamped_bindings() {
  printf '%s' "${LOGGING_REVAMPED_PLAN}" | awk 'previous == "" && $0 == "bind-key" { count++ } { previous = $0 } END { print count + 0 }'
}

logging_revamped_setting_name() {
  logging_revamped_setting_name_raw=$(printf '%s\n' "${1#--}" | tr '-' '_') || return
  case " ${LOGGING_REVAMPED_NAMES} " in
  *" ${logging_revamped_setting_name_raw} "*) printf '%s\n' "${logging_revamped_setting_name_raw}" ;;
  *) printf '\n' ;;
  esac
}

logging_revamped_dir() {
  case "${LOGGING_REVAMPED_S_path}" in
  \~) printf '%s\n' "${HOME}" ;;
  \~/*) printf '%s/%s\n' "${HOME}" "${LOGGING_REVAMPED_S_path#??}" ;;
  *) printf '%s\n' "${LOGGING_REVAMPED_S_path}" ;;
  esac
}

logging_revamped_ready() {
  umask 077
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  [ -d "${LOGGING_REVAMPED_DIR}" ] || mkdir -p "${LOGGING_REVAMPED_DIR}" 2>/dev/null || :
}

logging_revamped_stamp() {
  date +%Y%m%d-%H%M%S
}

logging_revamped_names() {
  awk -F '\t' '
    function clean(text) { gsub(/[^A-Za-z0-9._-]/, "-", text); return text }
    {
      label = clean($6)
      stamp = clean($5)
      if (label != "" && label != "-") { stamp = stamp "-" label }
      printf "%s\ttmux-%s-%s-%s-%s.%s\n", $1, clean($2), clean($3), clean($4), stamp, clean($7)
    }
  '
}

logging_revamped_name() {
  logging_revamped_name_row=$(printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "${LOGGING_REVAMPED_S_pane}" "${LOGGING_REVAMPED_S_session}" "${LOGGING_REVAMPED_S_window}" "${LOGGING_REVAMPED_S_index}" "$1" "$2" "$3" | logging_revamped_names) || logging_revamped_name_row=""
  printf '%s\n' "${logging_revamped_name_row}" | cut -f 2
}

logging_revamped_rolling_name() {
  printf '%s\n' "${LOGGING_REVAMPED_S_session}" | awk '{ gsub(/[^A-Za-z0-9._-]/, "-"); printf "tmux-%s-session.log\n", $0 }'
}

logging_revamped_free() {
  [ -e "$1" ] || {
    printf '%s\n' "$1"
    return 0
  }
  logging_revamped_free_base="${1%.*}" logging_revamped_free_ext="${1##*.}" logging_revamped_free_at=2
  while [ "${logging_revamped_free_at}" -le "${LOGGING_REVAMPED_MAX_COPIES}" ] && [ -e "${logging_revamped_free_base}-${logging_revamped_free_at}.${logging_revamped_free_ext}" ]; do
    logging_revamped_free_at=$((logging_revamped_free_at + 1))
  done
  printf '%s-%s.%s\n' "${logging_revamped_free_base}" "${logging_revamped_free_at}" "${logging_revamped_free_ext}"
}

logging_revamped_pipe_command() {
  printf '%s\n' "$1" | sed -e "s/'/'\\\\''/g" -e 's/#/##/g' -e "1s/^/umask 077; exec cat >> '/" -e "\$s/\$/'/"
}

logging_revamped_start_file() {
  if [ "${LOGGING_REVAMPED_S_rolling}" = 1 ]; then
    logging_revamped_start_file_name=$(logging_revamped_rolling_name) || return
  else
    logging_revamped_start_file_stamp=$(logging_revamped_stamp) || return
    logging_revamped_start_file_name=$(logging_revamped_name "${logging_revamped_start_file_stamp}" "" log) || return
  fi
  printf '%s/%s\n' "${LOGGING_REVAMPED_DIR}" "${logging_revamped_start_file_name}"
}

logging_revamped_toggle() {
  logging_revamped_load || return
  LOGGING_REVAMPED_PLAN=""
  if [ "${LOGGING_REVAMPED_S_piped}" = 1 ]; then
    logging_revamped_emit pipe-pane -t "${LOGGING_REVAMPED_S_pane}"
    logging_revamped_emit set-option -pqu -t "${LOGGING_REVAMPED_S_pane}" "${LOGGING_REVAMPED_FILE}"
    logging_revamped_say "tmux logging stopped" || return
    logging_revamped_deliver || return
    return 0
  fi
  logging_revamped_ready
  logging_revamped_toggle_file=$(logging_revamped_start_file) || return
  logging_revamped_toggle_command=$(logging_revamped_pipe_command "${logging_revamped_toggle_file}") || return
  logging_revamped_emit pipe-pane -t "${LOGGING_REVAMPED_S_pane}" "${logging_revamped_toggle_command}"
  revamped_tmux_word "${logging_revamped_toggle_file}"
  logging_revamped_emit set-option -pq -t "${LOGGING_REVAMPED_S_pane}" "${LOGGING_REVAMPED_FILE}" "${REVAMPED_TMUX_VALUE}"
  logging_revamped_say "tmux logging to ${logging_revamped_toggle_file}" || return
  logging_revamped_deliver
}

logging_revamped_filter_grep() {
  grep -vE -- "${LOGGING_REVAMPED_S_prompt_pattern:-${LOGGING_REVAMPED_DEFAULT_PROMPT}}"
  printf x
}

logging_revamped_capture_raw() {
  tmux capture-pane "$@" 2>/dev/null
  printf x
}

logging_revamped_filter() {
  if [ "${LOGGING_REVAMPED_S_output_only}" = 1 ]; then
    logging_revamped_filter_kept=$(logging_revamped_filter_grep)
    printf '%s' "${logging_revamped_filter_kept%x}" | sed 's/[[:space:]]*$//'
    return 0
  fi
  sed 's/[[:space:]]*$//'
}

logging_revamped_capture() {
  logging_revamped_load || return
  logging_revamped_ready
  logging_revamped_capture_stamp=$(logging_revamped_stamp) || return
  logging_revamped_capture_name=$(logging_revamped_name "${logging_revamped_capture_stamp}" "$3" "$1") || return
  logging_revamped_capture_file=$(logging_revamped_free "${LOGGING_REVAMPED_DIR}/${logging_revamped_capture_name}")
  set -- "$1" "$2" -p -t "${LOGGING_REVAMPED_S_pane}"
  [ "${LOGGING_REVAMPED_S_color}" != 1 ] || set -- "$@" -e
  [ "$1" != history ] || set -- "$@" -S -
  logging_revamped_capture_what="$2"
  shift 2
  logging_revamped_capture_text=$(logging_revamped_capture_raw "$@")
  printf '%s' "${logging_revamped_capture_text%x}" | logging_revamped_filter >"${logging_revamped_capture_file}.tmp" || return 1
  mv -f "${logging_revamped_capture_file}.tmp" "${logging_revamped_capture_file}" || return 1
  LOGGING_REVAMPED_PLAN=""
  logging_revamped_say "saved ${logging_revamped_capture_what} to ${logging_revamped_capture_file}" || return
  logging_revamped_deliver
}

logging_revamped_save() {
  logging_revamped_capture history scrollback "${1:-}"
}

logging_revamped_screenshot() {
  logging_revamped_capture screen screen "${1:-}"
}

logging_revamped_ask() {
  logging_revamped_plan_tool || return
  logging_revamped_ask_tool=$(logging_revamped_tmux_string "${LOGGING_REVAMPED_TOOL}") || return
  tmux command-prompt -p "$1" "set-option -gq ${LOGGING_REVAMPED_PROMPT} \"%%%\" ; run-shell \"${logging_revamped_ask_tool} $2\""
}

logging_revamped_plan_tool() {
  logging_revamped_load || return
  logging_revamped_plan_tool_path=$(logging_revamped_literal "${REVAMPED_LIB%/lib}/bin/logging-revamped") || return
  LOGGING_REVAMPED_TOOL="${logging_revamped_plan_tool_path}$(logging_revamped_carried)"
}

logging_revamped_reply() {
  logging_revamped_reply_text=$(tmux show-option -gqv "${LOGGING_REVAMPED_PROMPT}" 2>/dev/null) || logging_revamped_reply_text=""
  tmux set-option -gqu "${LOGGING_REVAMPED_PROMPT}" 2>/dev/null || :
  printf '%s\n' "${logging_revamped_reply_text}"
}

logging_revamped_label() {
  logging_revamped_ask "log label:" label-reply
}

logging_revamped_label_reply() {
  logging_revamped_label_reply_text=$(logging_revamped_reply)
  logging_revamped_save "${logging_revamped_label_reply_text}"
}

logging_revamped_window() {
  logging_revamped_load || return
  logging_revamped_ready
  logging_revamped_window_stamp=$(logging_revamped_stamp) || return
  logging_revamped_window_panes=$(tmux list-panes -t "${LOGGING_REVAMPED_S_window_id}" -F "#{pane_id}	#{session_name}	#{window_index}	#{pane_index}	${logging_revamped_window_stamp}		log" 2>/dev/null) || logging_revamped_window_panes=""
  logging_revamped_window_rows=$(printf '%s' "${logging_revamped_window_panes}" | logging_revamped_names) || return
  LOGGING_REVAMPED_PLAN=""
  logging_revamped_window_count=0
  while IFS='	' read -r logging_revamped_window_pane logging_revamped_window_name; do
    [ -n "${logging_revamped_window_pane}" ] || continue
    logging_revamped_window_command=$(logging_revamped_pipe_command "${LOGGING_REVAMPED_DIR}/${logging_revamped_window_name}") || return
    logging_revamped_emit pipe-pane -t "${logging_revamped_window_pane}" "${logging_revamped_window_command}"
    revamped_tmux_word "${LOGGING_REVAMPED_DIR}/${logging_revamped_window_name}"
    logging_revamped_emit set-option -pq -t "${logging_revamped_window_pane}" "${LOGGING_REVAMPED_FILE}" "${REVAMPED_TMUX_VALUE}"
    logging_revamped_window_count=$((logging_revamped_window_count + 1))
  done <<EOF
${logging_revamped_window_rows}
EOF
  logging_revamped_say "logging ${logging_revamped_window_count} panes in this window" || return
  logging_revamped_deliver
}

logging_revamped_clear() {
  logging_revamped_load || return
  LOGGING_REVAMPED_PLAN=""
  logging_revamped_emit clear-history -t "${LOGGING_REVAMPED_S_pane}"
  logging_revamped_say "cleared pane history" || return
  logging_revamped_deliver
}

logging_revamped_tail() {
  logging_revamped_load || return
  LOGGING_REVAMPED_PLAN=""
  if [ -z "${LOGGING_REVAMPED_S_file}" ]; then
    logging_revamped_say "this pane is not being logged" || return
    logging_revamped_deliver || return
    return 0
  fi
  revamped_tmux_unword "${LOGGING_REVAMPED_S_file}" || return
  logging_revamped_tail_file=$(logging_revamped_literal "${REVAMPED_TMUX_VALUE}") || return
  tmux display-popup -E "exec sh -c 'trap \"exit 0\" INT; tail -f -- \"\$1\"' sh ${logging_revamped_tail_file}"
}

logging_revamped_files() {
  for logging_revamped_files_path in "${LOGGING_REVAMPED_DIR}"/tmux-*; do
    [ -f "${logging_revamped_files_path}" ] || continue
    case "${logging_revamped_files_path##*/}" in
    *[!ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-]*) continue ;;
    *) printf '%s\n' "${logging_revamped_files_path##*/}" ;;
    esac
  done
}

logging_revamped_plain_files() {
  logging_revamped_files | grep -v '\.gz$' || :
}

logging_revamped_with_files() {
  logging_revamped_with_files_list="$1"
  shift
  logging_revamped_with_files_ifs="${IFS}"
  IFS='
'
  set -f
  for logging_revamped_with_files_name in ${logging_revamped_with_files_list}; do
    set -- "$@" "${logging_revamped_with_files_name}"
  done
  set +f
  IFS="${logging_revamped_with_files_ifs}"
  "$@"
}

logging_revamped_matches() {
  logging_revamped_matches_files=$(logging_revamped_plain_files)
  [ -n "${logging_revamped_matches_files}" ] || return 0
  (
    cd "${LOGGING_REVAMPED_DIR}" || exit 0
    logging_revamped_with_files "${logging_revamped_matches_files}" grep -n -- "$1" /dev/null 2>/dev/null || :
  )
}

logging_revamped_search() {
  if [ -z "${1:-}" ]; then
    logging_revamped_ask "search logs:" search-reply || return
    return 0
  fi
  logging_revamped_plan_tool || return
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  logging_revamped_search_found=$(logging_revamped_matches "$1")
  LOGGING_REVAMPED_PLAN=""
  if [ -z "${logging_revamped_search_found}" ]; then
    logging_revamped_say "no matches for $1" || return
    logging_revamped_deliver || return
    return 0
  fi
  revamped_tmux_word "$1"
  tmux set-option -gq "${LOGGING_REVAMPED_PATTERN}" "${REVAMPED_TMUX_VALUE}" || return 1
  tmux display-popup -E -w 90% -h 80% "${LOGGING_REVAMPED_TOOL} pick"
}

logging_revamped_search_reply() {
  logging_revamped_search_reply_text=$(logging_revamped_reply)
  [ -n "${logging_revamped_search_reply_text}" ] || return 0
  logging_revamped_search "${logging_revamped_search_reply_text}"
}

logging_revamped_pick() {
  logging_revamped_load || return
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  logging_revamped_pick_pattern=$(tmux show-option -gqv "${LOGGING_REVAMPED_PATTERN}" 2>/dev/null) || logging_revamped_pick_pattern=""
  revamped_tmux_unword "${logging_revamped_pick_pattern}" || return
  logging_revamped_pick_pattern="${REVAMPED_TMUX_VALUE}"
  [ -n "${logging_revamped_pick_pattern}" ] || return 0
  logging_revamped_pick_found=$(logging_revamped_matches "${logging_revamped_pick_pattern}")
  [ -n "${logging_revamped_pick_found}" ] || return 0
  logging_revamped_pick_choice=$(printf '%s\n' "${logging_revamped_pick_found}" | fzf --no-sort --reverse --height=100% --no-preview 2>/dev/null) || logging_revamped_pick_choice=""
  [ -n "${logging_revamped_pick_choice}" ] || return 0
  logging_revamped_pick_file="${logging_revamped_pick_choice%%:*}"
  logging_revamped_pick_line="${logging_revamped_pick_choice#*:}"
  set -f
  set --
  for logging_revamped_pick_word in ${LOGGING_REVAMPED_S_pager}; do
    set -- "$@" "${logging_revamped_pick_word}"
  done
  set +f
  "$@" "+${logging_revamped_pick_line%%:*}" -- "${LOGGING_REVAMPED_DIR}/${logging_revamped_pick_file}"
}

logging_revamped_times_stat() (
  cd "${LOGGING_REVAMPED_DIR}" || exit 0
  logging_revamped_with_files "$1" stat -c '%Y %n' -- 2>/dev/null || logging_revamped_with_files "$1" stat -f '%m %N' -- 2>/dev/null || :
)

logging_revamped_times() {
  logging_revamped_times_files=$(logging_revamped_files)
  [ -n "${logging_revamped_times_files}" ] || return 0
  logging_revamped_times_stats=$(logging_revamped_times_stat "${logging_revamped_times_files}")
  printf '%s' "${logging_revamped_times_stats}" | sort -k 1,1n -k 2
}

logging_revamped_copy() {
  logging_revamped_load || return
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  logging_revamped_copy_times=$(logging_revamped_times) || logging_revamped_copy_times=""
  logging_revamped_copy_last=$(printf '%s' "${logging_revamped_copy_times}" | awk '$2 !~ /\.gz$/ { last = $2 } END { print last }') || return
  LOGGING_REVAMPED_PLAN=""
  if [ -z "${logging_revamped_copy_last}" ]; then
    logging_revamped_say "no logs to copy" || return
    logging_revamped_deliver || return
    return 0
  fi
  tmux load-buffer -w - <"${LOGGING_REVAMPED_DIR}/${logging_revamped_copy_last}" 2>/dev/null || tmux load-buffer - <"${LOGGING_REVAMPED_DIR}/${logging_revamped_copy_last}" 2>/dev/null || :
  logging_revamped_say "copied ${logging_revamped_copy_last} to clipboard" || return
  logging_revamped_deliver
}

logging_revamped_active() {
  logging_revamped_active_panes=$(tmux list-panes -a -F "#{pane_pipe}	#{${LOGGING_REVAMPED_FILE}}" 2>/dev/null) || logging_revamped_active_panes=""
  printf '%s' "${logging_revamped_active_panes}" | awk -F '\t' '$1 == 1 && $2 != "" { name = $2; sub(/.*\//, "", name); print name }'
}

logging_revamped_idle() {
  LOGGING_REVAMPED_ACTIVE="$1" awk '
    BEGIN { count = split(ENVIRON["LOGGING_REVAMPED_ACTIVE"], row, "\n"); for (i = 1; i <= count; i++) { busy[row[i]] = 1 } }
    !($NF in busy)
  '
}

logging_revamped_say_count() {
  if [ "$2" -eq 1 ]; then
    logging_revamped_say "$1 1 log"
  else
    logging_revamped_say "$1 $2 logs"
  fi
}

logging_revamped_compress() {
  logging_revamped_load || return
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  logging_revamped_compress_active=$(logging_revamped_active) || return
  logging_revamped_compress_plain=$(logging_revamped_plain_files) || logging_revamped_compress_plain=""
  logging_revamped_compress_files=$(printf '%s' "${logging_revamped_compress_plain}" | logging_revamped_idle "${logging_revamped_compress_active}") || return
  logging_revamped_compress_count=0
  if [ -n "${logging_revamped_compress_files}" ]; then
    logging_revamped_compress_count=$(printf '%s\n' "${logging_revamped_compress_files}" | grep -c '') || return
    (
      cd "${LOGGING_REVAMPED_DIR}" || exit 0
      logging_revamped_with_files "${logging_revamped_compress_files}" gzip -- 2>/dev/null || :
    )
  fi
  LOGGING_REVAMPED_PLAN=""
  logging_revamped_say_count compressed "${logging_revamped_compress_count}" || return
  logging_revamped_deliver
}

logging_revamped_victims() {
  awk -v now="$1" -v days="$2" -v max="$3" -v day="${LOGGING_REVAMPED_DAY}" '
    { stamp[NR] = $1; name[NR] = $2 }
    END {
      if (days !~ /^[0-9]+$/) { days = 0 }
      if (max !~ /^[0-9]+$/) { max = 0 }
      kept = 0
      for (i = 1; i <= NR; i++) {
        if (days > 0 && name[i] !~ /\.gz$/ && int((now - stamp[i]) / day) > days) { gone[i] = 1 } else { kept++ }
      }
      extra = (max > 0) ? kept - max : 0
      for (i = 1; i <= NR && extra > 0; i++) { if (!gone[i]) { gone[i] = 1; extra-- } }
      for (i = 1; i <= NR; i++) { if (gone[i]) { print name[i] } }
    }
  '
}

logging_revamped_prune() {
  logging_revamped_load || return
  LOGGING_REVAMPED_DIR=$(logging_revamped_dir)
  logging_revamped_prune_now=$(date +%s) || return
  logging_revamped_prune_active=$(logging_revamped_active) || return
  logging_revamped_prune_times=$(logging_revamped_times) || logging_revamped_prune_times=""
  logging_revamped_prune_idle=$(printf '%s' "${logging_revamped_prune_times}" | logging_revamped_idle "${logging_revamped_prune_active}") || logging_revamped_prune_idle=""
  logging_revamped_prune_files=$(printf '%s' "${logging_revamped_prune_idle}" | logging_revamped_victims "${logging_revamped_prune_now}" "${LOGGING_REVAMPED_S_retain_days}" "${LOGGING_REVAMPED_S_retain_max}") || return
  logging_revamped_prune_count=0
  if [ -n "${logging_revamped_prune_files}" ]; then
    logging_revamped_prune_count=$(printf '%s\n' "${logging_revamped_prune_files}" | grep -c '') || return
    (
      cd "${LOGGING_REVAMPED_DIR}" || exit 0
      logging_revamped_with_files "${logging_revamped_prune_files}" rm -f --
    )
  fi
  LOGGING_REVAMPED_PLAN=""
  logging_revamped_say_count pruned "${logging_revamped_prune_count}" || return
  logging_revamped_deliver
}

logging_revamped_status() {
  logging_revamped_load || return
  if [ "${LOGGING_REVAMPED_S_piped}" = 1 ]; then
    printf '%s\n' "${LOGGING_REVAMPED_S_status_on}"
    return 0
  fi
  printf '%s\n' "${LOGGING_REVAMPED_S_status_off}"
}
