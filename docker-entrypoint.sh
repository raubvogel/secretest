#! /bin/ash

MESSAGE=$(cat /run/secrets/message)

echo "Message: $MESSAGE" > /tmp/message

cp /show_message.sh /tmp/show_message.sh
sed -i -e "s/SECRET_MESSAGE/${MESSAGE}/" /tmp/show_message.sh
