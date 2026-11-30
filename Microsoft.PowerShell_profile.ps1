if (Get-Module -ListAvailable PSReadLine) {
    Import-Module PSReadLine
    Set-PSReadLineOption -EditMode Emacs
    Set-PSReadLineKeyHandler -Chord 'Shift+Tab' -Function AcceptSuggestion
}

if ($PWD.Path -eq "$env:SystemRoot\System32") {
    Set-Location ~
}

function prompt {
    # --- CONFIGURATION ---
    
    # 1. Colors
    # Options: Black, DarkBlue, DarkGreen, DarkCyan, DarkRed, DarkMagenta, DarkYellow, Gray, 
    #          DarkGray, Blue, Green, Cyan, Red, Magenta, Yellow, White
    $adminColor      = "Red"        # Color for [ADMIN] label
    $venvColor       = "Green"      # Virtual Env (.venv)
    $prefixColor     = "Gray"       # "PS" prefix
    $pathColor       = "Gray"       # Abbreviated parent directories
    $separatorColor  = "DarkGray"   # The "\" separator
    $currentDirColor = "White"      # The current folder name (full)
    $symbolColor     = "DarkGray"   # The $ or # symbol

    # 2. Settings
    $abbrev_len      = 3            # Length of abbreviated parent folders (e.g. 3 = "Doc")
    
    # --- LOGIC START ---
    # A. Check Admin Status
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]$currentUser
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    # B. Define Behavior based on Status
    if ($isAdmin) {
        $symbol = "#"
        $showTilde = $false  # Admin: See literal paths
    } else {
        $symbol = "$"
        $showTilde = $true   # User: See "~" if in home folder
    }

    # --- RENDER START ---

    # 1. Render [ADMIN] Label
    if ($isAdmin) {
        Write-Host "[ADMIN] " -ForegroundColor $adminColor -NoNewline
    }

    # 3. Render PS Prefix
    Write-Host "PS " -ForegroundColor $prefixColor -NoNewline

    # 4. Path Processing
    $fullPath = $pwd.Path
    $homeDir = $HOME

    # Handle Tilde Logic
    if ($showTilde -and $fullPath.StartsWith($homeDir)) {
        $path = $fullPath.Replace($homeDir, "~")
    } else {
        $path = $fullPath
    }

    # Split path into parts
    $parts = $path -split '\\'
    $count = $parts.Count

    # 5. Render Path Loop
    for ($i = 0; $i -lt $count; $i++) {
        $part = $parts[$i]

        # IF it is the Current Directory (Last part) -> Print Full & Highlighted
        if ($i -eq $count - 1) {
            Write-Host $part -ForegroundColor $currentDirColor -NoNewline
        }
        # ELSE (Parent Directories) -> Abbreviate & Color
        else {
            # Don't abbreviate "~" or drive letters like "C:"
            if ($part -eq "~" -or $part -match "^[a-zA-Z]:$") {
                $displayPart = $part
            }
            # Abbreviate normal folders if they are longer than limit
            elseif ($part.Length -gt $abbrev_len) { 
                $displayPart = $part.Substring(0, $abbrev_len) 
            } else { 
                $displayPart = $part 
            }
            
            Write-Host $displayPart -ForegroundColor $pathColor -NoNewline
            Write-Host "\" -ForegroundColor $separatorColor -NoNewline
        }
    }

    Write-Host ""

    # 6. Render Symbol ($ or #)
    Write-Host "$symbol" -ForegroundColor $symbolColor -NoNewline
    
    # Return a single space for the cursor
    " "
}
