# Step 1: Ask user to input usernames/emails via Notepad
"Enter the usernames or email addresses (one per line) in Notepad..."
Start-Sleep -Seconds 2
$TXTfile = [System.IO.Path]::GetTempFileName()
cls
Start-Process notepad.exe -ArgumentList $TXTfile -Wait
$inputList = Get-Content $TXTfile.ToString()
Remove-Item -Path $TXTfile -Force

# Step 2: Ask for the AD group name
$groupName = Read-Host "Enter the exact name of the AD permission group"

# Step 3: Verify the group exists
try {
    $group = Get-ADGroup -Identity $groupName -ErrorAction Stop
} catch {
    Write-Host "ERROR: Group '$groupName' not found in Active Directory." -ForegroundColor Red
    exit
}

# Step 4: Prepare results list
$results = @()

# Step 5: Search users and check group membership
$forest = (Get-ADForest).Domains
foreach ($input in $inputList) {
    $userFound = $false

    foreach ($domain in $forest) {
        try {
            # Determine if input is email or username
            if ($input -like "*@*") {
                $user = Get-ADUser -Filter { mail -eq $input } -Server $domain -Properties mail, SamAccountName, MemberOf
            } else {
                $user = Get-ADUser -Filter { SamAccountName -eq $input } -Server $domain -Properties mail, SamAccountName, MemberOf
            }

            if ($user) {
                $userFound = $true
                $isMember = $user.MemberOf -contains $group.DistinguishedName

                $results += [PSCustomObject]@{
                    Username     = $user.SamAccountName
                    Email        = $user.mail
                    GroupChecked = $groupName
                    IsInGroup    = if ($isMember) { "Yes" } else { "No" }
                }
                break
            }
        } catch {
            # ignore and continue to next domain
        }
    }

    if (-not $userFound) {
        $results += [PSCustomObject]@{
            Username     = $input
            Email        = "-"
            IsInGroup    = "User Not Found"
            GroupChecked = $groupName
        }
    }
}

# Step 6: Export to CSV (Excel-compatible)
$outputPath = "C:\Users\Public\Downloads\AD_Group_Membership_Report.csv"
$results | Export-Csv -Path $outputPath -NoTypeInformation -Encoding UTF8

# Step 7: Open the result
Start-Process $outputPath 