#!/bin/bash

###########################################
##
##	WP Core Update Checker
##
##
############################################





blogs=$(docker ps -a --format "{{.Names}}\t{{.Image}}" | grep -iE "app" | awk '{print $1}')


telegram_alert="/home/monitoring/telegram_alert.sh"
aviso_file="/etc/ssh/aviso.txt"
counter=0

update_plugins(){

	 docker exec -it -u www-data $1 wp plugin list --update=available | grep -qE '^[1-9]'; 

}


update_core(){

	docker exec -u www-data "${blog}" wp core check-update | grep -qE '^[1-9]'
}



for blog in $blogs; do
	if update_core; then
		((counter++))
		versao=$(docker exec "${blog}" wp core version --allow-root 2>/dev/null)
                echo "Atualizar Wordpress:  ${blog}  | Versão Atual: ${versao}" >> $aviso_file 
	fi
done

if [ $counter -eq 0 ]; then
	MENSAGEM="Todos os Sites Com Wordpress Core Ok"
	if [ "$(cat "$aviso_file")" != "$MENSAGEM" ]; then
    		echo "$MENSAGEM" > "$aviso_file"
  	fi
else
	$telegram_alert_sh "Wordpress Core com atualização disponível!"
fi

for blog in $blogs; do
	if update_core; then
		echo "${blog} possui Plugin disponível para atualização!" >> $aviso_file
	fi
done

