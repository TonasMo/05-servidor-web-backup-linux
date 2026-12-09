# 🌐 Servidor Web Nginx & Backup Automatizado em Linux

Este projeto documenta a implementação, configuração e proteção de um servidor web **Nginx** em ambiente **Linux (Ubuntu/Debian)**, acompanhado de uma solução automatizada de **backup incremental/comprimido** via **Bash Script** e agendamento **Cron**.

## 🎯 Objetivos do Laboratório

* Implementar e configurar um servidor web de alto desempenho com **Nginx** e *Virtual Hosts* (*Server Blocks*).

* Aplicar regras básicas de segurança de perímetro ao nível do sistema operativo com **UFW (Uncomplicated Firewall)**.

* Automatizar rotinas de cópia de segurança dos ficheiros da aplicação web e das configurações do servidor com retenção automática de 7 dias e registo de logs.

## 🛠️ Tecnologias Utilizadas

* **Sistema Operativo:** Linux (Ubuntu Server / Debian)

* **Servidor Web:** Nginx

* **Segurança:** UFW (Firewall) & Gestão de Permissões Linux (`chmod` / `chown`)

* **Automação:** Bash Scripting & Cron (`crontab`)

## 📋 Arquitetura e Diretórios do Projeto

```
/
├── var/www/meu-servidor/html/index.html     # Diretório raiz da aplicação web
├── etc/nginx/sites-available/meu-servidor   # Configuração do Server Block (Virtual Host)
├── usr/local/bin/backup_webserver.sh        # Script Bash de backup automatizado
├── var/backups/webserver/                   # Repositório local dos arquivos .tar.gz
└── var/log/backup_webserver.log             # Registo de execução (SUCESSO / ERRO)

```

## 🚀 Passo a Passo da Implementação

### 1. Instalação do Nginx e Configuração da Firewall

Atualização dos pacotes do sistema, instalação do serviço web e liberação exclusiva das portas necessárias (`SSH` e `HTTP/HTTPS`):

```
sudo apt update && sudo apt install -y nginx

sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw --force enable
sudo ufw status

```

### 2. Estrutura do Site e Virtual Host

Criação do diretório dedicado para a aplicação web, definição de permissões e configuração do bloco de servidor no Nginx:

```
sudo mkdir -p /var/www/meu-servidor/html
sudo chown -R $USER:$USER /var/www/meu-servidor/html

```

Configuração aplicada em `/etc/nginx/sites-available/meu-servidor`:

```
server {
    listen 80;
    server_name _;

    root /var/www/meu-servidor/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}

```

Ativação do site e validação da sintaxe:

```
sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -s /etc/nginx/sites-available/meu-servidor /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx

```

### 3. Script de Backup Automatizado (`/usr/local/bin/backup_webserver.sh`)

Script desenvolvido para arquivar e comprimir (`.tar.gz`) tanto o conteúdo web (`/var/www/meu-servidor`) como as configurações do servidor (`/etc/nginx`), mantendo um histórico rotativo de 7 dias:

```
#!/bin/bash

DATA=$(date +"%Y-%m-%d_%H-%M-%S")
ORIGEM_WEB="/var/www/meu-servidor"
ORIGEM_NGINX="/etc/nginx"
DESTINO="/var/backups/webserver"
ARQUIVO="$DESTINO/backup_web_$DATA.tar.gz"
LOG="/var/log/backup_webserver.log"

mkdir -p "$DESTINO"

if tar -czf "$ARQUIVO" "$ORIGEM_WEB" "$ORIGEM_NGINX" 2>> "$LOG"; then
    echo "[$DATA] SUCESSO: Backup criado em $ARQUIVO" >> "$LOG"
else
    echo "[$DATA] ERRO: Falha ao criar backup" >> "$LOG"
    exit 1
fi

# Política de retenção: apaga backups com mais de 7 dias
find "$DESTINO" -type f -name "*.tar.gz" -mtime +7 -delete

```

### 4. Permissões e Agendamento via Cron

Atribuição de permissão de execução e agendamento diário às **02:00**:

```
sudo chmod +x /usr/local/bin/backup_webserver.sh
(sudo crontab -l 2>/dev/null; echo "0 2 * * * /usr/local/bin/backup_webserver.sh") | sudo crontab -

```

## ✅ Validação e Testes Realizados

1. **Disponibilidade Web:** Verificação via `curl -I http://localhost` com retorno `HTTP/1.1 200 OK` e acesso via navegador.

2. **Segurança:** Confirmação via `sudo ufw status` de que apenas as portas `22/tcp`, `80/tcp` e `443/tcp` estão expostas.

3. **Execução do Backup:** Execução manual do script, verificação da integridade do pacote com `tar -tzf` e confirmação da entrada de sucesso em `/var/log/backup_webserver.log`.

## 📈 Próximas Melhorias Planeadas

* \[ \] Implementação de certificado SSL/TLS gratuito com **Certbot (Let's Encrypt)** para tráfego HTTPS.

* \[ \] Instalação e configuração do **Fail2ban** para mitigação de ataques de força bruta.

* \[ \] Envio remoto dos backups comprimidos para armazenamento externo via `rsync` ou **AWS S3 / Azure Blob Storage**.

**Autor:** António Francisco Morais | [LinkedIn / Portfólio](https://github.com)
