<#
.SYNOPSIS
  Verifie l'environnement du cours FYC : Docker, Ollama, modeles, pgvector, cle d'IA en ligne.

.DESCRIPTION
  Un message par point, avec [OK], [AVERT] (a regarder) ou [ECHEC] (a corriger avant
  la seance 1), et la commande qui corrige. Le code de sortie vaut 0 s'il n'y a aucun
  echec, 1 sinon. Le script ne modifie rien : il ne lance ni ne telecharge rien, sauf
  l'image curlimages/curl la premiere fois (controle 3 du guide).

  Ecrit en ASCII (sans accents) a dessein : Windows PowerShell 5.1 lit mal un fichier
  UTF-8 sans BOM. Compatible Windows PowerShell 5.1 et PowerShell 7.

  Lancement, depuis le dossier du script ou du TP (le .env du dossier courant est lu) :
    powershell -ExecutionPolicy Bypass -File .\verifier-env.ps1

  Ce que le script lit : le fichier .env du dossier courant (LLM_OLLAMA_MODEL,
  LLM_HTTP_API_KEY, LLM_HTTP_BASE_URL) et la variable d'environnement LLM_HTTP_API_KEY.
  Si une cle est presente, elle est envoyee au fournisseur (GET /models), uniquement pour
  la tester. Elle n'est jamais affichee.
#>
param(
    [string]$OllamaUrl = "http://localhost:11434",
    [string]$Model = "",
    [string]$EmbeddingModel = "embeddinggemma",
    [string]$Container = "fyc-pgvector",
    [string]$EnvFile = ".env",
    [string]$HttpBaseUrl = "",
    [switch]$SkipGeneration
)

$script:fails = 0
$script:warns = 0

function Write-Result {
    param([string]$Status, [string]$Message, [string]$Fix = "")
    $color = "Gray"
    if ($Status -eq "OK") { $color = "Green" }
    elseif ($Status -eq "AVERT") { $color = "Yellow"; $script:warns++ }
    elseif ($Status -eq "ECHEC") { $color = "Red"; $script:fails++ }
    Write-Host ("[{0}] {1}" -f $Status, $Message) -ForegroundColor $color
    if ($Fix -ne "") { Write-Host ("        -> {0}" -f $Fix) }
}

function Invoke-Native {
    param([string]$Exe, [string[]]$Arguments)
    $out = ""
    try {
        $out = (& $Exe @Arguments 2>&1 | Out-String).Trim()
    } catch {
        return @{ Code = -1; Out = $_.Exception.Message }
    }
    return @{ Code = $LASTEXITCODE; Out = $out }
}

function FirstLine {
    param([string]$Text)
    if (-not $Text) { return "" }
    return ($Text -split "`r?`n")[0]
}

# --- Lecture du .env (un seul fichier, les variables du cours seulement) -------------
$envValues = @{}
if (Test-Path $EnvFile) {
    foreach ($line in Get-Content $EnvFile) {
        if ($line -match '^\s*(LLM_[A-Z_]+)\s*=\s*(.*?)\s*$') {
            $envValues[$Matches[1]] = $Matches[2].Trim('"').Trim("'")
        }
    }
}

if ($Model -eq "") {
    if ($envValues.ContainsKey("LLM_OLLAMA_MODEL") -and $envValues["LLM_OLLAMA_MODEL"] -ne "") {
        $Model = $envValues["LLM_OLLAMA_MODEL"]
    } else {
        $Model = "llama3.2:3b"
    }
}

Write-Host ""
Write-Host "Verification de l'environnement FYC (modele de chat : $Model)"
Write-Host ""

# --- 1. Docker ------------------------------------------------------------------------
$dockerOk = $false
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Write-Result "ECHEC" "Docker : la commande docker est introuvable." "Installez Docker Desktop (guide, etape 1), puis ouvrez une nouvelle fenetre PowerShell."
} else {
    $r = Invoke-Native "docker" @("version", "--format", "{{.Server.Version}}")
    if ($r.Code -eq 0 -and $r.Out -ne "") {
        $dockerOk = $true
        $compose = Invoke-Native "docker" @("compose", "version", "--short")
        if ($compose.Code -eq 0) {
            Write-Result "OK" ("Docker repond (serveur {0}, compose {1})." -f (FirstLine $r.Out), (FirstLine $compose.Out))
        } else {
            Write-Result "OK" ("Docker repond (serveur {0})." -f (FirstLine $r.Out))
            Write-Result "AVERT" "docker compose est introuvable." "Mettez Docker Desktop a jour : la commande docker compose en fait partie."
        }
    } else {
        Write-Result "ECHEC" ("Docker est installe mais ne repond pas : {0}" -f (FirstLine $r.Out)) "Lancez Docker Desktop et attendez qu'il soit demarre, puis relancez ce script."
    }
}

