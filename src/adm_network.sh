#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

while true; do

    echo -e "${BLUE}=== Administración de red ===${NC}"
    echo -e "${GREEN}1. Consultar interfaces de red, ipv4, mascara y puerta de enlace.${NC}"
    echo -e "${GREEN}2. Gestionar IP: agregar, eliminar una segunda ipv4 de la misma subred.${NC}"
    echo -e "${GREEN}3. Hacer ping a localhost, a la puerta de enlace y a un host externo.${NC}"
    echo -e "${GREEN}4. Asociar una IP al nombre servidor-empresa y comprobar su resolucion.${NC}"
    echo -e "${GREEN}5. Identificar los servidores DNS y comprobar su resolucion.${NC}"
    echo -e "${GREEN}6. Configurar ipv4, mascara, puerta de enlace y DNS mediante nmcli${NC}"
    echo -e "${GREEN}7. Restaurar la configuracion de red a su estado original DHCP y verificar que se ha restaurado correctamente.${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"
    read -p "Seleccione una opción: " opcion


    if [ "$opcion" -eq 1 ]; then
        echo "Consultando interfaces de red, ipv4, mascara y puerta de enlace..."
        ip addr show
        ip route show
    elif [ "$opcion" -eq 2 ]; then
        echo "Gestionando IP: "
        echo "1. Agregar, 2. Eliminar"
        read -p "Seleccione una opción: " opcion_ip
        if [ "$opcion_ip" -eq 1 ]; then
            read -p "Ingrese la interfaz de red (ejemplo: eth0): " interfaz
            read -p "Ingrese la nueva IP (ejemplo: 192.168.1.100): " nueva_ip
            read -p "Ingrese la máscara de subred (ejemplo: 24): " mascara
            sudo ip addr add $nueva_ip/$mascara dev $interfaz
        elif [ "$opcion_ip" -eq 2 ]; then
            read -p "Ingrese la interfaz de red (ejemplo: eth0): " interfaz
            read -p "Ingrese la IP a eliminar (ejemplo: 192.168.1.100): " ip_a_eliminar
            sudo ip addr del $ip_a_eliminar dev $interfaz
        else
            echo "Opción inválida. Intente nuevamente."
        fi
    elif [ "$opcion" -eq 3 ]; then
        echo "Haciendo ping a localhost, a la puerta de enlace y a un host externo..."
        ping -c 4 localhost
        ping -c 4 $(ip route | grep default | awk '{print $3}')
        ping -c 4 google.com
    elif [ "$opcion" -eq 4 ]; then
        read -p "Ingrese la IP a asociar al nombre servidor-empresa: " ip_servidor
        echo "$ip_servidor servidor-empresa" | sudo tee -a /etc/hosts
        ping -c 4 servidor-empresa
    elif [ "$opcion" -eq 5 ]; then
        echo "Identificando los servidores DNS y comprobando su resolucion..."
        cat /etc/resolv.conf
        nslookup google.com
    elif [ "$opcion" -eq 6 ]; then
        read -p "Ingrese la interfaz de red (ejemplo: eth0): " interfaz
        read -p "Ingrese la nueva IP (ejemplo: 192.168.1.100): " nueva_ip
        read -p "Ingrese la máscara de subred (ejemplo: 24): " mascara
        read -p "Ingrese la puerta de enlace (ejemplo: 192.168.1.1): " puerta_enlace
        read -p "Ingrese los servidores DNS separados por espacio (ejemplo: 8.8.8.8 8.8.4.4): " dns_servers
        sudo nmcli con mod $interfaz ipv4.addresses $nueva_ip/$mascara
        sudo nmcli con mod $interfaz ipv4.gateway $puerta_enlace
        sudo nmcli con mod $interfaz ipv4.dns "$dns_servers"
        sudo nmcli con mod $interfaz ipv4.method manual
        sudo nmcli con up $interfaz
    elif [ "$opcion" -eq 7 ]; then
        echo "Restaurando la configuración de red a su estado original DHCP..."
        read -p "Ingrese la interfaz de red (ejemplo: eth0): " interfaz
        sudo nmcli con mod $interfaz ipv4.method auto
        sudo nmcli con up $interfaz
        echo "Verificando que se ha restaurado correctamente..."
        ip addr show $interfaz
        ip route show
    elif [ "$opcion" -eq 0 ]; then
        echo "Saliendo al menu principal..."
        break
    else
        echo "Opción inválida. Intente nuevamente." 
    fi
    
done