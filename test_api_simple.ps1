# ==============================================================================
# Test BOTH APIs: GoldPriceZ (Gold) + MetalPriceApi (Silver)
# ==============================================================================

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "  Testing GOLD API (GoldPriceZ)..." -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

$goldHeaders = @{
    'X-API-KEY' = '0972e1b06fe84dad07a29f4823e3a3690972e1b0'
    'Accept'    = 'application/json'
}

try {
    $goldResponse = Invoke-RestMethod -Uri 'https://goldpricez.com/api/rates/currency/inr/measure/gram' -Headers $goldHeaders
    
    if ($goldResponse -is [String]) {
        $goldResponse = $goldResponse | ConvertFrom-Json
    }
    
    $rate24k = $goldResponse.gram_in_inr
    $rate22k = [math]::Round($rate24k * 0.9167, 2)
    
    Write-Host "SUCCESS! Live Gold Prices from GoldPriceZ API:" -ForegroundColor Green
    Write-Host "24K Gold (per gram): Rs. $rate24k" -ForegroundColor Yellow
    Write-Host "22K Gold (per gram): Rs. $rate22k" -ForegroundColor Yellow
    Write-Host ""
}
catch {
    Write-Host "GOLD API ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "  Testing SILVER API (MetalPriceApi)..." -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

try {
    $silverResponse = Invoke-RestMethod -Uri 'https://api.metalpriceapi.com/v1/latest?api_key=ed389bc3aec5d845bb4240fe7f55e967&base=INR&currencies=XAG'
    
    if ($silverResponse -is [String]) {
        $silverResponse = $silverResponse | ConvertFrom-Json
    }
    
    $xagRate = $silverResponse.rates.XAG
    $silverOunce = 1 / $xagRate
    $silverGram = [math]::Round($silverOunce / 31.1035, 2)
    
    Write-Host "SUCCESS! Live Silver Price from MetalPriceApi:" -ForegroundColor Green
    Write-Host "Silver (per gram):    Rs. $silverGram" -ForegroundColor Magenta
    Write-Host ""
}
catch {
    Write-Host "SILVER API ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
}

Write-Host "====================================================" -ForegroundColor Green
Write-Host "  Both APIs tested! Integration complete." -ForegroundColor Green
Write-Host "====================================================" -ForegroundColor Green
Write-Host ""
