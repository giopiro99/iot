#!/bin/bash

echo "configurazione ssh iniziata"

SSH_PATH="/home/vagrant/.ssh"
KEYS_PATH="/vagrant/confs"

# le chiavi non sono nel repo: la prima vm che parte (il server) le crea nella cartella condivisa,
# la seconda (il worker) le trova gia' pronte e usa la stessa coppia
if [ ! -f $KEYS_PATH/id_rsa ]; then
    echo "genero la coppia di chiavi ssh"
    mkdir -p $KEYS_PATH
    ssh-keygen -t rsa -N "" -f $KEYS_PATH/id_rsa
fi

cp $KEYS_PATH/id_rsa.pub $SSH_PATH/id_rsa.pub
cp $KEYS_PATH/id_rsa $SSH_PATH/id_rsa

cat $KEYS_PATH/id_rsa.pub >> $SSH_PATH/authorized_keys

chown -R vagrant:vagrant $SSH_PATH

chmod 755 ~
chmod 700 $SSH_PATH
chmod 644 $SSH_PATH/id_rsa.pub
chmod 600 $SSH_PATH/authorized_keys $SSH_PATH/id_rsa

echo "configurazione ssh finita"
