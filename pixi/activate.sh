# Workshop environment, sourced by pixi on activation

# Setup Zenoh ROS2 RMW
export RMW_IMPLEMENTATION=rmw_zenoh_cpp
export ZENOH_ROUTER_CONFIG_URI="$PIXI_PROJECT_ROOT/zenoh/ROUTER_CONFIG.json5"
export ZENOH_SESSION_CONFIG_URI="$PIXI_PROJECT_ROOT/zenoh/SESSION_CONFIG.json5"

# Enable ROS log colorised output
export RCUTILS_COLORIZED_OUTPUT=1

# Keep Gazebo transport on loopback, multicast discovery fails on some networks
export GZ_IP="${GZ_IP:-127.0.0.1}"

# A system ROS install sourced in ~/.bashrc (/opt/ros/jazzy/setup.bash) sets
# GZ_CONFIG_PATH, which makes our gz load the system's gz-sim plugins and die
# with "undefined symbol" errors. Point it back at this environment.
export GZ_CONFIG_PATH="$CONDA_PREFIX/share/gz"

export TURTLEBOT3_MODEL="${TURTLEBOT3_MODEL:-burger_cam}"

# conda-forge's cartographer can't find its own configuration_files (conda's
# prefix replacement leaves NULs in the built-in path), so put them next to
# the TurtleBot3 config, in the directory cartographer searches first
export CARTOGRAPHER_CONFIG_DIR="$CONDA_PREFIX/share/workshop_cartographer_config"
mkdir -p "$CARTOGRAPHER_CONFIG_DIR"
ln -sf "$CONDA_PREFIX"/share/cartographer/configuration_files/*.lua \
    "$CONDA_PREFIX"/share/turtlebot3_cartographer/config/*.lua \
    "$CARTOGRAPHER_CONFIG_DIR"/

# pixi doesn't run conda post-link scripts, so graphviz never registers its
# plugins (rqt_graph: 'Format: "dot" not recognized'); run it ourselves
if [ -f "$CONDA_PREFIX/bin/.graphviz-post-link.sh" ]; then
    PREFIX="$CONDA_PREFIX" bash "$CONDA_PREFIX/bin/.graphviz-post-link.sh"
fi

# Workshop packages, once built with `pixi run build`
if [ -f "$PIXI_PROJECT_ROOT/install/setup.sh" ]; then
    . "$PIXI_PROJECT_ROOT/install/setup.sh"
fi
