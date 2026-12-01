#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do

    echo -e "${BLUE}===== ADMINISTRACION DE USUARIOS Y GRUPOS =====${NC}"
    echo -e "${GREEN}1. Crear un usuario${NC}"
    echo -e "${GREEN}2. Eliminar un usuario${NC}"
    echo -e "${GREEN}3. Crear un grupo${NC}"
    echo -e "${GREEN}4. Añadir usuario a un grupo${NC}"
    echo -e "${GREEN}5. Eliminar usuario de un grupo${NC}"
    echo -e "${YELLOW}6. Consultar usuario${NC}"
    echo -e "${YELLOW}7. Listar usuarios y grupos${NC}"
    echo -e "${YELLOW}8. Crear multiples usuarios${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"

    read -p "Elige una opcion: " opcion

    if [ "$opcion" = "1" ]; then

        read -p "Nombre del usuario: " usuario
        sudo adduser "$usuario"

    elif [ "$opcion" = "2" ]; then

        read -p "Nombre del usuario: " usuario
        read -p "¿Eliminar tambien su carpeta personal? (s/n): " respuesta

        if [ "$respuesta" = "s" ]; then
            sudo deluser --remove-home "$usuario"

        elif [ "$respuesta" = "n" ]; then
            sudo deluser "$usuario"

        else
            echo "Opcion incorrecta"
        fi

    elif [ "$opcion" = "3" ]; then

        read -p "Nombre del grupo: " grupo
        sudo groupadd "$grupo"

    elif [ "$opcion" = "4" ]; then

        read -p "Nombre del usuario: " usuario
        read -p "Nombre del grupo: " grupo
        sudo usermod -aG "$grupo" "$usuario"

    elif [ "$opcion" = "5" ]; then

        read -p "Nombre del usuario: " usuario
        read -p "Nombre del grupo: " grupo
        sudo gpasswd -d "$usuario" "$grupo"

    elif [ "$opcion" = "6" ]; then

        read -p "Nombre del usuario: " usuario
        id "$usuario"

    elif [ "$opcion" = "7" ]; then

        echo -e "${BLUE}===== USUARIOS =====${NC}"
        cat /etc/passwd

        echo -e "${BLUE}===== GRUPOS =====${NC}"
        cat /etc/group

    elif [ "$opcion" = "8" ]; then

        read -p "¿Cuantos usuarios quieres crear? " cantidad

        if [[ "$cantidad" =~ ^[1-9][0-9]*$ ]]; then

            for ((i=1; i<=cantidad; i++)); do
                echo "Creando usuario numero $i"
                read -p "Nombre del usuario: " usuario
                sudo adduser "$usuario"
            done

        else
            echo "Debes introducir un numero entero positivo."
        fi
    elif [ "$opcion" = "0" ]; then
        echo "Saliendo al menu principal..."
        break
    else
        echo "Opcion incorrecta"

    fi
done