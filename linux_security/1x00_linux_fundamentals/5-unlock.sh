#!/bin/bash
chattr -i "$1" 2>/dev/null || true
rm -f "$1"
