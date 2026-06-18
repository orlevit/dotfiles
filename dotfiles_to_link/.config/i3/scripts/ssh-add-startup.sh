#!/bin/bash
sleep 5
for SSH_KEY in ~/.ssh/id_ed25519 ~/.ssh/id_rsa; do
    [ -f "$SSH_KEY" ] && ssh-add "$SSH_KEY" < /dev/null
done
