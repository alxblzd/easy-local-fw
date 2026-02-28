FIREWALL QUICK NOTES — prod-edge-hez-01

BUT / OBJECTIF
- Contrôler uniquement le trafic SORTANT (OUTPUT).
- SSH (22) et HAProxy (80/443 entrants) ne sont pas touchés.
- 3 modes: strict / maintenance / open.

SCRIPT
- Emplacement : /usr/local/bin/firewall.sh
- Commandes :
  - sudo firewall.sh strict       => DMZ (OUTPUT DROP), pas de web sortant
  - sudo firewall.sh maintenance  => comme strict + ouvre 80/443 sortant (updates)
  - sudo firewall.sh open         => tout autorisé (OUTPUT ACCEPT)

APT HOOKS (auto maintenance pendant apt/unattended-upgrades)
- Fichier : /etc/apt/apt.conf.d/99-firewall-maintenance
- Contenu :
  APT::Update::Pre-Invoke { "/usr/local/bin/firewall.sh maintenance"; };
  APT::Update::Post-Invoke-Success { "/usr/local/bin/firewall.sh strict"; };
  DPkg::Pre-Invoke { "/usr/local/bin/firewall.sh maintenance"; };
  DPkg::Post-Invoke { "/usr/local/bin/firewall.sh strict"; };

VERIF
- IPv4 : sudo iptables -L OUTPUT -n
- IPv6 : sudo ip6tables -L OUTPUT -n
- policy DROP => strict/maintenance
- policy ACCEPT => open

RESET D’URGENCE (tout ouvrir si problème)
sudo iptables -F
sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P OUTPUT ACCEPT
sudo ip6tables -F
sudo ip6tables -P INPUT ACCEPT
sudo ip6tables -P FORWARD ACCEPT
sudo ip6tables -P OUTPUT ACCEPT