# --- 2. Ollama et ses modeles ---------------------------------------------------------
$ollamaOk = $false
$models = @()
$version = $null
try {
    $version = (Invoke-RestMethod -Uri "$OllamaUrl/api/version" -TimeoutSec 10 -ErrorAction Stop).version
} catch {
    Write-Result "ECHEC" "Ollama ne repond pas sur $OllamaUrl." "Lancez Ollama depuis le menu Demarrer (icone dans la barre des taches), puis relancez ce script."
}

if ($version) {
    $ollamaOk = $true
    Write-Result "OK" "Ollama repond (version $version)."
    try {
        if ([version]($version -replace '[^0-9.].*$', '') -lt [version]"0.11.10") {
            Write-Result "AVERT" "Ollama $version est ancien : embeddinggemma demande la version 0.11.10 ou plus." "Mettez Ollama a jour (ollama.com/download)."
        }
    } catch { }

    try {
        $tags = Invoke-RestMethod -Uri "$OllamaUrl/api/tags" -TimeoutSec 10 -ErrorAction Stop
        $models = @($tags.models | ForEach-Object { $_.name })
    } catch {
        Write-Result "ECHEC" "Ollama repond, mais la liste des modeles est illisible." "Relancez Ollama."
    }

    $chatFound = $false
    foreach ($name in $models) { if ($name -eq $Model -or $name -eq "$Model`:latest") { $chatFound = $true } }
    if ($chatFound) {
        Write-Result "OK" "Modele de chat installe : $Model."
    } else {
        Write-Result "ECHEC" "Modele de chat absent : $Model." "ollama pull $Model   (machine de moins de 16 Go : ollama pull llama3.2:1b, guide etape 2.2)"
    }

    $embFound = $false
    foreach ($name in $models) { if ($name -eq $EmbeddingModel -or $name -like "$EmbeddingModel`:*") { $embFound = $true } }
    if ($embFound) {
        Write-Result "OK" "Modele d'embeddings installe : $EmbeddingModel."
    } else {
        Write-Result "ECHEC" "Modele d'embeddings absent : $EmbeddingModel (utilise des la seance 2)." "ollama pull $EmbeddingModel"
    }
}

