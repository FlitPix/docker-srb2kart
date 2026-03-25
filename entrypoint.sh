#!/bin/bash
cd /home/srb2kart || exit

ADDONS=$(find /home/srb2kart/.srb2kart/addons -type f,l | sort)

./srb2kart -dedicated -home /home/srb2kart -warp $KART_MAP -password $KART_ADMIN_PASS -file bonuschars.kart $ADDONS
