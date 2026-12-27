$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$baseUrl = 'https://api.tknowage.in'

function Format-ApiError {
    param($Err)
    $status = $null
    $body = ''
    if ($Err.Exception.Response) {
        try { $status = [int]$Err.Exception.Response.StatusCode.value__ } catch {}
        if ($Err.ErrorDetails -and $Err.ErrorDetails.Message) {
            $body = $Err.ErrorDetails.Message
        } else {
            try {
                $stream = $Err.Exception.Response.GetResponseStream()
                if ($stream) {
                    $reader = New-Object System.IO.StreamReader($stream)
                    $body = $reader.ReadToEnd()
                    $reader.Close()
                }
            } catch {}
        }
    }
    if (-not $body) { $body = $Err.Exception.Message }
    return "HTTP $status : $body"
}

function Invoke-AuthedGet {
    param([string]$Path, [string]$Token)
    Write-Host "`n=== GET $Path ===" -ForegroundColor Cyan
    try {
        $resp = Invoke-WebRequest -Uri "$baseUrl$Path" -Method GET -Headers @{ Authorization = "Bearer $Token" } -TimeoutSec 60 -UseBasicParsing
        Write-Host "HTTP $($resp.StatusCode)" -ForegroundColor Green
        try {
            ($resp.Content | ConvertFrom-Json) | ConvertTo-Json -Depth 10
        } catch {
            $resp.Content
        }
    } catch {
        Write-Host (Format-ApiError $_) -ForegroundColor Yellow
    }
}

$identifier = (Read-Host 'Enter your mobile number or email').Trim()
if (-not $identifier) {
    Write-Error 'Mobile number or email is required.'
    exit 1
}
$secPwd = Read-Host 'Enter password' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secPwd)
try {
    $plainPwd = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    $loginBody = @{
        emailOrMobile = $identifier
        password      = $plainPwd
    } | ConvertTo-Json -Compress
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    $plainPwd = $null
}

Write-Host "`nLogging in to $baseUrl..." -ForegroundColor Cyan
try {
    $loginResp = Invoke-WebRequest -Uri "$baseUrl/api/Auth/login" -Method POST -ContentType 'application/json' -Body $loginBody -TimeoutSec 60 -UseBasicParsing
    $loginJson = $loginResp.Content | ConvertFrom-Json
    $token = $loginJson.data.token
    if (-not $token) { $token = $loginJson.token }
    if (-not $token) {
        Write-Error 'Login succeeded but no JWT token was returned.'
        exit 1
    }
    Write-Host 'Login successful.' -ForegroundColor Green
} catch {
    Write-Error "Login failed: $(Format-ApiError $_)"
    exit 1
} finally {
    $loginBody = $null
}

Invoke-AuthedGet -Path '/api/MembershipPurchase/my' -Token $token
Invoke-AuthedGet -Path '/api/ReaderDashboard/membership-benefits' -Token $token
Invoke-AuthedGet -Path '/api/ReaderDashboard' -Token $token

$token = $null
Write-Host "`nDone." -ForegroundColor Green
