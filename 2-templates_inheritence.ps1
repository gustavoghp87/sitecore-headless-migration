#################################################################################################################################
##
##  This script:
##    -adds inheritance to the templates according to the classic mvc website
##
#################################################################################################################################

$targetRoot = Get-Item "/sitecore/templates/Project/HEADLESS_TENANT/Custom Templates"
$byName = @{}
Get-ChildItem $targetRoot.Paths.FullPath -Recurse | Where-Object { $_.TemplateName -eq "Template" } | ForEach-Object {
    $byName[$_.Name] = $_
}
Get-ChildItem "/sitecore/templates/CE" -Recurse | Where-Object { $_.TemplateName -eq "Template" } | ForEach-Object {
    $src = $_
    $dst = $byName[$src.Name]
    if (-not $dst) {
        return
    }
    $bases = $src.Fields["__Base template"].Value -split "\|"
    $add = @()
    foreach ($b in $bases) {
        $bt = Get-Item ("master:" + $b)
        if ($bt.Paths.FullPath -like "/sitecore/templates/CE/*") {
            $name = $bt.Name
            if ($byName.ContainsKey($name)) {
                $add += $byName[$name].ID.ToString()
            }
        }
    }
    if ($add.Count -gt 0) {
        $dst.Editing.BeginEdit() | Out-Null
        $dst.Fields["__Base template"].Value = (($dst.Fields["__Base template"].Value -split "\|") + $add | Select-Object -Unique) -join "|"
        $dst.Editing.EndEdit() | Out-Null
    }
}
