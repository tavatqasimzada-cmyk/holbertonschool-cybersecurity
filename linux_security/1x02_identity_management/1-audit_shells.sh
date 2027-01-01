#!/bin/bash
awk -F: '$1!="root" && $3<1000 {print $1":"$7}' /etc/passwd | grep -E ':(/(sh|bash)|sh)$' | cut -d: -f1
