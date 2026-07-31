#!/bin/bash

lace mvk.ms mvk

if [ -z ${MAVERICK_ROOT+x} ]; then
    echo "MAVERICK_ROOT has not been set. The script cannot proceed."
    exit
fi

dest="$MAVERICK_ROOT/mvk"
sudo cp ./mvk $dest
echo "mvk installed successfully!"