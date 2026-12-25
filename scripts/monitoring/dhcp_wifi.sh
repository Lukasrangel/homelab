case "$1" in
    bound|renew)
        ip addr replace "$ip/$mask" dev "$interface"

        echo "IP recebido: $ip"
        echo "Máscara: $mask"
        echo "Gateway: $router"

esac
