#!/bin/bash

read -p "¿Estás seguro? (escribe 'SI' para confirmar): " CONFIRM

if [ "$CONFIRM" != "SI" ]; then
    exit 0
fi

# Limpiar CA
if [ -d ../ca ]; then
    rm -rf ../ca/*
fi

# Limpiar servidor
if [ -d ../server ]; then
    rm -rf ../server/*
fi
