#!/usr/bin/env bash

NAME=zork
DIR="$(cd "$(dirname "$0")" && pwd)"

# stop
screen -S $NAME -X quit

# pull
git pull

# start
screen -dmS $NAME "$DIR/start.sh"
