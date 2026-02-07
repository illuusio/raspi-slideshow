#!/bin/bash
# SPDX-License-Identifier: MIT
#
# Copyright (c) 2026 Tuukka Pasanen
#
# Originally this file is from:
#
# Script to start fullscreen slide show from images or
# play videos in loop fullscreen
#
# Script is mostly tested on Raspberry Pi and labwc
# but should work with any composer and distribution (or BSD variant)
# which contains correct applications
#
# Autostart example is made for labwc composer
# (https://labwc.github.io/)
#
# Supported applications:
# - feh (https://feh.finalrewind.org/) supports images
# - mpv (https://mpv.io/) supports audio and video.
#   It's not as efficient with video on Raspberry Pi as VLC
#   but uses fewer resources if only audio is played
# - vlc (https://www.videolan.org/) supports audio and video
#
# With Raspberry Pi, one can install applications with:
# apt update
# apt install vlc
#
# Please note that there can be hiccups when using Raspi as a slideshow and video player.
#
# For autostart, please see .config/labwc/autostart
#
# Mainly all USB sticks are automounted under /media
# currently this script does not make any attempt to sniff mounted USB sticks.

SLIDESHOW_VIDEO_FORMATS=("avi" "mp4" "mpg" "AVI" "MP4" "MPG")
SLIDESHOW_AUDIO_FORMATS=("wav" "flac" "mp3" "mpa" "ogg" "opus" "WAV" "FLAC" "MP3" "MPA" "OGG" "OPUS")
SLIDESHOW_IMAGE_FORMATS=("jpg" "jpeg" "png" "gif" "JPG" "JPEG" "PNG" "GIF")
SLIDESHOW_MPV_PARAMS=("--really-quiet" "--loop")
SLIDESHOW_FEH_PARAMS=("--hide-pointer" "--ignore-aspect" "--quiet" "--fullscreen" "--auto-zoom")
SLIDESHOW_FEH_DELAY=5
SLIDESHOW_FEH_BACKGROUND_COLOR="black"
SLIDESHOW_VLC_PARAMS=("--fullscreen" "--disable-screensaver" "--no-video-title-show" "--quiet" "--loop")
SLIDESHOW_STICK_DIR="/media/pi/usb-stick"
SLIDESHOW_PROG="vlc"
SLIDESHOW_FORMATS=(${SLIDESHOW_VIDEO_FORMATS[@]})
SLIDESHOW_FORMAT_WILDCARDS=()
SLIDESHOW_WAIT=1
SLIDESHOW_PARAMS=(${SLIDESHOW_VLC_PARAMS[@]})

while getopts "h?s:ac:d:ivMFVo:n" opt; do
    case "$opt" in
    h | \?)
        echo "Parameters:"
        echo " -s [stick mount directory] In Raspi, USB sticks are automounted under /media/${USER}/[stick-name]."
        echo "                            If you are unsure about the location of the stick, you can check from console:"
        echo "                            ls /media/${USER} or check it in file browser"
        echo " -o [file location]         Play only this file"
        echo " -a                         Play audio formats [wav, flac, mp3, mpa, ogg and opus] (with feh this will fail)"
        echo " -i                         Show image formats [jpg, png and gif]"
        echo " -v                         Play video formats [avi, mp4, and mpg] (with feh this will fail). This is default"
        echo " -M                         play with mpv"
        echo " -F                         play with feh"
        echo " -V                         play with vlc"
        echo " -c [color]                 Feh slideshow image background. Default: black (This does not work with 'vlc' or 'mpv')"
        echo " -d [seconds]               Feh slideshow delay in seconds. Default: 5 (This does not work with 'vlc' or 'mpv')"
        echo " -n                         Do not wait for stick to appear or composer to settle down"
        exit 0
        ;;
    s)
        SLIDESHOW_STICK_DIR=$OPTARG
        ;;
    o)
        SLIDESHOW_FORMATS=("$OPTARG")
        ;;
    a)
        SLIDESHOW_FORMATS=(${SLIDESHOW_AUDIO_FORMATS[@]})
        ;;
    c)
        SLIDESHOW_FEH_BACKGROUND_COLOR=$OPTARG
        ;;
    d)
        SLIDESHOW_FEH_DELAY=$OPTARG
        ;;
    i)
        SLIDESHOW_FORMATS=(${SLIDESHOW_IMAGE_FORMATS[@]})
        ;;
    v)
        SLIDESHOW_FORMATS=(${SLIDESHOW_VIDEO_FORMATS[@]})
        ;;
    n)
        SLIDESHOW_WAIT=0
        ;;
    F)
        SLIDESHOW_PROG="feh"
        SLIDESHOW_PARAMS=(${SLIDESHOW_FEH_PARAMS[@]})
        SLIDESHOW_FORMATS=(${SLIDESHOW_IMAGE_FORMATS[@]})
        ;;
    M)
        SLIDESHOW_PROG="mpv"
        SLIDESHOW_PARAMS=(${SLIDESHOW_MPV_PARAMS[@]})
        ;;
    V)
        SLIDESHOW_PROG="vlc"
        SLIDESHOW_PARAMS=(${SLIDESHOW_VLC_PARAMS[@]})
        ;;
    *)
        echo "Use -h to for Parameters"
        exit 0
        ;;
    esac
done

if [ -z "$(which ${SLIDESHOW_PROG} 2>/dev/null)" ]; then
    echo -e "\nCan't find application '${SLIDESHOW_PROG}'"
    echo "With Raspberry Pi, install with:"
    echo "apt update"
    echo "apt install ${SLIDESHOW_PROG} or with 'synaptic' or 'aptitude'"
    exit 1
fi

if [ "${SLIDESHOW_PROG}" == "feh" ]; then
    SLIDESHOW_PARAMS=(${SLIDESHOW_PARAMS[@]} "--slideshow-delay ${SLIDESHOW_FEH_DELAY}" "--image-bg ${SLIDESHOW_FEH_BACKGROUND_COLOR}")
fi

if [ "${#SLIDESHOW_FORMATS[@]}" -gt "1" ]; then
    echo "From dir '${SLIDESHOW_STICK_DIR}' play formats: "

    for value in "${SLIDESHOW_FORMATS[@]}"; do
        CUR_FORMAT="${SLIDESHOW_STICK_DIR}/*.${value}"
        echo " ${CUR_FORMAT}"
        SLIDESHOW_FORMAT_WILDCARDS=(${SLIDESHOW_FORMAT_WILDCARDS[@]} ${CUR_FORMAT})
    done

else
    echo -n "From dir '${SLIDESHOW_STICK_DIR}' play file: ${SLIDESHOW_FORMATS[@]} "
    SLIDESHOW_FORMAT_WILDCARDS=(${SLIDESHOW_FORMATS[@]})
fi

echo "with application: '${SLIDESHOW_PROG}'"

if [ "$SLIDESHOW_WAIT" -eq "1" ]; then
    while [ ! -d "${SLIDESHOW_STICK_DIR}" ]; do
        echo "Waiting for stick to appear in: '${SLIDESHOW_STICK_DIR}'"
        sleep 1s
    done

    echo "Waiting for 5 seconds for composer stabilization"
    sleep 5s
fi

echo "${SLIDESHOW_PROG} ${SLIDESHOW_PARAMS[@]} ${SLIDESHOW_FORMAT_WILDCARDS[@]}"

"${SLIDESHOW_PROG}" "${SLIDESHOW_PARAMS[@]}" "${SLIDESHOW_FORMAT_WILDCARDS[@]}"
