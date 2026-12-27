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

function Show-JwtRoleClaim {
    param([string]$Token)
    try {
        $parts = $Token.Split('.')
        if ($parts.Count -lt 2) { return }
        $b64 = $parts[1].Replace('-', '+').Replace('_', '/')
        switch ($b64.Length % 4) {
            2 { $b64 += '==' }
            3 { $b64 += '=' }
        }
        $json = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($b64))
        $claims = $json | ConvertFrom-Json
        $role = $claims.role
        if (-not $role) { $role = $claims.'http://schemas.microsoft.com/ws/2008/06/identity/claims/role' }
        $roleId = $claims.roleId
        Write-Host "JWT role claim : '$role' (roleId: '$roleId')" -ForegroundColor Magenta
    } catch {
        Write-Host "Could not decode JWT role claim." -ForegroundColor DarkGray
    }
}

function Invoke-AuthedGet {
    param([string]$Label, [string]$Path, [string]$Token)
    Write-Host "`n=== $Label : GET $Path ===" -ForegroundColor Cyan
    try {
        $resp = Invoke-WebRequest -Uri "$baseUrl$Path" -Method GET -Headers @{ Authorization = "Bearer $Token" } -TimeoutSec 60 -UseBasicParsing
        Write-Host "HTTP $($resp.StatusCode)" -ForegroundColor Green
        try {
            ($resp.Content | ConvertFrom-Json) | ConvertTo-Json -Depth 20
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
    Show-JwtRoleClaim -Token $token
} catch {
    Write-Error "Login failed: $(Format-ApiError $_)"
    exit 1
} finally {
    $loginBody = $null
}

$nowUtc = (Get-Date).ToUniversalTime()
$monthStartUtc = [DateTime]::new($nowUtc.Year, $nowUtc.Month, 1, 0, 0, 0, [DateTimeKind]::Utc)
$fromIso = [Uri]::EscapeDataString($monthStartUtc.ToString('o'))
$toIso = [Uri]::EscapeDataString($nowUtc.ToString('o'))

Invoke-AuthedGet -Label '1. Total Revenue' -Path '/api/SellerReport/Revenue' -Token $token
Invoke-AuthedGet -Label '2. Current Month Revenue' -Path "/api/SellerReport/Revenue?fromDate=$fromIso&toDate=$toIso" -Token $token
Invoke-AuthedGet -Label '3. Seller Rentals' -Path '/api/SellerReport/Rentals' -Token $token
Invoke-AuthedGet -Label '4. Seller Sales' -Path '/api/SellerReport/Sales' -Token $token
Invoke-AuthedGet -Label '5. Seller Transactions' -Path '/api/SellerReport/Transactions' -Token $token
Invoke-AuthedGet -Label '6. Seller Invoices' -Path '/api/Seller/Invoice' -Token $token
Invoke-AuthedGet -Label '7. User Orders' -Path '/api/Order/Order/user' -Token $token

$token = $null
Write-Host "`nDone. (PDF download endpoints /api/Seller/Invoice/{orderId}/download and /api/Order/Invoice/{orderId}/download are skipped because they return binary PDFs.)" -ForegroundColor Green
