#!/bin/bash
# =================================
# Projeto: Auditoria Basica Linux
# By NeonGhost
# =================================

VERDE='\033[0;32m'
AZUL='\033[0;34m'
CIANO='\033[0;36m'
AMARELO='\033[0;33m'
VERMELHO='\033[0;31m'
RESET='\033[0m'

while true
do
    echo -e "${CIANO}============================${RESET}"
    echo -e "${VERDE}====== MENU AUDITORIA ======${RESET}"
    echo -e "${VERDE}======= By NeonGhost =======${RESET}"
    echo -e "${CIANO}============================${RESET}"
    echo "1 - Atualizacoes pendentes"
    echo "2 - Permissoes de arquivos criticos"
    echo "3 - Usuarios, SSH e firewall"
    echo "4 - Relatorio Completo"
    echo -e "5 - Sair${RESET}"

    read -p "Escolha uma opcao: " opcao
    echo ""

    case "$opcao" in
        1)
            echo -e "${CIANO}============================${RESET}"
            echo -e "${VERDE}== ATUALIZACOES PENDENTES ==${RESET}"
            echo -e "${CIANO}============================${RESET}"
            if command -v apt-get >/dev/null 2>&1; then
                apt-get -s upgrade 2>/dev/null | awk '/^Inst / {print $2 " (" $3 " -> " $5 ")"}' | head -n 25
                [ -f /var/run/reboot-required ] && echo -e "${AMARELO}Reinicializacao necessaria.${RESET}"
            elif command -v dnf >/dev/null 2>&1; then
                dnf -q check-update || true
            else
                echo -e "${AMARELO}Gerenciador nao suportado neste script.${RESET}"
            fi
            echo ""
            ;;
        2)
            echo -e "${CIANO}============================${RESET}"
            echo -e "${VERDE}== PERMISSOES CRITICAS =====${RESET}"
            echo -e "${CIANO}============================${RESET}"
            for arq in /etc/passwd /etc/group /etc/shadow /etc/sudoers /etc/ssh/sshd_config; do
                [ -e "$arq" ] && stat -c "%a %U:%G %n" "$arq" 2>/dev/null
            done
            echo -e "${AZUL}SUID/SGID (amostra):${RESET}"
            find /usr/bin /bin /sbin -perm -4000 2>/dev/null | head -n 15
            echo ""
            ;;
        3)
            echo -e "${CIANO}============================${RESET}"
            echo -e "${VERDE}== USUARIOS, SSH E REDE =====${RESET}"
            echo -e "${CIANO}============================${RESET}"
            echo -e "${AZUL}Usuarios com shell:${RESET}"
            awk -F: '($3 == 0 || $3 >= 1000) && $7 !~ /(nologin|false)$/ {print $1 " (UID " $3 ")"}' /etc/passwd
            echo -e "${AZUL}SSH:${RESET}"
            grep -ihE '^\s*(PermitRootLogin|PasswordAuthentication|Port)' /etc/ssh/sshd_config 2>/dev/null || true
            echo -e "${AZUL}Portas abertas:${RESET}"
            ss -tuln 2>/dev/null | head -n 15
            echo -e "${AZUL}Firewall:${RESET}"
            ufw status 2>/dev/null || echo "ufw nao encontrado"
            echo ""
            ;;
        4)
            echo -e "${AMARELO}=============================${RESET}"
            echo -e "${AMARELO}==== RELATORIO COMPLETO =====${RESET}"
            echo -e "${AMARELO}=============================${RESET}"
            echo "Data: $(date)"
            echo "Host: $(hostname) | Usuario: $(whoami)"
            echo ""
            echo -e "${VERDE}== ATUALIZACOES (APT) ==${RESET}"
            command -v apt-get >/dev/null 2>&1 && apt-get -s upgrade 2>/dev/null | grep -c '^Inst ' || echo "N/A"
            echo ""
            echo -e "${VERDE}== PERMISSOES ==${RESET}"
            for arq in /etc/passwd /etc/group /etc/shadow /etc/sudoers /etc/ssh/sshd_config; do
                [ -e "$arq" ] && stat -c "%a %U:%G %n" "$arq" 2>/dev/null
            done
            echo ""
            echo -e "${VERDE}== SSH ==${RESET}"
            grep -ihE '^\s*(PermitRootLogin|PasswordAuthentication|Port)' /etc/ssh/sshd_config 2>/dev/null || true
            echo ""
            echo -e "${VERDE}== PORTAS ==${RESET}"
            ss -tuln 2>/dev/null || true
            echo ""
            ;;
        5)
            echo "Saindo..."
            break
            ;;
        *)
            echo -e "${VERMELHO}Opcao invalida${RESET}"
            ;;
    esac
done
