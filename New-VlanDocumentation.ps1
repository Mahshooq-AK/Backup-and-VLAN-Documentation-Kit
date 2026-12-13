<#
.SYNOPSIS
    Validates a VLAN plan CSV and generates a Markdown document. Read-only: it never touches a switch.
.DESCRIPTION
    Checks for duplicate VLAN IDs, invalid IDs (1-4094), invalid CIDR subnets, overlapping subnets,
    and gateways outside their subnet. Writes a Markdown table you can drop into your documentation.
    CSV columns: VlanId, Name, Subnet, Gateway, Purpose, Owner
.EXAMPLE
    .\New-VlanDocumentation.ps1 -Path .\vlans-example.csv
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateScript({ Test-Path $_ -PathType Leaf })][string]$Path,
    [string]$OutputFile = (Join-Path $PSScriptRoot 'output\vlan-documentation.md')
)

function ConvertTo-UInt32([System.Net.IPAddress]$ip) {
    $b = $ip.GetAddressBytes(); [array]::Reverse($b); [BitConverter]::ToUInt32($b, 0)
}
function Get-Range([string]$cidr) {
    $parts = $cidr -split '/'
    if ($parts.Count -ne 2) { return $null }
    $ip = $null; $len = 0
    if (-not [System.Net.IPAddress]::TryParse($parts[0], [ref]$ip) -or $ip.AddressFamily -ne 'InterNetwork') { return $null }
    if (-not [int]::TryParse($parts[1], [ref]$len) -or $len -lt 0 -or $len -gt 32) { return $null }
    $mask = if ($len -eq 0) { [uint32]0 } else { [uint32]([math]::Pow(2, 32) - [math]::Pow(2, 32 - $len)) }
    $start = (ConvertTo-UInt32 $ip) -band $mask
    $end = $start -bor (-bnot $mask -band [uint32]::MaxValue)
    [pscustomobject]@{ Start = [uint32]$start; End = [uint32]$end }
}

$rows = @(Import-Csv $Path)
$problems = New-Object System.Collections.Generic.List[string]
$ranges = @{}

foreach ($r in $rows) {
    $id = 0
    if (-not [int]::TryParse($r.VlanId, [ref]$id) -or $id -lt 1 -or $id -gt 4094) { $problems.Add("VLAN '$($r.VlanId)' ($($r.Name)): ID must be 1-4094"); continue }
    $range = Get-Range $r.Subnet
    if (-not $range) { $problems.Add("VLAN $id ($($r.Name)): invalid subnet '$($r.Subnet)'"); continue }
    $ranges[$id] = $range
    $gw = $null
    if ($r.Gateway) {
        if (-not [System.Net.IPAddress]::TryParse($r.Gateway, [ref]$gw)) { $problems.Add("VLAN $id ($($r.Name)): invalid gateway '$($r.Gateway)'") }
        else { $g = ConvertTo-UInt32 $gw; if ($g -lt $range.Start -or $g -gt $range.End) { $problems.Add("VLAN $id ($($r.Name)): gateway $($r.Gateway) is outside $($r.Subnet)") } }
    }
}
$dupes = $rows | Group-Object VlanId | Where-Object Count -gt 1
foreach ($d in $dupes) { $problems.Add("Duplicate VLAN ID $($d.Name)") }
$ids = @($ranges.Keys | Sort-Object)
for ($i = 0; $i -lt $ids.Count; $i++) {
    for ($j = $i + 1; $j -lt $ids.Count; $j++) {
        $a = $ranges[$ids[$i]]; $b = $ranges[$ids[$j]]
        if ($a.Start -le $b.End -and $b.Start -le $a.End) { $problems.Add("Subnets of VLAN $($ids[$i]) and VLAN $($ids[$j]) overlap") }
    }
}

$md = New-Object System.Text.StringBuilder
[void]$md.AppendLine('# VLAN documentation'); [void]$md.AppendLine()
[void]$md.AppendLine("Generated $(Get-Date -Format 'yyyy-MM-dd'). Source: $(Split-Path $Path -Leaf)"); [void]$md.AppendLine()
[void]$md.AppendLine('| VLAN | Name | Subnet | Gateway | Purpose | Owner |'); [void]$md.AppendLine('| :-- | :-- | :-- | :-- | :-- | :-- |')
foreach ($r in ($rows | Sort-Object { [int]$_.VlanId })) { [void]$md.AppendLine("| $($r.VlanId) | $($r.Name) | $($r.Subnet) | $($r.Gateway) | $($r.Purpose) | $($r.Owner) |") }
[void]$md.AppendLine(); [void]$md.AppendLine('## Validation')
if ($problems.Count) { foreach ($p in $problems) { [void]$md.AppendLine("- PROBLEM: $p") } } else { [void]$md.AppendLine('- No problems found.') }

$dir = Split-Path $OutputFile -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
Set-Content -Path $OutputFile -Value $md.ToString() -Encoding UTF8
Write-Output "Wrote $OutputFile with $($problems.Count) problem(s)."
$problems | ForEach-Object { Write-Warning $_ }
