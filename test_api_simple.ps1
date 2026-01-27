$headers = @{
    'X-API-KEY' = '0972e1b06fe84dad07a29f4823e3a3690972e1b0'
    'Accept'    = 'application/json'
}

try {
    $response = Invoke-RestMethod -Uri 'https://goldpricez.com/api/rates/currency/inr/measure/gram' -Headers $headers
    
    # Handle double-encoded JSON (if response is a string)
    if ($response -is [String]) {
        $response = $response | ConvertFrom-Json
    }
    
    Write-Host ""
    Write-Host "SUCCESS! Live Gold Prices from GoldPriceZ API:" -ForegroundColor Green
    Write-Host "================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "24K Gold (per gram): Rs. $($response.gram_in_inr)" -ForegroundColor Yellow
    
    $rate22k = [math]::Round($response.gram_in_inr * 0.9167, 2)
    Write-Host "22K Gold (per gram): Rs. $rate22k" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "API is working perfectly!" -ForegroundColor Green
    Write-Host ""
}
catch {
    Write-Host ""
    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}
