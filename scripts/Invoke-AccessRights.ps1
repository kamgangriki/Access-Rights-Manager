# ============================================
# Invoke-AccessRights.ps1
# Gestion des droits d'accès par rôle
# Auteur : Riki Kamgang
# ============================================

param(
    [string]$UsersCsv = "..\data\users.csv",
    [string]$ResourcesCsv = "..\data\resources.csv",
    [string]$OutputHtml = "..\reports\access-rights-report.html",
    [string]$LogPath = "..\logs\access-rights.log",
    [ValidateSet("Attribuer","Revoquer","Auditer")]
    [string]$Action = "Auditer"
)

# ── FONCTIONS ──
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logLine = "[$timestamp] [$Level] $Message"
    Add-Content -Path $LogPath -Value $logLine
    switch ($Level) {
        "INFO"    { Write-Host $logLine -ForegroundColor Cyan }
        "SUCCESS" { Write-Host $logLine -ForegroundColor Green }
        "WARNING" { Write-Host $logLine -ForegroundColor Yellow }
        "ERROR"   { Write-Host $logLine -ForegroundColor Red }
    }
}

function Get-AccesParRole {
    param($Role, $Resource)
    switch ($Role) {
        "Admin"     { return $Resource.AccesAdmin }
        "Manager"   { return $Resource.AccesManager }
        "Standard"  { return $Resource.AccesStandard }
        "Stagiaire" { return $Resource.AccesStagiaire }
        default     { return "Aucun" }
    }
}

function Get-BadgeAcces {
    param($Acces)
    switch ($Acces) {
        "Lecture-Ecriture" { return "<span class='badge green'>✏️ Lecture-Écriture</span>" }
        "Lecture"          { return "<span class='badge blue'>👁️ Lecture</span>" }
        "Aucun"            { return "<span class='badge gray'>🚫 Aucun</span>" }
        default            { return "<span class='badge gray'>❓ Inconnu</span>" }
    }
}

function Get-BadgeRole {
    param($Role)
    switch ($Role) {
        "Admin"     { return "<span class='badge red'>🔑 Admin</span>" }
        "Manager"   { return "<span class='badge orange'>👔 Manager</span>" }
        "Standard"  { return "<span class='badge blue'>👤 Standard</span>" }
        "Stagiaire" { return "<span class='badge gray'>🎓 Stagiaire</span>" }
        default     { return "<span class='badge gray'>❓ Inconnu</span>" }
    }
}

function Get-BadgeType {
    param($Type)
    switch ($Type) {
        "Dossier"   { return "<span class='badge purple'>📁 Dossier</span>" }
        "Boite Mail"{ return "<span class='badge blue'>📧 Boîte Mail</span>" }
        "Teams"     { return "<span class='badge teal'>💬 Teams</span>" }
        default     { return "<span class='badge gray'>❓ Autre</span>" }
    }
}

# ── DÉBUT ──
Write-Host "=== Access Rights Manager ===" -ForegroundColor Cyan
Write-Host "Action : $Action" -ForegroundColor Yellow

New-Item -ItemType Directory -Path (Split-Path $LogPath) -Force | Out-Null
New-Item -ItemType Directory -Path (Split-Path $OutputHtml) -Force | Out-Null

Write-Log "Démarrage — Action : $Action" "INFO"

$users = Import-Csv -Path $UsersCsv -Delimiter ","
$resources = Import-Csv -Path $ResourcesCsv -Delimiter ","

Write-Log "$($users.Count) utilisateur(s) — $($resources.Count) ressource(s)" "INFO"

$results = @()

foreach ($user in $users) {
    $userAccess = @()

    foreach ($resource in $resources) {
        $acces = Get-AccesParRole -Role $user.Role -Resource $resource

        switch ($Action) {
            "Attribuer" {
                if ($acces -ne "Aucun") {
                    Write-Log "✅ Droits attribués : $($user.Utilisateur) → $($resource.Ressource) ($acces)" "SUCCESS"
                }
            }
            "Revoquer" {
                Write-Log "⚠️ Droits révoqués : $($user.Utilisateur) → $($resource.Ressource)" "WARNING"
            }
            "Auditer" {
                Write-Log "🔍 Audit : $($user.Utilisateur) → $($resource.Ressource) : $acces" "INFO"
            }
        }

        $userAccess += [PSCustomObject]@{
            Ressource   = $resource.Ressource
            Type        = $resource.Type
            Description = $resource.Description
            Acces       = $acces
        }
    }

    $results += [PSCustomObject]@{
        Utilisateur = $user.Utilisateur
        Email       = $user.Email
        Role        = $user.Role
        Departement = $user.Departement
        Acces       = $userAccess
        NbAcces     = ($userAccess | Where-Object { $_.Acces -ne "Aucun" }).Count
        NbRefus     = ($userAccess | Where-Object { $_.Acces -eq "Aucun" }).Count
    }
}

