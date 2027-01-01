#!/bin/bash
awk -F: '$3 >= 1000 {print $1, $4}' /etc/passwd | while read -r username gid
do
    for group in disk docker shadow
    do
        if getent group "$group" | awk -F: -v user="$username" -v gid="$gid" '$3 == gid || $4 ~ ("(^|,)" user "(,|$)") {found=1} END {exit !found}'
        then
            echo "$username:$group"
        fi
    done
done
