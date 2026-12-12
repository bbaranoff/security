# osmo-operator: the disk was written to outside a session (osmo-empreinte)
if [ -t 1 ] && [ -s /run/osmo-alerte ]; then
    printf '\033[5;1;31m%s\033[0m\n' "!!! DISQUE MODIFIE HORS SESSION : $(head -n1 /run/osmo-alerte) - voir /run/osmo-alerte !!!"
fi
if [ -t 1 ] && [ -s /run/osmo-alerte-copie ]; then
    printf '\033[1;31m%s\033[0m\n' "!!! BOITE NOIRE NON COPIEE AILLEURS : $(cat /run/osmo-alerte-copie) (sudo osmo-diffs envoyer) !!!"
fi
# the checkpoint of the session (osmo-point.timer) could not be kept: the box
# holds an OLD state of this session (osmo-racine-live, point_alerte)
if [ -t 1 ] && [ -s /run/osmo-alerte-point ]; then
    printf '\033[1;31m%s\033[0m\n' "!!! POINT DE CONTROLE EN ECHEC : $(cat /run/osmo-alerte-point) (valider la session, ou OSMO_ATTENTE_MAX_MO) !!!"
fi
