
#!/bin/bash

# GeoFind v0.2
# Kali Linux Edition

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$BASE_DIR" || exit 1

PHP_PID=""
CF_PID=""

GREEN='\033[1;92m'
YELLOW='\033[1;93m'
RED='\033[1;31m'
RESET='\033[0m'

stop() {
    echo
    echo -e "${YELLOW}[!] Stopping GeoFind...${RESET}"

    [[ -n "$PHP_PID" ]] && kill "$PHP_PID" 2>/dev/null
    [[ -n "$CF_PID" ]] && kill "$CF_PID" 2>/dev/null

    exit 0
}

trap stop INT TERM

banner() {
    clear
    echo -e "${GREEN}"
    echo '   ██████╗ ███████╗ ██████╗'
    echo '  ██╔════╝ ██╔════╝██╔═══██╗'
    echo '  ██║  ███╗█████╗  ██║   ██║'
    echo '  ██║   ██║██╔══╝  ██║   ██║'
    echo '  ╚██████╔╝███████╗╚██████╔╝'
    echo '   ╚═════╝ ╚══════╝ ╚═════╝'
    echo -e "${RESET}"
    echo -e "${YELLOW}       GeoFind Ver 0.2${RESET}"
    echo -e "${GREEN}       Kali Linux Edition${RESET}"
    echo "-----------------------------------------"
    echo " Educational Location Sharing Tool"
    echo "-----------------------------------------"
}

dependencies() {
    for cmd in php curl; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo -e "${RED}[!] Missing dependency: $cmd${RESET}"
            exit 1
        fi
    done
}

start_php() {
    mkdir -p data

    echo -e "${GREEN}[+] Starting PHP server...${RESET}"

    php -S 127.0.0.1:3333 server.php &
    PHP_PID=$!

    sleep 2

    if ! kill -0 "$PHP_PID" 2>/dev/null; then
        echo -e "${RED}[!] PHP server failed.${RESET}"
        exit 1
    fi
}

local_server() {
    start_php

    echo
    echo -e "${GREEN}[+] GeoFind is running${RESET}"
    echo "URL: http://127.0.0.1:3333"
    echo
    wait "$PHP_PID"
}

cf_server() {
    if ! command -v cloudflared >/dev/null 2>&1; then
        echo -e "${RED}[!] Install cloudflared first.${RESET}"
        echo "See: https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/"
        return 1
    fi

    start_php

    echo -e "${GREEN}[+] Starting Cloudflare Tunnel...${RESET}"

    cloudflared tunnel --url http://127.0.0.1:3333 &
    CF_PID=$!

    echo
    echo "Open the HTTPS URL displayed by cloudflared."
    echo "Location sharing requires explicit permission."
    echo

    wait "$CF_PID"
}

main() {
    banner
    dependencies

    echo "1. Localhost server"
    echo "2. Cloudflare HTTPS tunnel"
    echo "3. Exit"
    echo

    read -r -p "Select option: " option

    case "$option" in
        1) local_server ;;
        2) cf_server ;;
        3) exit 0 ;;
        *) echo -e "${RED}Invalid option${RESET}" ;;
    esac
}

main
