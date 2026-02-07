#!/bin/bash
INTERFACE="$1"
PREFIX="${2:-NOT_SET}"
SUBNET="$3"
HOST="$4"
reprefix='^(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
re='^(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
trap 'echo "Ping exit (Ctrl-C)"; exit 1' 2

if [[ ! "$PREFIX" =~ $reprefix ]]; then
  echo "ОШИБКА: \$2 должен иметь вид {0..255}.{0..255}"
  exit 1
fi

if [[ -n "$SUBNET" ]] && [[ ! "$SUBNET" =~ $re ]]; then
	echo "ОШИБКА: \$3 должен быть числом от 0 до 255"
	exit 1
fi

if [[ -n "$HOST" ]] && [[ ! "$HOST" =~ $re ]]; then
	echo "ОШИБКА: \$4 должен быть числом от 0 до 255"
	exit 1
fi


if [ "$(id -u)" != "0" ]; then
	echo "Этот скрипт должен быть запущен от имени root"
	exit 1
fi

[[ "$PREFIX" = "NOT_SET" ]] && { echo "\$PREFIX must be passed as first positional argument"; exit 1; }
if [[ -z "$INTERFACE" ]]; then
	echo "\$INTERFACE must be passed as second positional argument"
	exit 1
fi

ipsearch(){
	echo "[*] IP : ${PREFIX}.${SUBNET}.${HOST}"
	arping -c 3 -i "$INTERFACE" "${PREFIX}.${SUBNET}.${HOST}" 2> /dev/null

}
host(){
	if  [[ -z "$HOST" ]]; then
		for HOST in {1..255}
		do
			ipsearch
		done
	else
		ipsearch
	fi
}

if [[ -z "$SUBNET" ]]; then
	for SUBNET in {1..255}
	do
		host
	done
else
	host
fi

