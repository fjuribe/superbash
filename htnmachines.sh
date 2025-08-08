#!/bin/bash

# color
greenColor="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColor="\e[0;31m\033[1m"
blueColor="\033[1;34m"
yellowColor="\033[1;33m"
purpleColor="\033[1;35m"
turquoiseColor="\033[1;36m"
grayColor="\033[1;37m"
resetColor="\033[0m"
#variables globales 

main_url="https://htbmachines.github.io/bundle.js"


function ctrl_c(){
    echo -e "\n${blueColor}[!] Saliendo...${resetColor}\n"
    tput cnorm && exit 1
}


#ctrl+c
trap ctrl_c INT

function helpPanel(){
    echo -e "\n ${yellowColor}[+]${endColor}${grayColor} Uso: ${endColor}"
    echo -e "\n ${purpleColor}\t[u]${endColor}${grayColor} Descargar o actualizar  archivos necesarios${endColor}"
    echo -e "\n ${purpleColor}\t[m]${endColor}${grayColor} Buscar por un nombre de máquina ${endColor}"
    echo -e "\n ${purpleColor}\t[i]${endColor}${grayColor} Buscar por direccion IP ${endColor}"
    echo -e "\n ${purpleColor}\t[h]${endColor}${grayColor} Mostrar este panel de ayudas ${endColor} \n\n"

}



function updateFiles(){


    if [ ! -f bundle.js ]; then
        tput civis 
        echo -e "\n${yellowColor}[+]${endColor} ${grayColor}Descargando archivos necesarios ...${endColor}"
        curl -s $main_url > bundle.js
        js-beautify bundle.js | sponge bundle.js
        echo -e "\n${yellowColor}[+]${endColor} ${grayColor}Todos los archivos han sido descargados${endColor}"
        tput cnorm
    else
        tput civis

        echo -e "\n${yellowColor}[+]${endColor} ${grayColor}Comprobando si hay actualizaciones pendientes ...${endColor}"
        sleep 2
        curl -s $main_url > bundle_temp.js
        js-beautify bundle_temp.js | sponge bundle_temp.js
        md5_temp_value=$(md5sum bundle_temp.js | awk '{print $1}')
        md5_original_value=$(md5sum bundle.js | awk '{print $1}')


        if [ "$md5_temp_value" == "$md5_original_value" ]; then
            echo -e "\n${yellowColor}[+]${endColor} ${grayColor}No hay actualizaciones, lo tienes todo al día${endColor}"
            rm bundle_temp.js
        else
            echo -e "\n${yellowColor}[+]${endColor} ${grayColor}Se han encontrado actualizaciones disponibles${endColor}"
            rm bundle.js && mv bundle_temp.js bunble.js

            sleep 1

            rm bundle.js && mv bundle_temp.js

            echo -e "\n${yellowColor}[+]${endColor} ${grayColor}SLos archivos han sido actualizados ${endColor}"
        fi
        tput cnorm
    fi
}


function searchMachine(){
    machineName="$1"
    echo -e "\n${yellowColor}[+]${endColor}${grayColor}Listando las propiedades de la maquinas${endColor}${blueColor}$machineName${endColor}${grayColor}\n"
    cat bundle.js | awk "/name: \"$machineName\"/ ,/resuelta:/" | grep -vE "id:|sku:|resulta" | tr -d '""' | tr -d ',' | sed 's/^ *//'
}

declare -i parameter_counter=0


searchIP(){
    ipAddress="$1"
    machineName="$(cat bundle.js | grep "ip: \"$ipAddress\"" -B 3 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',')"
    echo -e "\n${yellowColor}[+]${endColor}${grayColor} La máquina correspondiente para la IP ${endColor}${blueColor}$ipAddress${endColor}${grayColor} es ${endColor}${purpleColor}$machineName${endColor} \n $machineName"
}


while getopts "m:ui:h" arg; do
    case $arg in
        m) machineName=$OPTARG; let parameter_counter+=1;;
        u) let parameter_counter+=2;;
        i) ipAddress=$OPTARG; let parameter_counter+=3;;
        h) ;;
    esac
done



if [ $parameter_counter -eq 1 ]; then
    searchMachine $machineName
elif [ $parameter_counter -eq 2 ]; then
    updateFiles
elif [ $parameter_counter -eq 3 ];then
    searchIP $ipAddress
else
    helpPanel
fi


