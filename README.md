# MiniLab — Infrastructure réseau Linux haute disponibilité

Infrastructure d'entreprise simulée pour une association de formation Linux, déployée sur **Debian 13** et **VMware Workstation**. Le projet met en œuvre une architecture redondante (maître/esclave) avec authentification centralisée, profils itinérants, et haute disponibilité de tous les services critiques.

> **Domaine :** `linuxisgood.local` — **Réseau :** `192.168.15.0/24`

---

## Architecture

![Schéma d'architecture](docs/MiniLab-Architecture.png)

| Machine | Rôle | Adresse |
|---------|------|---------|
| `gw` | Passerelle, pare-feu, VPN, NFS (RAID 5) | 192.168.15.254 |
| `srv1` | LDAP / DNS / DHCP **maître**, keepalived MASTER | 192.168.15.253 |
| `srv2` | LDAP / DNS / DHCP **esclave**, keepalived BACKUP | 192.168.15.252 |
| VIP | IP virtuelle DNS + LDAP (keepalived) | 192.168.15.250 |
| `client1/2` | Postes MATE, profil itinérant | .50 / DHCP |

---

## Services déployés

- **Annuaire LDAP** (OpenLDAP) maître/esclave avec réplication `syncrepl`, chiffré en **LDAPS (TLS)**.
- **DNS** (BIND9) maître/esclave avec transfert de zone automatique.
- **DHCP** (ISC DHCP) en **failover** entre les deux serveurs.
- **NFS** sur volume **RAID 5** pour les dossiers personnels (profils itinérants).
- **VPN** (OpenVPN) : seul service exposé vers l'extérieur.
- **Haute disponibilité** (keepalived) : IP virtuelle flottante, bascule automatique.

---

## Sécurité

- Pare-feu `iptables` en politique **DROP** par défaut ; seul OpenVPN (UDP 1194) ouvert côté WAN.
- Communications LDAP chiffrées (**LDAPS**), autorité de certification interne mutualisée avec OpenVPN.
- **Double authentification (MFA TOTP)** sur les comptes utilisateurs, itinérante via NFS.
- Administration par **clé SSH** ; connexion root par clé uniquement.
- **Script de mise à jour centralisé** du parc depuis la passerelle.

---

## Organisation du dépôt

```
minilab/
├── docs/        Documentation (Word) et schéma d'architecture
├── gw/          Configurations de la passerelle (pare-feu, NFS, VPN, réseau)
├── srv1/        Configurations du serveur maître (LDAP, DNS, DHCP, keepalived)
├── srv2/        Configurations du serveur esclave
├── clients/     Configurations clientes (nslcd, fstab, PAM)
└── scripts/     Script de mise à jour du parc
```

> ⚠️ **Sécurité :** aucune clé privée ni certificat n'est présent dans ce dépôt (voir `.gitignore`). Les fichiers de configuration sont fournis à titre de référence.

---

## Administration

- **Cockpit** (supervision système) : `https://192.168.15.253:9090`
- **LAM** (gestion des comptes LDAP) : `http://192.168.15.253/lam`
- **Mise à jour du parc** : `sudo /usr/local/sbin/maj-parc.sh`

La documentation technique détaillée (mise en œuvre, exploitation, PRA/PCA, retour d'expérience) est disponible dans le dossier [`docs/`](docs/).

---

*Projet réalisé dans le cadre d'une formation Systèmes & Réseaux.*
