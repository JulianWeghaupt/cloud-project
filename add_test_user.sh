#!/bin/bash
set -e

KCADM="/opt/keycloak/bin/kcadm.sh"
SERVER="http://keycloak:8080"
REALM="BetterThanWindoof"
CLIENT_ID="Calendar-Client"
ROLE="calendar-user"

echo "Waiting for Keycloak..."

until (echo > /dev/tcp/keycloak/8080) 2>/dev/null; do
    sleep 3
done

echo "Authenticating..."

$KCADM config credentials \
    --server "$SERVER" \
    --realm master \
    --user admin \
    --password admin

echo "Checking whether user test already exists..."

USER_ID=$($KCADM get users \
    -r "$REALM" \
    -q username=test \
    --fields id,username | \
    grep -o '"id" *: *"[^"]*"' | head -1 | cut -d '"' -f 4)

if [ -z "$USER_ID" ]; then
    echo "Creating user..."

    $KCADM create users \
        -r "$REALM" \
        -s username=test \
        -s email=test@user.com \
        -s firstName=test \
        -s lastName=test \
        -s enabled=true

    USER_ID=$($KCADM get users \
        -r "$REALM" \
        -q username=test \
        --fields id,username | \
        grep -o '"id" *: *"[^"]*"' | head -1 | cut -d '"' -f 4)

    echo "Setting password..."

    $KCADM set-password \
        -r "$REALM" \
        --userid "$USER_ID" \
        --new-password test
else
    echo "User test already exists."
fi

echo "Verifying email..."

$KCADM update "users/$USER_ID" \
    -r "$REALM" \
    -s emailVerified=true

echo "Assigning client role..."

CLIENT_UUID=$($KCADM get clients \
    -r "$REALM" \
    -q clientId="$CLIENT_ID" \
    --fields id,clientId | \
    grep -o '"id" *: *"[^"]*"' | head -1 | cut -d '"' -f 4)

if [ -z "$CLIENT_UUID" ]; then
    echo "ERROR: Client $CLIENT_ID not found!"
    exit 1
fi

$KCADM add-roles \
    -r "$REALM" \
    --uid "$USER_ID" \
    --cclientid "$CLIENT_ID" \
    --rolename "$ROLE"

echo "User test successfully configured!"

