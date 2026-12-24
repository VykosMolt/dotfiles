#!/bin/bash
# 23 XII 2026 20:15, one line per minute
r=(I II III IV V VI VII VIII IX X XI XII)
while :; do
    printf -v m '%(%-m)T'
    printf "%(%d)T ${r[m-1]} %(%Y %H:%M)T\n" || exit
    sleep $((60 - EPOCHSECONDS % 60))
done
