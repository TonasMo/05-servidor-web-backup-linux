DATA=$(date +"%Y-%m-%d_%H-%M-%S")
ORIGEM_WEB="/var/www/meu-servidor"
ORIGEM_NGINX="/etc/nginx"
DESTINO="/var/backups/webserver"
ARQUIVO="$DESTINO/backup_web_$DATA.tar.gz"
LOG="/var/log/backup_webserver.log"
mkdir -p "$DESTINO"

# Executar backup comprimido
if tar -czf "$ARQUIVO" "$ORIGEM_WEB" "$ORIGEM_NGINX" 2>> "$LOG"; then
    echo "[$DATA] SUCESSO: Backup criado em $ARQUIVO" >> "$LOG"
else
    echo "[$DATA] ERRO: Falha ao criar backup" >> "$LOG"
    exit 1
fi

# Limpeza: remover backups com mais de 7 dias
find "$DESTINO" -type f -name "*.tar.gz" -mtime +7 -delete
