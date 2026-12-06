#!/usr/bin/env fish
# host/pc_connect_helpers.fish
# Source this file in your fish shell to get handy helpers for the phone.

function phone_ssh --description "Forward Termux SSH port and connect"
    set -l port (test -n "$argv[1]"; and echo $argv[1]; or echo 8022)
    set -l user (test -n "$argv[2]"; and echo $argv[2]; or echo u0_a195)
    adb forward tcp:$port tcp:$port
    ssh -o StrictHostKeyChecking=no -p $port "$user@127.0.0.1"
end

function phone_view --description "Launch scrcpy for the connected phone"
    scrcpy --stay-awake
end
