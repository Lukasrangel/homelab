#####
#       Telegran notifications
#####

API_TOKEN=<your-api-token>
CHAT_ID=<your-chat-id>

send_notification() {
    local msg="$*"
    curl -s -X POST "https://api.telegram.org/bot$API_TOKEN/sendMessage" \
        -d "chat_id=$CHAT_ID" \
        --data-urlencode "text=$msg"
}


send_notification $*