# --- 3. Premier appel au modele : fonctionne-t-il, et sur quoi tourne-t-il ? --------
if ($ollamaOk -and -not $SkipGeneration) {
    $modelUsable = $false
    foreach ($name in $models) { if ($name -eq $Model -or $name -eq "$Model`:latest") { $modelUsable = $true } }
    if ($modelUsable) {
        Write-Host "        (appel au modele, la premiere fois il se charge : jusqu'a une minute)"
        $body = @{ model = $Model; prompt = "Dis bonjour en une phrase."; stream = $false; options = @{ num_predict = 24 } } | ConvertTo-Json -Depth 4
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        $answer = $null
        try {
            $answer = Invoke-RestMethod -Uri "$OllamaUrl/api/generate" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 240 -ErrorAction Stop
        } catch {
            Write-Result "ECHEC" ("Le modele {0} ne repond pas a un appel : {1}" -f $Model, (FirstLine $_.Exception.Message)) "Regardez la memoire disponible, ou essayez le modele leger : ollama pull llama3.2:1b"
        }
        $watch.Stop()
        if ($answer -and $answer.response) {
            $secs = [math]::Round($watch.Elapsed.TotalSeconds, 1)
            $text = ($answer.response -replace '\s+', ' ').Trim()
            if ($text.Length -gt 60) { $text = $text.Substring(0, 60) + "..." }
            if ($secs -gt 30) {
                Write-Result "AVERT" "Le modele a repondu en $secs s : c'est le chargement initial, mais trop long pour certains delais d'attente." "Refaites un appel de test avant chaque TP (guide, etape 2)."
            } else {
                Write-Result "OK" "Le modele repond en $secs s : $text"
            }

            try {
                $ps = Invoke-RestMethod -Uri "$OllamaUrl/api/ps" -TimeoutSec 10 -ErrorAction Stop
                $loaded = $ps.models | Where-Object { $_.name -eq $Model -or $_.name -eq "$Model`:latest" } | Select-Object -First 1
                if ($loaded) {
                    $totalGo = [math]::Round($loaded.size / 1GB, 1)
                    $where = "processeur (CPU)"
                    if ($loaded.size_vram -gt 0 -and $loaded.size_vram -ge $loaded.size) { $where = "carte graphique (GPU)" }
                    elseif ($loaded.size_vram -gt 0) { $where = "carte graphique et processeur" }
                    Write-Result "INFO" ("Charge en memoire : {0} Go, sur {1}." -f $totalGo, $where)
                    if ($loaded.context_length) {
                        if ([int]$loaded.context_length -lt 8192) {
                            Write-Result "AVERT" ("Fenetre de contexte : {0} tokens, le guide conseille 8192." -f $loaded.context_length) "Variable OLLAMA_CONTEXT_LENGTH=8192, puis relancez Ollama (guide, etape 2.1)."
                        } else {
                            Write-Result "OK" ("Fenetre de contexte : {0} tokens." -f $loaded.context_length)
                        }
                    }
                }
            } catch { }
        } elseif (-not $answer) {
            # l'echec a deja ete signale
        } else {
            Write-Result "ECHEC" "Le modele a repondu sans texte." "Relancez Ollama, puis ce script."
        }
    }
}

# --- 4. Ollama vu depuis un conteneur (le chemin des TP) ------------------------------
if ($dockerOk -and $ollamaOk) {
    $port = ([uri]$OllamaUrl).Port
    Write-Host "        (conteneur de test : la premiere fois, Docker telecharge l'image curlimages/curl)"
    $r = Invoke-Native "docker" @("run", "--rm", "curlimages/curl", "-s", "-o", "/dev/null", "-w", "%{http_code}", "--max-time", "15", "http://host.docker.internal:$port/api/tags")
    # Au premier lancement, la sortie contient aussi les messages de telechargement de l'image :
    # on cherche donc le code 200 seul sur sa ligne, et on affiche la derniere ligne en cas d'echec.
    if ($r.Code -eq 0 -and $r.Out -match '(?m)^\s*200\s*$') {
        Write-Result "OK" "Un conteneur joint Ollama (host.docker.internal:$port)."
    } else {
        Write-Result "ECHEC" ("Un conteneur ne joint pas Ollama (reponse : {0})." -f ($r.Out -split "`r?`n")[-1]) "Relancez Ollama, puis Docker Desktop (guide, etape 5, controle 3)."
    }
} else {
    Write-Result "AVERT" "Ollama vu depuis un conteneur : controle ignore (il faut Docker et Ollama qui repondent)."
}

