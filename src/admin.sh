#!/bin/bash

# verificar si el script se está ejecutando como root
if [ "$EUID" -ne 0 ]; then
    echo "Por favor, ejecute este script como root."
    exit 1
fi  
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do
    
    echo -e "${GREEN}=== Administración de Sistemas ===${NC}"
    echo -e "${BLUE}1. Administración de red${NC}"
    echo -e "${BLUE}2. Administración de firewall${NC}"
    echo -e "${BLUE}3. Administración de contraseñas${NC}"
    echo -e "${GREEN}4. Administración de usuarios y grupos${NC}"
    echo -e "${GREEN}5. Administración de permisos${NC}"
    echo -e "${GREEN}6. Administración de propietarios${NC}"
    echo -e "${YELLOW}7. Administración de DNS local (dnsmasq)${NC}"
    echo -e "${YELLOW}8. Salir${NC}"
    read -p "Seleccione una opción: " opcion

    if [ "$opcion" -eq 1 ]; then
        ./adm_network.sh
    elif [ "$opcion" -eq 2 ]; then
        ./adm_firewall.sh
    elif [ "$opcion" -eq 3 ]; then
        ./adm_passwd.sh
    elif [ "$opcion" -eq 4 ]; then
        ./adm_users_group.sh
    elif [ "$opcion" -eq 5 ]; then
        ./adm_permisos.sh
    elif [ "$opcion" -eq 6 ]; then
        ./adm_propietarios.sh
    elif [ "$opcion" -eq 7 ]; then
        ./adm_dnsmasq.sh
    elif [ "$opcion" -eq 8 ]; then
        echo -e "${YELLOW}Saliendo...${NC}"
        exit 0
    else
        echo -e "${RED}Opción inválida. Vuelva a intentarlo.${NC}"
    fi
done