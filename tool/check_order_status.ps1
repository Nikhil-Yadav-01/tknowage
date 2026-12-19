<#
.SYNOPSIS
Checks the live status of a T9A order across user, rent-request, lister, and admin endpoints.

.EXAMPLE
.\tool\check_order_status.ps1
.\tool\check_order_status.ps1 -OrderNo "ORD-20261217-1CEEDB" -Mobile "9917355708"
#>
param(
    [string]$OrderNo = "ORD-20261217-1CEEDB",
    [string]$Mobile = "",
    [string]$Password = "",
    [switch]$RawJson
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Optional: fill these in locally before running if you don't want prompts.
# Never commit real credentials to Git!
$DefaultMobile   = ""
$DefaultPassword = ""
$BaseUrl         = "https://api.tknowage.in"

function Normalize-OrderNo([string]$Value) {
    return ($Value -replace '^\s*#', '' -replace '\s+', '').Trim().ToUpperInvariant()
}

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
        TimeoutSec  = 20
        ErrorAction = "Stop"
    }
    if ($null -ne $Body) {
        $params["ContentType"] = "application/json"
        $params["Body"] = ($Body | ConvertTo-Json -Depth 10)
    }

    try {
        $resp = Invoke-RestMethod @params
        return @{ Status = 200; Data = $resp; Error = $null }
    } catch {
        $statusCode = 0
        $errBody = $null
        if ($_.Exception.Response) {
            try { $statusCode = [int]$_.Exception.Response.StatusCode } catch {}
            try {
                $stream = $_.Exception.Response.GetResponseStream()
                if ($stream) {
                    $reader = New-Object System.IO.StreamReader($stream)
                    $rawText = $reader.ReadToEnd()
                    if ($rawText) {
                        try { $errBody = $rawText | ConvertFrom-Json } catch { $errBody = $rawText }
                    }
                }
            } catch {}
        }
        return @{ Status = $statusCode; Data = $errBody; Error = $_.Exception.Message }
    }
}

