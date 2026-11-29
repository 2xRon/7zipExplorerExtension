#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Creates a self-signed certificate for development signing of the sparse package.
    Must match the Publisher in AppxManifest.xml: CN=7ZipExplorerExtension
#>

$ErrorActionPreference = "Stop"
$Subject = "CN=7ZipExplorerExtension"

# Remove-Item -DeleteKey only exists in Windows PowerShell 5.1.
function Remove-CertAndKey($Cert) {
    $key = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($Cert)
    if ($key -is [System.Security.Cryptography.RSACng]) { $key.Key.Delete() }
    elseif ($key -is [System.Security.Cryptography.RSACryptoServiceProvider]) { $key.PersistKeyInCsp = $false; $key.Clear() }
    Remove-Item -LiteralPath $Cert.PSPath -Force
}

# Older versions kept an exportable key in CurrentUser\My. Its trust must go too,
# or a copy taken from that store would still be trusted.
foreach ($storePath in "Cert:\CurrentUser\My", "Cert:\LocalMachine\My", "Cert:\LocalMachine\TrustedPeople") {
    foreach ($c in @(Get-ChildItem $storePath | Where-Object { $_.Subject -eq $Subject })) {
        Write-Host "Removing old certificate $($c.Thumbprint) from $storePath"
        Remove-CertAndKey $c
    }
}

Write-Host "Creating self-signed certificate with subject: $Subject"
# The machine store limits the key to administrators, so unelevated code running
# as the user can't sign with it, and NonExportable stops it being copied out.
$cert = New-SelfSignedCertificate `
    -Type Custom `
    -Subject $Subject `
    -KeyUsage DigitalSignature `
    -KeyExportPolicy NonExportable `
    -FriendlyName "7-Zip Explorer Extension Dev Certificate" `
    -CertStoreLocation "Cert:\LocalMachine\My" `
    -TextExtension @("2.5.29.37={text}1.3.6.1.5.5.7.3.3", "2.5.29.19={text}")

Write-Host "Certificate created: $($cert.Thumbprint)"

Write-Host "Trusting the public certificate in LocalMachine\TrustedPeople..."
$publicCert = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($cert.RawData)
$store = New-Object System.Security.Cryptography.X509Certificates.X509Store("TrustedPeople", "LocalMachine")
$store.Open("ReadWrite")
$store.Add($publicCert)
$store.Close()

# Older versions of this script exported one.
$oldPfx = Join-Path $PSScriptRoot "dev-cert.pfx"
if (Test-Path $oldPfx) { Remove-Item $oldPfx -Force; Write-Host "Removed stale dev-cert.pfx." }

Write-Host ""
Write-Host "Done. Run install.ps1 to sign and install the package with the new certificate."
