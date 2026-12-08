#!/bin/bash

HDD="/media/hdd"
PREFIX="/usr/local/e2/bin"
# Ubuntu does not use this file if it was created by you.
FI="/etc/network/interfaces"
LIBS=${exec_prefix}/lib/libopen.so.0.0.0

USER_ID=1000
USER_NAME=$(id -un $USER_ID)
RUNTIME_DIR="/run/user/$USER_ID"

# Фоновый «будильник»: ждёт 5 секунд (пока пойдёт картинка) и 1 раз будит звук
(
  sleep 5
  sudo -u "$USER_NAME" \
    XDG_RUNTIME_DIR="$RUNTIME_DIR" \
    DBUS_SESSION_BUS_ADDRESS="unix:path=$RUNTIME_DIR/bus" \
    bash -c '
      pactl set-sink-mute @DEFAULT_SINK@ 0
      pactl set-sink-volume @DEFAULT_SINK@ -1%
      paplay /usr/share/sounds/freedesktop/stereo/audio-volume-change.oga 2>/dev/null
      pactl set-sink-volume @DEFAULT_SINK@ +1%
    '
) &

# Запускаем OpenPLi-PC в её родном окружении (без проброса переменных!)
nice -n -10 $PREFIX/enigma2 > /tmp/BootLogEnigma2 2>&1

# enigma main loop
	# e2pc exit codes:
	#
	#  1 - poweroff
	#  2 - reboot
	#  3 - quit e2pc
	#
	# >128 signal

	ret=$?
	case $ret in
		1)
			rm -f $FI
			/sbin/poweroff
			;;
		2)
			rm -f $FI
			/sbin/reboot
			;;
		3)
			rm -f $FI
			;;
		*)
			;;
	esac

# Case crash - restart once.
if [ -f "$(find $HDD/ -name "enigma2_crash_*.log")" ]; then
	mv -f $HDD/enigma2_crash_*.log /tmp # Part of restart mechanism. See log in /tmp.
	sleep 5
	$PREFIX/enigma2 # Loopback.
fi
