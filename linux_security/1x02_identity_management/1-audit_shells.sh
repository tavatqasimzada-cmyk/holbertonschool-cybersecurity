#!/bin/bash
awk -F: '$1!="root" && $3<1000 && $7~/\/(sh|bash)$/{print $1}' /etc/passwd
# $7~/(?:(sh|bash)$|sh$)