# --- 5. PostgreSQL avec pgvector ---------------------------------------------------------
if ($dockerOk) {
    $r = Invoke-Native "docker" @("inspect", "-f", "{{.State.Running}}", $Container)
    if ($r.Code -ne 0 -or $r.Out -ne "true") {
        Write-Result "ECHEC" "La base $Container ne tourne pas." "Dans le dossier fyc-env : docker compose up -d --wait   (guide, etape 3)"
    } else {
        $r = Invoke-Native "docker" @("exec", $Container, "psql", "-U", "noteflow", "-d", "noteflow", "-tA", "-c", "SELECT extversion FROM pg_extension WHERE extname = 'vector';")
        if ($r.Code -ne 0) {
            Write-Result "ECHEC" ("La base ne repond pas : {0}" -f (FirstLine $r.Out)) "Patientez quelques secondes (docker compose up -d --wait attend que la base soit prete), puis relancez."
        } elseif ($r.Out -eq "") {
            Write-Result "ECHEC" "La base repond, mais l'extension pgvector n'est pas creee." "docker exec $Container psql -U noteflow -d noteflow -c `"CREATE EXTENSION IF NOT EXISTS vector;`""
        } elseif ($r.Out -eq "0.8.7") {
            Write-Result "OK" "pgvector 0.8.7 est actif dans la base noteflow."
        } else {
            Write-Result "AVERT" ("pgvector {0} est actif, le cours est ecrit pour 0.8.7." -f (FirstLine $r.Out)) "Verifiez l'image dans docker-compose.yml : pgvector/pgvector:0.8.7-pg18"
        }
    }
} else {
    Write-Result "AVERT" "pgvector : controle ignore (Docker ne repond pas)."
}

# --- 6. Memoire de la machine ----------------------------------------------------------------
$ramGo = $null
try {
    if ($PSVersionTable.PSVersion.Major -lt 6 -or $IsWindows) {
        $ramGo = [math]::Round((Get-CimInstance Win32_ComputerSystem -ErrorAction Stop).TotalPhysicalMemory / 1GB, 1)
    } elseif (Test-Path "/proc/meminfo") {
        $kb = ((Get-Content "/proc/meminfo" | Where-Object { $_ -match '^MemTotal:' }) -replace '[^0-9]', '')
        $ramGo = [math]::Round([double]$kb / 1MB, 1)
    }
} catch { }
if ($ramGo) {
    if ($ramGo -lt 16 -and $Model -ne "llama3.2:1b") {
        Write-Result "AVERT" ("Memoire : {0} Go, moins de 16 Go." -f $ramGo) "Prenez le modele leger : ollama pull llama3.2:1b, et LLM_OLLAMA_MODEL=llama3.2:1b dans le .env des TP (guide, etape 2.2)."
    } else {
        Write-Result "OK" ("Memoire : {0} Go." -f $ramGo)
    }
} else {
    Write-Result "INFO" "Memoire : non lisible sur cette machine."
}

# --- 7. Cle d'IA en ligne (facultative) --------------------------------------------------
$key = $env:LLM_HTTP_API_KEY
if (-not $key -and $envValues.ContainsKey("LLM_HTTP_API_KEY")) { $key = $envValues["LLM_HTTP_API_KEY"] }
if ($HttpBaseUrl -eq "") {
    if ($envValues.ContainsKey("LLM_HTTP_BASE_URL") -and $envValues["LLM_HTTP_BASE_URL"] -ne "") { $HttpBaseUrl = $envValues["LLM_HTTP_BASE_URL"] }
    else { $HttpBaseUrl = "https://api.mistral.ai/v1" }
}
if (-not $key) {
    Write-Result "INFO" "Cle d'IA en ligne : aucune. C'est facultatif, tous les TP marchent avec Ollama."
} elseif ($key -like "votre_cl*") {
    Write-Result "AVERT" "Cle d'IA en ligne : la valeur d'exemple n'a pas ete remplacee." "Mettez votre cle dans LLM_HTTP_API_KEY (guide, etape 4), ou videz la ligne."
} else {
    try {
        Invoke-RestMethod -Uri "$HttpBaseUrl/models" -Headers @{ Authorization = "Bearer $key" } -TimeoutSec 20 -ErrorAction Stop | Out-Null
        Write-Result "OK" "Cle d'IA en ligne acceptee par $HttpBaseUrl."
    } catch {
        $code = $null
        try { $code = [int]$_.Exception.Response.StatusCode } catch { }
        if ($code -eq 401 -or $code -eq 403) {
            Write-Result "ECHEC" "Cle d'IA en ligne refusee (code $code)." "Recopiez la cle depuis console.mistral.ai (guide, etape 4), sans espace ni guillemet."
        } else {
            Write-Result "AVERT" ("Cle d'IA en ligne : le fournisseur n'a pas pu etre joint ({0})." -f (FirstLine $_.Exception.Message)) "Verifiez la connexion Internet, puis relancez."
        }
    }
}

# --- Bilan ---------------------------------------------------------------------------------
Write-Host ""
if ($script:fails -eq 0) {
    if ($script:warns -eq 0) {
        Write-Host "Tout est en place." -ForegroundColor Green
    } else {
        Write-Host ("Aucun echec, {0} point(s) a regarder (AVERT)." -f $script:warns) -ForegroundColor Yellow
    }
    exit 0
}
Write-Host ("{0} echec(s) a corriger avant la seance 1. Corrigez, puis relancez le script." -f $script:fails) -ForegroundColor Red
exit 1
