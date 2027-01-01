#!/bin/bash
awk -F: '$3 >= 1000 {print $1, $4}' /etc/passwd | while read -r username gid
do
    for group in disk docker shadow
    do
        if id -nG "$username" | tr ' ' '\n' | grep -qx "$group"
        then
            echo "$username:$group"
        fi
    done
done
