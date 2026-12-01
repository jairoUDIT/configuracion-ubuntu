#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color (Reset)

CONF="/etc/dnsmasq.d/nexora.conf"
while true; do

    echo -e "${BLUE}===== ADMINISTRACION DE DNS LOCAL (dnsmasq) =====${NC}"
    echo -e "${GREEN}1. Instalar dnsmasq y crear la configuracion base${NC}"
    echo -e "${GREEN}2. Comprobar la configuracion y el estado del servicio${NC}"
    echo -e "${GREEN}3. Añadir nombres locales (nombre -> IP)${NC}"
    echo -e "${GREEN}4. Listar nombres locales${NC}"
    echo -e "${GREEN}5. Eliminar un nombre local${NC}"
    echo -e "${GREEN}6. Reiniciar dnsmasq${NC}"
    echo -e "${GREEN}7. Probar la resolucion de un nombre${NC}"
    echo -e "${GREEN}8. Comprobar que dnsmasq escucha en el puerto 53${NC}"
    echo -e "${RED}0. Salir al menu principal${NC}"

    read -p "Elige una opcion: " opcion

    if [ "$opcion" = "1" ]; then

        echo "Se creara (o reescribira) $CONF con la configuracion base."
        echo "Los nombres locales que hubiera se perderan."
        read -p "¿Continuar? (s/n): " respuesta

        if [ "$respuesta" = "s" ]; then
            sudo apt update
            sudo apt install -y dnsmasq
            sudo tee "$CONF" > /dev/null <<EOF

#Configuracion base NEXORA
listen-address=127.0.0.1
bind-interfaces
domain-needed
bogus-priv
server=8.8.8.8
server=1.1.1.1
local=/nexora.local/
domain=nexora.local
EOF

            sudo systemctl enable dnsmasq
            sudo systemctl restart dnsmasq
            echo "dnsmasq instalado y configurado en $CONF"
        else
            echo "Operacion cancelada"
        fi

    elif [ "$opcion" = "2" ]; then

        if [ -f "$CONF" ]; then
            echo "Comprobando la sintaxis de la configuracion:"
            sudo dnsmasq --test
            echo "Estado del servicio:"
            systemctl status dnsmasq --no-pager
        else
            echo "No existe $CONF. Usa primero la opcion 1."
        fi

    elif [ "$opcion" = "3" ]; then

        if [ -f "$CONF" ]; then
            read -p "¿Cuantos nombres quieres añadir? " cantidad

            if [[ "$cantidad" =~ ^[1-9][0-9]*$ ]]; then

                for ((i=1; i<=cantidad; i++)); do
                    echo "Nombre numero $i"
                    read -p "Nombre (ej. web.nexora.local): " nombre
                    read -p "Direccion IPv4 (ej. 192.168.1.10): " ip
                    ip_valida="s"
                    if [[ ! "$ip" =~ ^[0-9]{1,3}(\.[0-9]{1,3}){3}$ ]]; then
                        ip_valida="n"
                    else
                        for octeto in ${ip//./ }; do
                            if [ "$octeto" -gt 255 ]; then
                                ip_valida="n"
                            fi
                        done
                    fi

                    if [[ ! "$nombre" =~ ^[a-zA-Z0-9.-]+$ ]]; then
                        echo "Nombre no valido: usa letras, numeros, puntos y guiones"
                    elif [ "$ip_valida" = "n" ]; then
                        echo "IP no valida"
                    elif grep -qF "address=/$nombre/" "$CONF"; then
                        echo "Ese nombre ya existe. Elimínalo antes con la opcion 5."
                    else
                        echo "address=/$nombre/$ip" | sudo tee -a "$CONF" > /dev/null
                        echo "Añadido: $nombre -> $ip"
                    fi
                done

                sudo systemctl restart dnsmasq
                echo "dnsmasq reiniciado con los nombres nuevos"

            else
                echo "Debes introducir un numero entero positivo."
            fi
        else
            echo "No existe $CONF. Usa primero la opcion 1."
        fi

    elif [ "$opcion" = "4" ]; then

        if [ -f "$CONF" ]; then
            echo "Nombres locales definidos:"

            if grep -q "^address=" "$CONF"; then
                grep "^address=" "$CONF"
            else
                echo "(ninguno)"
            fi
        else
            echo "No existe $CONF. Usa primero la opcion 1."
        fi

    elif [ "$opcion" = "5" ]; then

        if [ -f "$CONF" ]; then
            read -p "Nombre a eliminar: " nombre

            if [[ ! "$nombre" =~ ^[a-zA-Z0-9.-]+$ ]]; then
                echo "Nombre no valido: usa letras, numeros, puntos y guiones"
            elif grep -qF "address=/$nombre/" "$CONF"; then
                read -p "¿Eliminar $nombre? (s/n): " respuesta

                if [ "$respuesta" = "s" ]; then
                    nombre_sed="${nombre//./\\.}"
                    sudo sed -i "\|^address=/$nombre_sed/|d" "$CONF"
                    sudo systemctl restart dnsmasq
                    echo "Eliminado: $nombre"
                else
                    echo "Operacion cancelada"
                fi
            else
                echo "Ese nombre no existe en la configuracion"
            fi
        else
            echo "No existe $CONF. Usa primero la opcion 1."
        fi

    elif [ "$opcion" = "6" ]; then

        sudo systemctl restart dnsmasq
        systemctl status dnsmasq --no-pager

    elif [ "$opcion" = "7" ]; then

        read -p "Nombre a resolver (ej. web.nexora.local o google.com): " nombre

        if [[ "$nombre" =~ ^[a-zA-Z0-9.-]+$ ]]; then
            echo "Preguntando directamente a dnsmasq (127.0.0.1):"
            nslookup -type=A "$nombre" 127.0.0.1
        else
            echo "Nombre no valido"
        fi

    elif [ "$opcion" = "8" ]; then

        echo "Programas que escuchan en el puerto 53 (UDP):"
        sudo ss -ulnp | grep -E ':53\s'

        if sudo ss -ulnp | grep -q "dnsmasq"; then
            echo "dnsmasq esta escuchando"
        else
            echo "dnsmasq NO esta escuchando (usa la opcion 6 para reiniciarlo)"
        fi
    elif [ "$opcion" = "0" ]; then
        echo "Saliendo al menu principal..."
        break
    else
        echo "Opcion incorrecta"
    fi
done