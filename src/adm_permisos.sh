#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do

    echo -e "${BLUE}===== ADMINISTRACION DE PERMISOS =====${NC}"
    echo -e "${GREEN}1. Consultar permisos de un archivo o directorio${NC}"
    echo -e "${GREEN}2. Consultar permisos de varios archivos o directorios${NC}"
    echo -e "${GREEN}3. Modificar permisos (formato numerico, ej. 755)${NC}"
    echo -e "${GREEN}4. Modificar permisos (formato simbolico, ej. u+x)${NC}"
    echo -e "${GREEN}5. Aplicar permisos de ejemplo (publico, privado, grupo, programa...)${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"

    read -p "Elige una opcion: " opcion

    if [ "$opcion" = "1" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            echo "Permisos (formato simbolico):"
            ls -ld "$ruta"
            echo "Permisos (formato numerico):"
            stat -c "%a  %n" "$ruta"
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "2" ]; then

        read -p "¿Cuantos archivos o directorios quieres consultar? " cantidad

        if [[ "$cantidad" =~ ^[1-9][0-9]*$ ]]; then

            for ((i=1; i<=cantidad; i++)); do
                read -p "Ruta numero $i: " ruta

                if [ -e "$ruta" ]; then
                    ls -ld "$ruta"
                    stat -c "Numerico: %a" "$ruta"
                else
                    echo "La ruta no existe"
                fi
            done

        else
            echo "Debes introducir un numero entero positivo."
        fi

    elif [ "$opcion" = "3" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            read -p "Permisos en formato numerico (3 cifras, ej. 755): " permisos

            if [[ "$permisos" =~ ^[0-7]{3}$ ]]; then
                sudo chmod "$permisos" "$ruta"
                echo "Permisos modificados:"
                ls -ld "$ruta"
            else
                echo "Formato incorrecto. Deben ser 3 cifras entre 0 y 7."
            fi
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "4" ]; then

        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then
            read -p "¿A quien? (u = propietario, g = grupo, o = otros, a = todos): " quien
            read -p "¿Que operacion? (+ añadir, - quitar, = establecer): " operacion
            read -p "¿Que permisos? (r, w, x o combinacion, ej. rx): " permisos

            if [ "$quien" != "u" ] && [ "$quien" != "g" ] && [ "$quien" != "o" ] && [ "$quien" != "a" ]; then
                echo "Opcion incorrecta: debe ser u, g, o o a"
            elif [ "$operacion" != "+" ] && [ "$operacion" != "-" ] && [ "$operacion" != "=" ]; then
                echo "Operacion incorrecta: debe ser +, - o ="
            elif sudo chmod "$quien$operacion$permisos" "$ruta"; then
                echo "Permisos modificados:"
                ls -ld "$ruta"
            else
                echo "Permisos incorrectos: usa r, w, x o una combinacion"
            fi
        else
            echo "La ruta no existe"
        fi

    elif [ "$opcion" = "5" ]; then

        echo "Archivos:"
        echo "  1. publico.txt   (todos leen, solo el propietario escribe) -> 644"
        echo "  2. privado.txt   (solo el propietario lee y escribe)       -> 600"
        echo "  3. grupo.txt     (propietario y grupo leen y escriben)     -> 660"
        echo "  4. programa.sh   (propietario rwx, grupo r-x)              -> 750"
        echo "Directorios:"
        echo "  5. publico       (todos acceden, solo el propietario modifica) -> 755"
        echo "  6. privado       (solo el propietario)                         -> 700"
        echo "  7. compartido    (propietario y grupo todo, otros nada)        -> 770"

        read -p "Elige el tipo de ejemplo: " tipo
        read -p "Ruta del archivo o directorio: " ruta

        if [ -e "$ruta" ]; then

            if [ "$tipo" = "1" ]; then
                permisos="644"
            elif [ "$tipo" = "2" ]; then
                permisos="600"
            elif [ "$tipo" = "3" ]; then
                permisos="660"
            elif [ "$tipo" = "4" ]; then
                permisos="750"
            elif [ "$tipo" = "5" ]; then
                permisos="755"
            elif [ "$tipo" = "6" ]; then
                permisos="700"
            elif [ "$tipo" = "7" ]; then
                permisos="770"
            else
                permisos=""
                echo "Tipo de ejemplo incorrecto"
            fi

            if [ -n "$permisos" ]; then
                sudo chmod "$permisos" "$ruta"
                echo "Permisos aplicados ($permisos):"
                ls -ld "$ruta"
            fi
        else
            echo "La ruta no existe"
        fi
    elif [ "$opcion" = "0" ]; then
        echo "Saliendo al menu principal..."
        break
    else
        echo "Opcion incorrecta"
    fi
done