#!/bin/bash

for file in $(find root -type f); do
    dest="$HOME/${file#root/}"
    src=$(realpath $file)

    # Create parent directory for file if it doesn't exist
    mkdir -p $(dirname $dest)

    ln -sf "${src}" "${dest}"
done