Write-Log "Traitement terminé — $($results.Count) utilisateur(s) analysé(s)" "SUCCESS"

# ── GÉNÉRATION HTML ──
Write-Host "`nGénération du rapport HTML..." -ForegroundColor Yellow

$dateGeneration = Get-Date -Format "dd/MM/yyyy à HH:mm"
$totalAcces = ($results | Measure-Object -Property NbAcces -Sum).Sum
$totalRefus = ($results | Measure-Object -Property NbRefus -Sum).Sum
$nbAdmins = ($results | Where-Object { $_.Role -eq "Admin" }).Count
$nbManagers = ($results | Where-Object { $_.Role -eq "Manager" }).Count

$userCards = ""
foreach ($r in $results) {
    $rolesBadge = Get-BadgeRole -Role $r.Role
    $accesRows = ""

    foreach ($a in $r.Acces) {
        $accesBadge = Get-BadgeAcces -Acces $a.Acces
        $typeBadge = Get-BadgeType -Type $a.Type
        $rowClass = if ($a.Acces -eq "Aucun") { "no-access" } elseif ($a.Acces -eq "Lecture-Ecriture") { "full-access" } else { "read-access" }
        $accesRows += "<tr class='$rowClass'>
            <td><strong>$($a.Ressource)</strong></td>
            <td>$typeBadge</td>
            <td>$($a.Description)</td>
            <td>$accesBadge</td>
        </tr>"
    }

    $userCards += "<div class='user-card'>
        <div class='user-header'>
            <div>
                <h3>👤 $($r.Utilisateur)</h3>
                <p>$($r.Email) — $($r.Departement)</p>
            </div>
            <div class='user-meta'>
                $rolesBadge
                <span class='badge green'>✅ $($r.NbAcces) accès</span>
                <span class='badge gray'>🚫 $($r.NbRefus) refus</span>
            </div>
        </div>
        <table>
            <tr><th>Ressource</th><th>Type</th><th>Description</th><th>Droits</th></tr>
            $accesRows
        </table>
    </div>"
}

# Matrice des droits par rôle
$matrixRows = ""
foreach ($resource in $resources) {
    $typeBadge = Get-BadgeType -Type $resource.Type
    $matrixRows += "<tr>
        <td><strong>$($resource.Ressource)</strong></td>
        <td>$typeBadge</td>
        <td>$(Get-BadgeAcces -Acces $resource.AccesAdmin)</td>
        <td>$(Get-BadgeAcces -Acces $resource.AccesManager)</td>
        <td>$(Get-BadgeAcces -Acces $resource.AccesStandard)</td>
        <td>$(Get-BadgeAcces -Acces $resource.AccesStagiaire)</td>
    </tr>"
}

$actionBadge = switch ($Action) {
    "Attribuer" { "<span class='badge green'>✅ Attribution</span>" }
    "Revoquer"  { "<span class='badge red'>🚫 Révocation</span>" }
    "Auditer"   { "<span class='badge blue'>🔍 Audit</span>" }
}

