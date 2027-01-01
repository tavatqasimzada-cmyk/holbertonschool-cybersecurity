#!/bin/bash

while IFS=: read -r username password uid gid gecos home shell
do
    if [ "$uid" -ge 1000 ]; then
        for group in disk docker shadow
        do
            if getent group "$group" | awk -F: -v user="$username" '
            {
                n = split($4, members, ",")
                for (i = 1; i <= n; i++)
                    if (members[i] == user)
                        found = 1
            }
            END { exit !found }
            '
            then
                echo "$username:$group"
            fi
        done
    fi
done < /etc/passwd
