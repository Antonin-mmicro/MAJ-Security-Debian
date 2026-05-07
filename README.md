# Script de mises à jour de sécurité Debian

Script Bash permettant d'**appliquer automatiquement les mises à jour de sécurité** sur un système Debian, en configurant dynamiquement le dépôt security correspondant à la version détectée.

Le script combine :
- La détection automatique de la **version Debian** (codename)
- La création d'un fichier **sources.list dédié** aux mises à jour de sécurité
- L'exécution ciblée d'`apt update` et `apt upgrade` **uniquement sur le dépôt security**

---

## ✨ Fonctionnalités

- Vérification des droits root
- Vérification que le système est bien une distribution Debian
- Détection automatique du codename Debian (`bookworm`, `bullseye`, etc.) via `lsb_release` ou `/etc/os-release`
- Création du fichier `/etc/apt/sources.list.d/security.list` avec les composants `main contrib non-free non-free-firmware`
- Mise à jour ciblée : seul le dépôt security est interrogé (isolation via les options APT)
- Comptage des mises à jour de sécurité disponibles avant installation
- Installation silencieuse des mises à jour avec gestion d'erreurs

---

## 🖥️ Déroulement

Le script suit 4 étapes principales :

- **Vérifications préalables**
  Contrôle les droits root et vérifie que le système est Debian

- **Détection de la version**
  Récupère le codename Debian via `lsb_release` ou `/etc/os-release`

- **Configuration du dépôt security**
  Crée le fichier `/etc/apt/sources.list.d/security.list` adapté à la version détectée

- **Application des mises à jour**
  Interroge uniquement le dépôt security, compte les mises à jour disponibles et les installe si nécessaire

---

## 🚀 Utilisation

### 1. Lancer le script

⚠️ **Le script doit être exécuté en tant que root**

```bash
sudo bash security_update.sh
```

Sans les droits root, le script s'arrêtera immédiatement.

---

### 2. Résultats possibles

| Résultat | Signification |
|---|---|
| `Systeme deja a jour` | Aucune mise à jour de sécurité disponible |
| `X mise(s) a jour de securite disponible(s)` | Des mises à jour ont été détectées et installées |
| `Failed to update package lists` | Échec de la connexion au dépôt security |
| `Failed to upgrade packages` | Échec de l'installation des mises à jour |

---

### 3. Déploiement via RMM / Cron

Le script est conçu pour fonctionner de manière non interactive. Il peut être planifié via cron ou déployé via un outil RMM :

```bash
# Exemple cron : tous les jours à 3h du matin
0 3 * * * /root/security_update.sh >> /var/log/security_update.log 2>&1
```

---

## ⚠️ Prérequis

- Debian (toute version supportée : `bullseye`, `bookworm`, etc.)
- Droits root
- Accès à Internet (dépôt `security.debian.org`)
- `lsb_release` ou `/etc/os-release` disponible pour la détection de version

---

## 📂 Structure du projet

```
.
└── security_update.sh
```

Le script crée automatiquement le fichier suivant lors de l'exécution :

```
/etc/apt/sources.list.d/security.list
```

---

## ⚙️ Configuration

Le dépôt security généré suit le format suivant :

```
deb http://security.debian.org/debian-security <codename>-security main contrib non-free non-free-firmware
```

Le codename est détecté automatiquement. Les options APT utilisées isolent la mise à jour au seul dépôt security, sans impacter les autres sources configurées sur le système.

---

## 🔐 Sécurité & avertissements

⚠️ Ce script **modifie la configuration APT** et **installe des paquets automatiquement**.

- Le fichier `/etc/apt/sources.list.d/security.list` est écrasé à chaque exécution
- Les mises à jour sont installées sans confirmation (`-y`)
- En cas de mise à jour du noyau, un redémarrage manuel peut être nécessaire
- Certaines mises à jour peuvent redémarrer des services en production

L'utilisation se fait **à vos propres risques**.

---

## 🧠 Détails techniques

- Script Bash avec `set -euo pipefail` (arrêt strict en cas d'erreur)
- Détection du codename via `lsb_release -cs` avec fallback sur `/etc/os-release`
- Isolation APT via les options `-o Dir::Etc::SourceList` et `-o Dir::Etc::SourceParts=/dev/null`
- Comptage des mises à jour via `apt list --upgradable` filtré sur `-security`
- Gestion d'erreurs par blocs try/catch Bash (`{ ... } || { ... }`)

---

## 📜 Licence

Projet fourni **tel quel**, sans garantie.

Utilisation libre à des fins personnelles ou éducatives.

---

## 🧨 Disclaimer

Ce logiciel modifie la configuration APT et installe des paquets système.

L'auteur ne pourra être tenu responsable :
- d'une instabilité système suite à une mise à jour
- d'une interruption de service
- d'une incompatibilité introduite par un paquet mis à jour