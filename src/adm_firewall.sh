#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset) 

while true; do
    echo -e "${BLUE}=== Administracion de Firewall ===${NC}"
    echo -e "${GREEN}1. Consultar estado del firewall${NC}"
    echo -e "${GREEN}2. Activar firewall${NC}"
    echo -e "${GREEN}3. Desactivar firewall${NC}"
    echo -e "${GREEN}4. Configurar politicas predeterminadas${NC}"
    echo -e "${GREEN}5. Permitir un puerto tcp/udp${NC}"
    echo -e "${GREEN}6. Bloquear un puerto tcp/udp${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"

    read -p "Seleccione una opcion: " opcion

    
        if [ "$opcion" -eq 1 ]; then
            sudo ufw status verbose
        elif [ "$opcion" -eq 2 ]; then
            sudo ufw enable
        elif [ "$opcion" -eq 3 ]; then
            sudo ufw disable
        elif [ "$opcion" -eq 4 ]; then
            echo ""
            echo "Configurando politicas predeterminadas"
            echo "1. Permitir todo el trafico entrante"
            echo "2. Denegar todo el trafico entrante"
            echo "3. Permitir todo el trafico saliente"
            echo "4. Denegar todo el trafico saliente"
            echo ""

            read -p "Ingrese la politica predeterminada (1/2/3/4): " politica
            
            if [ "$politica" == 1 ]; then
                sudo ufw default allow incoming
            elif [ "$politica" == 2 ]; then
                sudo ufw default deny incoming
            elif [ "$politica" == 3 ]; then
                sudo ufw default allow outgoing
            elif [ "$politica" == 4 ]; then
                sudo ufw default deny outgoing
            else
                echo "Opcion invalida. Intente nuevamente."
            fi
        elif [ "$opcion" -eq 5 ]; then
            read -p "Ingrese el puerto a permitir: " puerto
            read -p "Ingrese el protocolo (tcp/udp): " protocolo
            sudo ufw allow $puerto/$protocolo
        elif [ "$opcion" -eq 6 ]; then
            read -p "Ingrese el puerto a bloquear: " puerto
            read -p "Ingrese el protocolo (tcp/udp): " protocolo
            sudo ufw deny $puerto/$protocolo
        elif [ "$opcion" -eq 0 ]; then
            echo "Saliendo al menu principal..."
            break
        else
            echo "Opcion invalida. Intente nuevamente."
        fi
done