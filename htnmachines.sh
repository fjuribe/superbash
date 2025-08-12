#!/bin/bash

# color
greenColor="\033[1;32m"
redColor="\033[1;31m"
endColor="\033[0m"

blueColor="\033[1;34m"
yellowColor="\033[1;33m"
purpleColor="\033[1;35m"
turquoiseColor="\033[1;36m"
grayColor="\033[1;37m"
resetColor="\033[0m"
#variables globales 
declare -i parameter_counter=0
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
    echo -e "\n ${purpleColor}\t[y]${endColor}${grayColor} Obtener link de la resolucion de la maquina en Youtube ${endColor}"
    echo -e "\n ${purpleColor}\t[o]${endColor}${grayColor} Buscar por el sistema operativo ${endColor}"
    echo -e "\n ${purpleColor}\t[s]${endColor}${grayColor} Buscar por skill ${endColor}"
    echo -e "\n ${purpleColor}\t[d]${endColor}${grayColor} Buscar por la dificultad de una maquina ${endColor}"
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
            rm bundle.js && mv bundle_temp.js bundle.js
            

            sleep 1

            rm bundle.js && mv bundle_temp.js

            echo -e "\n${yellowColor}[+]${endColor} ${grayColor}SLos archivos han sido actualizados ${endColor}"
        fi
        tput cnorm
    fi
}


function searchMachine(){
    machineName="$1"
    machineName_checker= echo -e "\n${yellowColor}[+]${endColor}${grayColor}Listando las propiedades de la maquinas${endColor}${blueColor}$machineName${endColor}${grayColor}\n"

    if [ $machineName_checker ]; then
        echo -e "\n${yellowColor}[+]${endColor}${grayColor}Listando las propiedades de la maquinas${endColor}${blueColor}$machineName${endColor}${grayColor}\n"     
        cat bundle.js | awk "/name: \"$machineName\"/ ,/resuelta:/" | grep -vE "id:|sku:|resulta" | tr -d '""' | tr -d ',' | sed 's/^ *//'
    else
        echo -e "\n${redColor}[!] La maquina proporcionada no existe ${endColor}"
    fi
}


function searchIP(){
    ipAddress="$1"
    machineName="$(cat bundle.js | grep "ip: \"$ipAddress\"" -B 3 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',')"

    if [ "$machineName" ]; then
        echo -e "\n${yellowColor}[+]${endColor}${grayColor} La máquina correspondiente para la IP ${endColor}${blueColor}$ipAddress${endColor}${grayColor} es ${endColor}${purpleColor}$machineName${endColor} \n $machineName"
    else
        echo -e "\n${redColor}[!] La direccion IP proporcionada no existe ${endColor}"
    fi

}


function getYouTubeLink(){
 echo "obtener ayuda de youtube"
 machineName="$1"

 youtubeLink="$( cat bundle.js | awk "/name: \"$machineName\"/,/rsuelva:/" | grep -vE "id:|sku:|resuelva" | tr -d '"' |tr -d ',' | tr -d ',' | sed 's/^ *//' | grep youtube | awk 'NF{print $NF}')"


if [ $youtubeLink]; then
    echo -e "\n [+] el tutorial para esta maquina esta en el siguiente link"
else
    echo -e "\n[+] la maquina proporcionada no existe"
fi
}

function getMachineDifficultly(){
    difficulty="$1"

    results_checks="$(cat bundle.js | grep "dificultad: \"$dificulty\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$results_checks" ]; then
        echo -e "representando las maquinas que poseen un nivel de dificultad"
        cat bundle.js | grep "dificultad: \"$difficulty\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
        echo -e "la dificultad indicada no existe"
    fi
}

function getOsMachines(){
    os="$1"
    os_results="$(cat bundle.js | grep "so: \"$os\"" -B 5 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$os_results" ]; then
        echo -e "\n Mostrando las maquinas cuyo sistema operativo es  $os"
        cat bundle.js | grep "so: \"$so\"" -B 5 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
         echo -e "\n[!] El sistema operativo indicado no existe\n"
    fi
}

function getOSDifficultyMachines(){
    difficulty="$1"
    os="$2"
    echo -e "\n[!] Se va a aplicar una busqueda por la dificultad $difficulty y los sistemas operativos que sean $os\n"
    check_results="$(cat bundle.js | grep "so: \"Linux\"" -C 4 | grep "dificultad: \"Facil\"" -B 5 | grep "name:" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$check_results" ]; then
        echo -e "Listando maquinas de dificultad: $difficulty  que tengan sistema operativo $os :"
        cat bundle.js | grep "so:  \"$os\"" -C 4 | grep "dificultad: \"$difficulty\"" -B 5 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
        echo -e "\n[!] Se ha indicado una dificultad o sistema operativo incorrecta \n"

    fi
}


function getSkill(){
    skill="$1"
    check_skill="$(cat bundle.js | grep "skills:" -B 6 | grep "$skill" -i -B 6 | grep "name: " | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column)"

    if [ "$check_skill" ]; then
        echo -e "\n[+] Listado maquinas de dificultad $difficulty que tengan sistema operativo $os"
        cat bundle.js | grep "skills: " -B 6 | grep "$skill" -i -B 6 | grep "name :" | awk 'NF{print $NF}' | tr -d '"' | tr -d ',' | column
    else
        echo -e "\n Se ha indicado una dificultad o sistema operativo incorrectos \n"
    fi
}


declare -i chivato_difficulty=0
declare -i chivato_counter=0
declare -i chivato_os=0

while getopts "m:ui:y:d:o:s:h" arg; do
    case $arg in
        m) machineName="$OPTARG"; let parameter_counter+=1;;
        u) let parameter_counter+=2;;
        i) ipAddress="$OPTARG"; let parameter_counter+=3;;
        y) machineName="$OPTARG"; let parameter_counter+=4;;
        d) difficulty="$OPTARG"; chivato_difficulty=1;let parameter_counter+=5;;
        o) os="$OPTARG"; chivato_os=1;let parameter_counter+=6;;
        s) skill="$OPTARG"; let parameter_counter+=7;;
        h) ;;
    esac
done



if [ $parameter_counter -eq 1 ]; then
    searchMachine $machineName
elif [ $parameter_counter -eq 2 ]; then
    updateFiles
elif [ $parameter_counter -eq 3 ]; then
    searchIP $ipAddress
elif [ $parameter_counter -eq 4 ]; then
    getYoutubeLink $machineName
elif [ $parameter_counter -eq 5 ]; then
    getMachineDifficultly $difficulty
elif [ $parameter_counter -eq 6 ]; then
    getOsMachines $os
elif [ $parameter_counter -eq 7 ]; then
    getSkill "$skill"
elif [ $chivato_difficulty -eq 1 ] && [ $chivato_os -eq 1 ]; then
    getOSDifficultyMachines $difficulty $os
else
    helpPanel
fi


