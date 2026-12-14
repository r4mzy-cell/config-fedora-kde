#!/bin/bash
kitty \
  -o background_opacity=0 \
  -o hide_window_decorations=yes \
  -o remember_window_size=no \
  -o initial_window_width=110c \
  -o initial_window_height=38c \
  -e bash --norc -c 'fastfetch; read -r -d "" _ </dev/tty'
