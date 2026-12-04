#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/../setup/common.sh"

SESSION_NAME="ros2-workshop"

# Command pre-typed (but not executed) in the main terminal pane
APRILTAG_FIND_CMD="pixi run apriltag-find-tag 3"

export ROS_DOMAIN_ID=1
export TURTLEBOT3_MODEL=burger

# ================================================================
# Pixi helpers
# ================================================================

usage() {
    cat <<'EOF'
Usage: dev_session.sh [--stop]

  --stop    Stop the tmux session.
EOF
}

start_zenoh() {
    if pgrep -x rmw_zenohd >/dev/null; then
        echo "Zenoh router is already running."
        return 0
    fi

    echo "Starting Zenoh router..."
    pixi run zenoh
}

stop_session() {
    if tmux has-session -t "$SESSION_NAME" 2>/dev/null; then
        echo "Stopping tmux session '$SESSION_NAME'..."
        tmux kill-session -t "$SESSION_NAME"
    fi
}


# ================================================================
# Commands run by individual panes
# ================================================================

case "${1:-}" in

    --stop)
        stop_session
        exit $?
        ;;

    -h|--help)
        usage
        exit 0
        ;;

    terminal)
        wait_for_zenoh
        echo "Opening shell in the pixi environment..."
        pixi shell
        exit $?
        ;;

    zenoh)
        start_zenoh
        exit $?
        ;;

    find_tag)
        wait_for_zenoh
        echo "Preparing Apriltag Find service call..."
        # Pre-type the find-tag command once the pixi shell is up.
        # -l sends the text literally; no Enter (C-m) is sent, so the user
        # presses Enter when ready.
        if [[ -n "${TMUX_PANE:-}" ]]; then
            ( sleep 2; tmux send-keys -t "$TMUX_PANE" -l "$APRILTAG_FIND_CMD" ) &
        fi

        pixi run workshop-shell
        exit $?
        ;;

    sim)
        wait_for_zenoh
        echo "Starting Gazebo Simulation with custom Apriltag map..."
        run_apriltag_sim
        exit $?
        ;;

    navigation)
        wait_for_zenoh
        echo "Starting Turtlebot3 Navigation with custom Apriltag map..."
        pixi run apriltag-navigation
        exit $?
        ;;

    init_pose)
        wait_for_zenoh
        echo "Starting Turtlebot3 Navigation with custom Apriltag map..."
        pixi run pub-initial-pose
        exit $?
        ;;

    "")
        # Main launcher.
        ;;

    *)
        echo "Unknown command: $1"
        exit 1
        ;;

esac


# ================================================================
# Create tmux session
#
# ┌──────────────────────────────────┬─────────────────┐
# │                                  │                 │
# │          Main Terminal           │      Zenoh      │
# │                                  │                 │
# │──────────────────────────────────├─────────────────┤
# │          apriltag_sim            │   navigation    │
# ├──────────────────────────────────┴─────────────────┤
# │            find_tag              |  initial_pose   │
# └────────────────────────────────────────────────────┘
# ================================================================

new_session


# Main / Teleop
ZENOH_PANE=$(tmux split-window \
    -h -t "$MAIN_PANE" -P -F '#{pane_id}')

SIM=$(tmux split-window \
    -v -t "$MAIN_PANE" -P -F '#{pane_id}')

FIND_TAG=$(tmux split-window \
    -v -t "$SIM" -P -F '#{pane_id}')

NAV=$(tmux split-window \
    -v -t "$ZENOH_PANE" -P -F '#{pane_id}')

INIT_POSE=$(tmux split-window \
    -v -t "$NAV" -P -F '#{pane_id}')



# ================================================================
# Start pane processes
# ================================================================

start_pane "$MAIN_PANE" "$ARGS terminal" "Terminal"
start_pane "$SIM" sim
start_pane "$ZENOH_PANE" zenoh
start_pane "$FIND_TAG" find_tag
start_pane "$NAV" navigation
start_pane "$INIT_POSE" init_pose

# Start with keyboard focus on Teleop.
tmux select-pane -t "$SIM"

exec tmux attach-session -t "$SESSION_NAME"
