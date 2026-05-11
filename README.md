# 🔑 Access-Rights-Manager

Système de gestion des droits d'accès par rôle en PowerShell. Audite, attribue et révoque les accès aux ressources partagées (dossiers, boîtes mail, Teams) selon une matrice de droits par rôle — avec génération d'un rapport HTML professionnel.

> 💡 Projet développé dans le cadre de ma formation en Mastère 2 Architecte Système Réseau et Sécurité, simulant la gestion des droits d'accès réalisée en entreprise par les administrateurs systèmes Microsoft 365 / Azure AD.

---

## 📋 Fonctionnalités

| Fonctionnalité | Description |
|----------------|-------------|
| 🔍 **Audit** | Analyse les droits actuels de chaque utilisateur |
| ✅ **Attribution** | Attribue les droits selon le rôle de l'utilisateur |
| 🚫 **Révocation** | Révoque tous les accès d'un utilisateur |
| 📊 **Matrice des droits** | Vue globale des droits par rôle et ressource |
| 👤 **Fiche utilisateur** | Détail des accès par utilisateur |
| 📝 **Journalisation** | Log horodaté de chaque action |

---

## 📁 Structure du projet
Access-Rights-Manager/
│
├── scripts/
│   └── Invoke-AccessRights.ps1      # Script principal
├── data/
│   ├── users.csv                    # Utilisateurs et leurs rôles
│   └── resources.csv                # Ressources et droits par rôle
├── reports/
│   └── access-rights-report.html   # Rapport HTML généré
└── logs/
└── access-rights.log            # Journal des actions

---

## 👥 Rôles disponibles

| Rôle | Description | Niveau d'accès |
|------|-------------|----------------|
| 🔑 **Admin** | Administrateur système | Lecture-Écriture sur tout |
| 👔 **Manager** | Manager d'équipe | Lecture-Écriture étendu |
| 👤 **Standard** | Employé standard | Accès limité |
| 🎓 **Stagiaire** | Stagiaire | Accès minimal |

---

## 📄 Format des fichiers CSV

### users.csv
```csv
Utilisateur,Email,Role,Departement
Riki Kamgang,riki.kamgang@entreprise.fr,Admin,IT
Alice Martin,alice.martin@entreprise.fr,Manager,RH
Bob Dupont,bob.dupont@entreprise.fr,Standard,Finance
David Petit,david.petit@entreprise.fr,Stagiaire,Marketing
```

### resources.csv
```csv
Ressource,Type,Description,AccesAdmin,AccesManager,AccesStandard,AccesStagiaire
Dossier-IT,Dossier,Dossier partage IT,Lecture-Ecriture,Lecture,Aucun,Aucun
Dossier-General,Dossier,Dossier partage general,Lecture-Ecriture,Lecture-Ecriture,Lecture-Ecriture,Lecture
Teams-General,Teams,Canal Teams general,Lecture-Ecriture,Lecture-Ecriture,Lecture-Ecriture,Lecture
```

---

## ⚙️ Prérequis

- Windows 10 / 11
- PowerShell 5.1 ou PowerShell 7+
- *(En production)* Module Microsoft.Graph
- Aucune dépendance externe pour la version simulation

---

## 🚀 Installation

```powershell
# Cloner le repo
git clone https://github.com/kamgangriki/Access-Rights-Manager.git
cd Access-Rights-Manager

# Autoriser l'exécution des scripts
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

---

## 📖 Utilisation

### Mode Audit (défaut)
```powershell
cd scripts
.\Invoke-AccessRights.ps1 -Action "Auditer"
```

### Mode Attribution
```powershell
.\Invoke-AccessRights.ps1 -Action "Attribuer"
```

### Mode Révocation
```powershell
.\Invoke-AccessRights.ps1 -Action "Revoquer"
```

**Résultat dans le terminal :**
=== Access Rights Manager ===
Action : Auditer
[2026-05-11 13:10:00] [INFO] 6 utilisateur(s) — 7 ressource(s)
[2026-05-11 13:10:00] [INFO] Audit : Riki Kamgang → Dossier-IT : Lecture-Ecriture
[2026-05-11 13:10:00] [INFO] Audit : David Petit → Dossier-IT : Aucun
[2026-05-11 13:10:00] [SUCCESS] Traitement terminé — 6 utilisateur(s) analysé(s)
=== Terminé ! ===
✅ Utilisateurs analysés : 6
✅ Accès accordés        : 33
🚫 Accès refusés         : 9

---

## 📊 Aperçu du rapport HTML

Le rapport généré affiche :

- 📊 **6 cartes de statistiques** : utilisateurs, ressources, accès accordés, refusés, admins, managers
- 📋 **Matrice des droits** : vue globale par rôle et ressource
- 👤 **Fiches utilisateurs** détaillées avec :
  - Badge de rôle coloré (Admin, Manager, Standard, Stagiaire)
  - Tableau des droits par ressource
  - 🟢 Lignes vertes pour Lecture-Écriture
  - 🔵 Lignes bleues pour Lecture seule
  - ⚪ Lignes grises pour Aucun accès

---

## 🔧 En production avec Microsoft Graph API

```powershell
# Connexion
Connect-MgGraph -Scopes "User.ReadWrite.All", "Group.ReadWrite.All"

# Attribuer un utilisateur à un groupe (ressource)
New-MgGroupMember -GroupId "group-id" -DirectoryObjectId "user-id"

# Révoquer l'accès d'un groupe
Remove-MgGroupMemberByRef -GroupId "group-id" -DirectoryObjectId "user-id"

# Vérifier les groupes d'un utilisateur
Get-MgUserMemberOf -UserId "user@entreprise.fr"
```

---

## 🛠️ Technologies utilisées

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![Microsoft 365](https://img.shields.io/badge/Microsoft_365-D83B01?style=for-the-badge&logo=microsoft-office&logoColor=white)
![Azure AD](https://img.shields.io/badge/Azure_AD-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSV](https://img.shields.io/badge/CSV-217346?style=for-the-badge&logo=microsoft-excel&logoColor=white)

---

## 🔮 Évolutions prévues

- [ ] Connexion réelle à **Microsoft Graph API**
- [ ] Gestion des permissions SharePoint
- [ ] Intégration avec Active Directory on-premise
- [ ] Alertes sur les accès anormaux
- [ ] Export PDF du rapport
- [ ] Interface graphique PowerShell (WPF)

---

## 👤 Auteur

**Riki Kamgang**
- 📧 rikikamgang@gmail.com
- 💼 [LinkedIn](https://linkedin.com/in/rikikamgang)
- 🐙 [GitHub](https://github.com/kamgangriki)
- 🎓 Mastère 2 Architecte Système Réseau et Sécurité — PMN Paris

---

## 📄 Licence

Ce projet est sous licence MIT — libre d'utilisation et de modification.
