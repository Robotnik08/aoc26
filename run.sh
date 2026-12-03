#!/usr/bin/env bash

set -e

DEBUG=0

if [[ "$1" == "-d" || "$1" == "--debug" ]]; then
    DEBUG=1
    shift
fi

if [ $# -ne 1 ]; then
    echo "Usage: $0 [-d|--debug] <file.asm>"
    exit 1
fi

ASM_FILE="$1"
BASE="${ASM_FILE%.asm}"
OBJ_FILE="${BASE}.o"
EXEC_FILE="${BASE}"

if [ ! -f "$ASM_FILE" ]; then
    echo "Error: File '$ASM_FILE' not found."
    exit 1
fi

echo "[+] Assembling $ASM_FILE..."
nasm -f elf64 -g -F dwarf "$ASM_FILE" -o "$OBJ_FILE"

echo "[+] Linking with libc..."
gcc -no-pie "$OBJ_FILE" -o "$EXEC_FILE"

if [[ "$DEBUG" -eq 1 ]]; then
    echo "[+] Starting GDB..."
    exec gdb -tui "./$EXEC_FILE"
fi

echo "[+] Running $EXEC_FILE..."
echo "-------------------------"

set +e
"./$EXEC_FILE"
EXIT_CODE=$?
set -e

echo "-------------------------"
echo "[+] Program exited with code: $EXIT_CODE"

exit "$EXIT_CODE"