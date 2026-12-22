<#
.SYNOPSIS
Checks Firebase push token registration on T9A and sends a test push notification
without saving or exposing credentials.

.EXAMPLE
.\tool\send_test_push.ps1
.\tool\send_test_push.ps1 -Endpoint "/api/Push/send" -AlsoBell:$true
#>
param(
    [ValidateSet("/api/Push/test", "/api/Push/send")]
    [string]$Endpoint = "/api/Push/test",
    [string]$Title = "T9A Test Push",
    [string]$Body = "Hello! Firebase push notifications are working.",
    [string]$TargetUserId = "",
    [bool]$AlsoBell = $true
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$BaseUrl = "https://api.tknowage.in"

function Normalize-Mobile([string]$Value) {
    $trimmed = $Value.Trim()
    $digits = ($trimmed -replace '\D', '')
    if ($digits.Length -eq 12 -and $digits.StartsWith("91")) { return $digits.Substring(2) }
    if ($digits.Length -eq 11 -and $digits.StartsWith("0")) { return $digits.Substring(1) }
    if ($digits.Length -eq 10) { return $digits }
    return $trimmed
}

function Invoke-ApiJson {
    param(
        [string]$Method,
        [string]$Path,
        [object]$Body = $null,
        [string]$Token = ""
    )

    $headers = @{ "Accept" = "application/json" }
    if ($Token) {
        $headers["Authorization"] = "Bearer $Token"
    }

    $params = @{
        Uri         = "$BaseUrl$Path"
        Method      = $Method
        Headers     = $headers
        TimeoutSec  = 25
        ErrorAction = "Stop"
    }
    if ($null -ne $Body) {
        $params["ContentType"] = "application/json"
        $params["Body"] = ($Body | ConvertTo-Json -Depth 10)
    }

    try {
        $resp = Invoke-WebRequest @params -UseBasicParsing
        $parsed = $null
        if ($resp.Content) {
            try { $parsed = $resp.Content | ConvertFrom-Json } catch { $parsed = $resp.Content }
        }
        return @{ Status = [int]$resp.StatusCode; Data = $parsed; Error = $null }
    } catch {
        $statusCode = 0
        $errBody = $null
        if ($_.Exception.Response) {
            try { $statusCode = [int]$_.Exception.Response.StatusCode } catch {}
            try {
                $stream = $_.Exception.Response.GetResponseStream()
                if ($stream) {
                    $reader = New-Object System.IO.StreamReader($stream)
                    try {
                        if ($stream.CanSeek) { $stream.Position = 0 }
                        $rawText = $reader.ReadToEnd()
                    } finally {
                        $reader.Dispose()
                    }
                    if ($rawText) {
                        try { $errBody = $rawText | ConvertFrom-Json } catch { $errBody = $rawText }
                    }
                }
            } catch {}
            if ($null -eq $errBody -and $_.ErrorDetails -and $_.ErrorDetails.Message) {
                $rawDetails = [string]$_.ErrorDetails.Message
                if ($rawDetails.Trim()) {
                    try { $errBody = $rawDetails | ConvertFrom-Json } catch { $errBody = $rawDetails }
                }
            }
        }
        return @{ Status = $statusCode; Data = $errBody; Error = $_.Exception.Message }
    }
}

function Extract-Token([object]$Payload) {
    if ($null -eq $Payload) { return $null }
    if ($Payload.token) { return [string]$Payload.token }
    if ($Payload.data -and $Payload.data.token) { return [string]$Payload.data.token }
    if ($Payload.data -and $Payload.data.profile -and $Payload.data.profile.token) {
        return [string]$Payload.data.profile.token
    }
    return $null
}

function Format-ApiError([object]$Data, [string]$Fallback) {
    if ($null -eq $Data) { return $Fallback }
    if ($Data -is [string]) {
        $trimmed = $Data.Trim()
        if ($trimmed) { return $trimmed }
        return $Fallback
    }
    if ($Data.PSObject.Properties['message'] -and $Data.message) {
        return [string]$Data.message
    }
    $json = $null
    try { $json = $Data | ConvertTo-Json -Depth 6 -Compress } catch {}
    if ($json -and $json -ne '{}') { return $json }
    return $Fallback
}

$loginId = (Read-Host "Enter admin (or user) mobile number or email").Trim()
if (-not $loginId) {
    Write-Error "Mobile number or email is required."
    exit 1
}
$normalizedLoginId = Normalize-Mobile $loginId
if ($normalizedLoginId -notmatch '@' -and $normalizedLoginId -notmatch '^\d{10}$') {
    Write-Warning "Input '$normalizedLoginId' is not an email or 10-digit mobile number (length $($normalizedLoginId.Length)). Sending as entered."
}

$secPwd = Read-Host "Enter password" -AsSecureString
$bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($secPwd)
$plainPwd = $null
try {
    $plainPwd = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
} finally {
    [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}
if (-not $plainPwd) {
    Write-Error "Password is required."
    exit 1
}

Write-Host "`nLogging in to $BaseUrl..." -ForegroundColor Cyan
$loginRes = Invoke-ApiJson -Method "POST" -Path "/api/Auth/login" -Body @{
    emailOrMobile = $normalizedLoginId
    password      = $plainPwd
}
$plainPwd = $null

$token = Extract-Token $loginRes.Data
if ($loginRes.Status -ge 400 -or -not $token) {
    $msg = Format-ApiError -Data $loginRes.Data -Fallback $loginRes.Error
    Write-Error "Login failed (HTTP $($loginRes.Status)): $msg"
    exit 1
}
Write-Host "Login successful." -ForegroundColor Green

Write-Host "`n=== GET /api/Push/stats ===" -ForegroundColor Cyan
$statsRes = Invoke-ApiJson -Method "GET" -Path "/api/Push/stats" -Token $token
if ($statsRes.Status -eq 403) {
    Write-Warning "HTTP 403 Forbidden: this account does not have Admin role for /api/Push/stats."
} else {
    Write-Host "HTTP $($statsRes.Status)"
    if ($null -ne $statsRes.Data) {
        $statsRes.Data | ConvertTo-Json -Depth 6
    }
}

$search = (Read-Host "`nOptional: search registered push users by phone/name (Enter to skip)").Trim()
if ($search) {
    $encodedSearch = [Uri]::EscapeDataString($search)
    Write-Host "`n=== GET /api/Push/users?search=$search ===" -ForegroundColor Cyan
    $usersRes = Invoke-ApiJson -Method "GET" -Path "/api/Push/users?search=$encodedSearch" -Token $token
    if ($usersRes.Status -eq 403) {
        Write-Warning "HTTP 403 Forbidden: Admin role required for /api/Push/users."
    } else {
        Write-Host "HTTP $($usersRes.Status)"
        if ($null -ne $usersRes.Data) {
            $usersRes.Data | ConvertTo-Json -Depth 6
        }
    }
}

$customTitle = (Read-Host "`nNotification title [$Title]").Trim()
if ($customTitle) { $Title = $customTitle }

$customBody = (Read-Host "Notification body [$Body]").Trim()
if ($customBody) { $Body = $customBody }

if (-not $TargetUserId) {
    $TargetUserId = (Read-Host "Optional target userId UUID (Enter for endpoint default)").Trim()
}

$payload = @{
    title    = $Title
    body     = $Body
    alsoBell = $AlsoBell
}
if ($TargetUserId) {
    $payload["userIds"] = @($TargetUserId)
    $payload["target"] = "users"
}

Write-Host "`n=== POST $Endpoint ===" -ForegroundColor Cyan
$sendRes = Invoke-ApiJson -Method "POST" -Path $Endpoint -Body $payload -Token $token
$token = $null

Write-Host "HTTP $($sendRes.Status)" -ForegroundColor $(if ($sendRes.Status -ge 200 -and $sendRes.Status -lt 300) { "Green" } else { "Yellow" })
if ($sendRes.Status -eq 403) {
    Write-Warning "HTTP 403 Forbidden: an Admin account is required to send notifications via $Endpoint."
} elseif ($sendRes.Status -eq 401) {
    Write-Warning "HTTP 401 Unauthorized: token was rejected."
}

if ($null -ne $sendRes.Data) {
    $sendRes.Data | ConvertTo-Json -Depth 6
} elseif ($sendRes.Error) {
    Write-Host $sendRes.Error -ForegroundColor Red
}
