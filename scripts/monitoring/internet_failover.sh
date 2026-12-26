#!/bin/bash

###############################################################
##
##	Script FailOver para conexão internet
##
##	Monitoramento de Links e disponibilidade
##
##	Arquivos do programa:
##
##	- internet_failover.sh
##	- dhcp_wifi.sh
##	- telegram_alert.sh
##
##############################################################

# PATHS para rodar no cron
PATH=/usr/sbin:/usr/bin:/sbin
export PATH



# network interfaces
ethernet=enx00e04c534458
wifi=wlx001a3f7cbb58

dhcp_wifi_sh="/home/user/monitoring/dhcp.wifi.sh"
telegram_alert_sh="/home/user/monitoring/telegram_alert.sh"


#ethernet test
function ethernet_ping(){
	if ping -I $ethernet -c4 1.1.1.1 &>/dev/null; then
		return 0
	else
		return 1
	fi
}


#wifi test
function wifi_ping(){
	if ping -I $wifi -c4 1.1.1.1 &>/dev/null; then
		return 0
	else
		return 1
	fi
}


# up wifi interface
function up_wifi_internet(){
	echo "Interface desligada... ligando..."
	wpa_cli -i "$wifi" terminate	
	# up interface
	wpa_supplicant -B -i $wifi -c /etc/wpa_supplicant/wpa_supplicant-wlx001a3f7cbb58.conf

	# request dhcp ip
	sudo busybox udhcpc -i "$wifi" -s $dhcp_wifi_sh -q -f -v


	wifi_ip=$(ip -4 -o addr show dev "$wifi" | awk '{split($4,a,"/"); print a[1]}')
	# add route of wifi
	ip route add 192.168.0.0/24 dev wlx001a3f7cbb58 src $wifi_ip
	# set default route
	ip route replace default via 192.168.0.1 dev $wifi metric 0
	ip route replace default via 192.168.1.1 dev $ethernet metric 300

	"$telegram_alert_sh" $'[ Sentinela ] Link Principal Offline. \n Link Wifi ativo!'

}



# up ethernet interface
function up_ethernet(){
	wpa_cli -i "$wifi" terminate
	ip link set $wifi down	
	ip route replace default via 192.168.1.1 dev $ethernet metric 0

	"$telegram_alert_sh" $'[ Sentinela ] Link Principal Online. \n Rota principal restaurada!'
}

function test_ethernet(){

	# test conectivity 
	for i in 1 2 3; do
		if ethernet_ping; then
			exit 0;
		else
		#	sleep 2m;
			sleep 2
		fi
	done
	return 1
}


# get interface in use
function interfaces(){
        route=$(ip route get 1.1.1.1 | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}')

        if [[ "$route" == "$ethernet" ]]; then
                echo "Ethernet está ativa como rota principal"
		if test_ethernet; then
			exit 0;
		else
			up_wifi_internet
		fi
        elif [[ "$route" == "$wifi" ]]; then
                echo "Wi-Fi está assumindo a conexão"
		if ethernet_ping; then
			up_ethernet
        	fi
	fi

}

interfaces
