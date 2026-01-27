$headers = @{
    'X-API-KEY' = '0972e1b06fe84dad07a29f4823e3a3690972e1b0'
    'Accept'    = 'application/json'
}

Write-Host "Testing GoldPriceZ API..." -ForegroundColor Cyan
Write-Host ""

try {
    $response = Invoke-WebRequest -Uri 'https://goldpricez.com/api/rates/currency/inr/measure/gram' -Headers $headers -UseBasicParsing
    
    Write-Host "Status Code: $($response.StatusCode)" -ForegroundColor Green
    Write-Host ""
    Write-Host "Response Body:" -ForegroundColor Yellow
    Write-Host $response.Content
    Write-Host ""
    
    # Try to parse JSON
    $data = $response.Content | ConvertFrom-Json
    Write-Host "Parsed Data:" -ForegroundColor Cyan
    $data | Format-List
    
}
catch {
    Write-Host "ERROR:" -ForegroundColor Red
    Write-Host $_.Exception.Message
    
    if ($_.Exception.Response) {
        Write-Host ""
        Write-Host "Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Yellow
    }
}
