# Raspberry Pi slide show script

This repository contains a script which is intended to make slideshows from images or play audio or video files in loop. It can utilize several applications which are:

- [https://feh.finalrewind.org/](*feh*) supports images
- [https://mpv.io/](*mpv*) supports audio and video. It's not as efficient with video on Raspberry Pi as VLC but uses less resources if only audio is played
- [https://www.videolan.org/](*vlc*) supports audio and video

This script does not have a GUI and it's intended to autostart at the boot of Raspberry Pi LabWC GUI. The user needs to know basics of CLI to use this script!

## Getting the Script
One can download the application from the releases page or clone with `git`. If one wants to clone the repository, it can be done as follows (this has to be done in command line a.k.a CLI):
```
apt update
apt install git
git clone https://github.com/illuusio/raspi-slideshow
```

or

Download it from the releases page, unpack and carry on.

## Starting the Script
For using the script you need to know where your audio, image or video files are located and provide that info to the script. For example, USB sticks are mounted under `/media/[username]/`-directory in Raspberry Pi. The script lives in `bin/raspi-slideshow.sh`. One can test it with:
```
bin/raspi-slideshow.sh -s /media/[username]/[stick-name]
```
This launches vlc from the location `/media/[username]/[stick-name]` where `[username]` is your login username which is created at the beginning of installation and `/media/[username]/[stick-name]` is the directory where media files are located.

## Autostart Script at Boot
There is an example of how to autostart the script at `.config/labwc/autostart`. As said, it's just an example and it needs to be updated with the correct directory and wanted options. Also, the script installation location should be updated. If the script is copied under `/usr/bin`-directory then it's globally findable without a location otherwise one needs to update the correct location.

## Parameters

| Parm | Sub-paramter          | Description                                                                             |
|:----:|:---------------------:|-----------------------------------------------------------------------------------------|
| -s   | stick mount directory | In Raspi, USB sticks are automounted under `/media/${USER}/[stick-name]`.               |
| -o   | file location         | Play only this file                                                                     |
| -a   |                       | Play audio formats [wav, flac, mp3, mpa, ogg and opus] (with feh this will fail)        |
| -i   |                       | Show image formats [jpg, png and gif]                                                   |
| -v   |                       | Play video formats [avi, mp4, and mpg] (with feh this will fail). This is default       |
| -M   |                       | play with mpv                                                                           |
| -F   |                       | play with feh                                                                           |
| -V   |                       | play with vlc                                                                           |
| -c   | color                 | Feh slideshow image background. Default: black (This does not work with 'vlc' or 'mpv') |
| -d   | seconds               | Feh slideshow delay in seconds. Default: 5 (This does not work with 'vlc' or 'mpv')     |
| -n   |                       | Do not wait for stick to appear or composer to settle down                              |