function Unwrap-Items([object]$Payload) {
    if ($null -eq $Payload) { return @() }
    $inner = if ($Payload.PSObject.Properties.Name -contains "data" -and $null -ne $Payload.data) {
        $Payload.data
    } else {
        $Payload
    }

    if ($inner -is [System.Array]) { return @($inner) }
    foreach ($key in @("orders", "items", "purchases", "requests", "data", "results")) {
        if ($inner.PSObject.Properties.Name -contains $key -and $inner.$key -is [System.Array]) {
            return @($inner.$key)
        }
    }
    if ($inner.PSObject.Properties.Count -gt 0) { return @($inner) }
    return @()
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

$targetOrder = Normalize-OrderNo $OrderNo
if (-not $targetOrder) {
    Write-Error "OrderNo cannot be empty."
    exit 1
}

if (-not $Mobile) { $Mobile = $DefaultMobile }
if (-not $Password) { $Password = $DefaultPassword }

if (-not $Mobile) {
    $Mobile = (Read-Host "Enter mobile number (or email)").Trim()
}
if (-not $Mobile) {
    Write-Error "Mobile number is required."
    exit 1
}

if (-not $Password) {
    $sec = Read-Host "Enter password" -AsSecureString
    $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
    try {
        $Password = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    } finally {
        [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}
if (-not $Password) {
    Write-Error "Password is required."
    exit 1
}

Write-Host "`nLogging in to $BaseUrl..." -ForegroundColor Cyan
$loginRes = Invoke-ApiJson -Method "POST" -Path "/api/Auth/login" -Body @{
    emailOrMobile = (Normalize-Mobile $Mobile)
    password      = $Password
}
$token = Extract-Token $loginRes.Data
if ($loginRes.Status -ge 400 -or -not $token -or ($loginRes.Data.success -eq $false)) {
    $msg = if ($loginRes.Data -and $loginRes.Data.message) { $loginRes.Data.message } else { $loginRes.Error }
    Write-Error "Login failed ($($loginRes.Status)): $msg"
    exit 1
}

Write-Host "Login successful. Checking order #$targetOrder across endpoints...`n" -ForegroundColor Green

$endpoints = @(
    @{ Label = "User Orders (/api/Order/Order/user)";          Path = "/api/Order/Order/user" },
    @{ Label = "Rent Requests (/api/RentRequest/my-orders)";   Path = "/api/RentRequest/my-orders" },
    @{ Label = "Lister Requests (/api/RentRequest/lister)";    Path = "/api/RentRequest/lister" },
    @{ Label = "Admin Orders (/api/Order/Order/admin)";        Path = "/api/Order/Order/admin" },
    @{ Label = "Book Scan Lookup (/api/BookScan/scan/$targetOrder)"; Path = "/api/BookScan/scan/$([uri]::EscapeDataString($targetOrder))" }
)

$matches = @()

foreach ($ep in $endpoints) {
    $res = Invoke-ApiJson -Method "GET" -Path $ep.Path -Token $token
    if ($res.Status -ge 400 -or ($res.Data -and $res.Data.success -eq $false)) {
        if ($res.Status -in 401, 403, 404) {
            Write-Host "[-] $($ep.Label): HTTP $($res.Status) (skipped/not accessible)" -ForegroundColor DarkGray
        } else {
            Write-Host "[!] $($ep.Label): HTTP $($res.Status) - $($res.Error)" -ForegroundColor Yellow
        }
        continue
    }

    $items = Unwrap-Items $res.Data
    $matched = @($items | Where-Object {
        $cand = if ($_.orderNo) { [string]$_.orderNo } elseif ($_.purchaseNo) { [string]$_.purchaseNo } else { "" }
        (Normalize-OrderNo $cand) -eq $targetOrder
    })

    if ($matched.Count -gt 0) {
        Write-Host "[+] MATCH in $($ep.Label)" -ForegroundColor Green
        foreach ($m in $matched) {
            $matches += @{ Source = $ep.Label; Record = $m }
        }
    } else {
        Write-Host "[ ] $($ep.Label): $($items.Count) record(s), no match for #$targetOrder" -ForegroundColor Gray
    }
}

if ($matches.Count -eq 0) {
    Write-Host "`nOrder #$targetOrder was NOT found under this account." -ForegroundColor Yellow
    exit 0
}

Write-Host "`n==================== ORDER STATUS REPORT ====================" -ForegroundColor Cyan
foreach ($entry in $matches) {
    $r = $entry.Record
    Write-Host "`nSource         : $($entry.Source)" -ForegroundColor Yellow
    if ($r.orderNo)       { Write-Host "Order No       : $($r.orderNo)" }
    if ($r.orderId)       { Write-Host "Order ID       : $($r.orderId)" }
    if ($r.orderStatus)   { Write-Host "Order Status   : $($r.orderStatus)" -ForegroundColor Green }
    if ($r.orderStatusId) { Write-Host "Status ID      : $($r.orderStatusId)" }
    if ($r.paymentStatus) { Write-Host "Payment Status : $($r.paymentStatus)" }
    if ($r.paymentMode)   { Write-Host "Payment Mode   : $($r.paymentMode)" }
    if ($null -ne $r.grandTotal) { Write-Host "Grand Total    : Rs.$($r.grandTotal)" }
    if ($r.createdDate)   { Write-Host "Created Date   : $($r.createdDate)" }
    if ($r.deliveredDate) { Write-Host "Delivered Date : $($r.deliveredDate)" }
    if ($r.returnedDate)  { Write-Host "Returned Date  : $($r.returnedDate)" }
    if ($r.remarks)       { Write-Host "Remarks        : $($r.remarks)" }
    if ($r.refundState)   { Write-Host "Refund State   : $($r.refundState) (Amount: $($r.refundAmount))" }

    if ($r.requests) {
        Write-Host "Rent Requests  :"
        foreach ($req in $r.requests) {
            $modeLabel = if ($req.chosenModeName) { $req.chosenModeName } else { $req.originalMode }
            Write-Host "  - Req #$($req.requestId) | Lister: $($req.listerName) | Status: $($req.status) | Mode: $modeLabel | RejectReason: $($req.rejectReason)"
        }
    }
    if ($r.events) {
        Write-Host "Timeline Events:"
        foreach ($ev in $r.events) {
            Write-Host "  - [$($ev.createdDate)] $($ev.eventCode): $($ev.eventText)"
        }
    }
    if ($r.items) {
        Write-Host "Order Items    :"
        foreach ($it in $r.items) {
            $kind = if ($it.transactionTypeId -eq 2) { "Rent ($($it.rentDays)d)" } else { "Buy" }
            Write-Host "  - Listing #$($it.listingId) (Book #$($it.bookId)) | $kind | Qty $($it.quantity) | Total Rs.$($it.totalAmount)"
        }
    }

    if ($RawJson) {
        Write-Host "`nRaw JSON:" -ForegroundColor DarkCyan
        $r | ConvertTo-Json -Depth 12
    }
}
Write-Host "=============================================================" -ForegroundColor Cyan
