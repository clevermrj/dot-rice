#!/usr/bin/env bash
mem_icon=$'\uf2db'; cal_icon=$'\uf073'; bat_icon=$'\uf240'; bolt_icon=$'\uf0e7'
# ^u^ = underline the following text in the same color (custom dwm patch); ^d^ ends it
yellow='^c#e0af68^^u^'; red='^c#f7768e^^u^'; green='^c#9ece6a^^u^'; reset='^d^'

human() {  # kB -> 867M or 2.1G
    local kb=$1
    if (( kb >= 1048576 )); then
        local t=$(( kb * 10 / 1048576 ))
        (( t >= 100 )) && printf '%dG' $(( t / 10 )) || printf '%d.%dG' $(( t / 10 )) $(( t % 10 ))
    else
        printf '%dM' $(( kb / 1024 ))
    fi
}

last=""
while true; do
    total=0; avail=0
    while read -r k v _; do
        case $k in
            MemTotal:)     total=$v ;;
            MemAvailable:) avail=$v ;;
        esac
    done < /proc/meminfo
    ram="$(human $(( total - avail )))/$(human "$total")"

    printf -v when '%(%b %d (%a) %I:%M%p)T' -1

    bat=""; state=""
    for b in /sys/class/power_supply/BAT*; do
        [ -r "$b/capacity" ] || continue
        read -r bat < "$b/capacity"
        read -r state < "$b/status"
        break
    done

    out="$yellow$mem_icon $ram$reset | $red$cal_icon $when$reset"
    if [ -n "$bat" ]; then
        out="$out | $green$bat_icon $bat%"
        [ "$state" = "Charging" ] && out="$out $bolt_icon"
        out="$out$reset"
    fi

    # Only redraw the bar when something actually changed
    if [ "$out" != "$last" ]; then
        xsetroot -name "$out"
        last=$out
    fi

    sleep 1
done
