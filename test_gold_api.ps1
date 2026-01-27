# Quick Test Script for GoldPriceZ API
# This script tests the API independently of the Flutter app

Write-Host "🧪 Testing GoldPriceZ API Integration..." -ForegroundColor Cyan
Write-Host ""

# API Configuration
$apiUrl = "https://goldpricez.com/api/rates/currency/inr/measure/gram"
$apiKey = "0972e1b06fe84dad07a29f4823e3a3690972e1b0"

# Create headers
$headers = @{
    "X-API-KEY" = $apiKey
    "Accept"    = "application/json"
}

Write-Host "📡 Fetching live gold prices from API..." -ForegroundColor Yellow
Write-Host "URL: $apiUrl" -ForegroundColor Gray
Write-Host ""

try {
    # Make API request
    $response = Invoke-RestMethod -Uri $apiUrl -Headers $headers -Method Get -ErrorAction Stop
    
    Write-Host "✅ SUCCESS! API Response Received" -ForegroundColor Green
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host "  LIVE GOLD PRICES (INR)" -ForegroundColor White -BackgroundColor DarkGreen
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host ""
    
    # Extract prices
    $pricePerGram = [math]::Round($response.gram_in_inr, 2)
    $pricePerKg = [math]::Round($response.kg_in_inr, 2)
    $pricePerTola = [math]::Round($response.'tola-india_in_inr', 2)
    
    # Calculate 22K and 24K
    $rate24k = $pricePerGram
    $rate22k = [math]::Round($rate24k * 0.9167, 2)
    
    # Display results
    Write-Host "  💎 24K Gold (99.9% Pure)" -ForegroundColor Yellow
    Write-Host "     Per Gram:  ₹$pricePerGram" -ForegroundColor White
    Write-Host ""
    
    Write-Host "  💍 22K Gold (91.6% Pure)" -ForegroundColor Yellow  
    Write-Host "     Per Gram:  ₹$rate22k" -ForegroundColor White
    Write-Host ""
    
    Write-Host "  📊 Other Units:" -ForegroundColor Cyan
    Write-Host "     Per KG:    ₹$pricePerKg" -ForegroundColor White
    Write-Host "     Per Tola:  ₹$pricePerTola" -ForegroundColor White
    Write-Host ""
    
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "🎉 API Integration Test PASSED!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next Steps:" -ForegroundColor Cyan
    Write-Host "  1. Open lib/config/store_config.dart" -ForegroundColor White
    Write-Host "  2. Set isDemoMode = false" -ForegroundColor White
    Write-Host "  3. Run your Flutter app" -ForegroundColor White
    Write-Host "  4. Gold prices will update automatically!" -ForegroundColor White
    Write-Host ""
    
    # Save to JSON file for reference
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $testResult = @{
        timestamp        = $timestamp
        status           = "SUCCESS"
        data             = $response
        calculated_rates = @{
            rate_24k_per_gram = $rate24k
            rate_22k_per_gram = $rate22k
        }
    }
    
    $jsonOutput = $testResult | ConvertTo-Json -Depth 10
    $jsonOutput | Out-File -FilePath "gold_api_test_result.json" -Encoding UTF8
    
    Write-Host "📁 Test results saved to: gold_api_test_result.json" -ForegroundColor Gray
    Write-Host ""
    
}
catch {
    Write-Host "❌ ERROR: Failed to fetch data from API" -ForegroundColor Red
    Write-Host ""
    Write-Host "Error Details:" -ForegroundColor Yellow
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    
    if ($_.Exception.Response) {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "HTTP Status Code: $statusCode" -ForegroundColor Yellow
        
        switch ($statusCode) {
            401 { 
                Write-Host "⚠️  Invalid API Key" -ForegroundColor Red
                Write-Host "    Please verify your API key in store_config.dart" -ForegroundColor White
            }
            429 { 
                Write-Host "⚠️  Rate Limit Exceeded" -ForegroundColor Red  
                Write-Host "    Please wait a few minutes and try again" -ForegroundColor White
            }
            default {
                Write-Host "⚠️  Unexpected error. Please check:" -ForegroundColor Red
                Write-Host "    - Internet connection" -ForegroundColor White
                Write-Host "    - API service status" -ForegroundColor White
            }
        }
    }
    else {
        Write-Host "⚠️  Network Error. Please check:" -ForegroundColor Red
        Write-Host "    - Internet connection" -ForegroundColor White
        Write-Host "    - Firewall settings" -ForegroundColor White
    }
    
    Write-Host ""
    exit 1
}

Write-Host "✨ Test completed successfully!" -ForegroundColor Gray