$html = @"
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Access Rights Manager</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: Segoe UI, sans-serif; background: #f0f2f5; }
        .header { background: linear-gradient(135deg, #1a237e, #0d47a1); color: white; padding: 25px 40px; }
        .header h1 { font-size: 26px; margin-bottom: 8px; }
        .header p { opacity: 0.8; font-size: 13px; }
        .container { max-width: 1200px; margin: 30px auto; padding: 0 20px; }
        .stats { display: flex; gap: 15px; margin-bottom: 25px; flex-wrap: wrap; }
        .stat { background: white; border-radius: 10px; padding: 20px 25px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); flex: 1; min-width: 140px; border-top: 4px solid #0d47a1; }
        .stat h2 { font-size: 32px; color: #0d47a1; margin-bottom: 5px; }
        .stat p { font-size: 13px; color: #666; }
        .stat.green { border-top-color: #388e3c; } .stat.green h2 { color: #388e3c; }
        .stat.red { border-top-color: #d32f2f; } .stat.red h2 { color: #d32f2f; }
        .stat.orange { border-top-color: #f57c00; } .stat.orange h2 { color: #f57c00; }
        .section { background: white; border-radius: 10px; padding: 25px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); margin-bottom: 25px; overflow-x: auto; }
        .section h2 { font-size: 16px; color: #0d47a1; margin-bottom: 15px; padding-bottom: 10px; border-bottom: 2px solid #e3f2fd; text-transform: uppercase; }
        .user-card { background: white; border-radius: 10px; padding: 25px; box-shadow: 0 2px 10px rgba(0,0,0,0.08); margin-bottom: 20px; }
        .user-header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 15px; flex-wrap: wrap; gap: 10px; }
        .user-header h3 { font-size: 18px; color: #1a237e; margin-bottom: 5px; }
        .user-header p { font-size: 13px; color: #666; }
        .user-meta { display: flex; gap: 8px; flex-wrap: wrap; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #0d47a1; color: white; padding: 10px 14px; text-align: left; font-size: 13px; }
        td { padding: 10px 14px; border-bottom: 1px solid #f0f0f0; font-size: 13px; }
        tr:hover { background: #f5f8ff; }
        .full-access { background: #f1f8e9; }
        .read-access { background: #e3f2fd; }
        .no-access { background: #fafafa; color: #999; }
        .badge { padding: 3px 10px; border-radius: 20px; font-size: 11px; font-weight: bold; color: white; display: inline-block; }
        .badge.green { background: #388e3c; }
        .badge.blue { background: #1565c0; }
        .badge.red { background: #d32f2f; }
        .badge.orange { background: #f57c00; }
        .badge.gray { background: #757575; }
        .badge.purple { background: #7b1fa2; }
        .badge.teal { background: #00796b; }
        .footer { text-align: center; color: #999; font-size: 12px; padding: 20px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🔑 Access Rights Manager</h1>
        <p>Action : $actionBadge &nbsp;|&nbsp; Généré le $dateGeneration &nbsp;|&nbsp; Administrateur : Riki Kamgang</p>
    </div>
    <div class="container">
        <div class="stats">
            <div class="stat"><h2>$($results.Count)</h2><p>Utilisateurs</p></div>
            <div class="stat"><h2>$($resources.Count)</h2><p>Ressources</p></div>
            <div class="stat green"><h2>$totalAcces</h2><p>Accès accordés</p></div>
            <div class="stat red"><h2>$totalRefus</h2><p>Accès refusés</p></div>
            <div class="stat orange"><h2>$nbAdmins</h2><p>Administrateurs</p></div>
            <div class="stat"><h2>$nbManagers</h2><p>Managers</p></div>
        </div>

        <div class="section">
            <h2>📊 Matrice des droits par rôle</h2>
            <table>
                <tr>
                    <th>Ressource</th>
                    <th>Type</th>
                    <th>🔑 Admin</th>
                    <th>👔 Manager</th>
                    <th>👤 Standard</th>
                    <th>🎓 Stagiaire</th>
                </tr>
                $matrixRows
            </table>
        </div>

        <h2 style="margin-bottom:15px; color:#0d47a1;">👤 Droits par utilisateur</h2>
        $userCards

        <p class="footer">Access-Rights-Manager — Riki Kamgang | github.com/kamgangriki | linkedin.com/in/rikikamgang</p>
    </div>
</body>
</html>
"@

$html | Out-File -FilePath $OutputHtml -Encoding UTF8
Write-Log "Rapport HTML généré : $OutputHtml" "SUCCESS"
Start-Process $OutputHtml
Write-Host "`n=== Terminé ! ===" -ForegroundColor Cyan
Write-Host "✅ Utilisateurs analysés : $($results.Count)" -ForegroundColor Green
Write-Host "✅ Accès accordés        : $totalAcces" -ForegroundColor Green
Write-Host "🚫 Accès refusés         : $totalRefus" -ForegroundColor Yellow
