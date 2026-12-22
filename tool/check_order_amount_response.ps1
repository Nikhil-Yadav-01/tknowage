<#
.SYNOPSIS
Checks live order amount units (rupees vs paise) returned by T9A order endpoints
without storing credentials or creating orders unless you explicitly confirm.

.EXAMPLE
.\tool\check_order_amount_response.ps1
#>
param(
    [string]$BaseUrl = "https://api.tknowage.in"
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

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

function Extract-Token([object]$Payload) {
    if ($null -eq $Payload) { return $null }
    if ($Payload.token) { return [string]$Payload.token }
    if ($Payload.data -and $Payload.data.token) { return [string]$Payload.data.token }
    if ($Payload.data -and $Payload.data.profile -and $Payload.data.profile.token) {
        return [string]$Payload.data.profile.token
    }
    return $null
}

$loginId = (Read-Host "Enter mobile number or email (account that saw Rs.9000)").Trim()
if (-not $loginId) {
    Write-Error "Mobile number or email is required."
    exit 1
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
    emailOrMobile = (Normalize-Mobile $loginId)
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

Write-Host "`n=== READ-ONLY: GET /api/Order/Order/user (Latest 5) ===" -ForegroundColor Cyan
$ordersRes = Invoke-ApiJson -Method "GET" -Path "/api/Order/Order/user" -Token $token
if ($ordersRes.Status -ge 400) {
    Write-Warning "HTTP $($ordersRes.Status): $(Format-ApiError -Data $ordersRes.Data -Fallback $ordersRes.Error)"
} else {
    $orders = @($ordersRes.Data.data)
    $latest = @($orders | Select-Object -First 5)
    foreach ($o in $latest) {
        Write-Host ("  #{0} (id={1}) | grandTotal={2} | subTotal={3} | delivery={4} | platformFee={5} | {6} / {7} | {8}" -f `
            $o.orderNo, $o.orderId, $o.grandTotal, $o.subTotal, $o.deliveryCharge, $o.platformFee, $o.orderStatus, $o.paymentStatus, $o.createdDate)
    }
    if ($latest.Count -eq 0) {
        Write-Host "  (No orders returned.)" -ForegroundColor Gray
    }
}

Write-Host "`n=== READ-ONLY: GET /api/cart/cart/get ===" -ForegroundColor Cyan
$cartRes = Invoke-ApiJson -Method "GET" -Path "/api/cart/cart/get" -Token $token
if ($cartRes.Status -eq 200 -and $null -ne $cartRes.Data) {
    $cartRes.Data | ConvertTo-Json -Depth 6
} else {
    Write-Host "HTTP $($cartRes.Status)" -ForegroundColor DarkGray
}

Write-Host "`n=== OPTIONAL: Inspect POST /api/Order/Order/Create raw response ===" -ForegroundColor Yellow
Write-Host "WARNING: This CREATES a real order on the live server using your current cart (and clears the cart)." -ForegroundColor Yellow
$confirm = (Read-Host "Type YES to call POST /api/Order/Order/Create now (anything else skips)").Trim()
if ($confirm -eq "YES") {
    $addrRes = Invoke-ApiJson -Method "GET" -Path "/api/UserAddress/get" -Token $token
    $addresses = @($addrRes.Data.data)
    $defaultAddr = $addresses | Where-Object { $_.isDefault -eq $true } | Select-Object -First 1
    if (-not $defaultAddr -and $addresses.Count -gt 0) { $defaultAddr = $addresses[0] }

    $addrId = if ($defaultAddr -and $defaultAddr.addressId) { [string]$defaultAddr.addressId } `
        elseif ($defaultAddr -and $defaultAddr.id) { [string]$defaultAddr.id } else { "" }
    $addrIdInput = (Read-Host "Address UUID [$addrId]").Trim()
    if ($addrIdInput) { $addrId = $addrIdInput }

    $modeInput = (Read-Host "paymentModeId (1=Online/Razorpay, 2=COD) [1]").Trim()
    $modeId = if ($modeInput -eq "2") { 2 } else { 1 }

    Write-Host "`n--- POST /api/Order/Order/Create ---" -ForegroundColor Cyan
    $createRes = Invoke-ApiJson -Method "POST" -Path "/api/Order/Order/Create" -Token $token -Body @{
        addressId     = $addrId
        paymentModeId = $modeId
        remarks       = "Diagnostic check for amount units"
    }
    Write-Host "HTTP $($createRes.Status)"
    if ($null -ne $createRes.Data) {
        $createRes.Data | ConvertTo-Json -Depth 8
    } else {
        Write-Host $createRes.Error -ForegroundColor Red
    }

    $createdOrderNo = if ($createRes.Data -and $createRes.Data.data -and $createRes.Data.data.orderNo) {
        [string]$createRes.Data.data.orderNo
    } elseif ($createRes.Data -and $createRes.Data.orderNo) {
        [string]$createRes.Data.orderNo
    } else { "" }

    if ($modeId -eq 1 -and $createdOrderNo) {
        $rzpConfirm = (Read-Host "`nType YES to also call POST /api/Order/Order/CreateRazorpayOrder for $createdOrderNo (Enter to skip)").Trim()
        if ($rzpConfirm -eq "YES") {
            Write-Host "`n--- POST /api/Order/Order/CreateRazorpayOrder ---" -ForegroundColor Cyan
            $rzpRes = Invoke-ApiJson -Method "POST" -Path "/api/Order/Order/CreateRazorpayOrder" -Token $token -Body @{
                orderNo = $createdOrderNo
            }
            Write-Host "HTTP $($rzpRes.Status)"
            if ($null -ne $rzpRes.Data) {
                $rzpRes.Data | ConvertTo-Json -Depth 8
            } else {
                Write-Host $rzpRes.Error -ForegroundColor Red
            }
        }
    }
}

$token = $null
Write-Host "`nDone." -ForegroundColor Green
