#!/usr/bin/env bash
set -eu

sink=@DEFAULT_AUDIO_SINK@

volume() {
    local value
    value=$(LC_ALL=C wpctl get-volume "$1") || { echo "—"; return; }
    if [[ $value == *MUTED* ]]; then
        echo "Muted"
    else
        LC_ALL=C awk '{printf "%.0f%%", $2*100}' <<< "$value"
    fi
}

audio() {
    local device=$sink title=Volume level filled bar=""
    case $1 in
        up) wpctl set-volume "$device" 0.1+ --limit 1 ;;
        down) wpctl set-volume "$device" 0.1- ;;
        mute) wpctl set-mute "$device" toggle ;;
        mic)
            device=@DEFAULT_AUDIO_SOURCE@
            title=Microphone
            wpctl set-mute "$device" toggle ;;
    esac
    level=$(volume "$device")
    if [[ $level == *% ]]; then
        filled=$(( (${level%?} + 2) / 5 ))
        for ((i=0; i<20; i++)); do
            if ((i < filled)); then bar+=█; else bar+=░; fi
        done
        level="$bar $level"
    fi
    notify-send -a Niri -c desktop.audio -h string:x-canonical-private-synchronous:audio "$title" "$level"
}

cpu_sample() {
    awk 'NR==1 { printf "%.0f %.0f\n",$2+$3+$4+$5+$6+$7+$8+$9,$5+$6; exit }' /proc/stat
}

info() {
    local total idle next rest delta cpu ram disk seconds body
    read -r total idle < <(cpu_sample)
    sleep 0.2
    read -r next rest < <(cpu_sample)
    delta=$((next-total))
    cpu=$((delta > 0 ? 100*(delta-rest+idle)/delta : 0))
    ram=$(awk '/^MemTotal:/ {t=$2} /^MemAvailable:/ {printf "%.1f / %.1f GiB",(t-$2)/1048576,t/1048576}' /proc/meminfo)
    disk=$(df -P / | awk 'NR==2 {print $5}')
    read -r seconds _ < /proc/uptime
    seconds=${seconds%.*}
    printf -v body 'CPU     %s%%\nRAM     %s\nDisk    %s\nAudio   %s\nUptime  %dh %02dm' \
        "$cpu" "$ram" "$disk" "$(volume "$sink")" "$((seconds/3600))" "$((seconds/60%60))"
    notify-send -a Niri -c desktop.info -h string:x-canonical-private-synchronous:info \
        "$(LC_ALL=C date '+%a %d %b  %H:%M')" "$body"
}

projects() {
    local dir index label
    local -a dirs=() labels=()
    if [[ -d $HOME/dotfiles ]]; then
        dirs+=("$HOME/dotfiles")
        labels+=(dotfiles)
    fi
    if [[ -d $HOME/Projects ]]; then
        while IFS= read -r -d '' dir; do
            dirs+=("$dir")
            label=${dir#"$HOME/Projects/"}
            if [[ -f $dir/go.mod ]]; then label+="  [Go]"; fi
            labels+=("$label")
        done < <(find "$HOME/Projects" -mindepth 1 -maxdepth 5 \
            \( -name .git -o -name go.mod \) -printf '%h\0' -prune -o \
            \( -name '.*' -o -name node_modules -o -name vendor \) -prune | sort -zu)
    fi
    ((${#dirs[@]})) || { notify-send Projects "No projects found"; return; }
    index=$(printf '%s\0' "${labels[@]}" | fuzzel --dmenu0 --only-match --index -p 'Project > ') || return 0
    [[ $index =~ ^[0-9]+$ ]] && ((index < ${#dirs[@]})) || return 0
    cd -- "${dirs[index]}"
    exec kitty --session "$HOME/.config/kitty/sessions/project.conf"
}

power() {
    local choice confirm
    choice=$(printf '%s\n' Suspend 'Log out' Restart 'Shut down' |
        fuzzel --dmenu --only-match -p 'Power > ') || return 0
    case $choice in
        Suspend|'Log out'|Restart|'Shut down')
            confirm=$(printf 'Cancel\nConfirm\n' | fuzzel --dmenu --only-match -p "$choice? ") || return 0
            [[ $confirm == Confirm ]] || return 0 ;;
        *) return 0 ;;
    esac
    case $choice in
        Suspend) loginctl suspend ;;
        'Log out') niri msg action quit --skip-confirmation ;;
        Restart) loginctl reboot ;;
        'Shut down') loginctl poweroff ;;
    esac
}

case ${1:-} in
    up|down|mute|mic) audio "$1" ;;
    info) info ;;
    projects) projects ;;
    power) power ;;
    mode)
        makoctl mode -t do-not-disturb
        state=Off
        if makoctl mode | grep -qx do-not-disturb; then state=On; fi
        notify-send -a Niri -c desktop.mode -h string:x-canonical-private-synchronous:mode "Do Not Disturb" "$state" ;;
    *) exit 2 ;;
esac
