#!/usr/bin/env bats

# shellcheck source=test/server_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/server_helpers.bash"

bats_require_minimum_version 1.5.0

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local modes

  # Act
  modes=$(git -C "${ROOT}" ls-files --stage -- logging-revamped.tmux bin/logging-revamped)

  # Assert
  run awk '$1 != "100755" { bad++ } END { print NR ":" bad + 0 }' <<<"${modes}"
  [[ "${output}" == "2:0" ]]
}

@test "entrypoint - loading binds the menu key and turns the placeholder into a format" {
  # Arrange
  local keys
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{logging_status} end'

  # Act
  load_plugin

  # Assert
  keys=$(prefix_keys)
  run grep -c -x 'M-l' <<<"${keys}"
  [[ "${output}" == "1" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{?pane_pipe,*,} end' ]]
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${HOST}" resize-window -t host -x "$1"
    wait_for host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the on text at full width, the medium form and the compact character as its width narrows" {
  # Arrange
  tmux set-option -g status-right 'log[#{logging_status}]'
  tmux set-option -g status-interval 1
  setting status_on REC
  setting toggle_key L
  load_plugin
  press C-b L

  # Act
  run host_walk 250 'log[REC]' 150 'log[REC]' 90 'log[R]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client below the lower breakpoint draws nothing when the compact tier drops the indicator" {
  # Arrange
  tmux set-option -g status-right 'log[#{logging_status}]'
  tmux set-option -g status-interval 1
  tmux set-option -g @logging_revamped_compact off
  setting status_on REC
  setting toggle_key L
  load_plugin
  press C-b L

  # Act
  run host_walk 250 'log[REC]' 150 'log[REC]' 90 'log[]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - loading twice changes nothing" {
  # Arrange
  local before after
  tmux set-option -g status-right '#{logging_status} end'
  setting toggle_key L
  load_plugin
  before=$(everything)

  # Act
  load_plugin

  # Assert
  after=$(everything)
  [[ "${after}" == "${before}" ]]
}

@test "entrypoint - the indicator shows on the status line only while the pane is logged" {
  # Arrange
  tmux set-option -g status-right 'log[#{logging_status}]'
  tmux set-option -g status-interval 1
  tmux set-option -g @revamped_breakpoints off
  setting status_on REC
  setting toggle_key L
  load_plugin
  wait_for host_shows 'log[]'

  # Act
  press C-b L

  # Assert
  wait_for host_shows 'log[REC]'
}

@test "entrypoint - a checkout path with a space, a quote and a hash still logs from its key" {
  # Arrange
  local copy="${BATS_TEST_TMPDIR}/it's #1 dir"
  mkdir -p "${copy}"
  cp -Rf "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/logging-revamped.tmux" "${copy}/"
  setting toggle_key L
  load_plugin "${copy}"

  # Act
  press C-b L

  # Assert
  wait_for shows %0 '#{pane_pipe}' 1
  says from-a-strange-path
  wait_for log_holds log from-a-strange-path
}

@test "entrypoint - a value of several lines in every option the loader reads keeps apply working" {
  # Arrange
  local loaded loaded_names several=$'/ 8%\n/System/Volumes/VM 3%\n/x 1%'
  loaded_names=$(sh -c '. "$1/lib/state.sh" && printf "%s\n" "${LOGGING_REVAMPED_SETTINGS}" | cut -f 1' sh "${ROOT}")
  while IFS= read -r loaded; do
    case "${loaded}" in
    '' | *key* | render) continue ;;
    *) tmux set-option -g "@logging_revamped_${loaded}" "${several}" ;;
    esac
  done <<<"${loaded_names}"

  # Act
  tmux run-shell "'${ROOT}/logging-revamped.tmux' >'${BATS_TEST_TMPDIR:?}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g status-right $'a\n#{logging_status} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/logging-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n'*$' \\n\nb' ]]
  [[ "${output}" != *'#{logging_status}'* ]]
}

@test "entrypoint - a plan argument of several lines prints on one line and reaches tmux whole" {
  # Arrange
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  local value=$'one\n"two" \\n' script="REVAMPED_LIB=\$1/lib; . \"\${REVAMPED_LIB}/logging.sh\"; LOGGING_REVAMPED_PLAN=; logging_revamped_emit set-option -g @several \"\$2\"; logging_revamped_lines; logging_revamped_json; logging_revamped_send; LOGGING_REVAMPED_PLAN=; logging_revamped_emit set-option -g @again \"\$2\"; logging_revamped_send_each"

  # Act
  TMUX="${TMUX_SOCKET},1,0" run "${shell[@]}" -c "${script}" sh "${ROOT}" "${value}"

  # Assert
  [[ "${lines[0]}" == 'set-option -g @several one\n"two" \\n' ]]
  [[ "${lines[1]}" == '{"bindings":[["set-option","-g","@several","one\n\"two\" \\n"]]}' ]]
  run tmux -u show-option -gqv @several
  [[ "${output}" == "${value}" ]]
  run tmux -u show-option -gqv @again
  [[ "${output}" == "${value}" ]]
}
