export LS_OPTIONS='-F -la --color=auto'
alias ls='ls $LS_OPTIONS'

Color_Off='\033[0m'       # Text Reset
Green='\033[0;32m'        # Green

# add your boards' functions here
build-all(){
    build-nrfmicro-reset
    build-redox
    build-nn-reset
    build-sofle    
}

build-redox(){
    base-build nrfmicro/nrf52840 redox_left
    base-build nrfmicro/nrf52840 redox_right
}

build-sofle(){
    base-build nice_nano//zmk "sofle_left nice_view_adapter nice_view_gem"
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
    cd $ZMK_PATH
    BUILD_PATH=build/$1/${2// /_}
    #rm -rf build # clean the build folder
    west build \
        -s app \
        -d $BUILD_PATH \
        -b $1 \
        -- -DZMK_CONFIG=$WORKPACE_PATH/config \
        -DZMK_EXTRA_MODULES=$WORKPACE_PATH/nice-view-gem \
        -DSHIELD="$2"  # build
    FW_FILE="$WORKPACE_PATH/$BUILD_SUBFOLDER/${2// /_}_${1//\//_}-zmk.uf2"
    rm -rf $FW_FILE # remove the FW file from the target folder
    mkdir -p $WORKPACE_PATH/$BUILD_SUBFOLDER
    cp $BUILD_PATH/zephyr/zmk.uf2 $FW_FILE # copy FW to the target folder
    echo -e "${Green}SUCCESSFULLY build $FW_FILE${Color_Off}"
)