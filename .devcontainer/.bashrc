export LS_OPTIONS='-F -la --color=auto'
alias ls='ls $LS_OPTIONS'

Color_Off='\033[0m'       # Text Reset
Green='\033[0;32m'        # Green

# add your boards' functions here
build-all(){
    build-nrfmicro-reset &&
    build-redox &&
    build-nn-reset &&
    build-sofle    
}

build-redox(){
    base-build nrfmicro/nrf52840 redox_left --studio &&
    base-build nrfmicro/nrf52840 redox_right
}

build-sofle(){
    base-build nice_nano//zmk "sofle_left nice_view_adapter nice_view_gem" --studio &&
    base-build nice_nano//zmk "sofle_right nice_view_adapter nice_view_gem"
}

build-nn-reset(){
    base-build nice_nano//zmk settings_reset
}

build-nrfmicro-reset(){
    base-build nrfmicro/nrf52840 settings_reset
}

# the first param is a board, the second is a shield
base-build() ( # use a subshell
    set -e # to exit the subshell as soon as an error happens

    : "${ZMK_PATH:?Set ZMK_PATH}"
    : "${WORKSPACE_PATH:?Set WORKSPACE_PATH}"
    : "${BUILD_SUBFOLDER:?Set BUILD_SUBFOLDER}"
   if [[ $# -lt 2 || $# -gt 3 ]]; then
        printf 'Usage: base-build BOARD SHIELD [--studio]\n' >&2
        exit 2
    fi

    local board=$1
    local shield=$2
    local shield_slug=${shield// /_}
    local board_slug=${board//\//_}
    local build_dir="build/${board}/${shield_slug}"
    local output_dir="${WORKSPACE_PATH}/${BUILD_SUBFOLDER}"
    local firmware="${output_dir}/${shield_slug}_${board_slug}-zmk.uf2"

    if [[ -n "$studio_flag" && "$studio_flag" != "--studio" ]]; then
        printf 'Unknown option: %s\n' "$studio_flag" >&2
        exit 2
    fi

    local -a west_args=(west build
        -s app
        -d "$build_dir"
        -b "$board"
    )
    local -a cmake_args=(
        "-DZMK_CONFIG=${WORKSPACE_PATH}/config"
        "-DZMK_EXTRA_MODULES=${WORKSPACE_PATH}/nice-view-gem"
        "-DSHIELD=${shield}"
    )

    if [[ "$studio_flag" == "--studio" ]]; then
        west_args+=(-S studio-rpc-usb-uart)
        cmake_args+=(-DCONFIG_ZMK_STUDIO=y)
    fi

    cd $ZMK_PATH
    "${west_args[@]}" -- "${cmake_args[@]}"

    mkdir -p "$output_dir"
    cp "${build_dir}/zephyr/zmk.uf2" "$firmware"

    echo -e "${Green}SUCCESSFULLY build $FW_FILE${Color_Off}"
)