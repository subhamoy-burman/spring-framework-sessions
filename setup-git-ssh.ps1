# Git SSH Setup Script for Windows PowerShell (Session-Only)
# This script starts ssh-agent for the current PowerShell session only
# No admin privileges required, no system-wide changes

Write-Host "Starting Git SSH configuration (session-only)..." -ForegroundColor Cyan

# 1. Start SSH agent for current session
Write-Host "`n[1/6] Starting SSH agent for current session..." -ForegroundColor Yellow

# Check if ssh-agent is already running in this session
$agentRunning = $false
if ($env:SSH_AGENT_PID) {
    $process = Get-Process -Id $env:SSH_AGENT_PID -ErrorAction SilentlyContinue
    if ($process -and $process.Name -eq "ssh-agent") {
        $agentRunning = $true
        Write-Host "SSH agent already running in this session (PID: $env:SSH_AGENT_PID)" -ForegroundColor Green
    }
}

if (-not $agentRunning) {
    try {
        # Start ssh-agent and capture output
        $agentOutput = ssh-agent
        
        # Parse and set environment variables for PowerShell
        foreach ($line in $agentOutput) {
            if ($line -match "SSH_AUTH_SOCK=([^;]+)") {
                $env:SSH_AUTH_SOCK = $matches[1]
            }
            if ($line -match "SSH_AGENT_PID=([0-9]+)") {
                $env:SSH_AGENT_PID = $matches[1]
            }
        }
        
        if ($env:SSH_AGENT_PID) {
            Write-Host "SSH agent started for this session (PID: $env:SSH_AGENT_PID)" -ForegroundColor Green
        } else {
            Write-Host "SSH agent started for this session" -ForegroundColor Green
        }
        Write-Host "Note: Agent will stop when you close this terminal" -ForegroundColor Yellow
    } catch {
        Write-Host "ERROR: Failed to start ssh-agent: $_" -ForegroundColor Red
        Write-Host "Make sure OpenSSH Client is installed (Windows Settings > Apps > Optional Features)" -ForegroundColor Yellow
        exit 1
    }
}

# 2. Add SSH private key
Write-Host "`n[2/6] Adding SSH private key..." -ForegroundColor Yellow
$sshKeyPath = "$env:USERPROFILE\.ssh\id_rsa_own_github"

if (-not (Test-Path $sshKeyPath)) {
    Write-Host "ERROR: SSH key not found at $sshKeyPath" -ForegroundColor Red
    exit 1
}

# Check if key is already added
$existingKeys = ssh-add -l 2>&1
if ($existingKeys -match "id_rsa_own_github") {
    Write-Host "SSH key already added to agent." -ForegroundColor Green
} else {
    try {
        ssh-add $sshKeyPath
        Write-Host "SSH key added successfully." -ForegroundColor Green
    } catch {
        Write-Host "ERROR: Failed to add SSH key: $_" -ForegroundColor Red
        exit 1
    }
}

# 3. Verify key is loaded
Write-Host "`n[3/6] Verifying loaded keys..." -ForegroundColor Yellow
ssh-add -l

# 4. Configure Git user name (local to this repository)
Write-Host "`n[4/6] Configuring Git user name (local)..." -ForegroundColor Yellow
git config --local user.name "subhamoy-burman"
Write-Host "Git user.name set to: subhamoy-burman" -ForegroundColor Green

# 5. Configure Git email (local to this repository)
Write-Host "`n[5/6] Configuring Git email (local)..." -ForegroundColor Yellow
git config --local user.email "subhamoy.2.burman@gmail.com"
Write-Host "Git user.email set to: subhamoy.2.burman@gmail.com" -ForegroundColor Green

# 6. Test GitHub SSH authentication
Write-Host "`n[6/6] Testing GitHub SSH authentication..." -ForegroundColor Yellow
Write-Host "(You should see: 'Hi subhamoy-burman! You've successfully authenticated...')" -ForegroundColor Cyan
ssh -T git@github.com 2>&1

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Git SSH setup complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "`nYou can now use Git with SSH authentication in this terminal session." -ForegroundColor White
Write-Host "Note: The ssh-agent will stop when you close this terminal." -ForegroundColor Yellow
Write-Host "      Run this script again in new terminal sessions as needed." -ForegroundColor Yellow

# How to run: .\setup-git-ssh.ps1
# No admin privileges required - works only for current session