#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do

    echo -e "${BLUE}===== ADMINISTRACION DE PROPIETARIOS =====${NC}"
    echo -e "${GREEN}1. Consultar propietario y grupo de un archivo o directorio${NC}"
    echo -e "${GREEN}2. Cambiar usuario propietario${NC}"
    echo -e "${GREEN}3. Cambiar grupo propietario${NC}"
    echo -e "${GREEN}4. Cambiar usuario y grupo propietarios${NC}"
    echo -e "${GREEN}5. Cambiar usuario y grupo propietarios de varios archivos${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"
    read -p "Elige una opcion: " opcion

    if [ "$opcion" = "1" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            ls -ld "$ruta"
            stat -c "Propietario: %U   Grupo: %G" "$ruta"
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "2" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            read -p "Nuevo usuario propietario: " usuario

            if id "$usuario" &>/dev/null; then
                read -p "¿Seguro que quieres cambiar el propietario? (s/n): " respuesta

                if [ "$respuesta" = "s" ]; then
                    sudo chown "$usuario" "$ruta"
                    ls -ld "$ruta"
                else
                    echo "Operacion cancelada"
                fi
            else
                echo "El usuario no existe"
            fi
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "3" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            read -p "Nuevo grupo propietario: " grupo

            if getent group "$grupo" > /dev/null; then
                read -p "¿Seguro que quieres cambiar el grupo? (s/n): " respuesta

                if [ "$respuesta" = "s" ]; then
                    sudo chgrp "$grupo" "$ruta"
                    ls -ld "$ruta"
                else
                    echo "Operacion cancelada"
                fi
            else
                echo "El grupo no existe"
            fi
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "4" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            read -p "Nuevo usuario propietario: " usuario
            read -p "Nuevo grupo propietario: " grupo

            if ! id "$usuario" &>/dev/null; then
                echo "El usuario no existe"
            elif ! getent group "$grupo" > /dev/null; then
                echo "El grupo no existe"
            else
                read -p "¿Seguro que quieres cambiar usuario y grupo? (s/n): " respuesta

                if [ "$respuesta" = "s" ]; then
                    sudo chown "$usuario":"$grupo" "$ruta"
                    ls -ld "$ruta"
                else
                    echo "Operacion cancelada"
                fi
            fi
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "5" ]; then

        read -p "¿Cuantos archivos quieres modificar? " cantidad

        if [[ "$cantidad" =~ ^[1-9][0-9]*$ ]]; then
            read -p "Nuevo usuario propietario: " usuario
            read -p "Nuevo grupo propietario: " grupo

            if ! id "$usuario" &>/dev/null; then
                echo "El usuario no existe"
            elif ! getent group "$grupo" > /dev/null; then
                echo "El grupo no existe"
            else
                read -p "¿Aplicar $usuario:$grupo a $cantidad archivos? (s/n): " respuesta

                if [ "$respuesta" = "s" ]; then

                    for ((i=1; i<=cantidad; i++)); do
                        read -p "Ruta numero $i: " ruta

                        if [ -e "$ruta" ]; then
                            sudo chown "$usuario":"$grupo" "$ruta"
                            ls -ld "$ruta"
                        else
                            echo "La ruta no existe"
                        fi
                    done

                else
                    echo "Operacion cancelada"
                fi
            fi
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