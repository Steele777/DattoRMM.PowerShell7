$ErrorActionPreference = 'Stop'

# Mock web cmdlets to keep this test offline and credential-safe.
function Global:Invoke-RestMethod {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        $RemainingArgs
    )

    [pscustomobject]@{
        access_token = 'mock-token'
    }
}

function Global:Invoke-WebRequest {
    param(
        [Parameter(ValueFromRemainingArguments = $true)]
        $RemainingArgs
    )

    [pscustomobject]@{
        Content = '{"status":"ok"}'
    }
}

try {
    $moduleManifest = Join-Path -Path (Join-Path -Path $PSScriptRoot -ChildPath '..') -ChildPath 'DattoRMM.psd1'
    Import-Module $moduleManifest -Force

    $credential = [pscredential]::new(
        'mock-api-key',
        (ConvertTo-SecureString -String 'mock-api-secret' -AsPlainText -Force)
    )

    Set-DrmmApiParameters -Url 'https://merlot-api.centrastage.net' -Credential $credential
    $result = New-ApiRequest -ApiMethod GET -ApiRequest '/v2/account'

    if ($result -ne '{"status":"ok"}') {
        throw "Unexpected New-ApiRequest result: $result"
    }

    Write-Host 'Smoke test passed: module imports and mocked HTTP flow works in PowerShell 7+'
}
finally {
    Remove-Module DattoRMM -ErrorAction SilentlyContinue
    Remove-Item Function:\Invoke-RestMethod -ErrorAction SilentlyContinue
    Remove-Item Function:\Invoke-WebRequest -ErrorAction SilentlyContinue
}
