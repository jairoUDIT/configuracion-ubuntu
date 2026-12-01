#!/bin/bash

# create CRUD and expiration functionality for user password management using openssl
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do

    echo -e "${BLUE}==== Gestor de contraseñas ====${NC}"
    echo -e "${GREEN}1. Generar una contraseña segura${NC}"
    echo -e "${GREEN}2. Generar varias contraseñas seguras${NC}"
    echo -e "${GREEN}3. Cambiar contraseña de usuario${NC}"
    echo -e "${GREEN}4. Consultar estado de la contraseña de usuario${NC}"
    echo -e "${GREEN}5. Bloquear o desbloquear usuario${NC}"
    echo -e "${GREEN}6. Consultar politica de caducidad de contraseñas${NC}"
    echo -e "${GREEN}7. Configurar politica de caducidad de contraseñas${NC}"
    echo -e "${GREEN}8. Obligar cambio de contraseña en el próximo inicio de sesión${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"

    read -p "Seleccione una opción: " opcion

    case $opcion in
        1)
            read -p "Ingrese la longitud de la contraseña: " longitud
            read -p "Ingrese 1. base64 o 2. hexadecimal: " formato
            if [ "$formato" == "1" ]; then
                openssl rand -base64 $longitud
            elif [ "$formato" == "2" ]; then
                openssl rand -hex $longitud
            else
                echo "Formato inválido."
            fi
            ;;
        2)
            read -p "Ingrese la cantidad de contraseñas a generar: " cantidad
            read -p "Ingrese la longitud de las contraseñas: " longitud
            read -p "Ingrese 1. base64 o 2. hexadecimal: " formato
            for ((i=1; i<=cantidad; i++)); do
                if [ "$formato" == "1" ]; then
                    contrasena=$(openssl rand -base64 $longitud)
                    echo "Contraseña $i: $contrasena"
                elif [ "$formato" == "2" ]; then
                    contrasena=$(openssl rand -hex $longitud)
                    echo "Contraseña $i: $contrasena"
                else
                    echo "Formato inválido."
                    break
                fi
            done
            ;;
        3)
            read -p "Ingrese el nombre del usuario: " usuario
            passwd $usuario
            ;;
        4)
            read -p "Ingrese el nombre del usuario: " usuario
            chage -l $usuario
            ;;
        5)
            read -p "Ingrese el nombre del usuario: " usuario
            read -p "¿Desea bloquear (b) o desbloquear (d) al usuario? [b/d]: " accion
            if [ "$accion" == "b" ]; then
                usermod -L $usuario
                echo "Usuario $usuario bloqueado."
            elif [ "$accion" == "d" ]; then
                usermod -U $usuario
                echo "Usuario $usuario desbloqueado."
            else
                echo "Opción inválida."
            fi
            ;;
        6)
            read -p "Ingrese el nombre del usuario: " usuario
            chage -l $usuario
            ;;
        7)
            read -p "Ingrese el nombre del usuario: " usuario
            read -p "Ingrese el número de días antes de que la contraseña caduque: " dias
            chage -M $dias $usuario
            echo "Política de caducidad de contraseña configurada para el usuario $usuario."
            ;;
        8)
            read -p "Ingrese el nombre del usuario: " usuario
            chage -d 0 $usuario
            echo "El usuario $usuario deberá cambiar su contraseña en el próximo inicio de sesión."
            ;;
        9)
            echo "Saliendo del gestor de contraseñas."
            exit 0
            ;;
        0)
            echo "Saliendo al menu principal..."
            break
            ;;
        *)
            echo "Opción inválida."
            ;;
    esac
done